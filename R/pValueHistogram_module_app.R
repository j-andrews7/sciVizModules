#' Create a standalone Shiny app for the pValueHistogram module
#'
#' Generates a Shiny application with modular p-value histogram components,
#' built with [VizModules::createModuleApp()]: data import, a filterable data
#' table, and the plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with the
#' bundled `airway_edger` results, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on. The DESeq2 and limma results of
#' the same experiment can be selected too.
#'
#' @param data_list An optional named list of data frames of test results.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [pValueHistogram()], [sciVizModules::pValueHistogramInputsUI()],
#' [sciVizModules::pValueHistogramOutputUI()], [sciVizModules::pValueHistogramServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- pValueHistogramApp()
#' if (interactive()) shiny::runApp(app)
pValueHistogramApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("pvalhist", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = pValueHistogramInputsUI,
        output_ui_fn = pValueHistogramOutputUI,
        server_fn    = pValueHistogramServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "P-value Histogram"
    )
}
