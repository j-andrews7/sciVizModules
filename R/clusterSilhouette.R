#' Cluster silhouettes
#'
#' How well each cell sits in its cluster: the silhouette width compares its
#' distance to its own cluster with that to the closest other one. Widths near
#' one belong to well separated clusters, and negative ones to cells closer to
#' another cluster than to their own.
#'
#' @details
#' With `a` the cell's distance to its own cluster and `b` that to the closest
#' other cluster, the width is `(b - a) / max(a, b)`. The two methods differ in
#' the distance:
#'
#' - `"approximate"`: the root of the squared distance to the cluster's centroid
#'   plus the cluster's mean squared spread, as in `bluster::approxSilhouette()`.
#'   Fast for any number of cells.
#' - `"exact"`: the mean distance to the cluster's cells, as in
#'   `cluster::silhouette()`. It needs every pairwise distance, so up to 5,000
#'   cells are accepted.
#'
#' Reading it:
#' - **A cluster with a low mean and many negative widths** is not separated in
#'   this embedding, often because one population was split.
#' - **Negative cells that all point at one other cluster** suggest merging the
#'   two.
#' - Widths favour compact, round clusters, so the parts of a continuum
#'   (differentiation) score low without being wrong. A clustering is not better
#'   for having a higher mean: fewer clusters usually have one.
#'
#' Use the embedding the clustering used, such as the PCA. Distances in a UMAP or
#' t-SNE do not reflect those between cells.
#'
#' @param object A `SingleCellExperiment` or `Seurat` object with an embedding and
#'   cluster labels; a matrix of cells by dimensions; or widths computed before,
#'   by `bluster::approxSilhouette()` or `cluster::silhouette()`.
#' @param clusters The metadata column of clusters, or for a matrix a vector of
#'   labels.
#' @param reduction The embedding. Default: `"PCA"` (or the first there is).
#' @param n.dims Use the first of its dimensions only, or `NULL` for all.
#' @param method `"approximate"` or `"exact"`.
#' @param view `"profile"` for each cluster's widths in order, or
#'   `"distribution"` for a violin per cluster.
#' @param points In the distribution view, the cells drawn as points:
#'   `"negative"`, `"all"` or `"none"`. Negative ones take the colour of the
#'   cluster they are closest to. At most 3,000 are drawn.
#' @param show.mean Logical; mark the mean width of all cells.
#' @param colors Named colours of the clusters, or `NULL`.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per cluster: its
#'   cells, mean width, share of negative widths and the cluster closest to most
#'   of its cells. Attribute `"cells"` holds one row per cell: its cluster, the
#'   closest other one and its width.
#'
#' @references Rousseeuw PJ (1987). Silhouettes: a graphical aid to the
#'   interpretation and validation of cluster analysis. *Journal of Computational
#'   and Applied Mathematics* 20, 53-65.
#'
#' @import plotly
#' @seealso [clusterSilhouetteServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_sce)
#' fig <- clusterSilhouette(example_sce, clusters = "clustering")
#' fig
#' attr(fig, "table")
clusterSilhouette <- function(object, clusters = NULL, reduction = NULL, n.dims = NULL,
                              method = c("approximate", "exact"), view = c("profile", "distribution"),
                              points = c("negative", "all", "none"), show.mean = TRUE, colors = NULL,
                              main = NULL) {
    method <- match.arg(method)
    view <- match.arg(view)
    points <- match.arg(points)
    widths <- .sil_widths(object, clusters, reduction, n.dims, method)
    levels <- levels(widths$cluster)
    palette <- resolve_palette(
        levels, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors
    )
    table <- .sil_table(widths)
    ticks <- sprintf("%s<br>%.2f", table$cluster, table$mean.width)

    part <- if (view == "profile") {
        .sil_profile(widths, palette)
    } else {
        .sil_violins(widths, palette, points)
    }
    fig <- layout(part$fig,
        title = list(text = main %||% ""),
        xaxis = list(
            title = list(text = "Cluster and its mean width"), tickmode = "array", tickvals = part$at,
            ticktext = ticks, range = part$range, zeroline = FALSE, showgrid = FALSE
        ),
        yaxis = list(title = list(text = "Silhouette width"), zeroline = TRUE, zerolinecolor = "#4D4D4D")
    )
    if (isTRUE(show.mean)) {
        overall <- mean(widths$width)
        fig <- layout(fig,
            shapes = list(list(
                type = "line", xref = "x domain", yref = "y", x0 = 0, x1 = 1, y0 = overall, y1 = overall,
                line = list(color = "#333333", dash = "dash", width = 1.5)
            )),
            annotations = list(list(
                x = 1, y = overall, xref = "x domain", yref = "y", text = sprintf("mean %.2f", overall),
                showarrow = FALSE, xanchor = "right", yanchor = "bottom", font = list(size = 12)
            ))
        )
    }
    attr(fig, "table") <- table
    attr(fig, "cells") <- widths
    fig
}


