#' Read a cell type annotation with its scores
#'
#' @param x A `SingleR::SingleR()` result, or a list with `scores` (cells by
#'   labels) and optionally `labels`, `pruned.labels`, `delta.next` and `cells`, a
#'   data frame of cell metadata.
#' @param arg Argument name for error messages.
#' @return A list with `scores` (a matrix with named rows and columns), `labels`,
#'   `pruned` (logical, or `NULL`), `delta` (or `NULL`) and `cells` (a data frame of
#'   further metadata, perhaps without columns).
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_sa_input
#' @keywords internal
.sa_input <- function(x, arg = "data") {
    fields <- if (methods::is(x, "DataFrame") || is.list(x)) x
    scores <- if ("scores" %in% names(fields)) fields[["scores"]]
    if (!is.null(scores) && !is.matrix(scores) && "orig.results" %in% names(fields)) {
        stop("This result combines several references; pass that of one, such as `x$orig.results[[1]]`.",
            call. = FALSE)
    }
    if (is.data.frame(scores)) scores <- as.matrix(scores)
    if (!is.matrix(scores) || !is.numeric(scores) || is.null(colnames(scores))) {
        stop("'", arg, "' must be a SingleR result, or a list with a matrix `scores` of cells by named labels.",
            call. = FALSE)
    }
    # Cells of several samples can share a barcode.
    rownames(scores) <- make.unique(
        rownames(scores) %||% rownames(fields) %||% paste0("cell", seq_len(nrow(scores)))
    )
    labels <- fields[["labels"]]
    if (is.null(labels)) labels <- colnames(scores)[max.col(replace(scores, is.na(scores), -Inf), "first")]

    known <- c("scores", "labels", "first.labels", "pruned.labels", "delta.next", "tuning.scores", "orig.results",
        "reference", "cells")
    cells <- if (methods::is(fields, "DataFrame")) {
        own <- setdiff(names(fields), known)
        own <- own[vapply(own, function(k) is.atomic(fields[[k]]) || is.factor(fields[[k]]), logical(1))]
        as.data.frame(fields[own], optional = TRUE)
    } else {
        as.data.frame(fields[["cells"]] %||% matrix(nrow = nrow(scores), ncol = 0), optional = TRUE)
    }
    if (nrow(cells) != nrow(scores) || length(labels) != nrow(scores)) {
        stop("The labels and cell metadata need one entry for each row of `scores`.", call. = FALSE)
    }
    rownames(cells) <- rownames(scores)
    list(
        scores = scores, labels = as.character(labels),
        pruned = if ("pruned.labels" %in% names(fields)) is.na(fields[["pruned.labels"]]),
        delta = if ("delta.next" %in% names(fields)) as.numeric(fields[["delta.next"]]), cells = cells
    )
}


#' Bring each cell's scores to a common range
#'
#' As `SingleR::plotScoreHeatmap()`: a cell's lowest score becomes 0 and its
#' highest 1, and the cube of the result spreads the values near the top.
#'
#' @param scores Cells by labels.
#' @return A matrix of the same shape.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_normalize
#' @keywords internal
.sa_normalize <- function(scores) {
    low <- apply(scores, 1, min, na.rm = TRUE)
    high <- apply(scores, 1, max, na.rm = TRUE)
    ((scores - low) / pmax(high - low, 1e-8))^3
}


#' Choose cells to draw, in proportion to their labels
#'
#' @param labels Each cell's label.
#' @param most The most cells to draw.
#' @return Indices, the same each time. Each label keeps its share, and five cells
#'   (or all it has) at least.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_sample_cells
#' @keywords internal
.sa_sample_cells <- function(labels, most = 1000) {
    if (length(labels) <= most) {
        return(seq_along(labels))
    }
    with_stable_seed(sort(unlist(lapply(split(seq_along(labels), labels), function(i) {
        n <- min(length(i), max(5, floor(most * length(i) / length(labels))))
        i[sample.int(length(i), n)]
    }), use.names = FALSE)))
}


.sa_keys <- c("sa.order.by", "sa.normalize", "sa.drop.pruned", "sa.max.labels", "sa.max.cells")


#' Default inputs for the annotationHeatmap module
#'
#' @param x A [.sa_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_defaults
#' @keywords internal
.sa_defaults <- function(x, defaults = NULL) {
    known <- function(v) is.null(x) || v %in% c("label", names(x$cells))
    list(
        sa.order.by = get_default(defaults, "sa.order.by", "label", known),
        sa.normalize = get_default(defaults, "sa.normalize", TRUE, is.logical),
        sa.drop.pruned = get_default(defaults, "sa.drop.pruned", FALSE, is.logical),
        sa.max.labels = get_default(defaults, "sa.max.labels", 40, is.numeric),
        sa.max.cells = get_default(defaults, "sa.max.cells", 1000, is.numeric)
    )
}


