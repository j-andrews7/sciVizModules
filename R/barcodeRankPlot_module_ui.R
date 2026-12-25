#' Input UI components for the barcodeRankPlot module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `barcodeRankPlotServer()` and
#' `barcodeRankPlotOutputUI()` functions.
#'
#' @details The module draws [barcodeRankPlot()]: the total count of each droplet
#' barcode against its rank, with the knee and inflection points and the barcodes
#' called as cells.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `total.by` - Column of total counts (default: found by name)
#' - `sample.by` - Column of samples (default: one whose name starts with
#'   "sample", if there is one)
#' - `call.by` - Column of false discovery rates, or of `TRUE` for cells (default:
#'   `FDR`, if there is one)
#' - `fdr` - Rate up to which a barcode counts as a cell (default: 0.01)
#' - `lower` - Counts left out of the search for the points (default: 100)
#' - `show.knee`, `show.inflection` - Mark the points (default: TRUE)
#' - `palette.colours` - Named colours of the samples
#'
#' The Axes, Legend, Lines and Plotly tabs carry the shared VizModules inputs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data Barcodes with their total counts, as [barcodeRankPlot()] takes
#'   them.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [barcodeRankPlot()], [sciVizModules::barcodeRankPlotOutputUI()],
#' [sciVizModules::barcodeRankPlotServer()], [sciVizModules::barcodeRankPlotApp()]
#' @examples
#' library(sciVizModules)
#' data(example_droplets)
#' barcodeRankPlotInputsUI("ranks", example_droplets)
barcodeRankPlotInputsUI <- function(id, data, defaults = NULL, title = "Barcode Rank Settings", columns = 2) {
    ns <- NS(id)
    data <- .barcode_frame(data)
    d <- .br_defaults(data, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("total.by"), "Total Count", choices = .qc_metric_cols(data),
            selected = d$total.by
        ), "Each barcode's total count (UMIs)."),
        .sci_tip(viz_select_input(ns("sample.by"), "Sample",
            choices = c("", .sci_discrete_cols(data, keep = blank_to_null(d$sample.by))), selected = d$sample.by
        ), "Draw one curve per sample."),
        .sci_tip(viz_select_input(ns("call.by"), "Cells", choices = c("", .barcode_call_cols(data)),
            selected = d$call.by
        ), "A false discovery rate from emptyDrops(), or a column that is TRUE for cells."),
        .sci_tip(numericInput(ns("fdr"), "Max. FDR", value = d$fdr, min = 0, max = 1, step = 0.01),
            "Barcodes with a false discovery rate up to this are cells."),
        .sci_tip(numericInput(ns("lower"), "Ambient Below", value = d$lower, min = 0, step = 10),
            "Barcodes with this count or less are left out of the search for the knee and inflection points."),
        .sci_tip(materialSwitch(ns("show.knee"), "Knee", value = isTRUE(d$show.knee), status = "success"),
            "Mark where the drop starts."),
        .sci_tip(materialSwitch(ns("show.inflection"), "Inflection", value = isTRUE(d$show.inflection),
            status = "success"
        ), "Mark where the drop is steepest.")
    )
    aes_tab <- tagList(uiOutput(ns("palette.selection")))

    .sci_plot_inputs_ui(ns, "barcodeRankPlot", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the barcodeRankPlot module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' barcodeRankPlotOutputUI("ranks")
#' @export
#' @author Jared Andrews
barcodeRankPlotOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "barcodeRankPlot", resizable = resizable, height = "550px")
}
