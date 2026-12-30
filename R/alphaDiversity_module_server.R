#' Server logic for the alphaDiversity module
#'
#' Computes each sample's diversity indices with [alpha_diversity()] and draws
#' them with [VizModules::dittoViz_yPlotServer()], whose Stats tab tests for
#' differences between groups.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning a microbiome experiment; see
#'   [taxaAbundanceBarInputsUI()] for the forms it can take.
#' @param defaults A named list of default values, typically the same list
#'   passed to [alphaDiversityInputsUI()].
#' @return The value returned by [VizModules::dittoViz_yPlotServer()].
#'
#' @import shiny
#' @importFrom VizModules dittoViz_yPlotServer
#'
#' @seealso [alpha_diversity()], [sciVizModules::alphaDiversityInputsUI()],
#' [sciVizModules::alphaDiversityOutputUI()], [sciVizModules::alphaDiversityApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) alphaDiversityApp()
#' @export
#' @author Jared Andrews
alphaDiversityServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .mb_input)
    depth_default <- get_default(defaults, "ad.depth", NA, is.numeric)

    indices <- moduleServer(id, function(input, output, session) {
        observeEvent(input$reset, updateNumericInput(session, "ad.depth", value = depth_default))

        reactive({
            x <- data()
            req(x)
            isolate_fn <- setup_auto_update_logic(input)
            depth <- isolate_fn(input$ad.depth)
            .sci_soft_errors(alpha_diversity(.mb_input(x), depth))
        })
    })

    dittoViz_yPlotServer(
        id = id,
        data = indices,
        hide.inputs = hide.inputs,
        hide.tabs = hide.tabs,
        defaults = .ad_defaults(initial, defaults)
    )
}
