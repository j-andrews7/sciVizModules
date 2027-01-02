#' Server logic for the spatialSpotPlot module
#'
#' Collects one sample's spots and draws them with the VizModules
#' `dittoViz_scatterPlot` module, adding the tissue image and equal axes.
#'
#' @inheritParams rocCurveServer
#' @param data A `reactive` returning an object with positions, as
#'   [spatialSpotPlotInputsUI()] takes it.
#' @param defaults A named list of default values used when resetting the inputs.
#'   Typically the same list passed to [spatialSpotPlotInputsUI()].
#' @return The `dittoViz_scatterPlot` module server's return value.
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotServer
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [sciVizModules::spatialSpotPlotInputsUI()], [sciVizModules::spatialSpotPlotOutputUI()],
#' [sciVizModules::spatialSpotPlotApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) spatialSpotPlotApp()
#' @export
#' @author Jared Andrews
spatialSpotPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = c("Trajectory", "Facet", "Marginals"),
                                  defaults = NULL) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, .sp_input)
    d <- .sp_defaults(initial, defaults)
    first <- if (!is.null(initial)) tryCatch(.sp_frame(initial, d), error = function(e) NULL)

    parts <- moduleServer(id, function(input, output, session) {
        spots <- reactive({
            x <- data()
            req(x)
            .sci_soft_errors(.sp_input(x))
        })

        # What the object has no use for.
        observe({
            x <- spots()
            toggle <- function(ids, show) {
                if (show) show_input(session, setdiff(ids, hide.inputs)) else hide_input(session, ids)
            }
            images <- .sp_images(x$object)
            toggle("sp.sample", nlevels(x$sample) > 1)
            toggle(c("sp.image", "sp.image.opacity"), length(images) > 0)
            toggle("sp.image.id", length(images) > 1)
        })

        observeEvent(input$reset, {
            dd <- .sci_soft_errors(.sp_defaults(spots(), defaults))
            for (k in c("sp.color", "sp.assay", "sp.sample", "sp.image.id")) {
                update_viz_select(session, k, selected = dd[[k]])
            }
            for (k in c("sp.image", "sp.y.down")) updateMaterialSwitch(session, k, value = isTRUE(dd[[k]]))
            updateNumericInput(session, "sp.image.opacity", value = dd$sp.image.opacity)
        })

        frame <- reactive({
            isolate_fn <- setup_auto_update_logic(input)
            vals <- .sci_fill_inputs(list(
                sp.color = isolate_fn(input$sp.color),
                sp.assay = isolate_fn(input$sp.assay),
                sp.sample = isolate_fn(input$sp.sample)
            ), d)
            .sci_soft_errors(.sp_frame(spots(), vals))
        })

        # Encoding an image takes a moment, so it is kept until another is wanted.
        image <- reactive({
            isolate_fn <- setup_auto_update_logic(input)
            if (!isTRUE(isolate_fn(input$sp.image))) {
                return(NULL)
            }
            sample <- isolate_fn(input$sp.sample)
            x <- spots()
            .sp_image(
                x$object, if (isTRUE(sample %in% levels(x$sample))) sample else levels(x$sample)[1],
                isolate_fn(input$sp.image.id), !isFALSE(isolate_fn(input$sp.y.down))
            )
        })

        # Read when the base server is built, before any input exists, so a pause
        # (or any error) is the first colour rather than the end of the session.
        color <- reactive(tryCatch(attr(frame(), "color"), error = function(e) attr(first, "color")))
        # The hidden Color By only lists the columns it was built with. A select sent
        # a value it lacks turns blank, and would report that back as the colour.
        observeEvent(color(), {
            update_viz_select(session, "color.by", choices = color(), selected = color())
        }, ignoreInit = TRUE)
        list(frame = frame, image = image, color = color)
    })

    scatter_defaults <- .sp_scatter_defaults(first, defaults)
    scatter_defaults$color.by <- parts$color
    dittoViz_scatterPlotServer(
        id = id,
        data = parts$frame,
        hide.inputs = union(hide.inputs, "color.by"),
        hide.tabs = hide.tabs,
        defaults = scatter_defaults,
        fig.fn = function(fig, input, isolate_fn) {
            .spatial_spot_layers(fig, parts$frame(), parts$image(), input, isolate_fn)
        }
    )
}
