#' Create a standalone Shiny app for the clusterSilhouette module
#'
#' Generates a Shiny application with a selector over the supplied objects, a
#' read-only preview of the selected object's cell metadata, and the silhouette
#' plot with its settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with
#' `example_sce` split into more clusters than it has cell types, on the settings
#' the module gallery ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of `SingleCellExperiment` or `Seurat`
#'   objects, or of widths computed before, as [clusterSilhouette()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [clusterSilhouette()], [sciVizModules::clusterSilhouetteInputsUI()],
#' [sciVizModules::clusterSilhouetteOutputUI()], [sciVizModules::clusterSilhouetteServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- clusterSilhouetteApp()
#' if (interactive()) shiny::runApp(app)
clusterSilhouetteApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("silhouette", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        clusterSilhouetteInputsUI, clusterSilhouetteOutputUI, clusterSilhouetteServer, object_list,
        "Cluster Silhouettes",
        validate = .sil_input,
        preview = .sil_preview,
        preview_title = "Cells",
        preview_note = "Read-only preview of the cells.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}


#' Preview the cells of a clusterSilhouette object
#'
#' @param x As `object` for [clusterSilhouette()].
#' @return A data frame.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_preview
#' @keywords internal
.sil_preview <- function(x) {
    x <- .sil_input(x)
    if (is.data.frame(x)) x else .ditto_preview(x)
}
