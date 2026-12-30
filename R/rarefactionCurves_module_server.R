#' Server logic for the rarefactionCurves module
#'
#' Renders [rarefactionCurves()]. The per-sample table (reads, observed
#' richness, richness at the common depth, coverage) is included in the
#' source-data download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a microbiome experiment; see
#'   [taxaAbundanceBarInputsUI()] for the forms it can take.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [rarefactionCurvesInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [rarefactionCurves()], [sciVizModules::rarefactionCurvesInputsUI()],
#' [sciVizModules::rarefactionCurvesOutputUI()], [sciVizModules::rarefactionCurvesApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) rarefactionCurvesApp()
#' @export
#' @author Jared Andrews
rarefactionCurvesServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "rarefactionCurves",
        validate = .mb_input,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                mb <- object()
                by <- input$color.by
                if (nz_value(by) && by %in% names(mb$samples)) .rare_groups(mb, by) else colnames(mb$counts)
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Curve Colors")
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(mb, input, isolate_fn, state) {
            color.by <- isolate_fn(input$color.by)
            rank <- isolate_fn(input$rank)
            n.points <- isolate_fn(input$n.points)
            line.width <- isolate_fn(input$line.width)
            rarefactionCurves(
                mb,
                color.by = blank_to_null(color.by),
                rank = if (isTRUE(rank %in% .mb_rank_choices(mb))) rank,
                max.depth = isolate_fn(input$max.depth),
                n.points = na_to_null(n.points) %||% 40,
                show.depth = isTRUE(isolate_fn(input$show.depth)),
                line.width = na_to_null(line.width) %||% 2,
                colors = isolate_fn(state$palette_store())
            )
        },
        reset = function(session, mb, defaults, state) {
            d <- .rare_defaults(mb, defaults)
            for (k in c("color.by", "rank")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("max.depth", "n.points", "line.width")) updateNumericInput(session, k, value = d[[k]])
            updateMaterialSwitch(session, "show.depth", value = isTRUE(d$show.depth))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
        }
    )
}
