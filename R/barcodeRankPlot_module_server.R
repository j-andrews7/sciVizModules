#' Server logic for the barcodeRankPlot module
#'
#' Renders [barcodeRankPlot()]. Each sample's knee and inflection points and its
#' number of cells are included in the source-data download as the statistics
#' table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning barcodes with their total counts, as
#'   [barcodeRankPlot()] takes them.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [barcodeRankPlotInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [barcodeRankPlot()], [sciVizModules::barcodeRankPlotInputsUI()],
#' [sciVizModules::barcodeRankPlotOutputUI()], [sciVizModules::barcodeRankPlotApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) barcodeRankPlotApp()
#' @export
#' @author Jared Andrews
barcodeRankPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "barcodeRankPlot",
        validate = .barcode_frame,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                by <- input$sample.by
                if (!nz_value(by) || !by %in% names(object())) {
                    return("All barcodes")
                }
                levels(factor(object()[[by]]))
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Sample Colors")
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(df, input, isolate_fn, state) {
            barcodeRankPlot(
                df,
                total.by = blank_to_null(isolate_fn(input$total.by)),
                sample.by = blank_to_null(isolate_fn(input$sample.by)),
                call.by = blank_to_null(isolate_fn(input$call.by)),
                fdr = isolate_fn(input$fdr),
                lower = isolate_fn(input$lower),
                show.knee = isTRUE(isolate_fn(input$show.knee)),
                show.inflection = isTRUE(isolate_fn(input$show.inflection)),
                colors = isolate_fn(state$palette_store())
            )
        },
        reset = function(session, df, defaults, state) {
            d <- .br_defaults(df, defaults)
            for (k in c("total.by", "sample.by", "call.by")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("fdr", "lower")) updateNumericInput(session, k, value = d[[k]])
            for (k in c("show.knee", "show.inflection")) updateMaterialSwitch(session, k, value = isTRUE(d[[k]]))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
        }
    )
}
