#' Input UI components for the taxonomySunburst module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `taxonomySunburstServer()` and
#' `taxonomySunburstOutputUI()` functions.
#'
#' @details The module draws [taxonomySunburst()]: one sample's reads placed in
#' the taxonomy by Kraken 2, as a sunburst, icicle or treemap that zooms on a
#' click. It has no x or y axis, so there are no Axes or Lines tabs, and its
#' labels are its legend. To compare many samples, pass the same table to
#' [taxaAbundanceBarInputsUI()].
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `sample` - Sample drawn (default: the first)
#' - `type` - `"sunburst"`, `"icicle"` or `"treemap"` (default: `"sunburst"`)
#' - `min.percent` - Smallest share of the reads drawn, in percent (default: 0.1)
#' - `max.depth` - Levels shown at once (default: blank, all of them)
#' - `color.rank` - Rank that sets the colours, as Kraken's code (default: `"P"`, phylum)
#' - `main.ranks` - Draw the main ranks only (default: TRUE)
#' - `unclassified` - Include unclassified reads (default: TRUE)
#' - `palette.colours` - Named taxon colours (multiColorPicker)
#'
#' The Plotly tab carries the shared VizModules inputs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A data frame from [read_kraken_report()].
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [taxonomySunburst()], [read_kraken_report()], [sciVizModules::taxonomySunburstOutputUI()],
#' [sciVizModules::taxonomySunburstServer()], [sciVizModules::taxonomySunburstApp()]
#' @examples
#' library(sciVizModules)
#' reads <- read_kraken_report(system.file("extdata", "example_kraken_before.txt.gz",
#'     package = "sciVizModules"))
#' taxonomySunburstInputsUI("taxonomy", reads)
taxonomySunburstInputsUI <- function(id, data, defaults = NULL, title = "Taxonomy Settings", columns = 2) {
    ns <- NS(id)
    d <- .sunburst_defaults(data, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("sample"), "Sample", choices = unique(as.character(data$sample)),
            selected = d$sample), "The sample drawn."),
        .sci_tip(viz_select_input(ns("type"), "Layout",
            choices = c("Sunburst" = "sunburst", "Icicle" = "icicle", "Treemap" = "treemap"), selected = d$type
        ), "How the taxonomy is laid out. Each zooms in on a click."),
        .sci_tip(numericInput(ns("min.percent"), "Minimum Percent", value = d$min.percent, min = 0, max = 100,
            step = 0.1), "Taxa with a smaller share of the sample's reads are left out."),
        .sci_tip(numericInput(ns("max.depth"), "Levels Shown", value = d$max.depth, min = 2, max = 30, step = 1),
            "Levels shown at once. Blank shows them all; with fewer, zoom in to see the rest."),
        .sci_tip(materialSwitch(ns("main.ranks"), "Main Ranks Only", value = isTRUE(d$main.ranks),
            status = "success"), "Leave out the levels between the main taxonomic ranks."),
        .sci_tip(materialSwitch(ns("unclassified"), "Unclassified Reads", value = isTRUE(d$unclassified),
            status = "success"), "Include the reads Kraken could not classify, in the plot and the percentages.")
    )
    aes_tab <- tagList(
        .sci_tip(viz_select_input(ns("color.rank"), "Color By Rank",
            choices = stats::setNames(names(.kraken_ranks), .kraken_ranks), selected = d$color.rank
        ), "The rank whose taxa set the colours. Lower taxa take a lighter shade."),
        uiOutput(ns("palette.selection"))
    )

    .sci_plot_inputs_ui(ns, "taxonomySunburst", data_tab, aes_tab, defaults, title, columns, legend = FALSE,
        cartesian = FALSE)
}


#' Output UI components for the taxonomySunburst module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' taxonomySunburstOutputUI("taxonomy")
#' @export
#' @author Jared Andrews
taxonomySunburstOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "taxonomySunburst", resizable = resizable, height = "650px")
}
