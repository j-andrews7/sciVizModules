# The mean-variance views, as the module's View control lists them.
.mv_view_labels <- c(
    "Dispersion (DESeq2)" = "dispersion",
    "Biological variation (edgeR)" = "bcv",
    "Quasi-likelihood dispersion (edgeR)" = "ql",
    "voom trend (limma)" = "voom",
    "Residual SD (limma)" = "sa",
    "Mean and SD of expression" = "meansd"
)

# Colours of the point series, over all views. Estimates before shrinkage are
# grey, as is a view with one series.
.mv_series_colors <- c(
    "Gene-wise" = "#8C8C8C", "Final" = "#1E90FF", "Outlier" = "#E69F00",
    "Raw" = "#8C8C8C", "Squeezed" = "#1E90FF", "Genes" = "#6B7C93"
)


#' Mean-variance estimates of a fitted RNA-seq model
#'
#' Collects, as a data frame, what the diagnostic plots of the RNA-seq testing
#' packages draw: `DESeq2::plotDispEsts()`, `edgeR::plotBCV()`,
#' `edgeR::plotQLDisp()`, the trend plot of `limma::voom()`,
#' `limma::plotSA()` and `vsn::meanSdPlot()`. It reads the object's slots, so
#' the package that made it is not needed.
#'
#' @details
#' The views, and what each needs:
#'
#' - `"dispersion"`: a `DESeqDataSet` after `estimateDispersions()` or `DESeq()`.
#'   log10 dispersion against log10 mean count, with the gene-wise estimates, the
#'   final ones, the outliers and the fitted trend.
#' - `"bcv"`: a `DGEList` after `estimateDisp()`. The biological coefficient of
#'   variation against average log2 CPM, with the trended and common values.
#' - `"ql"`: a `DGEGLM` from `glmQLFit()`. Quarter-root mean deviance against
#'   average log2 CPM, raw and squeezed, with the prior.
#' - `"voom"`: an `EList` from `voom(save.plot = TRUE)`. The square-root standard
#'   deviation against log2 count, with the lowess trend.
#' - `"sa"`: an `MArrayLM` after `eBayes()`. The square-root residual standard
#'   deviation against average log2 expression, with the prior.
#' - `"meansd"`: any `SummarizedExperiment`, `DGEList`, `EList` or matrix. The
#'   standard deviation against the mean, or its rank, with a running median.
#'
#' Final dispersions are the gene-wise ones shrunk towards the fitted trend.
#' DESeq2 leaves a gene whose own dispersion is far above the trend unshrunk;
#' those are the outliers. A trend that does not follow the points, or points
#' that do not gather around it, means the model's variance is off.
#'
#' `"meansd"` checks a transformation: the running median is level when the
#' standard deviation no longer depends on the mean.
#'
#' @param object A fitted object or expression data; see Details.
#' @param view One of the views the object offers. Default: the first.
#' @param assay,transform For `"meansd"` on a `SummarizedExperiment`, the assay
#'   and its transformation: `"vst"`, `"log2cpm"`, `"log2"` or `"none"`, as in
#'   [sample_pca()]. By default, whole-number counts are transformed and other
#'   values are not.
#' @param ranks Logical; for `"meansd"`, put the rank of the mean on the x axis,
#'   which spreads the genes evenly.
#' @param min.disp For `"dispersion"`, draw smaller dispersions at this value,
#'   as `ymin` in `DESeq2::plotDispEsts()`. DESeq2 gives a gene with no more
#'   variance than Poisson counts a gene-wise dispersion of 1e-8, which
#'   stretches the axis. `NULL` draws them where they are.
#'
#' @return A data frame with columns `gene`, `mean`, `value` and `series`, and
#'   the object's gene annotation. Attribute `"trend"` holds the trend's `x`, `y`
#'   and `name`, `"labels"` the axis titles, and `"view"` the view.
#'
#' @seealso [meanVarianceServer()], [countDistributions()]
#' @export
#' @author Jared Andrews
#' @examples
#' set.seed(1)
#' mu <- 2^runif(500, 2, 12)
#' counts <- matrix(rnbinom(3000, mu = mu, size = 5), 500, dimnames = list(paste0("gene", 1:500), NULL))
#' mv <- mean_variance(counts, transform = "log2")
#' head(mv)
#' head(attr(mv, "trend"))
mean_variance <- function(object, view = NULL, assay = NULL, transform = NULL, ranks = TRUE,
                          min.disp = NULL) {
    views <- .mv_views(object)
    view <- if (nz_value(view)) view else views[[1]]
    if (!view %in% views) {
        stop("This object has no '", view, "' view; it offers ", paste0("'", views, "'", collapse = ", "), ".",
            call. = FALSE)
    }
    out <- switch(view,
        dispersion = .mv_dispersion(object, na_to_null(min.disp)),
        bcv = .mv_bcv(object),
        ql = .mv_ql(object),
        voom = .mv_voom(object),
        sa = .mv_sa(object),
        meansd = .mv_meansd(object, assay, transform, isTRUE(ranks))
    )
    points <- out$points
    points <- points[is.finite(points$mean) & is.finite(points$value), , drop = FALSE]
    if (!nrow(points)) stop("There are no genes to plot.", call. = FALSE)
    points$series <- factor(points$series, levels = intersect(names(.mv_series_colors), points$series))
    genes <- .mv_gene_columns(object)
    if (!is.null(genes)) {
        genes <- genes[setdiff(names(genes), names(points))]
        points <- cbind(points, genes[points$row, , drop = FALSE])
    }
    points$row <- NULL
    rownames(points) <- NULL
    attr(points, "trend") <- out$trend
    attr(points, "labels") <- out$labels
    attr(points, "view") <- view
    points
}


