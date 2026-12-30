#' Server logic for the countDistributions module
#'
#' Renders [countDistributions()]. The per-sample table (library size, genes
#' detected, size factor, relative log expression) is included in the
#' source-data download as the statistics table.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a `SummarizedExperiment` of counts, an
#'   edgeR `DGEList` or a count matrix.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [countDistributionsInputsUI()].
#' @return A `reactive` returning the source-data list.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [countDistributions()], [sciVizModules::countDistributionsInputsUI()],
#' [sciVizModules::countDistributionsOutputUI()], [sciVizModules::countDistributionsApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) countDistributionsApp()
#' @export
#' @author Jared Andrews
countDistributionsServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    defaults <- .cd_base_defaults(defaults)
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "countDistributions",
        validate = function(x) .as_count_se(x, "data"),
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive({
                levels(.count_groups(object(), input$color.by)) %||% character(0)
            })
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Group Colors")
            list(palette_groups = palette_groups, palette_store = palette_store)
        },
        build = function(se, input, isolate_fn, state) {
            view <- isolate_fn(input$view)
            normalize <- isolate_fn(input$normalize)
            assay <- isolate_fn(input$assay)
            countDistributions(
                se,
                view = view %||% "box",
                normalize = if (isTRUE(normalize %in% .count_norm_choices(se))) normalize else "ratio",
                compare = isTRUE(isolate_fn(input$compare)),
                assay = if (isTRUE(assay %in% .se_assays(se))) assay,
                color.by = blank_to_null(isolate_fn(input$color.by)),
                order.by.group = isTRUE(isolate_fn(input$order.by.group)),
                min.count = isolate_fn(input$min.count),
                ncol = isolate_fn(input$ncol),
                colors = isolate_fn(state$palette_store())
            )
        },
        reset = function(session, se, defaults, state) {
            d <- .cd_defaults(se, defaults)
            for (k in c("view", "normalize", "assay", "color.by")) update_viz_select(session, k, selected = d[[k]])
            for (k in c("min.count", "ncol")) updateNumericInput(session, k, value = d[[k]])
            for (k in c("compare", "order.by.group")) updateMaterialSwitch(session, k, value = isTRUE(d[[k]]))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
        }
    )
}