#' Read what clusterSilhouette takes
#'
#' @param x As `object` for [clusterSilhouette()].
#' @param arg Argument name for error messages.
#' @return A data frame of `cell`, `cluster`, `other` and `width` for widths
#'   computed before, and otherwise `x`, checked.
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_sil_input
#' @keywords internal
.sil_input <- function(x, arg = "object") {
    if (.is_ditto_object(x)) {
        if (!length(.ditto_reductions(x))) {
            stop("'", arg, "' has no embedding to take distances in; run a PCA first.", call. = FALSE)
        }
        return(x)
    }
    if (inherits(x, "silhouette")) {
        x <- data.frame(cluster = x[, "cluster"], other = x[, "neighbor"], width = x[, "sil_width"],
            row.names = rownames(x))
    }
    if (methods::is(x, "DataFrame")) x <- as.data.frame(x)
    if (is.data.frame(x) && all(c("cluster", "other", "width") %in% names(x))) {
        cluster <- if (is.factor(x$cluster)) droplevels(x$cluster) else factor(x$cluster)
        return(data.frame(
            cell = if ("cell" %in% names(x)) x$cell else rownames(x), cluster = cluster,
            other = as.character(x$other), width = as.numeric(x$width), stringsAsFactors = FALSE
        ))
    }
    if (is.matrix(x) && is.numeric(x)) {
        return(x)
    }
    stop("'", arg, "' must be a SingleCellExperiment or Seurat object, a matrix of cells by dimensions, or the ",
        "result of bluster::approxSilhouette() or cluster::silhouette().", call. = FALSE)
}


#' A cell embedding as a matrix
#'
#' @param object A `SingleCellExperiment` or `Seurat` object.
#' @param reduction The embedding's name.
#' @return A matrix with one row per cell.
#'
#' @importFrom methods is slot
#' @author Jared Andrews
#' @rdname INTERNAL_cell_embedding
#' @keywords internal
.cell_embedding <- function(object, reduction) {
    out <- if (methods::is(object, "Seurat")) {
        methods::slot(methods::slot(object, "reductions")[[reduction]], "cell.embeddings")
    } else {
        SingleCellExperiment::reducedDim(object, reduction)
    }
    as.matrix(out)
}


#' Silhouette widths of clustered cells
#'
#' @param object,clusters,reduction,n.dims,method As for [clusterSilhouette()].
#' @return A data frame with one row per cell that has a cluster: `cell`,
#'   `cluster` (a factor), `other` (the closest other cluster) and `width`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_widths
#' @keywords internal
.sil_widths <- function(object, clusters = NULL, reduction = NULL, n.dims = NULL, method = "approximate") {
    x <- .sil_input(object)
    if (is.data.frame(x)) {
        return(x)
    }
    if (!is.matrix(x)) {
        if (!nz_value(clusters) || !clusters %in% .ditto_metas(x)) {
            stop("Choose a metadata column of clusters.", call. = FALSE)
        }
        reductions <- .ditto_reductions(x)
        if (!nz_value(reduction)) reduction <- .sil_default_reduction(reductions)
        if (!reduction %in% reductions) stop("There is no embedding '", reduction, "'.", call. = FALSE)
        clusters <- .ditto_meta_values(x, clusters)
        x <- .cell_embedding(x, reduction)
    }
    if (length(clusters) != nrow(x)) stop("`clusters` needs a label for each cell.", call. = FALSE)
    n.dims <- na_to_null(n.dims)
    if (!is.null(n.dims)) x <- x[, seq_len(min(max(1, n.dims), ncol(x))), drop = FALSE]

    cells <- rownames(x) %||% as.character(seq_len(nrow(x)))
    ok <- !is.na(clusters) & rowSums(!is.finite(x)) == 0
    f <- if (is.factor(clusters)) droplevels(clusters[ok]) else factor(clusters[ok])
    x <- x[ok, , drop = FALSE]
    if (nlevels(f) < 2) stop("Silhouette widths compare clusters, so there must be at least two.", call. = FALSE)
    if (method == "exact" && nrow(x) > 5000) {
        stop("Exact widths need the distances between all ", format(nrow(x), big.mark = ",", scientific = FALSE),
            " cells; use the approximate ones above 5,000.", call. = FALSE)
    }

    group <- as.integer(f)
    size <- tabulate(group, nlevels(f))
    if (method == "exact") {
        total <- rowsum(as.matrix(stats::dist(x)), group)
        own <- total[cbind(group, seq_along(group))] / pmax(1, size[group] - 1)
        far <- t(total / size)
    } else {
        centre <- rowsum(x, group) / size
        spread <- as.vector(rowsum(rowSums((x - centre[group, , drop = FALSE])^2), group)) / size
        far <- vapply(seq_len(nlevels(f)), function(k) {
            sqrt(colSums((t(x) - centre[k, ])^2) + spread[k])
        }, numeric(nrow(x)))
        own <- far[cbind(seq_along(group), group)]
    }
    far[cbind(seq_along(group), group)] <- Inf
    other <- max.col(-far, ties.method = "first")
    b <- far[cbind(seq_along(group), other)]
    width <- (b - own) / pmax(own, b)
    # Cells in the same place as both clusters are as close to one as the other.
    width[own == b] <- 0
    # A cell alone in its cluster has no distance to it, and by convention a width of zero.
    if (method == "exact") width[size[group] == 1] <- 0
    data.frame(cell = cells[ok], cluster = f, other = levels(f)[other], width = unname(width),
        stringsAsFactors = FALSE)
}


