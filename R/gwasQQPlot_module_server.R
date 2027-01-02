#' Server logic for the gwasQQPlot module
#'
#' Computes observed against expected -log10(p) from GWAS summary statistics,
#' thins the points if asked, and plots them through
#' [VizModules::dittoViz_scatterPlotServer()]. Its `fig.fn` hook adds the
#' confidence band and lambda GC.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` containing a data frame of GWAS summary statistics.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide. Default hides the
#'   scatter module's "Trajectory", "Facet" and "Marginals" tabs; the expected
#'   quantiles are evenly spaced by construction, so their distribution is
#'   uninformative.
#' @param defaults A named list of default values, merged over the QQ defaults
#'   (user values win) and used to restore state on reset.
#' @return The value returned by [VizModules::dittoViz_scatterPlotServer()].
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#' @importFrom colourpicker updateColourInput
#' @importFrom VizModules dittoViz_scatterPlotServer
#'
#' @seealso [sciVizModules::gwasQQPlotInputsUI()], [sciVizModules::gwasQQPlotOutputUI()],
#' [sciVizModules::gwasQQPlotApp()], [sciVizModules::manhattanPlotServer()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) gwasQQPlotApp()
#' @export
#' @author Jared Andrews
gwasQQPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Facet", "Marginals"),
                             defaults = NULL) {
    stopifnot(is.reactive(data))

    res <- moduleServer(id, function(input, output, session) {
        table <- reactive({
            df <- data()
            req(df)
            .sci_soft_errors(.gwas_table(df))
        })

        columns <- reactive({
            isolate_fn <- setup_auto_update_logic(input)
            .gwas_chosen_columns(table(), list(
                p.col = isolate_fn(input$p.col), snp.col = isolate_fn(input$snp.col)
            ), defaults)
        })

        full <- reactive({
            cols <- columns()
            req(nz_value(cols$p.col))
            .sci_soft_errors(.gwas_qq_frame(table(), cols$p.col, blank_to_null(cols$snp.col)))
        })

        plotted <- reactive({
            qq <- full()
            isolate_fn <- setup_auto_update_logic(input)
            if (!isTRUE(isolate_fn(input$thin))) {
                return(qq)
            }
            d <- .gwas_defaults(NULL, defaults)
            .gwas_thin(qq, "qq.p", na_to_null(isolate_fn(input$thin.p)) %||% d$thin.p,
                na_to_null(isolate_fn(input$thin.fraction)) %||% d$thin.fraction)
        })

        observeEvent(input$reset, {
            d <- .sci_soft_errors(.gwas_qq_defaults(table(), defaults))
            .gwas_reset_inputs(session, d)
            updateMaterialSwitch(session, "show.band", value = isTRUE(d$show.band))
            updateNumericInput(session, "ci.level", value = d$ci.level)
            updateColourInput(session, "band.color", value = d$band.color)
            updateNumericInput(session, "band.opacity", value = d$band.opacity)
            updateMaterialSwitch(session, "show.lambda", value = isTRUE(d$show.lambda))
        })

        wrapped <- reactive(.gwas_qq_defaults(table(), utils::modifyList(defaults %||% list(), columns())))

        list(data = plotted, full = full, defaults = wrapped)
    })

    scatter_defaults <- .gwas_qq_defaults(NULL, defaults)
    follow <- c("hover.data", "annotate.by")
    scatter_defaults[follow] <- .sci_follow_defaults(res$defaults, identity, follow, defaults)

    dittoViz_scatterPlotServer(
        id = id,
        data = res$data,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = scatter_defaults[setdiff(names(scatter_defaults), .gwas_qq_keys)],
        fig.fn = function(fig, input, isolate_fn) {
            full <- res$full()
            .gwas_qq_layers(fig, attr(full, "n"), attr(full, "lambda"), input, isolate_fn)
        }
    )
}
