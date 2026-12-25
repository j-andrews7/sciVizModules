#' Input UI components for the pValueHistogram module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `pValueHistogramServer()` and
#' `pValueHistogramOutputUI()` functions.
#'
#' @details The module draws [pValueHistogram()]: the raw p-values of a
#' differential test, with the level expected of the null tests alone. It takes
#' the results table of any testing tool.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `p.col` - Raw p-value column (default: detected). The choices are the
#'   numeric columns whose values all lie between 0 and 1.
#' - `split.by` - Column with one panel per value, e.g. a contrast (default: none)
#' - `bins` - Number of bins (default: 20)
#' - `show.null` - Draw the null level and its `pi0` (default: TRUE)
#' - `lambda` - p-value above which tests are taken as null (default: 0.5)
#' - `alpha` - Threshold used in the exported table (default: 0.05)
#' - `ncol` - Panel columns (default: 2)
#' - `fill`, `null.color` - Bar and null-line colours (defaults: `"#7BA0C4"`, `"#B2182B"`)
#'
#' The Axes, Lines and Plotly tabs carry the shared VizModules inputs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A data frame of test results, one row per gene and test.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [pValueHistogram()], [sciVizModules::pValueHistogramOutputUI()],
#' [sciVizModules::pValueHistogramServer()], [sciVizModules::pValueHistogramApp()]
#' @examples
#' library(sciVizModules)
#' data(airway_deseq2)
#' pValueHistogramInputsUI("pvals", airway_deseq2)
pValueHistogramInputsUI <- function(id, data, defaults = NULL, title = "P-value Histogram Settings", columns = 2) {
    ns <- NS(id)
    d <- .ph_defaults(data, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("p.col"), "P-value", choices = .p_like_cols(data), selected = d$p.col),
            "The raw, unadjusted p-values."),
        .sci_tip(viz_select_input(ns("split.by"), "Split By",
            choices = c("", .sci_discrete_cols(data, keep = defaults$split.by)), selected = d$split.by
        ), "Draw one panel per value, e.g. per contrast."),
        .sci_tip(numericInput(ns("bins"), "Bins", value = d$bins, min = 2, max = 200, step = 5),
            "The number of bars from 0 to 1."),
        .sci_tip(materialSwitch(ns("show.null"), "Null Level", value = isTRUE(d$show.null), status = "success"),
            "Mark the height each bar would have if it held only the tests with no effect."),
        .sci_tip(numericInput(ns("lambda"), "Null Above", value = d$lambda, min = 0, max = 0.95, step = 0.05),
            "P-values above this are taken as null when estimating how many tests have no effect."),
        .sci_tip(numericInput(ns("alpha"), "Table Threshold", value = d$alpha, min = 0, max = 1, step = 0.01),
            "The exported table counts the p-values below this, and how many to expect from null tests alone."),
        .sci_tip(numericInput(ns("ncol"), "Panel Columns", value = d$ncol, min = 1, max = 10, step = 1),
            "Panels per row when the plot is split.")
    )
    aes_tab <- tagList(
        .sci_tip(colourInput(ns("fill"), "Bar Color", value = d$fill), "Colour of the bars."),
        .sci_tip(colourInput(ns("null.color"), "Null Line Color", value = d$null.color), "Colour of the null level.")
    )

    .sci_plot_inputs_ui(ns, "pValueHistogram", data_tab, aes_tab, defaults, title, columns, legend = FALSE)
}


#' Output UI components for the pValueHistogram module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' pValueHistogramOutputUI("pvals")
#' @export
#' @author Jared Andrews
pValueHistogramOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "pValueHistogram", resizable = resizable, height = "450px")
}
