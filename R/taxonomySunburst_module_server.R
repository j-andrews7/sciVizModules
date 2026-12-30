#' Server logic for the taxonomySunburst module
#'
#' Renders [taxonomySunburst()]. The taxa drawn are included in the source-data
#' download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` containing a data frame from [read_kraken_report()].
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [taxonomySunburstInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [taxonomySunburst()], [sciVizModules::taxonomySunburstInputsUI()],
#' [sciVizModules::taxonomySunburstOutputUI()], [sciVizModules::taxonomySunburstApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) taxonomySunburstApp()
#' @export
#' @author Jared Andrews
taxonomySunburstServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "taxonomySunburst",
        validate = .sci_require_df,
        cartesian = FALSE,
        setup = function(input, output, session, object, params) {
            # The taxa the chosen rank colours in the sample drawn. A table
            # filtered down to nothing has none, and the plot says why.
            palette_groups <- reactive({
                req(input$color.rank)
                nodes <- tryCatch(
                    .kraken_nodes(object(), input$sample, input$min.percent, isTRUE(input$main.ranks), FALSE,
                        input$color.rank),
                    error = function(e) NULL
                )
                unique(nodes$group[!is.na(nodes$group)]) %||% character(0)
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Taxon Colors")
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(df, input, isolate_fn, state) {
            type <- isolate_fn(input$type)
            color.rank <- isolate_fn(input$color.rank)
            taxonomySunburst(
                df,
                sample = isolate_fn(input$sample),
                type = type %||% "sunburst",
                min.percent = isolate_fn(input$min.percent),
                max.depth = isolate_fn(input$max.depth),
                color.rank = color.rank %||% "P",
                main.ranks = isTRUE(isolate_fn(input$main.ranks)),
                unclassified = isTRUE(isolate_fn(input$unclassified)),
                colors = isolate_fn(state$palette_store())
            )
        },
        reset = function(session, df, defaults, state) {
            d <- .sunburst_defaults(df, defaults)
            for (k in c("sample", "type", "color.rank")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("min.percent", "max.depth")) updateNumericInput(session, k, value = d[[k]])
            for (k in c("main.ranks", "unclassified")) updateMaterialSwitch(session, k, value = isTRUE(d[[k]]))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
        }
    )
}
