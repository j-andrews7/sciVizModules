#' Server logic for the manhattanPlot module
#'
#' Lays the variants of GWAS summary statistics end to end along the genome,
#' thins the non-significant ones if asked, and plots them through
#' [VizModules::dittoViz_scatterPlotServer()]. Its `fig.fn` hook labels the
#' x-axis with chromosome names and draws the significance lines.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` containing a data frame of GWAS summary statistics.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide. Default hides the
#'   scatter module's "Trajectory" and "Marginals" tabs; the distribution of
#'   genomic positions along the x-axis says nothing about the associations.
#' @param defaults A named list of default values, merged over the Manhattan
#'   defaults (user values win) and used to restore state on reset.
#' @return The value returned by [VizModules::dittoViz_scatterPlotServer()].
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotServer
#'
#' @seealso [sciVizModules::manhattanPlotInputsUI()], [sciVizModules::manhattanPlotOutputUI()],
#' [sciVizModules::manhattanPlotApp()], [sciVizModules::gwasQQPlotServer()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) manhattanPlotApp()
#' @export
#' @author Jared Andrews
manhattanPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Marginals"),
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
                chr.col = isolate_fn(input$chr.col), bp.col = isolate_fn(input$bp.col),
                p.col = isolate_fn(input$p.col), snp.col = isolate_fn(input$snp.col)
            ), defaults)
        })

        prepared <- reactive({
            cols <- columns()
            req(nz_value(cols$chr.col), nz_value(cols$bp.col), nz_value(cols$p.col))
            .sci_soft_errors(.gwas_prepare(table(), cols$chr.col, cols$bp.col, cols$p.col))
        })

        thinned <- reactive({
            df <- prepared()
            isolate_fn <- setup_auto_update_logic(input)
            if (!isTRUE(isolate_fn(input$thin))) {
                return(df)
            }
            d <- .gwas_defaults(NULL, defaults)
            .gwas_thin(df, columns()$p.col, na_to_null(isolate_fn(input$thin.p)) %||% d$thin.p,
                na_to_null(isolate_fn(input$thin.fraction)) %||% d$thin.fraction)
        })

        # The wrapped scatter server resets its own inputs; these are the
        # Manhattan module's.
        observeEvent(input$reset, {
            d <- .sci_soft_errors(.manhattan_defaults(table(), defaults))
            .gwas_reset_inputs(session, d)
            updateNumericInput(session, "sig.threshold", value = d$sig.threshold)
            updateNumericInput(session, "suggestive.threshold", value = d$suggestive.threshold)
        })

        # The wrapped module's defaults for the data and the columns chosen.
        wrapped <- reactive(.manhattan_defaults(table(), utils::modifyList(defaults %||% list(), columns())))

        list(data = thinned, centres = reactive(attr(prepared(), "centres")), defaults = wrapped)
    })

    scatter_defaults <- .manhattan_defaults(NULL, defaults)
    follow <- c("y.by", "hover.data", "annotate.by", "color.panel")
    scatter_defaults[follow] <- .sci_follow_defaults(res$defaults, identity, follow, defaults)

    dittoViz_scatterPlotServer(
        id = id,
        data = res$data,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = scatter_defaults[setdiff(names(scatter_defaults), .manhattan_keys)],
        fig.fn = function(fig, input, isolate_fn) .manhattan_layers(fig, res$centres(), input, isolate_fn)
    )
}
