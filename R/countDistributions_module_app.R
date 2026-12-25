#' Create a standalone Shiny app for the countDistributions module
#'
#' Generates a Shiny application with a selector over the supplied experiments, a
#' read-only preview of the selected experiment's samples, and the count
#' distributions with their settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' airway experiment from the airway package, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of `SummarizedExperiment`s of
#'   counts, edgeR `DGEList`s or count matrices.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [countDistributions()], [sciVizModules::countDistributionsInputsUI()],
#' [sciVizModules::countDistributionsOutputUI()], [sciVizModules::countDistributionsServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("airway", quietly = TRUE)) {
#'     app <- countDistributionsApp()
#'     if (interactive()) shiny::runApp(app)
#' }
countDistributionsApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("countdist", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        countDistributionsInputsUI, countDistributionsOutputUI, countDistributionsServer, object_list,
        "Count Distributions",
        validate = function(x) .as_count_se(x, "object_list element"),
        preview = function(x) .se_coldata(.as_count_se(x)),
        select_label = "Select Experiment:",
        preview_title = "Sample Metadata",
        preview_note = "Read-only preview of the experiment's samples.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
