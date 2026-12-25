#' Create a standalone Shiny app for the annotationHeatmap module
#'
#' Generates a Shiny application with a selector over the supplied annotations, a
#' read-only preview of the selected one's calls, and the score heatmap with its
#' settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_singler`, a SingleR annotation of simulated blood cells, on the
#' settings the module gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of cell type annotations with their
#'   scores, as [annotationHeatmapInputsUI()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [sciVizModules::annotationHeatmapInputsUI()], [sciVizModules::annotationHeatmapOutputUI()],
#' [sciVizModules::annotationHeatmapServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
#'     app <- annotationHeatmapApp()
#'     if (interactive()) shiny::runApp(app)
#' }
annotationHeatmapApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("annotation", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        annotationHeatmapInputsUI, annotationHeatmapOutputUI, annotationHeatmapServer, object_list,
        "Cell Type Annotation Scores",
        validate = .sa_input,
        preview = .sa_preview,
        preview_title = "Calls",
        preview_note = "Read-only preview of the cells' labels.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
