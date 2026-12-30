#' Create a standalone Shiny app for the barcodeRankPlot module
#'
#' Generates a Shiny application with modular barcode rank components, built with
#' [VizModules::createModuleApp()]: data import, a filterable table of the
#' barcodes, and the plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_droplets`, two simulated runs with their `emptyDrops()`
#' calls, on the settings the module gallery ([sciModuleGalleryApp()]) opens this
#' module on.
#'
#' @param data_list An optional named list of barcode tables, or of count matrices
#'   or `SingleCellExperiment` objects, as [barcodeRankPlot()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [barcodeRankPlot()], [sciVizModules::barcodeRankPlotInputsUI()],
#' [sciVizModules::barcodeRankPlotOutputUI()], [sciVizModules::barcodeRankPlotServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- barcodeRankPlotApp()
#' if (interactive()) shiny::runApp(app)
barcodeRankPlotApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("barcoderank", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)

    createModuleApp(
        inputs_ui_fn = barcodeRankPlotInputsUI,
        output_ui_fn = barcodeRankPlotOutputUI,
        server_fn    = barcodeRankPlotServer,
        data_list    = lapply(data_list, .barcode_frame, arg = "data_list"),
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Barcode Rank Plot"
    )
}
