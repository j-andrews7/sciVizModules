#' Input UI components for the pseudotimeExpression module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `pseudotimeExpressionServer()` and
#' `pseudotimeExpressionOutputUI()` functions.
#'
#' @details The module draws [pseudotimeExpression()]: chosen genes along the
#' lineages of a trajectory, with a smooth curve per lineage, or a heatmap of the
#' curves of many genes.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `genes` - Genes (default: the first three)
#' - `pseudotime` - Metadata columns, one per lineage (default: slingshot's, or the
#'   first named like a pseudotime)
#' - `view` - `"curves"` or `"heatmap"` (default: `"curves"`)
#' - `smoother` - `"spline"` or `"tradeseq"` (default: the tradeSeq model when the
#'   object carries one)
#' - `df` - Degrees of freedom of the spline (default: 4)
#' - `assay` - Assay (default: `"logcounts"`, or the first)
#' - `color.by` - Metadata column to colour the cells by (default: none, for their
#'   lineage)
#' - `show.points`, `show.band` - Draw the cells and the band (default: TRUE)
#' - `level` - Confidence level of the band (default: 0.95)
#' - `ncol` - Panel columns (default: 3)
#' - `point.size`, `line.width` - Cell size and curve width (defaults: 4, 3)
#' - `low.color`, `mid.color`, `high.color` - Colours of the heatmap
#' - `palette.colours` - Named colours of the lineages and cell groups
#'
#' The Axes, Legend, Lines and Plotly tabs carry the shared VizModules inputs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data An object with a pseudotime, as [pseudotimeExpression()] takes it.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [pseudotimeExpression()], [sciVizModules::pseudotimeExpressionOutputUI()],
#' [sciVizModules::pseudotimeExpressionServer()], [sciVizModules::pseudotimeExpressionApp()]
#' @examples
#' library(sciVizModules)
#' data(example_trajectory)
#' pseudotimeExpressionInputsUI("pt", example_trajectory)
pseudotimeExpressionInputsUI <- function(id, data, defaults = NULL, title = "Pseudotime Settings", columns = 2) {
    ns <- NS(id)
    data <- .pt_input(data)
    d <- .pt_defaults(data, defaults)
    times <- .pt_time_cols(data)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("genes"), "Genes", choices = .ditto_genes(data), selected = d$genes,
            multiple = TRUE
        ), "The genes to draw, one panel or heatmap row each."),
        .sci_tip(viz_select_input(ns("view"), "View", choices = .pt_views, selected = d$view),
            "A panel per gene, or all the curves as a heatmap, scaled per gene."),
        .sci_tip(viz_select_input(ns("pseudotime"), "Pseudotime", choices = times, selected = d$pseudotime,
            multiple = TRUE
        ), "One metadata column per lineage. Cells without a value are outside that lineage."),
        .sci_tip(viz_select_input(ns("smoother"), "Curves", choices = .pt_smoothers(data), selected = d$smoother),
            "A spline fitted here, or the model tradeSeq left in the object."),
        .sci_tip(numericInput(ns("df"), "Spline Flexibility", value = d$df, min = 1, max = 15, step = 1),
            "Degrees of freedom of the spline. More follow the cells more closely."),
        .sci_tip(viz_select_input(ns("assay"), "Assay", choices = .cell_assays(data), selected = d$assay),
            "The expression values."),
        .sci_tip(viz_select_input(ns("color.by"), "Color Cells By",
            choices = unique(c("", .ditto_discrete_metas(data), d$color.by)), selected = d$color.by
        ), "Colour the cells by this column. Blank colours them by lineage."),
        .sci_tip(numericInput(ns("ncol"), "Panel Columns", value = d$ncol, min = 1, max = 10, step = 1),
            "Panels per row."),
        .sci_tip(materialSwitch(ns("show.points"), "Cells", value = isTRUE(d$show.points), status = "success"),
            "Draw the cells, at most 3,000 per panel."),
        .sci_tip(materialSwitch(ns("show.band"), "Confidence Band", value = isTRUE(d$show.band), status = "success"),
            "Draw the confidence band of the spline. It takes the pseudotime as known.")
    )
    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(numericInput(ns("point.size"), "Cell Size", value = d$point.size, min = 1, max = 20, step = 1),
            "Diameter of the cells, in pixels."),
        .sci_tip(numericInput(ns("line.width"), "Curve Width", value = d$line.width, min = 0.5, max = 10, step = 0.5),
            "Width of the curves, in pixels."),
        .sci_tip(numericInput(ns("level"), "Confidence Level", value = d$level, min = 0.5, max = 0.999, step = 0.01),
            "Confidence level of the band."),
        .sci_tip(colourInput(ns("low.color"), "Low Color", value = d$low.color), "Colour of low expression."),
        .sci_tip(colourInput(ns("mid.color"), "Middle Color", value = d$mid.color), "Colour of a gene's mean."),
        .sci_tip(colourInput(ns("high.color"), "High Color", value = d$high.color), "Colour of high expression.")
    )

    .sci_plot_inputs_ui(ns, "pseudotimeExpression", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the pseudotimeExpression module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' pseudotimeExpressionOutputUI("pt")
#' @export
#' @author Jared Andrews
pseudotimeExpressionOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "pseudotimeExpression", resizable = resizable, height = "600px")
}
