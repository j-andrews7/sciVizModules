#' Server logic for the dittoFreqPlot module
#'
#' This module builds a per-sample frequency plot with
#' [dittoSeq::dittoFreqPlot()] and renders it as an interactive `plotly` figure.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning a `SingleCellExperiment`, `Seurat`, or
#'   `SummarizedExperiment` object.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [dittoFreqPlotInputsUI()].
#' @return The `moduleServer` function for the dittoFreqPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom colourpicker updateColourInput
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom dittoSeq dittoFreqPlot
#'
#' @seealso [dittoSeq::dittoFreqPlot()], [sciVizModules::dittoFreqPlotInputsUI()],
#' [sciVizModules::dittoFreqPlotOutputUI()], [sciVizModules::dittoFreqPlotApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) dittoFreqPlotApp()
#' @export
#' @author Jacob Martin, Jared Andrews
dittoFreqPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    data_reactive <- data

    moduleServer(id, function(input, output, session) {
        # Resolve any reactive() entries in `defaults` server-side, so a parent
        # app driving a parameter costs one render rather than a client round-trip.
        params <- setup_reactive_defaults(defaults, input, session)
        plot_source <- session$ns("dittoFreqPlot")
        edit_store <- setup_manual_edits(input, session, plot_source)

        ns <- session$ns

        # dittoFreqPlot always facets by var level, so there is no main title to style.
        hide_input(session, c(hide.inputs, main_title_input_ids))
        if (!is.null(hide.tabs)) {
            for (tab.name in hide.tabs) hideTab(inputId = "dittoFreqPlotTabsetPanel", target = tab.name)
        }

        default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

        # Palette groups come from color.by, falling back to group.by.
        palette_groups <- reactive({
            obj <- data_reactive()
            if (is.null(obj)) {
                return(character(0))
            }
            col <- blank_to_null(input$color.by) %||% blank_to_null(input$group.by)
            if (is.null(col)) {
                return(character(0))
            }
            .ditto_group_levels(obj, col)
        })

        # The group-to-colour mapping the plot draws with. The picker is rebuilt
        # by renderUI() whenever the group set changes, and the value it then
        # reports is exactly what the server seeded it with -- reading the raw
        # input would rebuild the plot for that echo, on load and again the first
        # time the user opens the tab the picker lives on. See
        # VizModules::setup_group_colors().
        palette_store <- setup_group_colors(
            input, "palette.colours", palette_groups,
            default_palette_values, defaults, params
        )

        output$palette.selection <- renderUI({
            groups <- palette_groups()
            if (length(groups) == 0) {
                return(NULL)
            }
            initial_colors <- isolate(resolve_palette(
                groups, input$palette.colours, default_palette_values,
                default_group_colors(defaults, "palette.colours")
            ))
            # Seed the store with what the picker is built from, so its first
            # report back is a no-op rather than a change.
            palette_store(initial_colors)
            multiColorPicker(
                ns("palette.colours"),
                label = "Group Colors",
                groups = groups,
                palette_options = default_palettes()[["choices"]],
                selected_palette = "dittoColors",
                colors = initial_colors,
                compact = TRUE
            )
        })

        observeEvent(input$reset, {
            obj <- data_reactive()
            req(obj)
            disc <- .ditto_discrete_metas(obj)
            update_viz_select(session, "var",
                selected = get_default(defaults, "var", if (length(disc)) disc[1] else ""))
            update_viz_select(session, "sample.by", selected = get_default(defaults, "sample.by", ""))
            update_viz_select(session, "group.by", selected = get_default(defaults, "group.by",
                if (length(disc) >= 2) disc[2] else if (length(disc)) disc[1] else ""))
            update_viz_select(session, "color.by", selected = get_default(defaults, "color.by", ""))
            update_viz_select(session, "scale", selected = get_default(defaults, "scale", "percent"))
            update_viz_select(session, "plots",
                selected = get_default(defaults, "plots", c("boxplot", "jitter")))
            updateMaterialSwitch(session, "max.normalize", value = get_default(defaults, "max.normalize", FALSE))
            updateNumericInput(session, "jitter.size", value = get_default(defaults, "jitter.size", 1))
            updateColourInput(session, "jitter.color", value = get_default(defaults, "jitter.color", "#000000"))
            updateNumericInput(session, "jitter.width", value = get_default(defaults, "jitter.width", 0.2))
            updateNumericInput(session, "boxplot.width", value = get_default(defaults, "boxplot.width", 0.4))
            updateNumericInput(session, "vlnplot.width", value = get_default(defaults, "vlnplot.width", 1))
            reset_group_colors(session, "palette.colours", defaults, palette_groups(), default_palette_values)
            .ditto_reset_uniform(session, defaults, edit_store)
        })

        # What is drawn, cached by cached_structure(): it runs again only for a
        # change to the data, to `extra`, or to an input read here as
        # isolate_fn(input$key). A styling change re-runs generate_*() alone.
        draw_dittoFreqPlot <- function(isolate_fn) {
            obj <- data_reactive()
            req(obj)

            var <- isolate_fn(input$var)
            group.by <- isolate_fn(input$group.by)
            req(nz_value(var), nz_value(group.by))

            plots <- isolate_fn(input$plots)
            req(length(plots) > 0)

            sample.by <- isolate_fn(input$sample.by)
            sample.by <- blank_to_null(sample.by)
            color.by <- isolate_fn(input$color.by)
            color.by <- blank_to_null(color.by) %||% group.by
            obj <- .ditto_factor_groups(obj, list(var, group.by, color.by, sample.by))

            groups <- isolate_fn(palette_groups())
            color.panel <- default_palette_values
            if (length(groups) > 0) {
                palette_values <- resolve_palette(
                    groups, isolate_fn(palette_store()), default_palette_values,
                    default_group_colors(defaults, "palette.colours")
                )
                color.panel <- palette_values[groups]
            }

            # Making theme arguments for uniform aesthetic 
            additional_theme <- create_ggplot_axis_style(input, isolate_fn = isolate_fn)
            theme_style <- theme_bw() + theme(
                panel.border = additional_theme$panel.border,
                axis.line = additional_theme$axis.line,
                axis.ticks = additional_theme$axis.ticks,
                strip.background = element_blank()
            )

            vlnplot.width <- na_to_null(isolate_fn(input$vlnplot.width)) %||% 1
            boxplot.width <- na_to_null(isolate_fn(input$boxplot.width)) %||% 0.4
            # ggplot2 draws a jitter layer's seed when the layer is created, so build under
            # a fixed one or the points jump to new positions on every rebuild.
            gg <- with_stable_seed(dittoSeq::dittoFreqPlot(
                object = obj,
                var = var,
                sample.by = sample.by,
                group.by = group.by,
                color.by = color.by,
                scale = isolate_fn(input$scale),
                plots = plots,
                max.normalize = isolate_fn(input$max.normalize),
                jitter.size = na_to_null(isolate_fn(input$jitter.size)) %||% 1,
                jitter.width = na_to_null(isolate_fn(input$jitter.width)) %||% 0.2,
                jitter.color = isolate_fn(input$jitter.color),
                boxplot.width = boxplot.width,
                vlnplot.width = vlnplot.width,
                color.panel = color.panel, 
                theme = theme_style
            ))

            fig <- .ditto_layer_widths(plotly::ggplotly(gg), plots, vlnplot.width, boxplot.width)
            list(fig = fig, faceted = TRUE)
        }
        base_dittoFreqPlot <- cached_structure(draw_dittoFreqPlot, input, session, data_reactive,
            params = params, extra = function() list(palette_groups(), palette_store())
        )

        # How it looks: re-run for a styling change, without redrawing.
        generate_dittoFreqPlot <- reactive({
            isolate_fn <- setup_auto_update_logic(input, params)
            base <- base_dittoFreqPlot()
            .sci_finalize_plotly(base$fig, input, isolate_fn, faceted = base$faceted)
        })

        output$dittoFreqPlot <- .sci_render_plotly(generate_dittoFreqPlot, input, plot_source, edit_store, session,
            guard = function() req(input$var, input$group.by, input$plots)
        )

        AllInputs <- reactive({
            reactiveValuesToList(input)
        })

        plot_source_reactive <- reactive({
            collect_source_data(
                plot_reactive = generate_dittoFreqPlot,
                inputs_reactive = AllInputs()
            )
        })

        output$download.source <- create_source_download_handler(
            data_list = plot_source_reactive,
            filename_base = "dittoFreqPlot_source"
        )

        return(plot_source_reactive)
    })
}
