#' Server logic for the goFanPlot module
#'
#' This module builds a GO enrichment sunburst ("fan") plot with
#' [GOfan::sunburstGO()] (via [goFanPlot()]) and renders it as an interactive
#' `plotly` figure.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning the enrichment results data frame. Must
#'   contain a column of GO identifiers and a numeric column to colour by. Values that
#'   are not data frames are coerced with [as.data.frame()]; a `NULL` value is
#'   treated as "not ready yet" and the module waits for data.
#' @param hide.inputs A character vector of input IDs to hide. These will still
#'   be initialized and their values passed to the plot function, but the user
#'   will not be able to see/adjust them in the UI.
#' @param hide.tabs A character vector of tab names to hide.
#' @param defaults A named list of default values used when resetting the
#'   inputs. Typically the same list passed to [goFanPlotInputsUI()].
#' @return The `moduleServer` function for the goFanPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [GOfan::sunburstGO()], [sciVizModules::goFanPlot()],
#' [sciVizModules::goFanPlotInputsUI()], [sciVizModules::goFanPlotOutputUI()],
#' [sciVizModules::goFanPlotApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) goFanPlotApp()
#' @export
#' @author Jacob Martin, Jared Andrews
goFanPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    # A NULL (a parent app switching datasets) becomes a silent wait, and anything
    # coercible, such as a DataFrame, is converted before the module reads it.
    data_reactive <- require_data_frame(data)

    moduleServer(id, function(input, output, session) {
        plot_source <- session$ns("goFanPlot")
        edit_store <- setup_manual_edits(input, session, plot_source)

        hide_input(session, hide.inputs)
        if (!is.null(hide.tabs)) {
            for (tab.name in hide.tabs) hideTab(inputId = "goFanPlotTabsetPanel", target = tab.name)
        }

        observeEvent(input$reset, {
            df <- data_reactive()
            req(df)

            detected.id <- .gofan_id_col(df)
            id.choices <- names(df)[vapply(df, function(x) !is.numeric(x), logical(1))]
            if (is.null(detected.id)) detected.id <- if (length(id.choices)) id.choices[1] else ""
            detected.fill <- .detect_column(df, .enrichment_pval_candidates, numeric = TRUE)
            num.choices <- names(df)[vapply(df, is.numeric, logical(1))]
            if (is.null(detected.fill)) detected.fill <- if (length(num.choices)) num.choices[1] else ""

            update_viz_select(session, "term.id", selected = get_default(defaults, "term.id", detected.id))
            update_viz_select(session, "onto", selected = get_default(defaults, "onto", .gofan_onto(df)))
            update_viz_select(session, "org", selected = get_default(defaults, "org", "org.Hs.eg.db"))
            update_viz_select(session, "fill", selected = get_default(defaults, "fill", detected.fill))
            update_viz_select(session, "palette", selected = get_default(defaults, "palette", "Viridis"))
            update_viz_select(session, "sub_rect", selected = get_default(defaults, "sub_rect", ""))
            updateNumericInput(session, "go.annotation.level.cutoff",
                value = get_default(defaults, "go.annotation.level.cutoff", 4))
            updateNumericInput(session, "filter.nodes.by.edge.number",
                value = get_default(defaults, "filter.nodes.by.edge.number", 2))
            updateMaterialSwitch(session, "fill.na.by.0", value = get_default(defaults, "fill.na.by.0",
                !get_default(defaults, "fill", detected.fill) %in% .enrichment_pval_candidates))
            reset_plotly_inputs(session, defaults)
            reset_manual_edits(edit_store)
        })

        # Terms missing from the data cannot be coloured as 0 for a p-value column,
        # so the switch follows the colour column. Frozen only when it changes, as a
        # value that does not is never reported back.
        observeEvent(input$fill, {
            value <- get_default(defaults, "fill.na.by.0", !input$fill %in% .enrichment_pval_candidates)
            if (!identical(value, input$fill.na.by.0)) {
                freezeReactiveValue(input, "fill.na.by.0")
                updateMaterialSwitch(session, "fill.na.by.0", value = value)
            }
        }, ignoreInit = TRUE, priority = 10)

        # What is drawn, cached by cached_structure(): it runs again only for a
        # change to the data, to `extra`, or to an input read here as
        # isolate_fn(input$key). A styling change re-runs generate_*() alone.
        draw_goFanPlot <- function(isolate_fn) {
            df <- data_reactive()
            req(df)

            term.id <- isolate_fn(input$term.id)
            fill <- isolate_fn(input$fill)
            req(nz_value(term.id), nz_value(fill))
            req(term.id %in% names(df), fill %in% names(df))

            sub_rect <- isolate_fn(input$sub_rect)
            sub_rect <- blank_to_null(sub_rect)

            fig <- goFanPlot(
                data = df,
                org = isolate_fn(input$org),
                term.id = term.id,
                fill = fill,
                palette = isolate_fn(input$palette),
                sub_rect = sub_rect,
                onto = isolate_fn(input$onto),
                go.annotation.level.cutoff = na_to_null(isolate_fn(input$go.annotation.level.cutoff)) %||% 4,
                filter.nodes.by.edge.number = na_to_null(isolate_fn(input$filter.nodes.by.edge.number)) %||% 2,
                fill.na.by.0 = isolate_fn(input$fill.na.by.0)
            )
            list(fig = fig)
        }
        base_goFanPlot <- cached_structure(draw_goFanPlot, input, session, data_reactive)

        # How it looks: re-run for a styling change, without redrawing.
        generate_goFanPlot <- reactive({
            isolate_fn <- setup_auto_update_logic(input)

            # Apply the generic (non-cartesian) plotly styling: title and export
            # config. Axis/legend/reference-line controls do not apply to a
            # radial sunburst layout and are intentionally omitted, as are the
            # shape-drawing modebar buttons, which need cartesian axes.
            fig <- VizModules::apply_title_layout(base_goFanPlot()$fig, input, isolate_fn)
            config_list <- add_plot_config(
                download.format = isolate_fn(input$download.format),
                include.modebar.buttons = FALSE, facet.by = NULL
            )
            fig <- do.call(config, c(list(p = fig), config_list))
            fig
        })

        output$goFanPlot <- .sci_render_plotly(generate_goFanPlot, input, plot_source, edit_store, session,
            guard = function() req(input$term.id, input$fill)
        )

        AllInputs <- reactive({
            reactiveValuesToList(input)
        })

        plot_source_reactive <- reactive({
            collect_source_data(
                plot_reactive = generate_goFanPlot,
                inputs_reactive = AllInputs()
            )
        })

        output$download.source <- create_source_download_handler(
            data_list = plot_source_reactive,
            filename_base = "goFanPlot_source"
        )

        return(plot_source_reactive)
    })
}
