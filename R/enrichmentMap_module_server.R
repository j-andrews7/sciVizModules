#' Server logic for the enrichmentMap module
#'
#' Renders [enrichmentMap()]. The source-data download holds its two tables, the
#' terms with their clusters and the links between them.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` containing a data frame of enriched terms.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [enrichmentMapInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [enrichmentMap()], [sciVizModules::enrichmentMapInputsUI()],
#' [sciVizModules::enrichmentMapOutputUI()], [sciVizModules::enrichmentMapApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) enrichmentMapApp()
#' @export
#' @author Jared Andrews
enrichmentMapServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "enrichmentMap",
        validate = .sci_require_df,
        cartesian = FALSE,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                by <- input$color.by
                req(by)
                if (!by %in% c("cluster", "group")) {
                    return(character(0))
                }
                map <- tryCatch(
                    .emap_graph(object(), input$n.terms, input$similarity, input$min.similarity),
                    error = function(e) NULL
                )
                if (is.null(map)) character(0) else levels(.emap_groups(map$terms, by))
            })
            .term_palette_state(input, output, session, params, palette_groups, defaults, "Node Colors")
        },
        build = function(df, input, isolate_fn, state) {
            similarity <- isolate_fn(input$similarity)
            color.by <- isolate_fn(input$color.by)
            label <- isolate_fn(input$label)
            layout <- isolate_fn(input$layout)
            label.size <- isolate_fn(input$label.size)
            fig <- enrichmentMap(
                df,
                n.terms = isolate_fn(input$n.terms),
                similarity = similarity %||% "jaccard",
                min.similarity = isolate_fn(input$min.similarity),
                color.by = color.by %||% "cluster",
                label = label %||% "clusters",
                layout = layout %||% "kk",
                colors = isolate_fn(state$palette_store()),
                low.color = isolate_fn(input$low.color),
                mid.color = isolate_fn(input$mid.color),
                high.color = isolate_fn(input$high.color),
                edge.color = isolate_fn(input$edge.color),
                node.size = isolate_fn(input$node.size),
                label.size = na_to_null(label.size) %||% 11
            )
            attr(fig, "table") <- list(terms = attr(fig, "table"), links = attr(fig, "links"))
            fig
        },
        reset = function(session, df, defaults, state) {
            d <- .emap_defaults(tryCatch(.enrich_sets(df), error = function(e) NULL), defaults)
            for (k in c("similarity", "color.by", "label", "layout")) {
                update_viz_select(session, k, selected = d[[k]])
            }
            for (k in c("n.terms", "min.similarity", "node.size", "label.size")) {
                updateNumericInput(session, k, value = d[[k]])
            }
            for (k in c("low.color", "mid.color", "high.color", "edge.color")) {
                updateColourInput(session, k, value = d[[k]])
            }
            reset_group_colors(session, "palette.colours", state$palette.defaults, state$palette_groups(), "#A6A6A6")
        }
    )
}
