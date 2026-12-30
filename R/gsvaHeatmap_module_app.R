#' Create a standalone Shiny app for the gsvaHeatmap module
#'
#' Generates a Shiny application with a selector over the supplied score
#' tables, a read-only preview of the selected one's samples, and the heatmap
#' with its settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_gsva`, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of gene set scores, as
#'   [gsvaHeatmapInputsUI()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [sciVizModules::gsvaHeatmapInputsUI()], [sciVizModules::gsvaHeatmapOutputUI()],
#' [sciVizModules::gsvaHeatmapServer()], [sciVizModules::example_gsva]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
#'     requireNamespace("InteractiveComplexHeatmap", quietly = TRUE) &&
#'     requireNamespace("circlize", quietly = TRUE)) {
#'     app <- gsvaHeatmapApp()
#'     if (interactive()) shiny::runApp(app)
#' }
gsvaHeatmapApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    .assert_heatmap_packages()
    if (is.null(object_list)) {
        example <- .sci_module_example("gsva", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        gsvaHeatmapInputsUI, gsvaHeatmapOutputUI, gsvaHeatmapServer, object_list, "Gene Set Scores",
        validate = .gs_input,
        preview = .gs_preview,
        select_label = "Select Scores:",
        preview_title = "Sample Metadata",
        preview_note = "Read-only preview of the samples.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}


#' Sample metadata of a gsvaHeatmap input, for a read-only preview
#'
#' @param x As [.gs_input()] takes it.
#' @return A data frame.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_gs_preview
#' @keywords internal
.gs_preview <- function(x) .se_coldata(.gs_input(x))
