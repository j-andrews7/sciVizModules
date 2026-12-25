#' Create a standalone Shiny app for the meanVariance module
#'
#' Generates a Shiny application with a selector over the supplied objects, a
#' read-only preview of the selected object's estimates, and the mean-variance
#' plot with its settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with DESeq2
#' dispersions estimated on 2,000 genes of the airway experiment (needs DESeq2
#' and airway), on the settings the module gallery ([sciModuleGalleryApp()])
#' opens this module on.
#'
#' @param object_list An optional named list of fitted objects or expression
#'   data, as [mean_variance()] takes them. They can come from different packages.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [mean_variance()], [sciVizModules::meanVarianceInputsUI()],
#' [sciVizModules::meanVarianceOutputUI()], [sciVizModules::meanVarianceServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(600, 20), 100, dimnames = list(paste0("gene", 1:100), NULL))
#' app <- meanVarianceApp(list(simulated = counts), defaults = list(mv.transform = "log2"))
#' if (interactive()) shiny::runApp(app)
meanVarianceApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("meanvar", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        meanVarianceInputsUI, meanVarianceOutputUI, meanVarianceServer, object_list, "Mean-Variance Plot",
        validate = .mv_views,
        preview = mean_variance,
        preview_title = "Estimates",
        preview_note = "Read-only preview of the first view's estimates.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
