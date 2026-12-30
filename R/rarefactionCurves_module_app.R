#' Create a standalone Shiny app for the rarefactionCurves module
#'
#' Generates a Shiny application with a selector over the supplied microbiome
#' experiments, a read-only preview of the selected experiment's samples, and
#' the rarefaction curves with their settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' GlobalPatterns data from the phyloseq package (needs phyloseq), on the
#' settings the module gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @inheritParams taxaAbundanceBarApp
#' @return A Shiny app object.
#'
#' @seealso [rarefactionCurves()], [sciVizModules::rarefactionCurvesInputsUI()],
#' [sciVizModules::rarefactionCurvesOutputUI()], [sciVizModules::rarefactionCurvesServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("phyloseq", quietly = TRUE)) {
#'     app <- rarefactionCurvesApp()
#'     if (interactive()) shiny::runApp(app)
#' }
rarefactionCurvesApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("rarefaction", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .mb_module_app(
        rarefactionCurvesInputsUI, rarefactionCurvesOutputUI, rarefactionCurvesServer, object_list,
        "Rarefaction Curves", defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
