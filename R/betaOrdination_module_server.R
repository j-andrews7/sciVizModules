#' Server logic for the betaOrdination module
#'
#' Ordinates the samples of a microbiome experiment with [beta_ordination()] and
#' draws them with [VizModules::dittoViz_scatterPlotServer()], titling the axes
#' and printing the PERMANOVA result through its `fig.fn` hook. The test runs
#' apart from the ordination, so changing its grouping does not repeat it.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a microbiome experiment; see
#'   [taxaAbundanceBarInputsUI()] for the forms it can take.
#' @param defaults A named list of default values, typically the same list
#'   passed to [betaOrdinationInputsUI()].
#' @return The value returned by [VizModules::dittoViz_scatterPlotServer()].
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotServer
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [beta_ordination()], [sciVizModules::betaOrdinationInputsUI()],
#' [sciVizModules::betaOrdinationOutputUI()], [sciVizModules::betaOrdinationApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) betaOrdinationApp()
#' @export
#' @author Jared Andrews
betaOrdinationServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .mb_input)
    d <- .bo_defaults(initial, defaults)

    parts <- moduleServer(id, function(input, output, session) {
        observeEvent(input$reset, {
            dd <- .sci_soft_errors(.bo_defaults(.mb_input(data()), defaults))
            for (k in c("bo.distance", "bo.method", "bo.rank", "bo.permanova.by")) {
                update_viz_select(session, k, selected = dd[[k]])
            }
            for (k in c("bo.relative", "bo.permanova")) updateMaterialSwitch(session, k, value = isTRUE(dd[[k]]))
        })

        ordination <- reactive({
            x <- data()
            req(x)
            isolate_fn <- setup_auto_update_logic(input)
            vals <- .sci_fill_inputs(list(
                bo.distance = isolate_fn(input$bo.distance),
                bo.method = isolate_fn(input$bo.method),
                bo.rank = isolate_fn(input$bo.rank),
                bo.relative = isolate_fn(input$bo.relative)
            ), d)
            .sci_soft_errors(.bo_ordinate(.mb_input(x), vals))
        })

        test <- reactive({
            isolate_fn <- setup_auto_update_logic(input)
            if (!isTRUE(isolate_fn(input$bo.permanova) %||% d$bo.permanova)) {
                return(NULL)
            }
            by <- isolate_fn(input$bo.permanova.by)
            if (!nz_value(by)) by <- isolate_fn(input$color.by)
            ord <- ordination()
            if (!nz_value(by) || !by %in% names(ord$points) || is.numeric(ord$points[[by]])) {
                return(NULL)
            }
            out <- .mb_permanova(ord$distance, ord$points[[by]])
            if (!is.null(out)) out$by <- by
            out
        })
        list(ordination = ordination, test = test)
    })

    dittoViz_scatterPlotServer(
        id = id,
        data = reactive(parts$ordination()$points),
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = .bo_scatter_defaults(initial, defaults),
        fig.fn = function(fig, input, isolate_fn) {
            .beta_ordination_layers(fig, parts$ordination(), parts$test(), input, isolate_fn)
        }
    )
}
