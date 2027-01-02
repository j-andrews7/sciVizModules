#' Input UI components for the betaOrdination module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `betaOrdinationServer()` and
#' `betaOrdinationOutputUI()` functions.
#'
#' @details The module shows how alike the samples of a microbiome experiment
#' are: [beta_ordination()] computes the distances between them and places them
#' on axes, by PCoA or NMDS, and [VizModules::dittoViz_scatterPlotInputsUI()]
#' draws them, so every scatter control applies (group ellipses, labels,
#' trajectories, marginal distributions); those inputs are documented there. A
#' PCoA axis is titled with the variance it explains (unless the plot is facetted or
#' an axis adjusted), and an NMDS plot carries
#' its stress.
#'
#' A PERMANOVA of a metadata column can be printed on the plot: the share of the
#' variation in the distances its groups explain, with a permutation p-value
#' (999 permutations, fixed seed). It tests for a difference in the groups'
#' centres, but groups that differ only in spread can give a small p-value too,
#' so read it with the plot. It is a one-way test: for blocked or
#' multi-factor designs use `vegan::adonis2()`.
#'
#' UniFrac distances, which need the phylogenetic tree, are not offered.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `bo.distance` - `"bray"`, `"jaccard"`, `"jaccard.binary"`, `"aitchison"`,
#'   `"hellinger"` or `"euclidean"` (UI: "Distance", default: `"bray"`)
#' - `bo.method` - `"PCoA"` or `"NMDS"`, which needs vegan (UI: "Ordination",
#'   default: `"PCoA"`)
#' - `bo.relative` - Convert samples to proportions first (UI: "Relative
#'   Abundance", default: TRUE)
#' - `bo.rank` - Taxonomic rank to sum the features at, or `"Feature"` (UI:
#'   "Taxonomic Rank", default: `"Feature"`)
#' - `bo.permanova` - Print the PERMANOVA result (UI: "PERMANOVA", default: TRUE)
#' - `bo.permanova.by` - The metadata column tested, or `""` for the Color By
#'   column (UI: "PERMANOVA Groups", default: `""`)
#'
#' The wrapped scatter module's defaults set here:
#'
#' - `x.by`, `y.by` - `"Axis1"`, `"Axis2"`
#' - `color.by` - The first metadata column that groups samples
#' - `hover.data` - `"sample"`; `size` - 3
#' - All other [VizModules::dittoViz_scatterPlotInputsUI()] parameters
#'
#' @inheritParams taxaAbundanceBarInputsUI
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotInputsUI
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [beta_ordination()], [VizModules::dittoViz_scatterPlotInputsUI()],
#' [sciVizModules::betaOrdinationOutputUI()], [sciVizModules::betaOrdinationServer()],
#' [sciVizModules::betaOrdinationApp()]
#' @examples
#' library(sciVizModules)
#' counts <- matrix(rpois(60, 5), 10, dimnames = list(NULL, paste0("S", 1:6)))
#' samples <- data.frame(group = rep(c("a", "b"), 3))
#' betaOrdinationInputsUI("beta", list(counts = counts, samples = samples))
betaOrdinationInputsUI <- function(id, data, defaults = NULL, title = "Ordination Settings", columns = 2) {
    ns <- NS(id)
    mb <- .mb_input(data)
    d <- .bo_defaults(mb, defaults)
    ord <- .bo_ordinate(mb, d)
    groups <- .sci_discrete_cols(mb$samples, keep = blank_to_null(d$bo.permanova.by))

    extras <- tagList(
        .sci_tip(viz_select_input(ns("bo.distance"), "Distance", choices = .mb_distances, selected = d$bo.distance),
            "How the difference between two samples is measured."),
        .sci_tip(viz_select_input(ns("bo.method"), "Ordination", choices = c("PCoA", "NMDS"), selected = d$bo.method),
            "PCoA keeps the distances as well as it can on each axis. NMDS keeps their order, and needs vegan."),
        .sci_tip(viz_select_input(ns("bo.rank"), "Taxonomic Rank", choices = rev(.mb_rank_choices(mb)),
            selected = d$bo.rank), "The rank the feature table is summed at first."),
        .sci_tip(viz_select_input(ns("bo.permanova.by"), "PERMANOVA Groups",
            choices = c("As Color By" = "", stats::setNames(groups, groups)), selected = d$bo.permanova.by
        ), "The sample grouping tested."),
        .sci_tip(materialSwitch(ns("bo.relative"), "Relative Abundance", value = isTRUE(d$bo.relative),
            status = "success"
        ), paste("Convert each sample to proportions before the Bray-Curtis, Jaccard and Euclidean distances,",
            "so sequencing depth does not drive them.")),
        .sci_tip(materialSwitch(ns("bo.permanova"), "PERMANOVA", value = isTRUE(d$bo.permanova), status = "success"),
            "Print the share of the variation the groups explain, with a permutation p-value.")
    )

    tagList(
        organize_inputs(extras, columns = columns),
        dittoViz_scatterPlotInputsUI(
            id = id, data = ord$points, defaults = .bo_scatter_defaults(mb, defaults),
            title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title),
            columns = columns
        )
    )
}


#' Output UI components for the betaOrdination module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput for the ordination.
#'
#' @importFrom VizModules dittoViz_scatterPlotOutputUI
#'
#' @examples
#' betaOrdinationOutputUI("beta")
#' @export
#' @author Jared Andrews
betaOrdinationOutputUI <- function(id, resizable = TRUE) {
    dittoViz_scatterPlotOutputUI(id, resizable = resizable)
}


