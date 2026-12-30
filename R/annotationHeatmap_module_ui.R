#' Input UI components for the annotationHeatmap module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `annotationHeatmapServer()` and
#' `annotationHeatmapOutputUI()` functions.
#'
#' @details The module draws the scores behind an automated cell type annotation,
#' as `SingleR::plotScoreHeatmap()` does: a row per label and a column per cell,
#' with the label each cell was given. A clear call has one bright row; a cell with
#' several is between related types, or matches none of the reference well. It wraps
#' the VizModules `ComplexHeatmap_Heatmap` module, so it is an
#' InteractiveComplexHeatmap widget and not a plotly figure, and needs
#' ComplexHeatmap, InteractiveComplexHeatmap and circlize.
#'
#' Scores are correlations with the reference, so they compare labels within a
#' cell. Differences between cells mostly reflect their depth, which scaling each
#' cell's scores takes out. A label that is always the best of the reference is
#' still given to cells of a type the reference lacks, so check the labels against
#' marker genes ([dittoDotPlotServer()]) and the clusters.
#'
#' @section Plot parameters and defaults:
#' The module's own inputs, which can be set in the UI and/or via `defaults`:
#'
#' - `sa.order.by` - What orders the cells: `"label"`, or a column of cell metadata
#'   such as a cluster (default: `"label"`)
#' - `sa.normalize` - Scale each cell's scores from 0 to 1 and cube them, as
#'   SingleR's plot does (default: TRUE)
#' - `sa.drop.pruned` - Leave out the cells whose label SingleR pruned (default: FALSE)
#' - `sa.max.labels` - The most labels shown, those given to most cells first
#'   (default: 40)
#' - `sa.max.cells` - The most cells drawn; above it a sample is, with each label
#'   keeping its share, and at least five cells (default: 1000)
#'
#' The heatmap module's inputs are documented in
#' [VizModules::ComplexHeatmap_HeatmapInputsUI()]. The column annotations are
#' `label`, `delta` (the margin over the next label), `pruned` and the cell
#' metadata; the row annotation is `cells.assigned`.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A `SingleR::SingleR()` result, whose further columns are offered as
#'   cell metadata (`pred$cluster <- sce$cluster`). Or a list with `scores`, a
#'   matrix of cells by labels, and optionally `labels`, `pruned.labels`,
#'   `delta.next` and `cells`, a data frame of cell metadata, for other tools that
#'   score cell types. A result that combines several references is not accepted;
#'   pass one of its `orig.results`.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @references Aran D et al. (2019). Reference-based analysis of lung single-cell
#'   sequencing reveals a transitional profibrotic macrophage. *Nature Immunology*
#'   20, 163-172.
#'
#' @export
#' @author Jared Andrews
#' @seealso [sciVizModules::annotationHeatmapOutputUI()], [sciVizModules::annotationHeatmapServer()],
#' [sciVizModules::annotationHeatmapApp()]
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
#'     requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
#'     data(example_singler)
#'     annotationHeatmapInputsUI("scores", example_singler)
#' }
annotationHeatmapInputsUI <- function(id, data, defaults = NULL, title = "Annotation Score Settings", columns = 2) {
    ns <- NS(id)
    x <- .sa_input(data)
    d <- .sa_defaults(x, defaults)
    frame <- .sa_heatmap_data(x, d)

    extras <- tagList(
        .sci_tip(viz_select_input(ns("sa.order.by"), "Order Cells By",
            choices = c("Assigned label" = "label", stats::setNames(nm = names(x$cells))), selected = d$sa.order.by
        ), "Put the cells in the order of their label, or of a cluster or other column and then their label."),
        .sci_tip(numericInput(ns("sa.max.labels"), "Max. Labels", value = d$sa.max.labels, min = 2, step = 5),
            "The most labels to show, those given to most cells first."),
        .sci_tip(numericInput(ns("sa.max.cells"), "Max. Cells", value = d$sa.max.cells, min = 10, step = 100),
            "Draw a sample when there are more cells. Each label keeps its share."),
        .sci_tip(materialSwitch(ns("sa.normalize"), "Scale per Cell", value = isTRUE(d$sa.normalize),
            status = "success"
        ), "Bring each cell's scores to the range 0 to 1, which compares the labels within a cell."),
        .sci_tip(materialSwitch(ns("sa.drop.pruned"), "Hide Pruned Cells", value = isTRUE(d$sa.drop.pruned),
            status = "success"
        ), "Leave out the cells whose label was pruned for a small margin over the others.")
    )

    .heatmap_wrapper_inputs_ui(id, extras, frame, .sa_heat_defaults(frame, d, defaults), title, columns)
}


#' Output UI components for the annotationHeatmap module
#'
#' This should be placed in the UI where the plot should be shown. The heatmap
#' is an InteractiveComplexHeatmap widget, not a plotly figure.
#'
#' @inheritParams amrGenePresenceOutputUI
#' @return A Shiny tagList with the heatmap widget.
#'
#' @importFrom VizModules ComplexHeatmap_HeatmapOutputUI
#'
#' @export
#' @author Jared Andrews
#' @examples
#' if (requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
#'     annotationHeatmapOutputUI("scores")
#' }
annotationHeatmapOutputUI <- function(id, resizable = TRUE, width1 = 700, height1 = 500, ...) {
    ComplexHeatmap_HeatmapOutputUI(id, resizable = resizable, width1 = width1, height1 = height1, ...)
}
