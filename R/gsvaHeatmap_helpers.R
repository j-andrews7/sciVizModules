#' Read per-sample gene set scores
#'
#' @param x A `SummarizedExperiment` of scores (GSVA's result for one), a
#'   numeric matrix with gene sets in rows and samples in columns, or a list of
#'   such a matrix as `scores` and a data frame of sample metadata as `samples`.
#' @param arg Argument name for error messages.
#' @return A `SummarizedExperiment`.
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_gs_input
#' @keywords internal
.gs_input <- function(x, arg = "data") {
    if (methods::is(x, "SummarizedExperiment")) {
        return(x)
    }
    samples <- NULL
    if (is.list(x) && !is.data.frame(x) && !isS4(x)) {
        samples <- x[["samples"]]
        x <- x[["scores"]]
    }
    mat <- if (is.data.frame(x) || is.matrix(x) || methods::is(x, "Matrix")) as.matrix(x)
    if (is.null(mat) || !is.numeric(mat) || is.null(rownames(mat)) || is.null(colnames(mat))) {
        stop("'", arg, "' must be a SummarizedExperiment, a numeric matrix with named gene sets in rows and ",
            "samples in columns, or list(scores =, samples =).", call. = FALSE)
    }
    se <- SummarizedExperiment::SummarizedExperiment(assays = list(scores = mat))
    if (!is.null(samples)) {
        samples <- as.data.frame(samples, optional = TRUE)
        i <- if (all(colnames(mat) %in% rownames(samples))) {
            match(colnames(mat), rownames(samples))
        } else if (nrow(samples) == ncol(mat)) {
            seq_len(ncol(mat))
        } else {
            stop("`samples` needs a row for each column of `scores`, named by sample.", call. = FALSE)
        }
        samples <- samples[i, , drop = FALSE]
        rownames(samples) <- colnames(mat)
        SummarizedExperiment::colData(se) <- S4Vectors::DataFrame(samples, check.names = FALSE)
    }
    se
}


#' Test gene set scores between groups
#'
#' An F test per gene set, of a linear model with the groups against one
#' without them, both holding the blocking factor when there is one.
#'
#' @param mat Scores, gene sets by samples.
#' @param group One value per sample; samples without one are left out.
#' @param block A further factor to adjust for (a donor or batch), or `NULL`.
#' @return A data frame with one row per set: `highest.in`, the group with the
#'   highest mean score, `difference`, the second group's mean less the first's
#'   (the highest less the lowest with more than two groups), `p` and
#'   `p.adjust` (Benjamini-Hochberg over all sets). The p-values are missing when
#'   the design leaves no residual degrees of freedom.
#'
#' @importFrom stats model.matrix pf p.adjust
#' @author Jared Andrews
#' @rdname INTERNAL_gs_test
#' @keywords internal
.gs_test <- function(mat, group, block = NULL) {
    group <- if (is.factor(group)) droplevels(group) else factor(group, levels = unique(group[!is.na(group)]))
    ok <- !is.na(group) & (if (is.null(block)) TRUE else !is.na(block))
    group <- droplevels(group[ok])
    if (nlevels(group) < 2) stop("The chosen groups have fewer than two values.", call. = FALSE)
    mat <- mat[, ok, drop = FALSE]
    means <- vapply(levels(group), function(g) rowMeans(mat[, group == g, drop = FALSE], na.rm = TRUE),
        numeric(nrow(mat)))
    means <- matrix(means, nrow(mat), dimnames = list(rownames(mat), levels(group)))

    reduced <- if (is.null(block)) {
        matrix(1, sum(ok), 1)
    } else {
        block <- droplevels(factor(block[ok]))
        if (nlevels(block) > 1) model.matrix(~block) else matrix(1, sum(ok), 1)
    }
    fit <- function(x) {
        q <- qr(x)
        list(rank = q$rank, rss = colSums(qr.resid(q, t(mat))^2))
    }
    small <- fit(reduced)
    full <- fit(cbind(reduced, model.matrix(~group)[, -1, drop = FALSE]))
    df1 <- full$rank - small$rank
    df2 <- ncol(mat) - full$rank
    p <- if (df1 > 0 && df2 > 0) {
        pf((small$rss - full$rss) / df1 / (full$rss / df2), df1, df2, lower.tail = FALSE)
    } else {
        rep(NA_real_, nrow(mat))
    }
    data.frame(
        highest.in = factor(levels(group)[max.col(means, ties.method = "first")], levels = levels(group)),
        difference = if (nlevels(group) == 2) means[, 2] - means[, 1] else apply(means, 1, function(m) diff(range(m))),
        p = unname(p), p.adjust = unname(p.adjust(p, "BH")), row.names = rownames(mat)
    )
}


