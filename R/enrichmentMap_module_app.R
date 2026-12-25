#' Create a standalone Shiny app for the enrichmentMap module
#'
#' Generates a Shiny application with modular enrichment map components, built
#' with [VizModules::createModuleApp()]: data import, a filterable data table,
#' and the plot with its settings.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_ora`, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param data_list An optional named list of data frames of enriched terms, each
#'   with a column of the terms' genes. Convert a clusterProfiler result with
#'   `as.data.frame()`.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [enrichmentMap()], [sciVizModules::enrichmentMapInputsUI()],
#' [sciVizModules::enrichmentMapOutputUI()], [sciVizModules::enrichmentMapServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- enrichmentMapApp()
#' if (interactive()) shiny::runApp(app)
enrichmentMapApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(data_list)) {
        example <- .sci_module_example("emap", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = enrichmentMapInputsUI,
        output_ui_fn = enrichmentMapOutputUI,
        server_fn    = enrichmentMapServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Enrichment Map"
    )
}
