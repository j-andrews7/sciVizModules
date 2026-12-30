#' Input UI components for the countDistributions module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `countDistributionsServer()` and
#' `countDistributionsOutputUI()` functions.
#'
#' @details The module draws [countDistributions()]: each sample's log counts as
#' boxes or densities, its relative log expression, or its library size and
#' number of genes detected, before and after normalisation.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `view` - `"box"`, `"density"`, `"rle"` or `"library"` (default: `"box"`)
#' - `normalize` - Size factors: `"ratio"` (DESeq2's median of ratios), `"tmm"`
#'   (with edgeR installed), `"object"` (when the object carries some) or
#'   `"none"` (default: `"ratio"`)
#' - `compare` - Show the counts before normalisation too (default: TRUE)
#' - `assay` - Assay of counts (default: `"counts"`, or the first)
#' - `color.by` - Sample metadata column colouring the samples (default: the
#'   first column that groups samples)
#' - `order.by.group` - Place a group's samples side by side (default: TRUE)
#' - `min.count` - Leave out genes with fewer counts in total (default: 10)
#' - `ncol` - Panel columns (default: 2)
#' - `palette.colours` - Named group colours (multiColorPicker)
#'
#' The Legend, Axes, Lines and Plotly tabs carry the shared VizModules inputs,
#' with `axis.tickangle.x` -45 for the sample names.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A `SummarizedExperiment` of counts (a `DESeqDataSet` will do), an
#'   edgeR `DGEList`, or a matrix with genes in rows and samples in columns.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [countDistributions()], [sciVizModules::countDistributionsOutputUI()],
#' [sciVizModules::countDistributionsServer()], [sciVizModules::countDistributionsApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(60, 5), 20, dimnames = list(NULL, c("a", "b", "c")))
#' countDistributionsInputsUI("counts", counts)
countDistributionsInputsUI <- function(id, data, defaults = NULL, title = "Count Distribution Settings",
                                       columns = 2) {
    ns <- NS(id)
    se <- .as_count_se(data, "data")
    defaults <- .cd_base_defaults(defaults)
    d <- .cd_defaults(se, defaults)
    groups <- .sci_discrete_cols(.se_coldata(se), keep = blank_to_null(d$color.by))

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("view"), "View", choices = .count_views, selected = d$view),
            "What is drawn for each sample."),
        .sci_tip(viz_select_input(ns("normalize"), "Normalization",
            choices = .count_norm_choices(se), selected = d$normalize
        ), "Where the size factors the counts are divided by come from."),
        .sci_tip(materialSwitch(ns("compare"), "Before and After", value = isTRUE(d$compare), status = "success"),
            "Show the counts before normalisation beside those after it."),
        .sci_tip(viz_select_input(ns("assay"), "Assay", choices = .se_assays(se), selected = d$assay),
            "The assay of counts."),
        .sci_tip(viz_select_input(ns("color.by"), "Color By", choices = c("", groups), selected = d$color.by),
            "Sample metadata column colouring the samples."),
        .sci_tip(materialSwitch(ns("order.by.group"), "Order by Group",
            value = isTRUE(d$order.by.group), status = "success"
        ), "Place the samples of a group side by side."),
        .sci_tip(numericInput(ns("min.count"), "Minimum Total Count", value = d$min.count, min = 1, step = 5),
            "Genes with fewer counts than this over all samples are left out."),
        .sci_tip(numericInput(ns("ncol"), "Panel Columns", value = d$ncol, min = 1, max = 2, step = 1),
            "1 stacks the two panels, which leaves more room for many samples.")
    )
    aes_tab <- tagList(uiOutput(ns("palette.selection")))

    .sci_plot_inputs_ui(ns, "countDistributions", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the countDistributions module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' countDistributionsOutputUI("counts")
#' @export
#' @author Jared Andrews
countDistributionsOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "countDistributions", resizable = resizable, height = "500px")
}
