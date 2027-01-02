#' Input UI components for the taxaAbundanceBar module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `taxaAbundanceBarServer()` and
#' `taxaAbundanceBarOutputUI()` functions.
#'
#' @details The module draws the composition of each sample of a microbiome
#' experiment as a stacked bar, the most common microbiome figure: the feature
#' table is summed at a taxonomic rank, the most abundant taxa (by mean share)
#' are kept, and the rest are pooled as "Other", with any taxon that is itself
#' called "Other". Features without a name at that rank are "Unclassified". Taxa
#' with the same name are summed together.
#'
#' The result is a long table with columns `Sample`, `Taxon`, `Relative abundance`
#' (the share of the sample's reads), `Reads` and the sample metadata, drawn by
#' [VizModules::plotthis_BarPlotInputsUI()], so every bar-plot control applies;
#' those inputs are documented there. Switch the Y value between
#' `Relative abundance` and `Reads`, and facet by a metadata column to separate
#' groups of samples.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `ta.rank` - Taxonomic rank, or `"Feature"` for the features themselves
#'   (UI: "Taxonomic Rank", default: the phylum column, when there is one)
#' - `ta.top.n` - Taxa shown by name (UI: "Top Taxa", default: 10)
#' - `ta.sort` - `"abundance"` (by the most abundant taxon's share) or `"data"`
#'   (UI: "Sample Order", default: `"abundance"`)
#'
#' The wrapped bar module's defaults set here:
#'
#' - `x.data` - `"Sample"`; `y.data` - `"Relative abundance"`; `fill.by` - `"Taxon"`
#' - `facet.by` - The first metadata column that groups samples, with
#'   `facet.scale = "free_x"`
#' - `palette.colours` - Greys for "Other" and "Unclassified"
#' - All other [VizModules::plotthis_BarPlotInputsUI()] parameters
#'
#' @inheritParams rocCurveInputsUI
#' @param data A `phyloseq` object, a `TreeSummarizedExperiment` (or other
#'   `SummarizedExperiment` of features by samples), a [read_kraken_report()]
#'   table, or a list with a `counts` matrix (features by samples) and optional
#'   `taxonomy` and `samples` data frames.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom VizModules plotthis_BarPlotInputsUI
#'
#' @export
#' @author Jared Andrews
#' @seealso [VizModules::plotthis_BarPlotInputsUI()], [sciVizModules::taxaAbundanceBarOutputUI()],
#' [sciVizModules::taxaAbundanceBarServer()], [sciVizModules::taxaAbundanceBarApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(40, 20), 8, dimnames = list(NULL, paste0("S", 1:5)))
#' taxa <- data.frame(Phylum = rep(c("Bacillota", "Bacteroidota"), 4), Genus = letters[1:8])
#' taxaAbundanceBarInputsUI("taxa", list(counts = counts, taxonomy = taxa))
taxaAbundanceBarInputsUI <- function(id, data, defaults = NULL, title = "Taxa Abundance Settings", columns = 2) {
    ns <- NS(id)
    mb <- .mb_input(data)
    d <- .ta_defaults(mb, defaults)

    extras <- tagList(
        .sci_tip(viz_select_input(ns("ta.rank"), "Taxonomic Rank", choices = .mb_rank_choices(mb),
            selected = d$ta.rank),
            "The rank the feature table is summed at. Feature plots the features themselves."),
        .sci_tip(numericInput(ns("ta.top.n"), "Top Taxa", value = d$ta.top.n, min = 1, max = 40, step = 1),
            "The most abundant taxa, by mean share, shown by name. The rest are pooled as Other."),
        .sci_tip(viz_select_input(ns("ta.sort"), "Sample Order",
            choices = c("By the top taxon's share" = "abundance", "As in the data" = "data"), selected = d$ta.sort
        ), "Order samples by the share of the most abundant taxon, or keep their order.")
    )

    tagList(
        organize_inputs(extras, columns = columns),
        plotthis_BarPlotInputsUI(
            id = id, data = .mb_abundance_long(mb, d$ta.rank, d$ta.top.n, d$ta.sort),
            defaults = .ta_bar_defaults(mb, defaults),
            title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title),
            columns = columns
        )
    )
}


#' Output UI components for the taxaAbundanceBar module
#'
#' @inheritParams mutationalProfileOutputUI
#' @return A Shiny plotlyOutput for the stacked bars.
#'
#' @import shiny
#' @importFrom plotly plotlyOutput
#' @importFrom shinyjqui jqui_resizable
#'
#' @examples
#' taxaAbundanceBarOutputUI("taxa")
#' @export
#' @author Jared Andrews
taxaAbundanceBarOutputUI <- function(id, resizable = TRUE, height = "650px") {
    # The output id the wrapped bar module renders to; plotthis_BarPlotOutputUI()
    # itself has no height argument.
    .sci_plot_output_ui(id, "BarPlot", resizable = resizable, height = height)
}


#' Default inputs for the taxaAbundanceBar module
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_ta_defaults
#' @keywords internal
.ta_defaults <- function(mb, defaults = NULL) {
    ranks <- if (is.null(mb)) NULL else .mb_rank_choices(mb)
    list(
        ta.rank = get_default(defaults, "ta.rank", if (is.null(mb)) "" else .mb_default_rank(mb),
            function(x) is.null(ranks) || x %in% ranks),
        ta.top.n = get_default(defaults, "ta.top.n", 10, is.numeric),
        ta.sort = get_default(defaults, "ta.sort", "abundance", function(x) x %in% c("abundance", "data"))
    )
}

.ta_keys <- c("ta.rank", "ta.top.n", "ta.sort")


#' Bar-plot defaults for the taxaAbundanceBar module
#'
#' User values win, colour by colour in `palette.colours`.
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return Defaults for [VizModules::plotthis_BarPlotServer()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_ta_bar_defaults
#' @keywords internal
.ta_bar_defaults <- function(mb, defaults = NULL) {
    group <- .mb_group_default(mb)
    out <- list(
        x.data = "Sample", y.data = "Relative abundance", fill.by = "Taxon", group.by = "", facet.by = group,
        facet.scale = "free_x", subplot.margin.y = 0.16, axis.tickangle.x = -90, axis.tickfont.size.x = 9,
        show.grid.x = FALSE
    )
    user <- defaults %||% list()
    user <- user[setdiff(names(user), .ta_keys)]
    colors <- c(Other = "#BDBDBD", Unclassified = "#E3E3E3")
    given <- user$palette.colours
    if (!is.reactive(given)) user$palette.colours <- c(given, colors[setdiff(names(colors), names(given))])
    out[names(user)] <- user
    out
}
