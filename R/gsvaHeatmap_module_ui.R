#' Input UI components for the gsvaHeatmap module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `gsvaHeatmapServer()` and
#' `gsvaHeatmapOutputUI()` functions.
#'
#' @details The module draws per-sample gene set scores, as `GSVA::gsva()`
#' returns them, as a heatmap: the sets that vary most, or that differ most
#' between groups of samples. The scores can come from any of GSVA's methods
#' (GSVA, ssGSEA, PLAGE, z-score) or another tool that gives one number per set
#' and sample, such as singscore or decoupleR. It wraps the VizModules
#' `ComplexHeatmap_Heatmap` module, so it needs ComplexHeatmap,
#' InteractiveComplexHeatmap and circlize, and it is not a plotly figure.
#'
#' With a group chosen, each set is tested with an ordinary F test between the
#' groups, adjusted for the blocking column when there is one, and its
#' Benjamini-Hochberg adjusted p-value over all the sets given. The test
#' picks what is drawn. For results to report, and with few samples, fit the
#' scores with limma, which shares the variance estimate between sets. Do not
#' test sets chosen by an earlier test of the same groups, since the adjustment
#' then no longer counts those left out.
#'
#' @section Plot parameters and defaults:
#' The module's own inputs, which can be set in the UI and/or via `defaults`:
#'
#' - `gs.group` - Sample metadata column the sets are tested between (default: none)
#' - `gs.block` - Column to adjust the test for, e.g. a donor or batch (default: none)
#' - `gs.rank.by` - `"variance"` or `"test"` (default: `"test"` with a group in
#'   `defaults`, otherwise `"variance"`)
#' - `gs.top.n` - The most sets to show (default: 40)
#' - `gs.padj.cutoff` - Keep sets with an adjusted p-value up to this (default: 1)
#' - `gs.label.width` - Characters after which a set's name is cut (default: 38)
#' - `gs.assay` - Assay of scores (default: the first)
#' - Wrapped heatmap defaults set here: `scale = "None"`, a colour scale centred
#'   on zero when the scores have both signs, the group and the first metadata
#'   columns as column annotations, and, with a group, the rows split by
#'   `highest.in`, the group with the highest mean
#' - All other [VizModules::ComplexHeatmap_HeatmapInputsUI()] parameters, except
#'   `matrix.cols` and `rowname.col`, which the module sets
#'
#' With a group, the row annotations `highest.in`, `difference` (second group
#' less first, or the range over more than two) and `p.adjust` can be shown from
#' the Annotations tab.
#'
#' @inheritParams deHeatmapInputsUI
#' @param data A `SummarizedExperiment` of scores, a matrix with gene sets in
#'   rows and samples in columns, or a list of such a matrix as `scores` and a
#'   data frame of sample metadata as `samples`.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#'
#' @export
#' @author Jared Andrews
#' @seealso [VizModules::ComplexHeatmap_HeatmapInputsUI()], [sciVizModules::gsvaHeatmapOutputUI()],
#' [sciVizModules::gsvaHeatmapServer()], [sciVizModules::gsvaHeatmapApp()]
#' @examples
#' library(sciVizModules)
#' data(example_gsva)
#' if (requireNamespace("ComplexHeatmap", quietly = TRUE)) {
#'     gsvaHeatmapInputsUI("gsva", example_gsva, defaults = list(gs.group = "dex"))
#' }
gsvaHeatmapInputsUI <- function(id, data, defaults = NULL, title = "Gene Set Score Settings", columns = 2) {
    ns <- NS(id)
    se <- .gs_input(data)
    d <- .gs_defaults(se, defaults)
    frame <- .gs_heatmap_data(.se_stage(se, d$gs.assay, "none"), d)
    metas <- .sci_discrete_cols(.se_coldata(se), keep = c(blank_to_null(d$gs.group), blank_to_null(d$gs.block)))

    extras <- tagList(
        .sci_tip(viz_select_input(ns("gs.group"), "Compare Groups", choices = c("", metas), selected = d$gs.group),
            "Test each gene set between these groups of samples."),
        .sci_tip(viz_select_input(ns("gs.block"), "Adjust For", choices = c("", metas), selected = d$gs.block),
            "Take this column's differences out of the test, e.g. the donor of paired samples, or a batch."),
        .sci_tip(viz_select_input(ns("gs.rank.by"), "Rank By", choices = .gs_ranks, selected = d$gs.rank.by),
            "Which gene sets count as the top ones."),
        .sci_tip(numericInput(ns("gs.top.n"), "Top Gene Sets", value = d$gs.top.n, min = 2, step = 5),
            "The most gene sets to show."),
        .sci_tip(numericInput(ns("gs.padj.cutoff"), "Adj. P-value Cut-off",
            value = d$gs.padj.cutoff, min = 0, max = 1, step = 0.01
        ), "Keep gene sets with an adjusted p-value up to this. It applies when groups are compared."),
        .sci_tip(numericInput(ns("gs.label.width"), "Label Length", value = d$gs.label.width, min = 8, step = 5),
            "Longer gene set names are cut short. Blank keeps them whole."),
        .sci_tip(viz_select_input(ns("gs.assay"), "Assay", choices = .se_assays(se), selected = d$gs.assay),
            "The assay of scores.")
    )

    .heatmap_wrapper_inputs_ui(id, extras, frame, .gs_heat_defaults(frame, d, defaults), title, columns)
}


#' Output UI components for the gsvaHeatmap module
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
#'     gsvaHeatmapOutputUI("gsva")
#' }
gsvaHeatmapOutputUI <- function(id, resizable = TRUE, width1 = 650, height1 = 600, ...) {
    ComplexHeatmap_HeatmapOutputUI(id, resizable = resizable, width1 = width1, height1 = height1, ...)
}
