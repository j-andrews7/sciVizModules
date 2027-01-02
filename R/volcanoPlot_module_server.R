#' Server logic for volcanoPlot module
#'
#' This module builds upon the [VizModules::dittoViz_scatterPlotServer()] to provide a volcano plot
#' with interactive significance and fold-change thresholding.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` containing the data frame to plot.
#'   Must contain effect size (e.g., log2FoldChange) and significance (e.g., padj) columns.
#' @param hide.inputs A character vector of input IDs to hide. The continuous
#'   colour-scale and contour controls are always hidden, since a volcano plot
#'   colours by the discrete `group` column.
#' @param hide.tabs A character vector of tab names to hide. Default hides:
#'   "Trajectory" and "Facet".
#' @param defaults A named list of default values. Merged over the module's
#'   volcano defaults (user values win) and used to restore state on reset.
#'   Group colours are set with `color.up` / `color.down` / `color.ns`, or
#'   directly with a named `color.panel` vector.
#' @return The `moduleServer` function for the volcanoPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom VizModules dittoViz_scatterPlotServer
#'
#' @seealso [VizModules::dittoViz_scatterPlotServer()], [sciVizModules::volcanoPlotInputsUI()],
#' [sciVizModules::volcanoPlotOutputUI()], [sciVizModules::volcanoPlotApp()]
#' 
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) volcanoPlotApp()
#' @export
#' @author Jacob Martin
volcanoPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Facet"), defaults = NULL) {
    .de_scatter_server(id, data, hide.inputs, hide.tabs, defaults, .volcano_defaults,
        lfc.key = "x.by", p.key = "y.by", plot_p = TRUE)
}
