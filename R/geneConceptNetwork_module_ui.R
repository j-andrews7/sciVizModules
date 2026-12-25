#' Input UI components for the geneConceptNetwork module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `geneConceptNetworkServer()` and
#' `geneConceptNetworkOutputUI()` functions.
#'
#' @details The module draws [geneConceptNetwork()]: enriched terms joined to
#' their genes, which are coloured by fold change.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `terms` - Terms shown, by name (default: none, the most significant)
#' - `n.terms` - How many when `terms` is empty (default: 5)
#' - `label.genes` - `"auto"`, `"all"`, `"shared"` or `"none"` (default: `"auto"`)
#' - `label.terms` - Write the terms' names in the network (default: TRUE)
#' - `layout` - `"kk"`, `"fr"` or `"circle"` (default: `"kk"`)
#' - `gene.size` - Diameter of the genes' nodes (default: 11)
#' - `label.size` - Label font size (default: 10)
#' - `low.color`, `mid.color`, `high.color` - Colours of negative, zero and
#'   positive fold changes (defaults: `"#2166AC"`, `"#F7F7F7"`, `"#B2182B"`)
#' - `fold.limit` - Fold change drawn in the full colour (default: blank, the largest)
#' - `gene.color` - Colour of genes without a fold change (default: `"#B0B0B0"`)
#' - `palette.colours` - Named term colours (multiColorPicker)
#'
#' The Legend and Plotly tabs carry the shared VizModules inputs. A network has
#' no axes, so there are no Axes or Lines tabs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A clusterProfiler result or a data frame of enriched terms, as
#'   [geneConceptNetwork()] takes it, or a list of that as `enrichment` and a
#'   named numeric vector as `fold.changes`.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [geneConceptNetwork()], [sciVizModules::geneConceptNetworkOutputUI()],
#' [sciVizModules::geneConceptNetworkServer()], [sciVizModules::geneConceptNetworkApp()]
#' @examples
#' library(sciVizModules)
#' data(example_ora)
#' geneConceptNetworkInputsUI("cnet", example_ora)
geneConceptNetworkInputsUI <- function(id, data, defaults = NULL, title = "Gene-Concept Network Settings",
                                       columns = 2) {
    ns <- NS(id)
    x <- .cnet_input(data)
    d <- .cnet_defaults(x, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("terms"), "Terms", choices = x$sets$terms$term, selected = d$terms,
            multiple = TRUE
        ), "The terms shown. With none chosen, the most significant are."),
        .sci_tip(numericInput(ns("n.terms"), "Top Terms", value = d$n.terms, min = 1, max = 50, step = 1),
            "How many of the most significant terms are shown when none are chosen."),
        .sci_tip(viz_select_input(ns("label.genes"), "Gene Labels",
            choices = .cnet_label_modes, selected = d$label.genes
        ), "Which genes are named. Automatic names all of 60 or fewer, and otherwise those in several terms."),
        .sci_tip(viz_select_input(ns("layout"), "Layout", choices = .network_layouts, selected = d$layout),
            "How the nodes are placed."),
        .sci_tip(materialSwitch(ns("label.terms"), "Term Labels", value = isTRUE(d$label.terms), status = "success"),
            "Write the terms' names in the network.")
    )
    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(numericInput(ns("gene.size"), "Gene Size", value = d$gene.size, min = 2, max = 60, step = 1),
            "Diameter of the genes' nodes, in pixels."),
        .sci_tip(numericInput(ns("label.size"), "Label Size", value = d$label.size, min = 1, max = 40, step = 1),
            "Font size of the gene names. The terms are a little larger."),
        .sci_tip(colourInput(ns("low.color"), "Low Color", value = d$low.color), "Colour of negative fold changes."),
        .sci_tip(colourInput(ns("mid.color"), "Middle Color", value = d$mid.color), "Colour of no change."),
        .sci_tip(colourInput(ns("high.color"), "High Color", value = d$high.color),
            "Colour of positive fold changes."),
        .sci_tip(numericInput(ns("fold.limit"), "Color Limit", value = d$fold.limit, min = 0, step = 0.5),
            "The fold change drawn in the full colour; larger ones look the same. Blank takes the largest."),
        .sci_tip(colourInput(ns("gene.color"), "Gene Color", value = d$gene.color),
            "Colour of genes without a fold change.")
    )

    .sci_plot_inputs_ui(ns, "geneConceptNetwork", data_tab, aes_tab, defaults, title, columns, cartesian = FALSE)
}


#' Output UI components for the geneConceptNetwork module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' geneConceptNetworkOutputUI("cnet")
#' @export
#' @author Jared Andrews
geneConceptNetworkOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "geneConceptNetwork", resizable = resizable, height = "650px")
}
