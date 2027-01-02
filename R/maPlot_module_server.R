#' Server logic for maPlot module
#'
#' This module builds upon the [VizModules::dittoViz_scatterPlotServer()] to provide an MA plot
#' (log fold change versus mean abundance) with interactive significance and fold-change thresholding.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` containing the data frame to plot.
#'   Must contain a mean abundance (e.g., baseMean, logCPM, AveExpr), effect size
#'   (e.g., log2FoldChange, logFC), and significance (e.g., padj, FDR) columns.
#' @param hide.inputs A character vector of input IDs to hide. The continuous
#'   colour-scale and contour controls are always hidden, since an MA plot
#'   colours by the discrete `group` column.
#' @param hide.tabs A character vector of tab names to hide. Default hides:
#'   "Trajectory" and "Facet".
#' @param defaults A named list of default values. Merged over the module's
#'   MA defaults (user values win) and used to restore state on reset.
#'   Group colours are set with `color.up` / `color.down` / `color.ns`, or
#'   directly with a named `color.panel` vector.
#' @return The `moduleServer` function for the maPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom VizModules dittoViz_scatterPlotServer
#'
#' @seealso [VizModules::dittoViz_scatterPlotServer()], [sciVizModules::maPlotInputsUI()],
#' [sciVizModules::maPlotOutputUI()], [sciVizModules::maPlotApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) maPlotApp()
#' @export
#' @author Jared Andrews
maPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Facet"), defaults = NULL) {
    .de_scatter_server(id, data, hide.inputs, hide.tabs, defaults, .ma_defaults, lfc.key = "y.by", p.key = "sig.by")
}
