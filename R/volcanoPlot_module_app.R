#' Create a standalone Shiny app for the volcanoPlot module
#'
#' This function generates a Shiny application with modular volcano plot components.
#' The app features a **Data Import** section for uploading Excel, CSV and tab-separated files,
#' a **Data Table** for viewing and editing the active dataset, and a **Plot** area
#' for configuring and displaying an interactive volcano plot.
#'
#' When `data_list` is not provided (or `NULL`), the app launches with
#' `airway_deseq2` as an example dataset, on the settings the module gallery
#' ([sciModuleGalleryApp()]) opens this module on: thresholds of FDR 0.05 and a
#' two-fold change, with some well-known dexamethasone-responsive genes
#' labelled. Uploaded files are added to the available datasets. One that shares
#' a name with an existing dataset replaces it, with a warning.
#'
#' @param data_list An optional named list of data frames. If `NULL` (the default),
#'   `list("airway_deseq2" = airway_deseq2)` is used as example data. Each data frame
#'   must contain effect size (e.g., log2FoldChange) and significance (e.g., padj) columns.
#' @param defaults A named list of input IDs and their default values to apply on
#'   startup. With the example data, they are applied over the settings the module
#'   gallery opens the module on, a key given here replacing its showcase value.
#' @param hide.inputs A character vector of input IDs to hide. Their values are still
#'   initialized and used, but the controls are not shown in the UI.
#' @param hide.tabs A character vector of tab names to hide. Inputs in these tabs are
#'   still initialized and used. `NULL` (the default) keeps the module's own default.
#' @return A Shiny app object.
#'
#' @import shiny
#'
#' @seealso [sciVizModules::volcanoPlotInputsUI()], [sciVizModules::volcanoPlotOutputUI()],
#' [sciVizModules::volcanoPlotServer()], [sciVizModules::airway_deseq2]
#'
#' @export
#' @author Jacob Martin
#' @examples
#' library(sciVizModules)
#' # Launch with default example data:
#' app <- volcanoPlotApp()
#' if (interactive()) runApp(app)
#'
#' # Launch with custom data:
#' data(airway_deseq2)
#' app2 <- volcanoPlotApp(list("airway" = airway_deseq2))
#' if (interactive()) runApp(app2)
volcanoPlotApp <- function(data_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    # Use default example data when none is provided
    if (is.null(data_list)) {
        example <- .sci_module_example("volcano", defaults)
        data_list <- example$data_list
        defaults <- example$defaults
    }

    stopifnot(is.list(data_list), length(data_list) >= 1)
    lapply(data_list, function(data) stopifnot(is.data.frame(data)))

    createModuleApp(
        inputs_ui_fn = volcanoPlotInputsUI,
        output_ui_fn = volcanoPlotOutputUI,
        server_fn    = volcanoPlotServer,
        data_list    = data_list,
        defaults     = defaults,
        hide.inputs  = hide.inputs,
        hide.tabs    = hide.tabs,
        title        = "Modular Volcano Plot"
    )
}
