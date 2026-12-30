#' Create a standalone Shiny app for the spatialSpotPlot module
#'
#' Generates a Shiny application with a selector over the supplied objects, a
#' read-only preview of the selected object's spots, and the spatial plot with its
#' settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the bundled
#' `example_spatial`, simulated Visium spots, over the image of a mouse brain
#' section when SpatialExperiment is installed, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on.
#'
#' @param object_list An optional named list of objects with positions, as
#'   [spatialSpotPlotInputsUI()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [sciVizModules::spatialSpotPlotInputsUI()], [sciVizModules::spatialSpotPlotOutputUI()],
#' [sciVizModules::spatialSpotPlotServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' data(example_spatial)
#' app <- spatialSpotPlotApp(list(section = example_spatial))
#' if (interactive()) shiny::runApp(app)
spatialSpotPlotApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("spatial", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        spatialSpotPlotInputsUI, spatialSpotPlotOutputUI, spatialSpotPlotServer, object_list, "Spatial Plot",
        validate = .sp_input,
        preview = .ditto_preview,
        preview_title = "Spots",
        preview_note = "Read-only preview of the spots' metadata.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
