#' Server logic for the meanVariance module
#'
#' Collects [mean_variance()] from the object, and draws it with the VizModules
#' `dittoViz_scatterPlot` module, adding the trend and the axis titles.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a fitted object or expression data, as
#'   [mean_variance()] takes it.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [meanVarianceInputsUI()].
#' @return The `dittoViz_scatterPlot` module server's return value.
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotServer
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#'
#' @seealso [mean_variance()], [sciVizModules::meanVarianceInputsUI()],
#' [sciVizModules::meanVarianceOutputUI()], [sciVizModules::meanVarianceApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) meanVarianceApp()
#' @export
#' @author Jared Andrews
meanVarianceServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Facet", "Marginals"),
                               defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, function(x) {
        .mv_views(x)
        x
    })
    d <- .mv_defaults(initial, defaults)

    frame <- moduleServer(id, function(input, output, session) {
        # These apply to one view each.
        observe({
            view <- input$mv.view
            req(view)
            own <- list(meansd = c("mv.assay", "mv.transform", "mv.ranks"), dispersion = "mv.min.disp")
            hide_input(session, unlist(own[names(own) != view]))
            show_input(session, setdiff(own[[view]], hide.inputs))
        })

        observeEvent(input$reset, {
            dd <- .sci_soft_errors(.mv_defaults(data(), defaults))
            for (k in c("mv.view", "mv.assay", "mv.transform")) update_viz_select(session, k, selected = dd[[k]])
            for (k in c("mv.ranks", "mv.trend")) updateMaterialSwitch(session, k, value = isTRUE(dd[[k]]))
            updateNumericInput(session, "mv.min.disp", value = dd$mv.min.disp)
            updateColourInput(session, "mv.trend.color", value = dd$mv.trend.color)
        })

        reactive({
            x <- data()
            req(x)
            isolate_fn <- setup_auto_update_logic(input)
            vals <- .sci_fill_inputs(list(
                mv.view = isolate_fn(input$mv.view),
                mv.assay = isolate_fn(input$mv.assay),
                mv.transform = isolate_fn(input$mv.transform),
                mv.ranks = isolate_fn(input$mv.ranks)
            ), d)
            # Not among the filled ones, since blank means no lowest value.
            vals$mv.min.disp <- isolate_fn(input$mv.min.disp) %||% d$mv.min.disp
            .sci_soft_errors(.mv_frame(x, vals))
        })
    })

    dittoViz_scatterPlotServer(
        id = id,
        data = frame,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = .mv_scatter_defaults(initial, defaults),
        fig.fn = function(fig, input, isolate_fn) .mean_variance_layers(fig, frame(), input, isolate_fn)
    )
}
