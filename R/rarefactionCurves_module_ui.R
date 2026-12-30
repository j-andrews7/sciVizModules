#' Input UI components for the rarefactionCurves module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `rarefactionCurvesServer()` and
#' `rarefactionCurvesOutputUI()` functions.
#'
#' @details The module draws [rarefactionCurves()]: the richness expected at
#' each sequencing depth, one curve per sample, with a line at the smallest
#' sample's total. The inputs are organised into tabs via
#' [VizModules::organize_inputs()].
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `color.by` - Metadata column colouring the curves, or `""` for one colour
#'   per sample (default: the first column that groups samples)
#' - `rank` - Taxonomic rank counted, or `"Feature"` (default: `"Feature"`)
#' - `max.depth` - Deepest point drawn (default: blank, each sample's total)
#' - `n.points` - Points per curve (default: 40)
#' - `show.depth` - Mark the smallest sample's total (default: TRUE)
#' - `line.width` - Curve width (default: 2)
#' - `palette.colours` - Named group colours (multiColorPicker)
#'
#' The Legend, Axes, Lines and Plotly tabs carry the shared VizModules inputs.
#'
#' @inheritParams taxaAbundanceBarInputsUI
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [rarefactionCurves()], [sciVizModules::rarefactionCurvesOutputUI()],
#' [sciVizModules::rarefactionCurvesServer()], [sciVizModules::rarefactionCurvesApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(60, 5), 20, dimnames = list(NULL, c("a", "b", "c")))
#' rarefactionCurvesInputsUI("rare", list(counts = counts))
rarefactionCurvesInputsUI <- function(id, data, defaults = NULL, title = "Rarefaction Settings", columns = 2) {
    ns <- NS(id)
    mb <- .mb_input(data)
    d <- .rare_defaults(mb, defaults)
    groups <- .sci_discrete_cols(mb$samples, keep = blank_to_null(d$color.by))

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("color.by"), "Color By",
            choices = c("Sample" = "", stats::setNames(groups, groups)), selected = d$color.by
        ), "Sample metadata column colouring the curves."),
        .sci_tip(viz_select_input(ns("rank"), "Count", choices = rev(.mb_rank_choices(mb)), selected = d$rank),
            "What is counted: the features themselves, or the taxa of a rank."),
        .sci_tip(numericInput(ns("max.depth"), "Maximum Depth", value = d$max.depth, min = 2),
            "The deepest point drawn. Blank draws each curve to its sample's total."),
        .sci_tip(numericInput(ns("n.points"), "Points per Curve", value = d$n.points, min = 5, max = 500, step = 5),
            "How many depths each curve is worked out at."),
        .sci_tip(materialSwitch(ns("show.depth"), "Smallest Sample", value = isTRUE(d$show.depth), status = "success"),
            "Mark the smallest sample's total, the greatest depth all samples can be compared at.")
    )
    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(numericInput(ns("line.width"), "Line Width", value = d$line.width, min = 0.5, step = 0.5),
            "Width of the curves.")
    )

    .sci_plot_inputs_ui(ns, "rarefactionCurves", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the rarefactionCurves module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' rarefactionCurvesOutputUI("rare")
#' @export
#' @author Jared Andrews
rarefactionCurvesOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "rarefactionCurves", resizable = resizable, height = "500px")
}
