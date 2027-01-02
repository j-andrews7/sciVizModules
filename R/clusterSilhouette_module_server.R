#' Server logic for the clusterSilhouette module
#'
#' Renders [clusterSilhouette()]. The summary per cluster and the width of each
#' cell are included in the source-data download as two tables.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning what [clusterSilhouetteInputsUI()] takes.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [clusterSilhouetteInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [clusterSilhouette()], [sciVizModules::clusterSilhouetteInputsUI()],
#' [sciVizModules::clusterSilhouetteOutputUI()], [sciVizModules::clusterSilhouetteApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) clusterSilhouetteApp()
#' @export
#' @author Jared Andrews
clusterSilhouetteServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "clusterSilhouette",
        validate = function(x) .sil_input(x, "data"),
        setup = function(input, output, session, object, params) {
            # In a reactive of its own, so a new colour does not take the distances again.
            widths <- reactive({
                isolate_fn <- setup_auto_update_logic(input, params)
                .sil_widths(
                    object(),
                    clusters = blank_to_null(isolate_fn(input$clusters)),
                    reduction = blank_to_null(isolate_fn(input$reduction)),
                    n.dims = isolate_fn(input$n.dims),
                    method = isolate_fn(input$method) %||% "approximate"
                )
            })
            palette_groups <- reactive({
                x <- object()
                if (is.data.frame(x)) {
                    return(levels(x$cluster))
                }
                by <- input$clusters
                if (!nz_value(by) || !by %in% .ditto_metas(x)) {
                    return(character(0))
                }
                levels(droplevels(factor(.ditto_meta_values(x, by))))
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Cluster Colors")

            observe({
                toggle <- function(ids, show) {
                    if (show) show_input(session, setdiff(ids, hide.inputs)) else hide_input(session, ids)
                }
                toggle(c("clusters", "reduction", "n.dims", "method"), !is.data.frame(.sci_soft_errors(object())))
                toggle("points", identical(input$view, "distribution"))
            })
            list(widths = widths, palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(x, input, isolate_fn, state) {
            view <- isolate_fn(input$view)
            points <- isolate_fn(input$points)
            fig <- clusterSilhouette(
                state$widths(),
                view = view %||% "profile",
                points = points %||% "negative",
                show.mean = isTRUE(isolate_fn(input$show.mean)),
                colors = isolate_fn(state$palette_store())
            )
            attr(fig, "table") <- list(summary = attr(fig, "table"), cells = attr(fig, "cells"))
            fig
        },
        reset = function(session, x, defaults, state) {
            d <- .sil_defaults(x, defaults)
            for (k in c("clusters", "reduction", "method", "view", "points")) {
                update_viz_select(session, k, selected = d[[k]])
            }
            updateNumericInput(session, "n.dims", value = d$n.dims)
            updateMaterialSwitch(session, "show.mean", value = isTRUE(d$show.mean))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
        }
    )
}
