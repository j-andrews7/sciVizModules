#' Server logic for the gsvaHeatmap module
#'
#' Chooses the gene sets to show, testing them between groups when asked, and
#' draws their scores with the VizModules `ComplexHeatmap_Heatmap` module.
#'
#' @inheritParams deHeatmapServer
#' @param data A `reactive` returning gene set scores, as
#'   [gsvaHeatmapInputsUI()] takes them.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [gsvaHeatmapInputsUI()].
#' @return The wrapped heatmap module server's return value.
#'
#' @import shiny
#'
#' @seealso [sciVizModules::gsvaHeatmapInputsUI()], [sciVizModules::gsvaHeatmapOutputUI()],
#' [sciVizModules::gsvaHeatmapApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) gsvaHeatmapApp()
#' @export
#' @author Jared Andrews
gsvaHeatmapServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .gs_input)
    d <- .gs_defaults(initial, defaults)
    frame <- if (!is.null(initial)) {
        tryCatch(.gs_heatmap_data(.se_stage(initial, d$gs.assay, "none"), d), error = function(e) NULL)
    }
    heat_defaults <- if (is.null(frame)) {
        defaults[setdiff(names(defaults), .gs_keys)]
    } else {
        .gs_heat_defaults(frame, d, defaults)
    }

    .heatmap_wrapper_server(
        id, data, hide.inputs, hide.tabs, heat_defaults,
        stage = function(x, input, isolate_fn) {
            se <- .gs_input(x)
            assay <- isolate_fn(input$gs.assay)
            .se_stage(se, if (isTRUE(assay %in% .se_assays(se))) assay else .se_assays(se)[1], "none")
        },
        prepare = function(staged, input, isolate_fn) {
            vals <- .sci_fill_inputs(list(
                gs.group = isolate_fn(input$gs.group),
                gs.block = isolate_fn(input$gs.block),
                gs.rank.by = isolate_fn(input$gs.rank.by),
                gs.top.n = isolate_fn(input$gs.top.n),
                gs.padj.cutoff = isolate_fn(input$gs.padj.cutoff)
            ), d)
            # Not among the filled ones, since blank keeps the names whole.
            vals$gs.label.width <- isolate_fn(input$gs.label.width) %||% d$gs.label.width
            .gs_heatmap_data(staged, vals)
        },
        reset = function(session, x) {
            dd <- .gs_defaults(.gs_input(x), defaults)
            for (k in c("gs.assay", "gs.group", "gs.block", "gs.rank.by")) {
                update_viz_select(session, k, selected = dd[[k]])
            }
            for (k in c("gs.top.n", "gs.padj.cutoff", "gs.label.width")) {
                updateNumericInput(session, k, value = dd[[k]])
            }
        }
    )
}
