#' Create a standalone Shiny app for the modelForestPlot module
#'
#' Generates a Shiny application with modular forest plot components, built with
#' [VizModules::createModuleApp()]: data import, a filterable data table, and the
#' plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with the
#' bundled `survival_lung` dataset.
#'
#' With the example data, the app opens on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param data_list An optional named list of data frames. If `NULL` (the default),
#'   `list("survival_lung" = survival_lung)` is used as example data.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [sciVizModules::modelForestPlotInputsUI()], [sciVizModules::modelForestPlotOutputUI()],
#' [sciVizModules::modelForestPlotServer()], [sciVizModules::modelForestPlot()],
#' [sciVizModules::survival_lung]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- modelForestPlotApp()
#' if (interactive()) shiny::runApp(app)
modelForestPlotApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("forest", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }

    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) {
        stopifnot(is.data.frame(data))
    })

    createModuleApp(
        inputs_ui_fn = modelForestPlotInputsUI,
        output_ui_fn = modelForestPlotOutputUI,
        server_fn    = modelForestPlotServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Modular Forest Plot"
    )
}
