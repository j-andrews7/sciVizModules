#' Server logic for the pseudotimeExpression module
#'
#' Renders [pseudotimeExpression()]. The summary of the curves is included in the
#' source-data download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning an object with a pseudotime, as
#'   [pseudotimeExpression()] takes it.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [pseudotimeExpressionInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [pseudotimeExpression()], [sciVizModules::pseudotimeExpressionInputsUI()],
#' [sciVizModules::pseudotimeExpressionOutputUI()], [sciVizModules::pseudotimeExpressionApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) pseudotimeExpressionApp()
#' @export
#' @author Jared Andrews
pseudotimeExpressionServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]
    palette_defaults <- as.list(defaults)
    palette_defaults$palette.colours <- unlist(utils::modifyList(
        list(Shared = "#A6A6A6"), as.list(palette_defaults$palette.colours)
    ))

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "pseudotimeExpression",
        validate = .pt_input,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                x <- object()
                if (identical(input$view, "heatmap")) {
                    return(character(0))
                }
                time <- tryCatch(
                    if (identical(input$smoother, "tradeseq") && .pt_has_model(x)) {
                        .pt_model(x, rownames(x)[1])$time
                    } else {
                        .pt_times(x, intersect(input$pseudotime, .pt_time_cols(x)))
                    },
                    error = function(e) NULL
                )
                if (is.null(time)) {
                    return(character(0))
                }
                union(colnames(time), levels(.pt_cell_groups(x, list(time = time), input$color.by)))
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, palette_defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, palette_defaults, "Colors")

            # Each of these belongs to one view or one kind of curve.
            observe({
                toggle <- function(ids, show) {
                    if (show) show_input(session, setdiff(ids, hide.inputs)) else hide_input(session, ids)
                }
                curves <- !identical(input$view, "heatmap")
                spline <- !identical(input$smoother, "tradeseq")
                toggle(c("color.by", "ncol", "show.points", "point.size", "line.width"), curves)
                toggle(c("show.band", "level"), curves && spline)
                toggle(c("pseudotime", "df", "assay"), spline)
                toggle(c("low.color", "mid.color", "high.color"), !curves)
            })
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(x, input, isolate_fn, state) {
            genes <- isolate_fn(input$genes)
            pseudotime <- isolate_fn(input$pseudotime)
            assay <- isolate_fn(input$assay)
            smoother <- isolate_fn(input$smoother)
            view <- isolate_fn(input$view)
            low.color <- isolate_fn(input$low.color)
            mid.color <- isolate_fn(input$mid.color)
            high.color <- isolate_fn(input$high.color)
            # Choices left over from another object fall back to this one's defaults.
            pseudotimeExpression(
                x,
                genes = intersect(genes, .ditto_genes(x)),
                pseudotime = intersect(pseudotime, .pt_time_cols(x)),
                assay = if (isTRUE(assay %in% .cell_assays(x))) assay,
                color.by = blank_to_null(isolate_fn(input$color.by)),
                view = view %||% "curves",
                smoother = if (isTRUE(smoother %in% .pt_smoothers(x))) smoother,
                df = isolate_fn(input$df),
                show.points = isTRUE(isolate_fn(input$show.points)),
                show.band = isTRUE(isolate_fn(input$show.band)),
                level = isolate_fn(input$level),
                colors = isolate_fn(state$palette_store()),
                point.size = isolate_fn(input$point.size),
                line.width = isolate_fn(input$line.width),
                low.color = low.color %||% "#2166AC",
                mid.color = mid.color %||% "#F7F7F7",
                high.color = high.color %||% "#B2182B",
                ncol = isolate_fn(input$ncol)
            )
        },
        reset = function(session, x, defaults, state) {
            d <- .pt_defaults(x, defaults)
            for (k in c("genes", "view", "pseudotime", "smoother", "assay", "color.by")) {
                update_viz_select(session, k, selected = d[[k]])
            }
            for (k in c("df", "level", "point.size", "line.width", "ncol")) {
                updateNumericInput(session, k, value = d[[k]])
            }
            for (k in c("low.color", "mid.color", "high.color")) updateColourInput(session, k, value = d[[k]])
            for (k in c("show.points", "show.band")) updateMaterialSwitch(session, k, value = isTRUE(d[[k]]))
            reset_group_colors(session, "palette.colours", palette_defaults, state$palette_groups(),
                default_palette_values)
        }
    )
}