#' The mean-variance views an object offers
#'
#' @param object As for [mean_variance()].
#' @return The views, named by their labels. Errors when there are none.
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_mv_views
#' @keywords internal
.mv_views <- function(object) {
    has <- function(...) any(vapply(c(...), function(k) !is.null(object[[k]]), logical(1)))
    views <- if (methods::is(object, "DESeqTransform")) {
        # It keeps its DESeqDataSet's dispersions, but is made to be checked.
        "meansd"
    } else if (methods::is(object, "SummarizedExperiment")) {
        c(if (all(c("baseMean", "dispersion") %in% names(rowData(object)))) "dispersion", "meansd")
    } else if (methods::is(object, "DGEList")) {
        c(if (has("tagwise.dispersion")) "bcv", "meansd")
    } else if (methods::is(object, "DGEGLM")) {
        if (has("s2.post")) "ql"
    } else if (methods::is(object, "EList")) {
        c(if (has("voom.xy")) "voom", "meansd")
    } else if (methods::is(object, "MArrayLM")) {
        if (has("s2.prior")) "sa"
    } else if (is.data.frame(object)) {
        if (ncol(object) && all(vapply(object, is.numeric, logical(1)))) "meansd"
    } else if (is.matrix(object) || methods::is(object, "Matrix")) {
        "meansd"
    }
    if (is.null(views)) {
        stop("There is no mean-variance trend in this ", class(object)[1],
            "; see ?mean_variance for the objects and the steps that add one.", call. = FALSE)
    }
    .mv_view_labels[.mv_view_labels %in% views]
}


#' Gene annotation of an object, as plain columns
#'
#' @param object As for [mean_variance()].
#' @return A data frame of the character and factor columns, one row per gene,
#'   or `NULL`.
#'
#' @importFrom SummarizedExperiment rowData
#' @author Jared Andrews
#' @rdname INTERNAL_mv_gene_columns
#' @keywords internal
.mv_gene_columns <- function(object) {
    genes <- if (methods::is(object, "SummarizedExperiment")) {
        as.data.frame(rowData(object)[.se_label_cols(object)], optional = TRUE)
    } else if (is.matrix(object) || is.data.frame(object) || methods::is(object, "Matrix")) {
        NULL
    } else {
        object[["genes"]]
    }
    if (!is.data.frame(genes) || !ncol(genes)) {
        return(NULL)
    }
    genes <- genes[vapply(genes, function(x) is.character(x) || is.factor(x), logical(1))]
    if (ncol(genes)) genes else NULL
}


#' Points of one mean-variance series
#'
#' @param gene Gene names, or `NULL`.
#' @param mean,value Coordinates, one per gene.
#' @param series The series' name.
#' @return A data frame; `row` is the gene's row in the object.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_points
#' @keywords internal
.mv_points <- function(gene, mean, value, series) {
    n <- length(mean)
    data.frame(
        gene = if (is.null(gene)) paste0("feature", seq_len(n)) else as.character(gene),
        mean = as.numeric(mean), value = as.numeric(value), series = series, row = seq_len(n),
        stringsAsFactors = FALSE
    )
}


