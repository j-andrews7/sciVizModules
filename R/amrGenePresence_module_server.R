#' Server logic for the amrGenePresence module
#'
#' Turns a table of resistance-gene hits into a gene by isolate matrix and draws
#' it with [VizModules::ComplexHeatmap_HeatmapServer()].
#'
#' @inheritParams sampleDistanceHeatmapServer
#' @param data A `reactive` returning a data frame from [read_amr()], or one of
#'   the tools' own tables.
#' @param defaults A named list of default values, typically the same list
#'   passed to [amrGenePresenceInputsUI()].
#' @return The source-data reactive of [VizModules::ComplexHeatmap_HeatmapServer()]:
#'   the matrix drawn, the inputs, and SVG/PNG renderers.
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [read_amr()], [sciVizModules::amrGenePresenceInputsUI()],
#' [sciVizModules::amrGenePresenceOutputUI()], [sciVizModules::amrGenePresenceApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) amrGenePresenceApp()
#' @export
#' @author Jared Andrews
amrGenePresenceServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .amr_table)
    d <- .amr_defaults(initial, defaults)
    frame <- if (!is.null(initial)) {
        tryCatch(.amr_heatmap_data(initial, d$amr.value, d$amr.types, d$amr.min.identity, d$amr.min.coverage,
            d$amr.min.isolates, d$amr.accessory), error = function(e) NULL)
    }
    heat_defaults <- if (is.null(frame)) {
        defaults[setdiff(names(defaults), .amr_keys)]
    } else {
        .amr_heat_defaults(frame, defaults)
    }

    .heatmap_wrapper_server(
        id, data, hide.inputs, hide.tabs, heat_defaults,
        prepare = function(hits, input, isolate_fn) {
            vals <- .sci_fill_inputs(list(
                amr.value = isolate_fn(input$amr.value),
                amr.min.identity = isolate_fn(input$amr.min.identity),
                amr.min.coverage = isolate_fn(input$amr.min.coverage),
                amr.min.isolates = isolate_fn(input$amr.min.isolates),
                amr.accessory = isolate_fn(input$amr.accessory)
            ), d)
            .amr_heatmap_data(hits, vals$amr.value, isolate_fn(input$amr.types), vals$amr.min.identity,
                vals$amr.min.coverage, vals$amr.min.isolates, isTRUE(vals$amr.accessory))
        },
        reactive.defaults = function(input, prepared) {
            list(name = reactive(if (identical(input$amr.value %||% d$amr.value, "identity")) "% identity" else "Gene"))
        },
        reset = function(session, hits) {
            dd <- .amr_defaults(hits, defaults)
            for (k in c("amr.value", "amr.types")) update_viz_select(session, k, selected = dd[[k]])
            for (k in c("amr.min.identity", "amr.min.coverage", "amr.min.isolates")) {
                updateNumericInput(session, k, value = dd[[k]])
            }
            updateMaterialSwitch(session, "amr.accessory", value = isTRUE(dd$amr.accessory))
        }
    )
}
