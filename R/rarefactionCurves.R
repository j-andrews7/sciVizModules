#' Rarefaction curves
#'
#' Expected richness against sequencing depth for each sample of a microbiome
#' experiment, the check that sampling was deep enough: a curve that has
#' levelled off would gain few new taxa from more reads. The curves are the exact
#' expectation of subsampling without replacement, so they are smooth and the
#' same each time, and match `vegan::rarefy()`.
#'
#' @details
#' Denoisers such as DADA2 discard singletons, which flattens every curve
#' whatever the depth, so a plateau on their output is not evidence that a
#' sample was sequenced deeply enough. The same applies to the coverage in the
#' table, which is worked out from the singletons.
#'
#' @param x A `phyloseq` object, a `TreeSummarizedExperiment` (or other
#'   `SummarizedExperiment` of features by samples), a [read_kraken_report()]
#'   table, or a list with a `counts` matrix (features by samples) and an
#'   optional `samples` data frame.
#' @param color.by A sample-metadata column to colour the curves by, or `NULL`
#'   for one colour per sample.
#' @param rank A taxonomic rank to count, or `NULL` for the features themselves.
#' @param max.depth The deepest point drawn. Default: each sample's total.
#' @param n.points The number of points per curve.
#' @param show.depth Logical; mark the smallest sample's total, the greatest
#'   depth every sample can be compared at.
#' @param line.width Width of the curves.
#' @param colors Named vector of colours for the groups (or samples).
#' @param main Optional plot title.
#'
#' @return A `plotly` object. The per-sample table (reads, observed richness,
#'   richness at the common depth, and Good's coverage) is attached as attribute
#'   `"table"`.
#'
#' @import plotly
#' @seealso [rarefactionCurvesServer()], [alpha_diversity()]
#' @export
#' @author Jared Andrews
#' @examples
#' counts <- matrix(rpois(300, rexp(100, 0.2)), 100, dimnames = list(NULL, c("a", "b", "c")))
#' rarefactionCurves(list(counts = counts))
rarefactionCurves <- function(x, color.by = NULL, rank = NULL, max.depth = NULL, n.points = 40, show.depth = TRUE,
                              line.width = 2, colors = NULL, main = NULL) {
    mb <- .mb_input(x, "x")
    counts <- if (nz_value(rank)) .mb_agglomerate(mb, rank) else mb$counts
    .mb_assert_counts(counts, "A rarefaction curve")
    counts <- counts[, colSums(counts) > 0, drop = FALSE]
    if (!ncol(counts)) stop("Every sample is empty.", call. = FALSE)
    samples <- colnames(counts)
    totals <- colSums(counts)
    common <- min(totals)
    max.depth <- na_to_null(max.depth) %||% Inf
    if (max.depth < 2) stop("The maximum depth must be 2 reads or more.", call. = FALSE)

    color.by <- if (nz_value(color.by) && color.by %in% names(mb$samples)) color.by else NULL
    group <- if (is.null(color.by)) samples else as.character(mb$samples[samples, color.by])
    group[is.na(group)] <- "NA"
    levels <- if (is.null(color.by)) samples else .rare_groups(mb, color.by)
    levels <- levels[levels %in% group]
    palette <- resolve_palette(levels, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors)

    fig <- plot_ly()
    shown <- character(0)
    # Drawn group by group, so the legend follows the groups' order.
    for (i in order(match(group, levels))) {
        depth <- unique(round(seq(1, min(totals[i], max.depth), length.out = max(2, n.points))))
        richness <- .mb_rarefy(counts[, i], depth)
        g <- group[i]
        fig <- add_trace(fig,
            x = depth, y = richness, type = "scatter", mode = "lines", name = g, legendgroup = g,
            showlegend = !g %in% shown, line = list(color = palette[[g]], width = line.width),
            text = sprintf("%s%s<br>%s reads<br>%.1f expected", samples[i],
                if (is.null(color.by)) "" else paste0("<br>", color.by, ": ", g),
                format(depth, big.mark = ",", scientific = FALSE, trim = TRUE), richness),
            hoverinfo = "text"
        )
        shown <- c(shown, g)
    }

    fig <- layout(fig,
        title = list(text = main %||% ""),
        legend = list(title = list(text = color.by %||% "sample")),
        xaxis = list(title = list(text = "Reads"), rangemode = "tozero", zeroline = FALSE),
        yaxis = list(title = list(text = paste("Expected", .rare_label(rank))), rangemode = "tozero", zeroline = FALSE),
        shapes = if (isTRUE(show.depth) && common <= max.depth) {
            list(list(type = "line", x0 = common, x1 = common, y0 = 0, y1 = 1, xref = "x", yref = "paper",
                line = list(color = "#7F7F7F", dash = "dash", width = 1)))
        }
    )

    table <- data.frame(
        sample = samples,
        reads = unname(totals),
        observed = unname(colSums(counts > 0)),
        richness.at.common.depth = vapply(seq_along(samples), function(i) .mb_rarefy(counts[, i], common), numeric(1)),
        common.depth = common,
        coverage = unname(1 - colSums(counts == 1) / totals),
        stringsAsFactors = FALSE
    )
    if (!is.null(color.by)) table[[make.unique(c(names(table), color.by))[7]]] <- group
    attr(fig, "table") <- table
    fig
}


#' The groups of a sample-metadata column, in order
#'
#' @param mb A [.mb_input()] result.
#' @param color.by A metadata column.
#' @return Its levels as characters, with `"NA"` last when values are missing.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_rare_groups
#' @keywords internal
.rare_groups <- function(mb, color.by) {
    v <- mb$samples[[color.by]]
    lv <- if (is.factor(v)) levels(droplevels(v)) else as.character(sort(unique(v)))
    c(lv, if (anyNA(v)) "NA")
}


#' What a rarefaction curve counts
#'
#' @param rank A taxonomic rank, or `NULL`.
#' @return `"features"`, or the rank in lower case.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_rare_label
#' @keywords internal
.rare_label <- function(rank) {
    if (!nz_value(rank) || identical(rank, "Feature")) {
        return("features")
    }
    plural <- c(phylum = "phyla", class = "classes", family = "families", genus = "genera", species = "species")
    key <- tolower(rank)
    if (key %in% names(plural)) plural[[key]] else paste0(key, "s")
}


#' Default inputs for the rarefactionCurves module
#'
#' @param mb A [.mb_input()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_rare_defaults
#' @keywords internal
.rare_defaults <- function(mb, defaults = NULL) {
    list(
        color.by = get_default(defaults, "color.by", .mb_group_default(mb),
            function(x) x %in% c("", names(mb$samples))),
        rank = get_default(defaults, "rank", "Feature", function(x) x %in% .mb_rank_choices(mb)),
        max.depth = get_default(defaults, "max.depth", NA, is.numeric),
        n.points = get_default(defaults, "n.points", 40, is.numeric),
        show.depth = get_default(defaults, "show.depth", TRUE, is.logical),
        line.width = get_default(defaults, "line.width", 2, is.numeric)
    )
}
