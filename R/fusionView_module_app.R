#' Create a standalone Shiny app for the fusionView module
#'
#' Generates a Shiny application with modular gene fusion view components,
#' built with [VizModules::createModuleApp()]: data import, a filterable data
#' table of fusion calls, and the ProteinPaint view with the read-support plot
#' and their settings.
#'
#' When `data` is not provided (or `NULL`), the app launches with the
#' bundled [example_fusions], on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on: TPM3::NTRK1 selected, with its
#' junction reads and spanning fragments in every sample carrying it.
#'
#' The ProteinPaint view needs a network connection to the ProteinPaint server
#' (see [fusionView()]).
#'
#' @param data An optional data frame of fusion calls, or a named list of them
#'   (the app offers each). If `NULL` (the default), the bundled
#'   [example_fusions] is used.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [fusionView()], [fusionReadSupport()], [sciVizModules::fusionViewInputsUI()],
#' [sciVizModules::fusionViewOutputUI()], [sciVizModules::fusionViewServer()],
#' [sciVizModules::example_fusions]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- fusionViewApp()
#' if (interactive()) shiny::runApp(app)
fusionViewApp <- function(data = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    data_list <- if (is.data.frame(data)) list(fusions = data) else data
    if (is.null(data_list)) {
        example <- .sci_module_example("fusion", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }
    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(d) stopifnot(is.data.frame(d)))

    createModuleApp(
        inputs_ui_fn = fusionViewInputsUI,
        output_ui_fn = fusionViewOutputUI,
        server_fn    = fusionViewServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Gene Fusion View"
    )
}