#' Default inputs for the betaOrdination module
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_bo_defaults
#' @keywords internal
.bo_defaults <- function(mb, defaults = NULL) {
    ranks <- if (is.null(mb)) NULL else .mb_rank_choices(mb)
    metas <- if (is.null(mb)) NULL else names(mb$samples)
    list(
        bo.distance = get_default(defaults, "bo.distance", "bray", function(x) x %in% .mb_distances),
        bo.method = get_default(defaults, "bo.method", "PCoA", function(x) x %in% c("PCoA", "NMDS")),
        bo.rank = get_default(defaults, "bo.rank", "Feature", function(x) is.null(ranks) || x %in% ranks),
        bo.relative = get_default(defaults, "bo.relative", TRUE, is.logical),
        bo.permanova = get_default(defaults, "bo.permanova", TRUE, is.logical),
        bo.permanova.by = get_default(defaults, "bo.permanova.by", "",
            function(x) is.null(metas) || x %in% c("", metas))
    )
}

.bo_keys <- c("bo.distance", "bo.method", "bo.rank", "bo.relative", "bo.permanova", "bo.permanova.by")


#' Scatter defaults for the betaOrdination module
#'
#' User values win.
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return Defaults for [VizModules::dittoViz_scatterPlotServer()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_bo_scatter_defaults
#' @keywords internal
.bo_scatter_defaults <- function(mb, defaults = NULL) {
    out <- list(x.by = "Axis1", y.by = "Axis2", color.by = .mb_group_default(mb), hover.data = "sample", size = 3)
    user <- defaults %||% list()
    user <- user[setdiff(names(user), .bo_keys)]
    out[names(user)] <- user
    out
}


#' The ordination the betaOrdination module draws
#'
#' @param mb A [.mb_input()] result.
#' @param d The wrapper's input values.
#' @return A [beta_ordination()] result.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_bo_ordinate
#' @keywords internal
.bo_ordinate <- function(mb, d) {
    rank <- if (d$bo.rank %in% .mb_rank_choices(mb)) d$bo.rank else "Feature"
    beta_ordination(mb, distance = d$bo.distance, method = d$bo.method, relative = isTRUE(d$bo.relative), rank = rank)
}


#' Axis titles and test results drawn on the ordination
#'
#' Titles the axes with the variance they explain, and prints the NMDS stress
#' and the PERMANOVA result inside the panel. Runs in the scatter module's
#' styling step, so it only adds what it is given.
#'
#' @param fig The scatter module's figure.
#' @param ord A [beta_ordination()] result.
#' @param test A [.mb_permanova()] result with its column as `by`, or `NULL`.
#' @param input,isolate_fn The module's input and isolation helper.
#' @return The figure.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_beta_ordination_layers
#' @keywords internal
.beta_ordination_layers <- function(fig, ord, test, input, isolate_fn) {
    adjusted <- any(vapply(
        list(isolate_fn(input$x.adjustment), isolate_fn(input$x.adj.fxn),
            isolate_fn(input$y.adjustment), isolate_fn(input$y.adj.fxn)),
        nz_value, logical(1)
    ))
    if (nz_value(isolate_fn(input$split.by)) || adjusted) {
        return(fig)
    }
    axis_title <- function(col) {
        label <- sub("^Axis", paste0(ord$method, " "), col)
        if (is.null(ord$variance)) label else sprintf("%s (%.1f%%)", label, ord$variance[[col]])
    }
    axes <- grep("^Axis[0-9]+$", names(ord$points), value = TRUE)
    x <- isolate_fn(input$x.by)
    y <- isolate_fn(input$y.by)
    if (isTRUE(x %in% axes)) fig$x$layout$xaxis$title$text <- axis_title(x)
    if (isTRUE(y %in% axes)) fig$x$layout$yaxis$title$text <- axis_title(y)

    notes <- c(
        if (!is.null(ord$stress)) sprintf("Stress %.3f", ord$stress),
        if (!is.null(test)) {
            sprintf("PERMANOVA by %s<br>R\u00b2 = %.3f, pseudo-F = %.2f, p = %.3g", test$by, test$r2, test$f, test$p)
        }
    )
    if (length(notes)) {
        at <- .emptiest_corner(ord$points[[x]], ord$points[[y]])
        fig$x$layout$annotations <- c(fig$x$layout$annotations, list(list(
            text = paste(notes, collapse = "<br>"), xref = "x domain", yref = "y domain",
            x = if (at$x == "left") 0.01 else 0.99, y = if (at$y == "top") 0.98 else 0.02,
            xanchor = at$x, yanchor = at$y, align = at$x, showarrow = FALSE, font = list(size = 12)
        )))
    }
    fig
}


#' The corner of a plot with the fewest points
#'
#' @param x,y The points' coordinates.
#' @return `list(x =, y =)`: `"left"` or `"right"`, and `"top"` or `"bottom"`.
#'   Ties go to the top left.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_emptiest_corner
#' @keywords internal
.emptiest_corner <- function(x, y) {
    unit <- function(v) {
        r <- range(v, finite = TRUE)
        if (!is.numeric(v) || !all(is.finite(r)) || diff(r) == 0) rep(0.5, length(v)) else (v - r[1]) / diff(r)
    }
    x <- unit(x)
    y <- unit(y)
    corners <- list(c("left", "top"), c("right", "top"), c("left", "bottom"), c("right", "bottom"))
    n <- vapply(corners, function(k) {
        sum((if (k[1] == "left") x < 0.45 else x > 0.55) & (if (k[2] == "top") y > 0.8 else y < 0.2), na.rm = TRUE)
    }, numeric(1))
    best <- corners[[which.min(n)]]
    list(x = best[1], y = best[2])
}
