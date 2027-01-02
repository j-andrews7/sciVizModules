#' Server logic for the dose-response module
#'
#' Dose-response curve fitting built on the VizModules scatter plot module
#' ([VizModules::dittoViz_scatterPlotServer()]). The module registers a
#' **drc** `"drm"` model backend and delegates to the scatter plot server
#' with dose-response defaults (dose on a log10 x-axis, response on the y-axis,
#' and a `drc` log-logistic model drawn as the fitted curve). Tabs and inputs
#' that are not relevant to a single dose-response curve are hidden. The curve is
#' fitted to the doses themselves. A dose of zero counts towards the fit but is not
#' drawn on the log axis; turn **Log Dose Axis** off to see it.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning the dose-response data frame.
#' @param hide.inputs Additional input IDs to hide, on top of the module's
#'   built-in dose-response hidden set.
#' @param hide.tabs Additional tab names to hide, on top of the module's
#'   built-in dose-response hidden set.
#' @param defaults A named list of default values. Merged over the module's
#'   dose-response defaults (user values win).
#' @return The value returned by [VizModules::dittoViz_scatterPlotServer()].
#'
#' @importFrom VizModules dittoViz_scatterPlotServer
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [sciVizModules::doseResponseInputsUI()],
#' [sciVizModules::doseResponseOutputUI()], [sciVizModules::doseResponseApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) doseResponseApp()
#' @export
#' @author Jacob Martin
doseResponseServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL,
                               defaults = NULL) {
    stopifnot(is.reactive(data))

    # Tabs and inputs that are not relevant to a single dose-response curve.
    dose_response_hidden_tabs <- c(
        "Adjustments", "Facet", "Annotations", "Trajectory", "Marginals", "Extras"
    )
    dose_response_hidden_inputs <- c(
        "color.by", "shape.by", "split.by",
        "show.others", "split.show.all.others", "shape.panel"
    )

    current <- function() .dose_response_defaults(.sci_initial_data(data) %||% data.frame(), defaults)
    dr_defaults <- current()

    moduleServer(id, function(input, output, session) {
        observeEvent(input$reset, {
            updateMaterialSwitch(session, "log.dose", value = !isFALSE(dr_defaults$log.dose))
            # The model names the columns of the dataset shown, which may not be the
            # first one. Sent after the scatter module's own reset, so it stands.
            updateMultiDynamicInput(session, "custom.models", current()$custom.models)
        }, priority = -1)
    })

    follow <- c("x.by", "y.by")
    dr_defaults[follow] <- .sci_follow_defaults(data, function(df) .dose_response_defaults(df, defaults), follow,
        defaults)

    dittoViz_scatterPlotServer(
        id,
        data = data,
        fig.fn = .dose_response_layers,
        hide.inputs = union(dose_response_hidden_inputs, hide.inputs),
        hide.tabs = union(dose_response_hidden_tabs, hide.tabs),
        defaults = dr_defaults[setdiff(names(dr_defaults), "log.dose")]
    )
}