#' Build the heatmap data for the annotationHeatmap module
#'
#' @param x A [.sa_input()] result.
#' @param d The wrapper's resolved inputs (as from [.sa_defaults()]).
#' @return A [.heatmap_frame()] result: labels by cells, with the assigned label,
#'   its margin over the next (`delta`), whether it was pruned and the further
#'   metadata as column annotations, and the cells assigned as a row annotation.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_heatmap_data
#' @keywords internal
.sa_heatmap_data <- function(x, d) {
    keep <- rowSums(is.finite(x$scores)) > 0
    if (isTRUE(d$sa.drop.pruned) && !is.null(x$pruned)) keep <- keep & !x$pruned
    if (sum(keep) < 2) stop("Fewer than two cells are left to draw.", call. = FALSE)
    scores <- x$scores[keep, , drop = FALSE]
    assigned <- table(factor(x$labels[keep], levels = colnames(scores)))

    # The labels most cells were given, and among the rest those that score highest somewhere.
    best <- apply(scores, 2, max, na.rm = TRUE)
    top <- utils::head(order(-assigned, -best), max(2L, as.integer(d$sa.max.labels %||% 40)))
    if (isTRUE(d$sa.normalize)) scores <- .sa_normalize(scores)
    scores <- scores[, top, drop = FALSE]

    meta <- data.frame(label = x$labels[keep], row.names = rownames(scores), stringsAsFactors = FALSE)
    shown <- colnames(scores)[order(-assigned[colnames(scores)])]
    meta$label <- factor(meta$label, levels = c(shown, setdiff(unique(meta$label), shown)))
    if (!is.null(x$pruned)) meta$pruned <- factor(ifelse(x$pruned[keep], "Pruned", "Kept"), c("Kept", "Pruned"))
    if (!is.null(x$delta)) meta$delta <- x$delta[keep]
    own <- x$cells[keep, setdiff(names(x$cells), names(meta)), drop = FALSE]
    meta <- cbind(meta, own)

    i <- .sa_sample_cells(as.character(meta$label), max(2, d$sa.max.cells %||% 1000))
    by <- if (isTRUE(d$sa.order.by %in% names(meta))) meta[[d$sa.order.by]] else meta$label
    # Within a group by label, and the clearest calls first.
    clear <- meta$delta %||% apply(scores, 1, max, na.rm = TRUE)
    i <- i[order(by[i], meta$label[i], -clear[i])]

    mat <- .heatmap_clean_rows(t(scores[i, , drop = FALSE]))
    .heatmap_frame(
        mat, col.meta = droplevels(meta[i, , drop = FALSE]), label = "cell.type",
        row.annotations = data.frame(cells.assigned = as.vector(assigned[rownames(mat)])), key = "cell"
    )
}


#' Heatmap defaults for the annotationHeatmap module
#'
#' @param frame A [.sa_heatmap_data()] result.
#' @param d The wrapper's defaults.
#' @param defaults The caller's defaults.
#' @return Defaults for the wrapped heatmap module.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_heat_defaults
#' @keywords internal
.sa_heat_defaults <- function(frame, d, defaults = NULL) {
    shown <- unique(c(if (d$sa.order.by != "label") d$sa.order.by, "label", "delta",
        if (any(frame$column_annotations$pruned == "Pruned")) "pruned"))
    base <- c(
        list(
            scale = "None", cluster_rows = TRUE, cluster_columns = FALSE, show_column_dend = FALSE,
            show_column_names = FALSE, low_color = "#440154", mid_color = "#21908C", high_color = "#FDE725",
            column_annotations = .heatmap_annotation_rows(intersect(shown, names(frame$column_annotations))),
            row_names_fontsize = 10
        ),
        .sa_style(isTRUE(d$sa.normalize))
    )
    .heatmap_defaults(frame, defaults, base, wrapper.keys = .sa_keys)
}


#' @rdname INTERNAL_sa_heat_defaults
#' @param normalized Whether the scores are brought to a common range.
.sa_style <- function(normalized) {
    at <- if (normalized) c(0, 0.5, 1) else c(NA_real_, NA_real_, NA_real_)
    list(name = if (normalized) "Scaled score" else "Score", min_value = at[1], mid_value = at[2], max_value = at[3])
}


#' Preview the calls of a cell type annotation
#'
#' @param x As [.sa_input()] takes it.
#' @return A data frame with one row per cell.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sa_preview
#' @keywords internal
.sa_preview <- function(x) {
    x <- .sa_input(x)
    out <- data.frame(cell = rownames(x$scores), label = x$labels, stringsAsFactors = FALSE)
    out$pruned <- x$pruned
    out$delta <- x$delta
    out <- cbind(out, x$cells)
    rownames(out) <- NULL
    out
}
