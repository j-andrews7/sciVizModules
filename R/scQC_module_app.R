#' Create a standalone Shiny app for the scQC module
#'
#' Generates a Shiny application with modular cell quality components, built with
#' [VizModules::createModuleApp()]: data import, a filterable table of the cells,
#' and the plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_cell_qc` metrics of four simulated samples, on the settings
#' the module gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param data_list An optional named list of data frames of per-cell metrics, or
#'   of objects that hold them, as [scQC()] takes them. Their cell metadata is
#'   what the table shows.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [scQC()], [sciVizModules::scQCInputsUI()], [sciVizModules::scQCOutputUI()],
#' [sciVizModules::scQCServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- scQCApp()
#' if (interactive()) shiny::runApp(app)
scQCApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("scqc", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)

    createModuleApp(
        inputs_ui_fn = scQCInputsUI,
        output_ui_fn = scQCOutputUI,
        server_fn    = scQCServer,
        data_list    = lapply(data_list, .qc_frame, arg = "data_list"),
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Cell Quality Control"
    )
}