#' A mean-variance trend line
#'
#' @param x,y Coordinates; a single `y` is a level line over the range of `x`.
#' @param name The line's legend entry.
#' @return A data frame ordered by `x`, thinned to at most 500 points.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_trend
#' @keywords internal
.mv_trend <- function(x, y, name) {
    x <- as.numeric(x)
    if (length(y) == 1) {
        x <- range(x[is.finite(x)])
        y <- rep(as.numeric(y), 2)
    }
    ok <- which(is.finite(x) & is.finite(y))
    ok <- ok[order(x[ok])]
    ok <- ok[unique(round(seq(1, length(ok), length.out = min(500, length(ok)))))]
    data.frame(x = x[ok], y = as.numeric(y)[ok], name = rep(name, length(ok)), stringsAsFactors = FALSE)
}


#' Mean-variance views, one function each
#'
#' @param object,min.disp As for [mean_variance()].
#' @return A list with `points`, `trend` and `labels` (the x and y axis titles).
#'
#' @importFrom SummarizedExperiment rowData
#' @author Jared Andrews
#' @rdname INTERNAL_mv_view_functions
#' @keywords internal
.mv_dispersion <- function(object, min.disp = NULL) {
    rd <- rowData(object)
    # A dispersion of zero has no logarithm; DESeq2's own floor is 1e-8.
    log_pos <- function(x) ifelse(!is.na(x) & x > 0, log10(pmax(x, .Machine$double.xmin)), NA_real_)
    log_disp <- function(x) if (is.null(min.disp)) log_pos(x) else pmax(log_pos(x), log10(min.disp))
    mean <- log_pos(rd$baseMean)
    outlier <- if (is.null(rd$dispOutlier)) rep(FALSE, nrow(rd)) else rd$dispOutlier %in% TRUE
    final <- .mv_points(rownames(object), mean, log_disp(rd$dispersion), ifelse(outlier, "Outlier", "Final"))
    # An outlier keeps its gene-wise estimate, so it is drawn once.
    raw <- if (!is.null(rd$dispGeneEst)) {
        .mv_points(rownames(object), mean, log_disp(rd$dispGeneEst), "Gene-wise")[!outlier, , drop = FALSE]
    }
    list(
        points = rbind(raw, final),
        trend = if (!is.null(rd$dispFit)) .mv_trend(mean, log_pos(rd$dispFit), "Fitted trend"),
        labels = c("log<sub>10</sub> mean normalized count", "log<sub>10</sub> dispersion")
    )
}


#' @rdname INTERNAL_mv_view_functions
.mv_bcv <- function(object) {
    a <- object[["AveLogCPM"]]
    if (is.null(a)) stop("The DGEList has no AveLogCPM; run edgeR::estimateDisp() on it.", call. = FALSE)
    common <- object[["common.dispersion"]]
    trended <- object[["trended.dispersion"]]
    list(
        points = .mv_points(rownames(object[["counts"]]), a, sqrt(object[["tagwise.dispersion"]]), "Genes"),
        trend = rbind(
            if (!is.null(trended)) .mv_trend(a, sqrt(trended), "Trend"),
            if (!is.null(common)) .mv_trend(a, sqrt(common)[1], "Common")
        ),
        labels = c("Average log<sub>2</sub> CPM", "Biological coefficient of variation")
    )
}


#' @rdname INTERNAL_mv_view_functions
.mv_ql <- function(object) {
    a <- object[["AveLogCPM"]]
    if (is.null(a)) stop("The fit has no AveLogCPM; fit it on a DGEList.", call. = FALSE)
    # The legacy quasi-likelihood fit counts zeros out of the residual degrees of
    # freedom, and the current one adjusts the deviance.
    legacy <- !is.null(object[["df.residual.zeros"]])
    df <- if (legacy) object[["df.residual.zeros"]] else object[["df.residual.adj"]]
    deviance <- if (legacy) object[["deviance"]] else object[["deviance.adj"]]
    s2 <- deviance / df
    s2[df < 1e-8] <- 0
    genes <- rownames(object[["counts"]]) %||% rownames(object[["coefficients"]])
    list(
        points = rbind(
            .mv_points(genes, a, s2^(1 / 4), "Raw"),
            .mv_points(genes, a, object[["s2.post"]]^(1 / 4), "Squeezed")
        ),
        trend = .mv_trend(a, object[["s2.prior"]]^(1 / 4), "Trend"),
        labels = c("Average log<sub>2</sub> CPM", "Quarter-root mean deviance")
    )
}


#' @rdname INTERNAL_mv_view_functions
.mv_voom <- function(object) {
    xy <- object[["voom.xy"]]
    line <- object[["voom.line"]]
    genes <- names(xy$x)
    points <- .mv_points(genes, xy$x, xy$y, "Genes")
    # voom() leaves genes without counts out of its trend.
    if (!is.null(genes)) points$row <- match(genes, rownames(object[["E"]]))
    list(
        points = points,
        trend = if (!is.null(line)) .mv_trend(line$x, line$y, "voom trend"),
        labels = c("log<sub>2</sub>(count size + 0.5)", "\u221a standard deviation")
    )
}


