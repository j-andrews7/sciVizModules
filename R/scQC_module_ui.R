#' Input UI components for the scQC module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `scQCServer()` and `scQCOutputUI()`
#' functions.
#'
#' @details The module draws [scQC()]: each cell's library size, detected genes
#' and mitochondrial share, and the cells that lie too far from their sample's
#' median. The source-data download holds the cut-offs per sample and the list of
#' cells with whether to discard each and why.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `metrics` - Metric columns (default: library size, detected genes and
#'   mitochondrial share, found by name)
#' - `sample.by` - Column of samples (default: `sample`, `orig.ident`, `batch` or
#'   `donor`, if there is one)
#' - `view` - `"violin"` or `"scatter"` (default: `"violin"`)
#' - `nmads` - MADs from the median that mark a cell (default: 3)
#' - `flag.high` - Mark high library sizes and gene numbers too (default: FALSE)
#' - `min.counts`, `min.features`, `max.percent` - Fixed cut-offs (default:
#'   blank, for the MAD rule)
#' - `points` - `"flagged"`, `"all"` or `"none"` (default: `"flagged"`)
#' - `ncol` - Panel columns (default: blank, for three, or one with more than
#'   eight samples)
#' - `flag.color`, `cutoff.color` - Colours of the marked cells and the cut-offs
#' - `palette.colours` - Named colours of the samples, or of the reasons (`"Kept"`,
#'   `"Library size"`, `"Detected genes"`, `"Mitochondrial share"`, `"Several"`)
#'   in the scatter
#'
#' The Axes, Legend, Lines and Plotly tabs carry the shared VizModules inputs, with
#' `axis.tickangle.x` -45 when the sample names would run into each other.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A data frame of per-cell metrics or an object that holds them, as
#'   [scQC()] takes it.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [scQC()], [sciVizModules::scQCOutputUI()], [sciVizModules::scQCServer()],
#' [sciVizModules::scQCApp()]
#' @examples
#' library(sciVizModules)
#' data(example_cell_qc)
#' scQCInputsUI("qc", example_cell_qc)
scQCInputsUI <- function(id, data, defaults = NULL, title = "Cell Quality Settings", columns = 2) {
    ns <- NS(id)
    data <- .qc_frame(data)
    defaults <- .qc_base_defaults(data, defaults)
    d <- .qc_defaults(data, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("view"), "View", choices = .qc_views, selected = d$view),
            "Each metric per sample, or the first two metrics against each other."),
        .sci_tip(viz_select_input(ns("sample.by"), "Sample",
            choices = c("", .sci_discrete_cols(data, keep = blank_to_null(d$sample.by))), selected = d$sample.by
        ), "Each sample gets cut-offs of its own."),
        .sci_tip(viz_select_input(ns("metrics"), "Metrics", choices = .qc_metric_cols(data), selected = d$metrics,
            multiple = TRUE
        ), "Library sizes and gene numbers are checked for low values, any other metric for high ones."),
        .sci_tip(numericInput(ns("nmads"), "MADs", value = d$nmads, min = 0.5, step = 0.5),
            "A cell this many median absolute deviations from its sample's median is marked."),
        .sci_tip(numericInput(ns("min.counts"), "Min. Library Size", value = d$min.counts, min = 0, step = 100),
            "A fixed cut-off, in place of the MADs. Blank uses the MADs."),
        .sci_tip(numericInput(ns("min.features"), "Min. Genes", value = d$min.features, min = 0, step = 50),
            "A fixed cut-off, in place of the MADs. Blank uses the MADs."),
        .sci_tip(numericInput(ns("max.percent"), "Max. Percent", value = d$max.percent, min = 0, max = 100, step = 1),
            "A fixed cut-off for the percentages, in the column's own units. Blank uses the MADs."),
        .sci_tip(numericInput(ns("ncol"), "Panel Columns", value = d$ncol, min = 1, max = 10, step = 1),
            "Panels per row. Blank picks for the number of samples."),
        .sci_tip(materialSwitch(ns("flag.high"), "Mark High Sizes", value = isTRUE(d$flag.high), status = "success"),
            "Also mark cells with unusually many counts or genes, which can be doublets.")
    )
    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(viz_select_input(ns("points"), "Points", choices = .qc_points, selected = d$points),
            "The cells drawn over the violins, at most 3,000 of each kind."),
        .sci_tip(colourInput(ns("flag.color"), "Marked Color", value = d$flag.color), "Colour of the marked cells."),
        .sci_tip(colourInput(ns("cutoff.color"), "Cut-off Color", value = d$cutoff.color), "Colour of the cut-offs.")
    )

    .sci_plot_inputs_ui(ns, "scQC", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the scQC module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' scQCOutputUI("qc")
#' @export
#' @author Jared Andrews
scQCOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "scQC", resizable = resizable, height = "500px")
}