#' Default inputs for the gsvaHeatmap module
#'
#' @param se A [.gs_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_gs_defaults
#' @keywords internal
.gs_defaults <- function(se, defaults = NULL) {
    metas <- if (is.null(se)) NULL else names(.se_coldata(se))
    known <- function(x) is.null(se) || x %in% c("", metas)
    group <- get_default(defaults, "gs.group", "", known)
    list(
        gs.assay = get_default(defaults, "gs.assay", if (is.null(se)) "" else .se_assays(se)[1],
            function(x) is.null(se) || x %in% .se_assays(se)),
        gs.group = group,
        gs.block = get_default(defaults, "gs.block", "", known),
        gs.rank.by = get_default(defaults, "gs.rank.by", if (nz_value(group)) "test" else "variance",
            function(x) x %in% .gs_ranks),
        gs.top.n = get_default(defaults, "gs.top.n", 40, is.numeric),
        gs.padj.cutoff = get_default(defaults, "gs.padj.cutoff", 1, is.numeric),
        gs.label.width = get_default(defaults, "gs.label.width", 38, function(x) is.na(x) || is.numeric(x))
    )
}

.gs_keys <- c("gs.assay", "gs.group", "gs.block", "gs.rank.by", "gs.top.n", "gs.padj.cutoff", "gs.label.width")
.gs_ranks <- c("Variance" = "variance", "Test between groups" = "test")


#' Build the heatmap data for the gsvaHeatmap module
#'
#' @param staged A [.se_stage()] result.
#' @param d The wrapper's resolved inputs (as from [.gs_defaults()]).
#' @return A [.heatmap_frame()] result: the chosen gene sets by samples, with
#'   the test's columns as row annotations when there is a group.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_gs_heatmap_data
#' @keywords internal
.gs_heatmap_data <- function(staged, d) {
    mat <- .heatmap_clean_rows(staged$mat)
    meta <- .se_coldata(staged$se)
    test <- NULL
    if (nz_value(d$gs.group) && d$gs.group %in% names(meta)) {
        blocked <- nz_value(d$gs.block) && d$gs.block %in% names(meta) && d$gs.block != d$gs.group
        test <- .gs_test(mat, meta[[d$gs.group]], if (blocked) meta[[d$gs.block]])
        # The cut-off is on the test, so without a p-value it does not apply.
        keep <- is.na(test$p.adjust) | test$p.adjust <= (d$gs.padj.cutoff %||% 1)
        if (sum(keep) < 2) {
            stop("Fewer than two gene sets have an adjusted p-value of ", d$gs.padj.cutoff,
                " or less; raise the cut-off.", call. = FALSE)
        }
        mat <- mat[keep, , drop = FALSE]
        test <- test[keep, , drop = FALSE]
    }
    rank <- if (identical(d$gs.rank.by, "test") && !is.null(test) && !all(is.na(test$p))) {
        order(test$p, -abs(test$difference))
    } else {
        order(-.row_vars(mat))
    }
    top <- utils::head(rank, max(2L, as.integer(d$gs.top.n %||% 40)))
    mat <- mat[top, , drop = FALSE]
    rownames(mat) <- .shorten_labels(rownames(mat), d$gs.label.width)
    .heatmap_frame(
        mat, col.meta = meta, label = "gene.set",
        row.annotations = if (!is.null(test)) test[top, c("highest.in", "difference", "p.adjust")],
        key = "sample"
    )
}


#' Cut long labels short
#'
#' @param x Labels.
#' @param width The most characters to keep; blank keeps them all.
#' @return `x`, long ones ending in three dots, made unique.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_shorten_labels
#' @keywords internal
.shorten_labels <- function(x, width = 38) {
    width <- na_to_null(width)
    if (!is.null(width)) {
        width <- max(8, width)
        long <- nchar(x) > width
        x[long] <- paste0(trimws(substr(x[long], 1, width - 3), "right"), "...")
    }
    make.unique(x)
}


#' Heatmap defaults for the gsvaHeatmap module
#'
#' Scores on both sides of zero get a scale centred on it.
#'
#' @param frame A [.gs_heatmap_data()] result.
#' @param d The wrapper's defaults.
#' @param defaults The caller's defaults.
#' @return Defaults for the wrapped heatmap module.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_gs_heat_defaults
#' @keywords internal
.gs_heat_defaults <- function(frame, d, defaults = NULL) {
    keys <- attr(frame, "keys")
    values <- unlist(frame$matrix[keys$matrix.cols], use.names = FALSE)
    limit <- signif(max(abs(values)), 2)
    signed <- min(values) < 0 && max(values) > 0
    meta <- frame$column_annotations[-1]
    tested <- "highest.in" %in% names(frame$matrix)
    shown <- unique(c(if (nz_value(d$gs.group)) d$gs.group, .se_annotation_default(meta)))
    base <- list(
        name = "Score",
        scale = "None",
        min_value = if (signed) -limit,
        mid_value = if (signed) 0,
        max_value = if (signed) limit,
        row_annotations = if (tested) list(r1 = list(column = "highest.in", side = "Left")),
        row_split_by = if (tested) "Annotation",
        row_split_cols = if (tested) "highest.in",
        show_row_slice_titles = FALSE,
        column_annotations = .heatmap_annotation_rows(utils::head(shown, 2)),
        row_names_fontsize = 9
    )
    .heatmap_defaults(frame, defaults, base[!vapply(base, is.null, logical(1))], wrapper.keys = .gs_keys)
}
