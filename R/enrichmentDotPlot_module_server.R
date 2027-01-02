#' Server logic for the enrichmentDotPlot module
#'
#' This module builds an enrichment dot plot with
#' [VizModules::plotthis_DotPlotServer()] and renders it as an interactive
#' `plotly` figure. The incoming enrichment results are augmented with a numeric
#' `GeneRatio` column, a `neg_log10_pvalue` column, and a categorical grouping
#' column before being handed to the wrapped DotPlot server (see
#' [enrichmentDotPlotInputsUI()] for details).
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning the enrichment results data frame.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [enrichmentDotPlotInputsUI()].
#' @return The `moduleServer` function for the enrichmentDotPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom VizModules plotthis_DotPlotServer
#'
#' @seealso [plotthis::DotPlot()], [VizModules::plotthis_DotPlotServer()],
#' [sciVizModules::enrichmentDotPlotInputsUI()], [sciVizModules::enrichmentDotPlotOutputUI()],
#' [sciVizModules::enrichmentDotPlotApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) enrichmentDotPlotApp()
#' @export
#' @author Jacob Martin, Jared Andrews
enrichmentDotPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))

    # Augment the enrichment data with the derived numeric columns and grouping
    # column so the DotPlot server sees the same columns the UI offered.
    enriched_data <- reactive({
        req(data())
        .sci_soft_errors(.prepare_enrichment(data())$data)
    })

    # Reset restores the enrichment-aware selections rather than the generic
    # DotPlot fallbacks, for the table shown and not only the first.
    compute <- function(df) {
        # Without rows there is nothing to choose by, so the last choices stand.
        stopifnot(nrow(as.data.frame(df)) > 0)
        .enrich_defaults(defaults, .prepare_enrichment(df)$mapping)
    }
    resolved_defaults <- .sci_initial_data(data, compute) %||% defaults %||% list()
    follow <- c("y.data", "x.data", "size.by", "fill.by")
    resolved_defaults[follow] <- .sci_follow_defaults(data, compute, follow, defaults)

    plotthis_DotPlotServer(
        id = id,
        data = enriched_data,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = resolved_defaults
    )
}
