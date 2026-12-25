#' Server logic for the pValueHistogram module
#'
#' Renders [pValueHistogram()]. The number of tests, the p-values under the
#' threshold and the estimated share of null tests are included in the
#' source-data download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` containing a data frame of test results.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [pValueHistogramInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [pValueHistogram()], [sciVizModules::pValueHistogramInputsUI()],
#' [sciVizModules::pValueHistogramOutputUI()], [sciVizModules::pValueHistogramApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) pValueHistogramApp()
#' @export
#' @author Jared Andrews
pValueHistogramServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "pValueHistogram",
        validate = .sci_require_df,
        build = function(df, input, isolate_fn, state) {
            fill <- isolate_fn(input$fill)
            null.color <- isolate_fn(input$null.color)
            pValueHistogram(
                df,
                p.col = blank_to_null(isolate_fn(input$p.col)),
                split.by = blank_to_null(isolate_fn(input$split.by)),
                bins = isolate_fn(input$bins),
                show.null = isTRUE(isolate_fn(input$show.null)),
                lambda = isolate_fn(input$lambda),
                alpha = isolate_fn(input$alpha),
                fill = fill %||% "#7BA0C4",
                null.color = null.color %||% "#B2182B",
                ncol = isolate_fn(input$ncol)
            )
        },
        reset = function(session, df, defaults, state) {
            d <- .ph_defaults(df, defaults)
            for (k in c("p.col", "split.by")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("bins", "lambda", "alpha", "ncol")) updateNumericInput(session, k, value = d[[k]])
            for (k in c("fill", "null.color")) updateColourInput(session, k, value = d[[k]])
            updateMaterialSwitch(session, "show.null", value = isTRUE(d$show.null))
        }
    )
}
