#' Server logic for the taxaAbundanceBar module
#'
#' Sums a microbiome experiment's feature table at a taxonomic rank, keeps the
#' most abundant taxa, and draws each sample's composition with
#' [VizModules::plotthis_BarPlotServer()].
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a microbiome experiment; see
#'   [taxaAbundanceBarInputsUI()] for the forms it can take.
#' @param defaults A named list of default values, typically the same list
#'   passed to [taxaAbundanceBarInputsUI()].
#' @return The value returned by [VizModules::plotthis_BarPlotServer()].
#'
#' @import shiny
#' @importFrom VizModules plotthis_BarPlotServer
#'
#' @seealso [sciVizModules::taxaAbundanceBarInputsUI()], [sciVizModules::taxaAbundanceBarOutputUI()],
#' [sciVizModules::taxaAbundanceBarApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) taxaAbundanceBarApp()
#' @export
#' @author Jared Andrews
taxaAbundanceBarServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .mb_input)
    d <- .ta_defaults(initial, defaults)

    long <- moduleServer(id, function(input, output, session) {
        observeEvent(input$reset, {
            dd <- .sci_soft_errors(.ta_defaults(.mb_input(data()), defaults))
            for (k in c("ta.rank", "ta.sort")) update_viz_select(session, k, selected = dd[[k]])
            updateNumericInput(session, "ta.top.n", value = dd$ta.top.n)
        })

        experiment <- reactive({
            x <- data()
            req(x)
            .sci_soft_errors(.mb_input(x))
        })

        reactive({
            mb <- experiment()
            isolate_fn <- setup_auto_update_logic(input)
            vals <- .sci_fill_inputs(list(
                ta.rank = isolate_fn(input$ta.rank),
                ta.top.n = isolate_fn(input$ta.top.n),
                ta.sort = isolate_fn(input$ta.sort)
            ), d)
            # A rank left over from another dataset gives way to this one's.
            if (!vals$ta.rank %in% .mb_rank_choices(mb)) vals$ta.rank <- .mb_default_rank(mb)
            .sci_soft_errors(.mb_abundance_long(mb, vals$ta.rank, vals$ta.top.n, vals$ta.sort))
        })
    })

    plotthis_BarPlotServer(
        id = id,
        data = long,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = .ta_bar_defaults(initial, defaults)
    )
}
