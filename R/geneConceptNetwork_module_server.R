#' Server logic for the geneConceptNetwork module
#'
#' Renders [geneConceptNetwork()]. The genes shown, with their fold changes and
#' terms, are included in the source-data download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning what [geneConceptNetworkInputsUI()] takes.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [geneConceptNetworkInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [geneConceptNetwork()], [sciVizModules::geneConceptNetworkInputsUI()],
#' [sciVizModules::geneConceptNetworkOutputUI()], [sciVizModules::geneConceptNetworkApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) geneConceptNetworkApp()
#' @export
#' @author Jared Andrews
geneConceptNetworkServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "geneConceptNetwork",
        validate = function(x) .cnet_input(x, arg = "data"),
        cartesian = FALSE,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                sets <- tryCatch(object()$sets, error = function(e) NULL)
                if (is.null(sets)) character(0) else .enrich_pick(sets, input$terms, input$n.terms)$terms$term
            })
            .term_palette_state(input, output, session, params, palette_groups, defaults, "Term Colors")
        },
        build = function(x, input, isolate_fn, state) {
            label.genes <- isolate_fn(input$label.genes)
            layout <- isolate_fn(input$layout)
            gene.size <- isolate_fn(input$gene.size)
            label.size <- isolate_fn(input$label.size)
            geneConceptNetwork(
                x,
                terms = isolate_fn(input$terms),
                n.terms = isolate_fn(input$n.terms),
                label.genes = label.genes %||% "auto",
                label.terms = isTRUE(isolate_fn(input$label.terms)),
                layout = layout %||% "kk",
                colors = isolate_fn(state$palette_store()),
                low.color = isolate_fn(input$low.color),
                mid.color = isolate_fn(input$mid.color),
                high.color = isolate_fn(input$high.color),
                fold.limit = isolate_fn(input$fold.limit),
                gene.color = isolate_fn(input$gene.color),
                gene.size = na_to_null(gene.size) %||% 11,
                label.size = na_to_null(label.size) %||% 10
            )
        },
        reset = function(session, x, defaults, state) {
            d <- .cnet_defaults(x, defaults)
            for (k in c("terms", "label.genes", "layout")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("n.terms", "gene.size", "label.size", "fold.limit")) {
                updateNumericInput(session, k, value = d[[k]])
            }
            for (k in c("low.color", "mid.color", "high.color", "gene.color")) {
                updateColourInput(session, k, value = d[[k]])
            }
            updateMaterialSwitch(session, "label.terms", value = isTRUE(d$label.terms))
            reset_group_colors(session, "palette.colours", state$palette.defaults, state$palette_groups(), "#A6A6A6")
        }
    )
}
