#' Create a standalone Shiny app for the mutationSummary module
#'
#' Generates a Shiny application with modular MAF-summary components, built
#' with [VizModules::createModuleApp()]: data import, a filterable data table,
#' and the plot with its settings.
#'
#' @param data_list An optional named list of MAF data frames or maftools `MAF`
#'   objects. If `NULL` (the default), the TCGA LAML cohort maftools ships is
#'   used (needs maftools), on the settings the module gallery
#'   ([sciModuleGalleryApp()]) opens this module on.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [mutationSummary()], [sciVizModules::mutationSummaryInputsUI()], [sciVizModules::mutationSummaryOutputUI()],
#' [sciVizModules::mutationSummaryServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("maftools", quietly = TRUE)) {
#'     app <- mutationSummaryApp()
#'     if (interactive()) shiny::runApp(app)
#' }
mutationSummaryApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("mafsummary", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    .maf_module_app(
        mutationSummaryInputsUI, mutationSummaryOutputUI, mutationSummaryServer, data_list, "Modular MAF Summary",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
