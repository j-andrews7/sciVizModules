#' Create a standalone Shiny app for the taxonomySunburst module
#'
#' Generates a Shiny application with modular taxonomy plot components, built
#' with [VizModules::createModuleApp()]: data import, a filterable data table,
#' and the plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with two
#' bundled simulated reports, a stool sample before and after antibiotics, on
#' the settings the module gallery ([sciModuleGalleryApp()]) opens this module
#' on.
#'
#' @param data_list An optional named list of data frames from
#'   [read_kraken_report()].
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [taxonomySunburst()], [read_kraken_report()], [sciVizModules::taxonomySunburstInputsUI()],
#' [sciVizModules::taxonomySunburstOutputUI()], [sciVizModules::taxonomySunburstServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- taxonomySunburstApp()
#' if (interactive()) shiny::runApp(app)
taxonomySunburstApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("taxonomy", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = taxonomySunburstInputsUI,
        output_ui_fn = taxonomySunburstOutputUI,
        server_fn    = taxonomySunburstServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Taxonomic Composition"
    )
}
