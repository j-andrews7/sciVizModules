#' Create a standalone Shiny app for the amrGenePresence module
#'
#' Generates a Shiny application with modular resistance-gene heatmap
#' components, built with [VizModules::createModuleApp()]: data import, a
#' filterable data table, and the heatmap with its settings. Needs
#' ComplexHeatmap, InteractiveComplexHeatmap and circlize.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with bundled
#' simulated AMRFinderPlus results for 18 isolates, on the settings the module
#' gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param data_list An optional named list of data frames from [read_amr()].
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [read_amr()], [sciVizModules::amrGenePresenceInputsUI()],
#' [sciVizModules::amrGenePresenceOutputUI()], [sciVizModules::amrGenePresenceServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
#'     requireNamespace("InteractiveComplexHeatmap", quietly = TRUE) &&
#'     requireNamespace("circlize", quietly = TRUE)) {
#'     app <- amrGenePresenceApp()
#'     if (interactive()) shiny::runApp(app)
#' }
amrGenePresenceApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    .assert_heatmap_packages()
    if (is.null(data_list)) {
        example <- .sci_module_example("amr", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = amrGenePresenceInputsUI,
        output_ui_fn = amrGenePresenceOutputUI,
        server_fn    = amrGenePresenceServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "AMR Gene Presence"
    )
}