#' @rdname INTERNAL_mv_view_functions
.mv_sa <- function(object) {
    a <- object[["Amean"]]
    if (is.null(a)) stop("The fit has no Amean; fit it with limma::lmFit().", call. = FALSE)
    list(
        points = .mv_points(names(a) %||% rownames(object[["coefficients"]]), a, sqrt(object[["sigma"]]), "Genes"),
        trend = .mv_trend(a, object[["s2.prior"]]^(1 / 4), "Prior"),
        labels = c("Average log<sub>2</sub> expression", "\u221a residual standard deviation")
    )
}


#' @rdname INTERNAL_mv_view_functions
#' @param assay,transform,ranks As for [mean_variance()].
.mv_meansd <- function(object, assay = NULL, transform = NULL, ranks = TRUE) {
    se <- .mv_expression(object)
    transform <- if (nz_value(transform)) transform else .mv_default_transform(se, assay)
    mat <- .se_transform(se, assay, transform)
    mean <- rowMeans(mat, na.rm = TRUE)
    # A gene with one value has no spread, and one that never varies says nothing.
    sd <- ifelse(rowSums(!is.na(mat)) > 1, sqrt(.row_vars(mat)), NA_real_)
    ok <- is.finite(mean) & is.finite(sd) & rowSums(mat != 0, na.rm = TRUE) > 0
    r <- rep(NA_real_, length(mean))
    r[ok] <- rank(mean[ok], ties.method = "first")

    n <- sum(ok)
    step <- 0.025
    at <- seq(step, 1 - step, by = step)
    running <- vapply(at, function(q) {
        stats::median(sd[ok & r / n >= q - 2 * step & r / n <= q + 2 * step], na.rm = TRUE)
    }, numeric(1))
    x <- if (ranks) at * n else stats::quantile(mean[ok], at, names = FALSE)
    points <- .mv_points(rownames(mat), if (ranks) r else mean, sd, "Genes")
    unit <- c(vst = "variance-stabilised", log2cpm = "log<sub>2</sub> CPM", log2 = "log<sub>2</sub>(x + 1)")[transform]
    unit <- if (is.na(unit)) "expression" else unname(unit)
    list(
        points = points[ok, , drop = FALSE],
        trend = .mv_trend(x, running, "Running median"),
        labels = c(
            if (ranks) paste("Rank of mean", unit) else paste("Mean", unit),
            "Standard deviation"
        )
    )
}


#' The expression values of an object, as a SummarizedExperiment
#'
#' @param object A `SummarizedExperiment`, `DGEList`, `EList` or matrix.
#' @return A `SummarizedExperiment`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_expression
#' @keywords internal
.mv_expression <- function(object) {
    if (methods::is(object, "EList")) object <- object[["E"]]
    .as_count_se(object)
}


#' Transformation to check an assay's mean-SD relation with
#'
#' @param se A `SummarizedExperiment`.
#' @param assay An assay, or `NULL`.
#' @return `"none"` for values that are not whole-number counts, otherwise
#'   [.se_default_transform()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mv_default_transform
#' @keywords internal
.mv_default_transform <- function(se, assay = NULL) {
    mat <- .se_transform(se, blank_to_null(assay), "none")
    counts <- all(mat >= 0 & mat == round(mat), na.rm = TRUE)
    if (counts) .se_default_transform() else "none"
}


#' The example fitted model: DESeq2 dispersions on airway
#'
#' 2,000 genes, evenly spaced along the experiment's rows among those with ten
#' counts or more, which takes DESeq2 a couple of seconds.
#'
#' @return A `DESeqDataSet` with dispersions estimated.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_dds_example
#' @keywords internal
.dds_example <- function() {
    if (!requireNamespace("DESeq2", quietly = TRUE)) {
        stop("The example model is fitted by DESeq2: BiocManager::install('DESeq2').", call. = FALSE)
    }
    se <- .se_example()
    keep <- which(rowSums(SummarizedExperiment::assay(se, "counts")) >= 10)
    se <- se[keep[round(seq(1, length(keep), length.out = 2000))], ]
    suppressMessages({
        dds <- DESeq2::DESeqDataSet(se, design = ~ cell + dex)
        DESeq2::estimateDispersions(DESeq2::estimateSizeFactors(dds))
    })
}
