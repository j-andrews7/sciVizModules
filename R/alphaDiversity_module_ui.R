#' Input UI components for the alphaDiversity module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `alphaDiversityServer()` and
#' `alphaDiversityOutputUI()` functions.
#'
#' @details The module compares the within-sample diversity of groups of
#' samples: [alpha_diversity()] computes the richness, diversity and evenness
#' indices of each sample, and [VizModules::dittoViz_yPlotInputsUI()] draws them
#' as box, violin or jitter plots, one point per sample. Every control of that
#' module applies, including its Stats tab for tests between groups; those
#' inputs are documented there.
#'
#' Observed richness and Chao1 rise with sequencing depth. Compare `Rarefied`,
#' the expected richness at one common depth, when library sizes differ, and see
#' [rarefactionCurvesInputsUI()] for whether that depth is enough.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `ad.depth` - Reads per sample for the `Rarefied` index (UI: "Rarefaction
#'   Depth", default: blank, the smallest sample's total)
#'
#' The wrapped module's defaults set here:
#'
#' - `var` - `"Shannon"`; also `"Reads"`, `"Observed"`, `"Rarefied"`, `"Chao1"`,
#'   `"Simpson"`, `"InvSimpson"` and `"Evenness"`
#' - `group.by`, `color.by` - The first metadata column that groups samples
#' - `plots` - `c("boxplot", "jitter")`
#' - `hover.data` - `"sample"`
#' - All other [VizModules::dittoViz_yPlotInputsUI()] parameters
#'
#' @inheritParams taxaAbundanceBarInputsUI
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom VizModules dittoViz_yPlotInputsUI
#'
#' @export
#' @author Jared Andrews
#' @seealso [alpha_diversity()], [VizModules::dittoViz_yPlotInputsUI()],
#' [sciVizModules::alphaDiversityOutputUI()], [sciVizModules::alphaDiversityServer()],
#' [sciVizModules::alphaDiversityApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(60, 5), 10, dimnames = list(NULL, paste0("S", 1:6)))
#' samples <- data.frame(group = rep(c("a", "b"), 3))
#' alphaDiversityInputsUI("alpha", list(counts = counts, samples = samples))
alphaDiversityInputsUI <- function(id, data, defaults = NULL, title = "Alpha Diversity Settings", columns = 2) {
    ns <- NS(id)
    mb <- .mb_input(data)
    depth <- get_default(defaults, "ad.depth", NA, is.numeric)

    extras <- tagList(
        .sci_tip(numericInput(ns("ad.depth"), "Rarefaction Depth", value = depth, min = 1),
            paste("Reads per sample the Rarefied index is worked out for. Blank uses the smallest sample's total.",
                "Samples with fewer reads are left out of that index."))
    )

    tagList(
        organize_inputs(extras, columns = columns),
        dittoViz_yPlotInputsUI(
            id = id, data = alpha_diversity(mb, depth), defaults = .ad_defaults(mb, defaults),
            title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title),
            columns = columns
        )
    )
}


#' Output UI components for the alphaDiversity module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput for the diversity plot.
#'
#' @importFrom VizModules dittoViz_yPlotOutputUI
#'
#' @examples
#' alphaDiversityOutputUI("alpha")
#' @export
#' @author Jared Andrews
alphaDiversityOutputUI <- function(id, resizable = TRUE) {
    dittoViz_yPlotOutputUI(id, resizable = resizable)
}


#' yPlot defaults for the alphaDiversity module
#'
#' User values win.
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return Defaults for [VizModules::dittoViz_yPlotServer()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_ad_defaults
#' @keywords internal
.ad_defaults <- function(mb, defaults = NULL) {
    group <- .mb_group_default(mb)
    if (!nzchar(group)) group <- "sample"
    out <- list(
        var = "Shannon", group.by = group, color.by = group, plots = c("boxplot", "jitter"), hover.data = "sample"
    )
    user <- defaults %||% list()
    user <- user[setdiff(names(user), "ad.depth")]
    out[names(user)] <- user
    out
}
