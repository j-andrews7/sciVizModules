#' Create a standalone Shiny app for the pseudotimeExpression module
#'
#' Generates a Shiny application with a selector over the supplied objects, a
#' read-only preview of the selected object's cell metadata, and the pseudotime
#' plot with its settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_trajectory`, simulated cells that slingshot ordered along two
#' lineages, on the settings the module gallery ([sciModuleGalleryApp()]) opens
#' this module on.
#'
#' @param object_list An optional named list of objects with a pseudotime, as
#'   [pseudotimeExpression()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [pseudotimeExpression()], [sciVizModules::pseudotimeExpressionInputsUI()],
#' [sciVizModules::pseudotimeExpressionOutputUI()], [sciVizModules::pseudotimeExpressionServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- pseudotimeExpressionApp()
#' if (interactive()) shiny::runApp(app)
pseudotimeExpressionApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("pseudotime", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        pseudotimeExpressionInputsUI, pseudotimeExpressionOutputUI, pseudotimeExpressionServer, object_list,
        "Expression along Pseudotime",
        validate = .pt_input,
        preview = .ditto_preview,
        preview_title = "Cells",
        preview_note = "Read-only preview of the cell metadata.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}
