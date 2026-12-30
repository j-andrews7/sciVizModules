#' Server logic for the annotationHeatmap module
#'
#' Prepares the scores of a cell type annotation and draws them with the VizModules
#' `ComplexHeatmap_Heatmap` module.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a cell type annotation with its scores, as
#'   [annotationHeatmapInputsUI()] takes it.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [annotationHeatmapInputsUI()].
#' @return The wrapped heatmap module server's return value.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [sciVizModules::annotationHeatmapInputsUI()], [sciVizModules::annotationHeatmapOutputUI()],
#' [sciVizModules::annotationHeatmapApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) annotationHeatmapApp()
#' @export
#' @author Jared Andrews
annotationHeatmapServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .sa_input)
    d <- .sa_defaults(initial, defaults)
    frame <- if (!is.null(initial)) tryCatch(.sa_heatmap_data(initial, d), error = function(e) NULL)
    heat_defaults <- if (is.null(frame)) {
        defaults[setdiff(names(defaults), .sa_keys)]
    } else {
        .sa_heat_defaults(frame, d, defaults)
    }

    .heatmap_wrapper_server(
        id, data, hide.inputs, hide.tabs, heat_defaults,
        stage = function(x, input, isolate_fn) .sa_input(x),
        prepare = function(staged, input, isolate_fn) {
            .sa_heatmap_data(staged, .sci_fill_inputs(list(
                sa.order.by = isolate_fn(input$sa.order.by),
                sa.normalize = isolate_fn(input$sa.normalize),
                sa.drop.pruned = isolate_fn(input$sa.drop.pruned),
                sa.max.labels = isolate_fn(input$sa.max.labels),
                sa.max.cells = isolate_fn(input$sa.max.cells)
            ), d))
        },
        reactive.defaults = function(input, prepared) {
            style <- reactive(.sa_style(isTRUE(input$sa.normalize %||% d$sa.normalize)))
            keys <- setdiff(names(.sa_style(TRUE)), names(defaults))
            stats::setNames(lapply(keys, function(k) {
                force(k)
                reactive(style()[[k]])
            }), keys)
        },
        reset = function(session, x) {
            dd <- .sa_defaults(.sa_input(x), defaults)
            update_viz_select(session, "sa.order.by", selected = dd$sa.order.by)
            for (k in c("sa.normalize", "sa.drop.pruned")) updateMaterialSwitch(session, k, value = isTRUE(dd[[k]]))
            for (k in c("sa.max.labels", "sa.max.cells")) updateNumericInput(session, k, value = dd[[k]])
        }
    )
}
