#' Create a standalone Shiny app for the maPlot module
#'
#' This function generates a Shiny application with modular MA plot components.
#' The app features a **Data Import** section for uploading Excel, CSV and tab-separated files,
#' a **Data Table** for viewing and editing the active dataset, and a **Plot** area
#' for configuring and displaying an interactive MA plot.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with
#' `airway_deseq2` as an example dataset, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on. Uploaded files are added
#' to the available datasets. One that shares a name with an existing dataset
#' replaces it, with a warning.
#'
#' @param data_list An optional named list of data frames. If `NULL` (the default),
#'   `list("airway_deseq2" = airway_deseq2)` is used as example data. Each data frame
#'   must contain a mean abundance (e.g., baseMean), effect size (e.g., log2FoldChange),
#'   and significance (e.g., padj) columns.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @import shiny
#'
#' @seealso [sciVizModules::maPlotInputsUI()], [sciVizModules::maPlotOutputUI()],
#' [sciVizModules::maPlotServer()], [sciVizModules::airway_deseq2]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' # Launch with default example data:
#' app <- maPlotApp()
#' if (interactive()) runApp(app)
#'
#' # Launch with custom data:
#' data(airway_deseq2)
#' app2 <- maPlotApp(list("airway" = airway_deseq2))
#' if (interactive()) runApp(app2)
maPlotApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    # Use default example data when none is provided
    if (is.null(data_list)) {
        example <- .sci_module_example("ma", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }

    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = maPlotInputsUI,
        output_ui_fn = maPlotOutputUI,
        server_fn    = maPlotServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Modular MA Plot"
    )
}
