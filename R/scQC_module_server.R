#' Server logic for the scQC module
#'
#' Renders [scQC()]. The cut-offs per sample and the cells with their verdicts are
#' included in the source-data download as two tables.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a data frame of per-cell metrics or an
#'   object that holds them, as [scQC()] takes it.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [scQCInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [scQC()], [sciVizModules::scQCInputsUI()], [sciVizModules::scQCOutputUI()],
#' [sciVizModules::scQCApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) scQCApp()
#' @export
#' @author Jared Andrews
scQCServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]
    # The reasons have colours of their own, which the caller's override.
    palette_defaults <- as.list(defaults)
    own <- as.list(palette_defaults$palette.colours)
    reasons <- as.list(.qc_status_colors(c("Kept", "Library size", "Detected genes", "Mitochondrial share", "Several")))
    palette_defaults$palette.colours <- unlist(utils::modifyList(reasons, own))

    defaults <- .qc_base_defaults(.sci_initial_data(data, .qc_frame), defaults)

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "scQC",
        validate = .qc_frame,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                if (identical(input$view, "scatter")) {
                    metrics <- input$metrics
                    return(c("Kept", .qc_labels(if (length(metrics)) metrics else .qc_default_metrics(object())),
                        "Several"))
                }
                by <- input$sample.by
                if (!nz_value(by) || !by %in% names(object())) {
                    return("All cells")
                }
                levels(factor(object()[[by]]))
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, palette_defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, palette_defaults, "Colors")
            # The scatter has neither violins nor panels.
            observe({
                own <- c("points", "flag.color", "ncol")
                if (identical(input$view, "scatter")) {
                    hide_input(session, own)
                } else {
                    show_input(session, setdiff(own, hide.inputs))
                }
            })
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(df, input, isolate_fn, state) {
            view <- isolate_fn(input$view)
            points <- isolate_fn(input$points)
            flag.color <- isolate_fn(input$flag.color)
            cutoff.color <- isolate_fn(input$cutoff.color)
            metrics <- isolate_fn(input$metrics)
            fig <- scQC(
                df,
                metrics = intersect(metrics, names(df)),
                sample.by = blank_to_null(isolate_fn(input$sample.by)),
                view = view %||% "violin",
                nmads = isolate_fn(input$nmads),
                flag.high = isTRUE(isolate_fn(input$flag.high)),
                min.counts = isolate_fn(input$min.counts),
                min.features = isolate_fn(input$min.features),
                max.percent = isolate_fn(input$max.percent),
                points = points %||% "flagged",
                colors = isolate_fn(state$palette_store()),
                flag.color = flag.color %||% "#D7191C",
                cutoff.color = cutoff.color %||% "#333333",
                ncol = isolate_fn(input$ncol)
            )
            attr(fig, "table") <- list(summary = attr(fig, "table"), cells = attr(fig, "cells"))
            fig
        },
        reset = function(session, df, defaults, state) {
            d <- .qc_defaults(df, defaults)
            for (k in c("view", "sample.by", "metrics", "points")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("nmads", "min.counts", "min.features", "max.percent", "ncol")) {
                updateNumericInput(session, k, value = d[[k]])
            }
            for (k in c("flag.color", "cutoff.color")) updateColourInput(session, k, value = d[[k]])
            updateMaterialSwitch(session, "flag.high", value = isTRUE(d$flag.high))
            reset_group_colors(session, "palette.colours", palette_defaults, state$palette_groups(),
                default_palette_values)
        }
    )
}