#' @rdname INTERNAL_sil_widths
#' @param reductions Names of embeddings.
.sil_default_reduction <- function(reductions) {
    c(grep("^pca$", reductions, value = TRUE, ignore.case = TRUE), reductions, "")[1]
}


#' Summarise silhouette widths by cluster
#'
#' @param widths A [.sil_widths()] result.
#' @return A data frame with one row per cluster.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_table
#' @keywords internal
.sil_table <- function(widths) {
    parts <- split(widths, widths$cluster)
    out <- do.call(rbind, lapply(parts, function(p) {
        near <- sort(table(p$other), decreasing = TRUE)
        data.frame(
            cluster = as.character(p$cluster[1]), cells = nrow(p), mean.width = mean(p$width),
            percent.negative = 100 * mean(p$width < 0), closest.cluster = names(near)[1],
            percent.closest = 100 * near[[1]] / nrow(p), stringsAsFactors = FALSE
        )
    }))
    rownames(out) <- NULL
    out
}


#' Draw the views of clusterSilhouette
#'
#' @param widths A [.sil_widths()] result.
#' @param palette Named colours of the clusters.
#' @param points As for [clusterSilhouette()].
#' @return A list of `fig`, the clusters' positions `at` and the x axis `range`.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_sil_views
#' @keywords internal
.sil_profile <- function(widths, palette) {
    size <- as.vector(table(widths$cluster))
    # A gap between clusters, in cells, that stays visible whatever their number.
    gap <- max(1, 0.015 * sum(size))
    start <- cumsum(c(0, utils::head(size, -1) + gap))
    fig <- plot_ly()
    for (k in seq_along(size)) {
        name <- levels(widths$cluster)[k]
        w <- widths[widths$cluster == name, ]
        w <- w[order(-w$width), ]
        # The outline is no different with a few hundred of a large cluster's cells.
        i <- unique(round(seq(1, nrow(w), length.out = min(nrow(w), 500))))
        fig <- add_trace(fig,
            type = "scatter", mode = "lines", x = start[k] + c(i[1] - 1, i), y = w$width[c(1, i)],
            fill = "tozeroy", fillcolor = palette[[name]], line = list(color = palette[[name]], width = 1),
            name = name, legendgroup = name, hoverinfo = "text", hovertext = sprintf(
                "<b>%s</b>, %s cells<br>width %.3f<br>closest other: %s", name,
                format(nrow(w), big.mark = ",", scientific = FALSE),
                w$width[c(1, i)], w$other[c(1, i)]
            ), showlegend = TRUE, inherit = FALSE
        )
    }
    end <- start[length(start)] + size[length(size)]
    list(fig = fig, at = start + size / 2, range = c(-gap, end + gap))
}


