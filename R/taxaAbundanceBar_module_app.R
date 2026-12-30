#' Create a standalone Shiny app for the taxaAbundanceBar module
#'
#' Generates a Shiny application with a selector over the supplied microbiome
#' experiments, a read-only preview of the selected experiment's samples, and
#' the stacked abundance bars with their settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' GlobalPatterns data from the phyloseq package (needs phyloseq), on the
#' settings the module gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of microbiome experiments; see
#'   [taxaAbundanceBarInputsUI()] for the forms they can take.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [sciVizModules::taxaAbundanceBarInputsUI()], [sciVizModules::taxaAbundanceBarOutputUI()],
#' [sciVizModules::taxaAbundanceBarServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("phyloseq", quietly = TRUE)) {
#'     app <- taxaAbundanceBarApp()
#'     if (interactive()) shiny::runApp(app)
#' }
taxaAbundanceBarApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("taxabar", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .mb_module_app(
        taxaAbundanceBarInputsUI, taxaAbundanceBarOutputUI, taxaAbundanceBarServer, object_list,
        "Taxa Abundance", defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
