#' Input UI components for the meanVariance module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `meanVarianceServer()` and
#' `meanVarianceOutputUI()` functions.
#'
#' @details The module draws [mean_variance()], the diagnostic plot of the
#' variance model behind an RNA-seq test: DESeq2's dispersions, edgeR's
#' biological or quasi-likelihood variation, limma's voom trend and residual
#' standard deviations, or the mean-SD relation of transformed expression. It
#' wraps the VizModules `dittoViz_scatterPlot` module, whose controls style the
#' points, label genes and so on. The View control offers what the object holds;
#' see [mean_variance()] for the objects and the steps that add each view.
#'
#' @section Plot parameters and defaults:
#' The module's own inputs, which can be set in the UI and/or via `defaults`:
#'
#' - `mv.view` - `"dispersion"`, `"bcv"`, `"ql"`, `"voom"`, `"sa"` or `"meansd"`
#'   (default: the first the object offers)
#' - `mv.assay`, `mv.transform` - Assay and transformation for `"meansd"`
#'   (defaults: `"counts"` or the first; the variance-stabilising transformation
#'   for whole-number counts, and `"none"` otherwise)
#' - `mv.ranks` - For `"meansd"`, rank the genes by mean on the x axis (default: TRUE)
#' - `mv.min.disp` - For `"dispersion"`, draw smaller dispersions at this value
#'   (default: blank, where they are)
#' - `mv.trend` - Draw the trend (default: TRUE)
#' - `mv.trend.color` - Its colour (default: `"#D7191C"`)
#'
#' The scatter module's inputs are documented in
#' [VizModules::dittoViz_scatterPlotInputsUI()]. The data it is given has the
#' columns `mean`, `value`, `series` and `gene`, and the object's gene
#' annotation, any of which can go in `annotate.by`. `color.panel` sets the
#' series colours, whose names are `"Gene-wise"`, `"Final"` and `"Outlier"` for
#' DESeq2, `"Raw"` and `"Squeezed"` for the quasi-likelihood view, and `"Genes"`
#' otherwise.
#'
#' @section Data adjustments:
#' The trend and the axis titles are left out when the axes show other columns or
#' an adjusted scale, or when the plot is split, since they would no longer
#' describe it.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A fitted object or expression data, as [mean_variance()] takes it.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotInputsUI
#' @importFrom shinyWidgets materialSwitch
#' @importFrom colourpicker colourInput
#'
#' @export
#' @author Jared Andrews
#' @seealso [mean_variance()], [sciVizModules::meanVarianceOutputUI()],
#' [sciVizModules::meanVarianceServer()], [sciVizModules::meanVarianceApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(600, 20), 100, dimnames = list(paste0("gene", 1:100), NULL))
#' meanVarianceInputsUI("mv", counts, defaults = list(mv.transform = "log2"))
meanVarianceInputsUI <- function(id, data, defaults = NULL, title = "Mean-Variance Settings", columns = 2) {
    ns <- NS(id)
    d <- .mv_defaults(data, defaults)
    assays <- .mv_assays(data)

    extras <- tagList(
        .sci_tip(viz_select_input(ns("mv.view"), "View", choices = .mv_views(data), selected = d$mv.view),
            "Which variance estimate is drawn. The choices are those the object holds."),
        .sci_tip(materialSwitch(ns("mv.trend"), "Trend", value = isTRUE(d$mv.trend), status = "success"),
            "Draw the trend the estimates are shrunk towards, or the running median."),
        .sci_tip(colourInput(ns("mv.trend.color"), "Trend Color", value = d$mv.trend.color), "Colour of the trend."),
        .sci_tip(numericInput(ns("mv.min.disp"), "Lowest Dispersion", value = d$mv.min.disp, min = 1e-8, max = 1),
            paste("Draw smaller dispersions at this value. Genes with no more variance than Poisson counts",
                "are at 1e-8, which stretches the axis.")),
        .sci_tip(viz_select_input(ns("mv.transform"), "Transformation",
            choices = .se_transform_choices(), selected = d$mv.transform
        ), "How the assay is transformed before the means and standard deviations are taken."),
        .sci_tip(viz_select_input(ns("mv.assay"), "Assay", choices = assays, selected = d$mv.assay),
            "The assay the means and standard deviations are taken from."),
        .sci_tip(materialSwitch(ns("mv.ranks"), "Rank Means", value = isTRUE(d$mv.ranks), status = "success"),
            "Put the rank of the mean on the x axis, which spreads the genes evenly.")
    )

    tagList(
        organize_inputs(extras, columns = columns),
        dittoViz_scatterPlotInputsUI(
            id = id, data = .mv_frame(data, d), defaults = .mv_scatter_defaults(data, defaults),
            title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title),
            columns = columns
        )
    )
}


#' Output UI components for the meanVariance module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput for the plot.
#'
#' @importFrom VizModules dittoViz_scatterPlotOutputUI
#'
#' @examples
#' meanVarianceOutputUI("mv")
#' @export
#' @author Jared Andrews
meanVarianceOutputUI <- function(id, resizable = TRUE) {
    dittoViz_scatterPlotOutputUI(id, resizable = resizable)
}


.mv_keys <- c("mv.view", "mv.assay", "mv.transform", "mv.ranks", "mv.min.disp", "mv.trend", "mv.trend.color")