#' @rdname INTERNAL_sil_views
.sil_violins <- function(widths, palette, points) {
    levels <- levels(widths$cluster)
    place <- as.integer(widths$cluster)
    fig <- plot_ly()
    for (k in seq_along(levels)) {
        w <- widths$width[place == k]
        shape <- .violin_outline(w, k)
        if (is.null(shape)) next
        fig <- add_trace(fig,
            type = "scatter", mode = "lines", x = shape$x, y = shape$y, fill = "toself",
            fillcolor = palette[[levels[k]]], line = list(color = "#4D4D4D", width = 0.8), hoveron = "fills",
            hoverinfo = "text", text = sprintf("<b>%s</b>: %s cells<br>mean width %.3f<br>%.1f%% negative", levels[k],
                format(length(w), big.mark = ",", scientific = FALSE), mean(w), 100 * mean(w < 0)),
            name = levels[k], legendgroup = levels[k], showlegend = TRUE, inherit = FALSE
        )
    }
    drawn <- switch(points, all = seq_len(nrow(widths)), negative = which(widths$width < 0), integer(0))
    drawn <- .some_points(drawn)
    if (length(drawn)) {
        p <- widths[drawn, ]
        near <- unlist(palette)[ifelse(p$width < 0, p$other, as.character(p$cluster))]
        # Widths of part of the clusters can name one that has no colour.
        near[is.na(near)] <- "#7F7F7F"
        fig <- add_trace(fig,
            type = "scatter", mode = "markers",
            x = place[drawn] + with_stable_seed(stats::runif(length(drawn), -0.3, 0.3)), y = p$width,
            marker = list(
                color = unname(near), size = 5, line = list(color = "#000000", width = 0.6)
            ),
            name = "Cells", showlegend = FALSE, hoverinfo = "text",
            hovertext = sprintf("%s<br>in %s, closest other: %s<br>width %.3f", p$cell, p$cluster, p$other, p$width),
            inherit = FALSE
        )
    }
    list(fig = fig, at = seq_along(levels), range = c(0.4, length(levels) + 0.6))
}


#' A random part of the points when there are too many to draw
#'
#' @param i Indices.
#' @param most The most to keep.
#' @return `i`, or the same `most` of them each time, in order.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_some_points
#' @keywords internal
.some_points <- function(i, most = 3000) {
    if (length(i) > most) sort(with_stable_seed(sample(i, most))) else i
}


.sil_methods <- c("Approximate" = "approximate", "Exact (up to 5,000 cells)" = "exact")
.sil_view_choices <- c("Profile" = "profile", "Distribution" = "distribution")
.sil_points <- c("Negative widths" = "negative", "All cells" = "all", "None" = "none")


#' Columns that look like cluster labels
#'
#' @param x A [.sil_input()] result.
#' @return Metadata columns, likely clusterings first.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_cluster_cols
#' @keywords internal
.sil_cluster_cols <- function(x) {
    if (!.is_ditto_object(x)) {
        return(character(0))
    }
    cols <- .ditto_discrete_metas(x)
    likely <- grepl("clust|louvain|leiden|snn_res|^label$|walktrap", cols, ignore.case = TRUE)
    c(cols[likely], cols[!likely])
}


#' Default inputs for the clusterSilhouette module
#'
#' @param x A [.sil_input()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_defaults
#' @keywords internal
.sil_defaults <- function(x, defaults = NULL) {
    clusters <- .sil_cluster_cols(x)
    reductions <- .ditto_reductions(x)
    list(
        clusters = get_default(defaults, "clusters", c(clusters, "")[1], function(v) v %in% .ditto_metas(x)),
        reduction = get_default(defaults, "reduction", .sil_default_reduction(reductions),
            function(v) v %in% reductions),
        n.dims = get_default(defaults, "n.dims", NA, function(v) is.na(v) || is.numeric(v)),
        method = get_default(defaults, "method", "approximate", function(v) v %in% .sil_methods),
        view = get_default(defaults, "view", "profile", function(v) v %in% .sil_view_choices),
        points = get_default(defaults, "points", "negative", function(v) v %in% .sil_points),
        show.mean = get_default(defaults, "show.mean", TRUE, is.logical)
    )
}


#' The example clustering for clusterSilhouette
#'
#' `example_sce` with a further clustering, `overclustered`, that splits its four
#' cell types into six clusters by k-means, so two clusters are not separated.
#'
#' @return A `SingleCellExperiment`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sil_example
#' @keywords internal
.sil_example <- function() {
    sce <- .sci_example_data("example_sce")
    pca <- SingleCellExperiment::reducedDim(sce, "PCA")
    k <- with_stable_seed(stats::kmeans(pca, 6, nstart = 25)$cluster)
    sce$overclustered <- factor(paste0("K", match(k, unique(k))))
    sce
}
