#' Server logic for the dittoDimHex module
#'
#' This module builds a hexagonal-bin dimensionality-reduction plot with
#' [dittoSeq::dittoDimHex()] and renders it as an interactive `plotly` figure.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning a `SingleCellExperiment`, `Seurat`, or
#'   `SummarizedExperiment` object.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [dittoDimHexInputsUI()].
#' @return The `moduleServer` function for the dittoDimHex module.
#'
#' @import shiny
#' @import plotly
#' @importFrom colourpicker updateColourInput
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom dittoSeq dittoDimHex
#'
#' @seealso [dittoSeq::dittoDimHex()], [sciVizModules::dittoDimHexInputsUI()],
#' [sciVizModules::dittoDimHexOutputUI()], [sciVizModules::dittoDimHexApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) dittoDimHexApp()
#' @export
#' @author Jacob Martin
dittoDimHexServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    data_reactive <- data

    moduleServer(id, function(input, output, session) {
        # Resolve any reactive() entries in `defaults` server-side, so a parent
        # app driving a parameter costs one render rather than a client round-trip.
        params <- setup_reactive_defaults(defaults, input, session)
        plot_source <- session$ns("dittoDimHex")
        edit_store <- setup_manual_edits(input, session, plot_source)

        hide_input(session, hide.inputs)
        if (!is.null(hide.tabs)) {
            for (tab.name in hide.tabs) hideTab(inputId = "dittoDimHexTabsetPanel", target = tab.name)
        }

        default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

        # "Color Method" is free text naming a summary function, so it reports on
        # every keystroke; without this the plot rebinds and redraws the hexes
        # once per character. See .sci_debounced_input().
        color_method_text <- .sci_debounced_input(input, "color.method", params)

        observeEvent(input$reset, {
            obj <- data_reactive()
            req(obj)
            update_viz_select(session, "color.var", selected = get_default(defaults, "color.var", ""))
            update_viz_select(session, "reduction.use",
                selected = get_default(defaults, "reduction.use", get_default_reduction(obj)))
            updateNumericInput(session, "dim.1", value = get_default(defaults, "dim.1", 1))
            updateNumericInput(session, "dim.2", value = get_default(defaults, "dim.2", 2))
            updateNumericInput(session, "bins", value = get_default(defaults, "bins", 30))
            updateTextInput(session, "color.method", value = get_default(defaults, "color.method", ""))
            update_viz_select(session, "split.by", selected = get_default(defaults, "split.by", ""))
            updateColourInput(session, "min.color", value = get_default(defaults, "min.color", "#F0E442"))
            updateColourInput(session, "max.color", value = get_default(defaults, "max.color", "#0072B2"))
            updateNumericInput(session, "min.opacity", value = get_default(defaults, "min.opacity", 0.2))
            updateNumericInput(session, "max.opacity", value = get_default(defaults, "max.opacity", 1))
            updateMaterialSwitch(session, "do.contour", value = get_default(defaults, "do.contour", FALSE))
            updateMaterialSwitch(session, "do.ellipse", value = get_default(defaults, "do.ellipse", FALSE))
            .ditto_reset_uniform(session, defaults, edit_store)
        })

        observeEvent(input$split.by, {
            split.set <- nz_value(input$split.by)
            toggle_facet_title_inputs(session, split.set, hidden = hide.inputs)
        }, ignoreNULL = FALSE)

        # What is drawn, cached by cached_structure(): it runs again only for a
        # change to the data, to `extra`, or to an input read here as
        # isolate_fn(input$key). A styling change re-runs generate_*() alone.
        draw_dittoDimHex <- function(isolate_fn) {
            obj <- data_reactive()
            req(obj)

            reduction.use <- isolate_fn(input$reduction.use)
            req(nz_value(reduction.use))

            color.var <- isolate_fn(input$color.var)
            color.var <- blank_to_null(color.var)

            color.method <- isolate_fn(color_method_text())
            color.method <- blank_to_null(color.method)

            split.by <- isolate_fn(input$split.by)
            split.by <- blank_to_null(split.by)

            # Making theme arguments for uniform aesthetic
            additional_theme <- create_ggplot_axis_style(input, isolate_fn = isolate_fn)
            theme_style <- theme_bw() + theme(
                panel.border = additional_theme$panel.border,
                axis.line = additional_theme$axis.line,
                axis.ticks = additional_theme$axis.ticks,
                strip.background = element_blank()
            )

            gg <- dittoSeq::dittoDimHex(
                object = obj,
                color.var = color.var,
                bins = na_to_null(isolate_fn(input$bins)) %||% 30,
                color.method = color.method,
                reduction.use = reduction.use,
                dim.1 = na_to_null(isolate_fn(input$dim.1)) %||% 1,
                dim.2 = na_to_null(isolate_fn(input$dim.2)) %||% 2,
                split.by = split.by,
                min.color = isolate_fn(input$min.color),
                max.color = isolate_fn(input$max.color),
                min.opacity = na_to_null(isolate_fn(input$min.opacity)) %||% 0.2,
                max.opacity = na_to_null(isolate_fn(input$max.opacity)) %||% 1,
                do.contour = isolate_fn(input$do.contour),
                do.ellipse = isolate_fn(input$do.ellipse),
                color.panel = default_palette_values,
                theme = theme_style
            )

            list(fig = plotly::ggplotly(gg), faceted = !is.null(split.by))
        }
        base_dittoDimHex <- cached_structure(draw_dittoDimHex, input, session, data_reactive,
            params = params, extra = function() list(color_method_text())
        )

        # How it looks: re-run for a styling change, without redrawing.
        generate_dittoDimHex <- reactive({
            isolate_fn <- setup_auto_update_logic(input, params)
            base <- base_dittoDimHex()
            .sci_finalize_plotly(base$fig, input, isolate_fn, faceted = base$faceted)
        })

        output$dittoDimHex <- .sci_render_plotly(generate_dittoDimHex, input, plot_source, edit_store, session,
            guard = function() req(input$reduction.use)
        )

        AllInputs <- reactive({
            reactiveValuesToList(input)
        })

        plot_source_reactive <- reactive({
            collect_source_data(
                plot_reactive = generate_dittoDimHex,
                inputs_reactive = AllInputs()
            )
        })

        output$download.source <- create_source_download_handler(
            data_list = plot_source_reactive,
            filename_base = "dittoDimHex_source"
        )

        return(plot_source_reactive)
    })
}