#' Assays the mean-SD view can use
#'
#' @param object As for [mean_variance()], or `NULL`.
#' @return Assay names; `""` when the object has no expression values.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_assays
#' @keywords internal
.mv_assays <- function(object) {
    if (is.null(object) || !"meansd" %in% .mv_views(object)) {
        return("")
    }
    .se_assays(.mv_expression(object))
}


#' Default inputs for the meanVariance module
#'
#' @param object As for [mean_variance()], or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_defaults
#' @keywords internal
.mv_defaults <- function(object, defaults = NULL) {
    views <- if (is.null(object)) .mv_view_labels else .mv_views(object)
    assays <- .mv_assays(object)
    assay <- get_default(defaults, "mv.assay", if ("counts" %in% assays) "counts" else assays[1],
        function(x) x %in% assays)
    transform <- if (nz_value(assay)) {
        .se_default_transform(.mv_expression(object), assay)
    } else {
        .se_default_transform()
    }
    list(
        mv.view = get_default(defaults, "mv.view", unname(views[1]), function(x) x %in% views),
        mv.assay = assay,
        mv.transform = get_default(defaults, "mv.transform", transform, function(x) x %in% .se_transform_choices()),
        mv.ranks = get_default(defaults, "mv.ranks", TRUE, is.logical),
        mv.min.disp = get_default(defaults, "mv.min.disp", NA, function(x) is.na(x) || (is.numeric(x) && x > 0)),
        mv.trend = get_default(defaults, "mv.trend", TRUE, is.logical),
        mv.trend.color = get_default(defaults, "mv.trend.color", "#D7191C", is.character)
    )
}


#' The data the meanVariance module draws
#'
#' @param object As for [mean_variance()].
#' @param d The wrapper's input values.
#' @return A [mean_variance()] result. A view, assay or transformation left over
#'   from another object falls back to this one's default.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_frame
#' @keywords internal
.mv_frame <- function(object, d) {
    views <- .mv_views(object)
    view <- if (isTRUE(d$mv.view %in% views)) d$mv.view else views[[1]]
    assay <- if (isTRUE(d$mv.assay %in% .mv_assays(object))) blank_to_null(d$mv.assay)
    mean_variance(object, view, assay, d$mv.transform, isTRUE(d$mv.ranks), d$mv.min.disp)
}


#' Scatter defaults for the meanVariance module
#'
#' User values win.
#'
#' @param object As for [mean_variance()], or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return Defaults for [VizModules::dittoViz_scatterPlotServer()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_scatter_defaults
#' @keywords internal
.mv_scatter_defaults <- function(object, defaults = NULL) {
    labels <- if (is.null(object)) NULL else names(.mv_gene_columns(object))
    symbol <- intersect(c("symbol", "SYMBOL", "Symbol", "gene_name", "gene_symbol"), labels)
    out <- list(
        x.by = "mean", y.by = "value", color.by = "series", color.panel = .mv_series_colors,
        hover.data = c("gene", symbol), annotate.by = c(symbol, "gene")[1], size = 1, opacity = 0.6
    )
    user <- defaults %||% list()
    user <- user[setdiff(names(user), .mv_keys)]
    out[names(user)] <- user
    out
}


#' Add the trend and axis titles to the mean-variance scatter
#'
#' @param fig The scatter module's figure.
#' @param frame The [mean_variance()] result it was drawn from.
#' @param input,isolate_fn As the scatter module's `fig.fn` gets them.
#' @return The figure.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mean_variance_layers
#' @keywords internal
.mean_variance_layers <- function(fig, frame, input, isolate_fn) {
    adjusted <- any(vapply(
        list(isolate_fn(input$x.adjustment), isolate_fn(input$x.adj.fxn),
            isolate_fn(input$y.adjustment), isolate_fn(input$y.adj.fxn)),
        nz_value, logical(1)
    ))
    on_axes <- identical(isolate_fn(input$x.by), "mean") && identical(isolate_fn(input$y.by), "value")
    if (!on_axes || adjusted || nz_value(isolate_fn(input$split.by))) {
        return(fig)
    }
    labels <- attr(frame, "labels")
    fig$x$layout$xaxis$title$text <- labels[[1]]
    fig$x$layout$yaxis$title$text <- labels[[2]]

    trend <- attr(frame, "trend")
    if (!isTRUE(isolate_fn(input$mv.trend)) || is.null(trend)) {
        return(fig)
    }
    color <- isolate_fn(input$mv.trend.color)
    # A WebGL canvas sits above SVG traces, so the line joins the points there.
    webgl <- any(vapply(fig$x$data, function(tr) identical(tr$type, "scattergl"), logical(1)))
    lines <- lapply(seq_along(unique(trend$name)), function(i) {
        tr <- trend[trend$name == unique(trend$name)[i], ]
        list(
            type = if (webgl) "scattergl" else "scatter", mode = "lines", x = tr$x, y = tr$y,
            name = tr$name[1], legendgroup = tr$name[1], showlegend = TRUE, hoverinfo = "name",
            line = list(color = if (nz_value(color)) color else "#D7191C", width = 2.5,
                dash = if (i == 1) "solid" else "dash"),
            xaxis = "x", yaxis = "y"
        )
    })
    fig$x$data <- c(fig$x$data, lines)
    fig
}
