#' Input UI components for the enrichmentMap module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `enrichmentMapServer()` and
#' `enrichmentMapOutputUI()` functions.
#'
#' @details The module draws [enrichmentMap()]: enriched terms joined where they
#' share genes, coloured by cluster, p-value, enrichment score or group.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `n.terms` - Most significant terms shown (default: 30)
#' - `similarity` - `"jaccard"` or `"overlap"` (default: `"jaccard"`)
#' - `min.similarity` - Similarity from which terms are joined (default: 0.2)
#' - `color.by` - `"cluster"`, `"p"`, `"score"` (with an `NES` or similar column)
#'   or `"group"` (with a `Cluster` or similar column) (default: `"cluster"`)
#' - `label` - `"clusters"`, `"all"` or `"none"` (default: `"clusters"`)
#' - `layout` - `"kk"`, `"fr"` or `"circle"` (default: `"kk"`)
#' - `node.size` - Diameter of the largest node (default: 40)
#' - `label.size` - Label font size (default: 11)
#' - `low.color`, `mid.color`, `high.color` - Colours of the scores and p-values
#'   (defaults: `"#2166AC"`, `"#F7F7F7"`, `"#B2182B"`)
#' - `edge.color` - Edge colour (default: `"#B8B8B8"`)
#' - `palette.colours` - Named cluster or group colours (multiColorPicker)
#'
#' The Legend and Plotly tabs carry the shared VizModules inputs. A network has
#' no axes, so there are no Axes or Lines tabs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A data frame with one row per term and a column of its genes; see
#'   [enrichmentMap()].
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [enrichmentMap()], [sciVizModules::enrichmentMapOutputUI()],
#' [sciVizModules::enrichmentMapServer()], [sciVizModules::enrichmentMapApp()]
#' @examples
#' library(sciVizModules)
#' data(example_ora)
#' enrichmentMapInputsUI("map", example_ora)
enrichmentMapInputsUI <- function(id, data, defaults = NULL, title = "Enrichment Map Settings", columns = 2) {
    ns <- NS(id)
    sets <- tryCatch(.enrich_sets(data), error = function(e) NULL)
    d <- .emap_defaults(sets, defaults)

    data_tab <- tagList(
        .sci_tip(numericInput(ns("n.terms"), "Terms", value = d$n.terms, min = 2, max = 500, step = 5),
            "The most significant terms are shown."),
        .sci_tip(viz_select_input(ns("similarity"), "Similarity",
            choices = .emap_similarities, selected = d$similarity
        ), "Shared genes over the genes in either term, or over the smaller term's."),
        .sci_tip(numericInput(ns("min.similarity"), "Minimum Similarity",
            value = d$min.similarity, min = 0.01, max = 1, step = 0.05
        ), "Terms at least this similar are joined."),
        .sci_tip(viz_select_input(ns("color.by"), "Color By",
            choices = .emap_color_choices(sets), selected = d$color.by
        ), "What the nodes' colours show."),
        .sci_tip(viz_select_input(ns("label"), "Labels", choices = .emap_label_modes, selected = d$label),
            "Which terms are named. Hover over a node for the others."),
        .sci_tip(viz_select_input(ns("layout"), "Layout", choices = .network_layouts, selected = d$layout),
            "How the nodes are placed.")
    )
    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(numericInput(ns("node.size"), "Largest Node", value = d$node.size, min = 6, max = 150, step = 2),
            "Diameter of the largest term's node, in pixels."),
        .sci_tip(numericInput(ns("label.size"), "Label Size", value = d$label.size, min = 1, max = 40, step = 1),
            "Font size of the labels."),
        .sci_tip(colourInput(ns("low.color"), "Low Color", value = d$low.color), "Colour of the most negative score."),
        .sci_tip(colourInput(ns("mid.color"), "Middle Color", value = d$mid.color),
            "Colour of a score of zero, or of the least significant term."),
        .sci_tip(colourInput(ns("high.color"), "High Color", value = d$high.color),
            "Colour of the most positive score, or of the most significant term."),
        .sci_tip(colourInput(ns("edge.color"), "Line Color", value = d$edge.color), "Colour of the lines.")
    )

    .sci_plot_inputs_ui(ns, "enrichmentMap", data_tab, aes_tab, defaults, title, columns, cartesian = FALSE)
}


#' Output UI components for the enrichmentMap module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' enrichmentMapOutputUI("map")
#' @export
#' @author Jared Andrews
enrichmentMapOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "enrichmentMap", resizable = resizable, height = "600px")
}
