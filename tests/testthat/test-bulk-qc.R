# pValueHistogram, countDistributions and mean_variance / meanVariance.

.count_matrix <- function(n = 300) {
    set.seed(1)
    mu <- 2^stats::runif(n, 1, 11)
    depth <- c(0.5, 1, 2, 1, 1.5, 0.8)
    m <- vapply(depth, function(d) stats::rnbinom(n, mu = mu * d, size = 5), numeric(n))
    dimnames(m) <- list(paste0("g", seq_len(n)), paste0("s", 1:6))
    m
}

.count_se <- function() {
    SummarizedExperiment::SummarizedExperiment(
        list(counts = .count_matrix()),
        colData = S4Vectors::DataFrame(arm = rep(c("b", "a"), 3), row.names = paste0("s", 1:6))
    )
}

traces <- function(fig) plotly::plotly_build(fig)$x$data

# ---- pValueHistogram ---------------------------------------------------------

test_that("bins start at zero and hold every p-value, 1 included", {
    df <- data.frame(pvalue = c(0, 0.049, 0.05, 0.5, 0.999, 1, NA))
    fig <- pValueHistogram(df, bins = 20)
    bars <- traces(fig)[[1]]
    expect_equal(as.numeric(bars$y)[c(1, 2, 11, 20)], c(2, 1, 1, 2))
    expect_equal(sum(as.numeric(bars$y)), 6)
    expect_equal(as.numeric(bars$x)[1], 0.025)
    tab <- attr(fig, "table")
    expect_equal(tab$tests, 6)
    expect_equal(tab$missing, 1)
    expect_equal(tab$below.alpha, 2)
})

test_that("pi0 matches qvalue, and sets the null level", {
    set.seed(2)
    p <- c(stats::runif(800), stats::rbeta(200, 0.2, 5))
    fig <- pValueHistogram(data.frame(P.Value = p), bins = 25)
    pi0 <- min(1, mean(p >= 0.5) / 0.5)
    expect_equal(attr(fig, "table")$pi0, pi0)
    line <- traces(fig)[[2]]
    expect_equal(as.numeric(line$y), rep(pi0 * 1000 / 25, 2))
    expect_length(traces(pValueHistogram(data.frame(P.Value = p), show.null = FALSE)), 1)

    skip_if_not_installed("qvalue")
    expect_equal(pi0, qvalue::pi0est(p, lambda = 0.5)$pi0)
})

test_that("a split draws a titled panel per value, in the factor's order", {
    df <- data.frame(
        pvalue = c(0.1, 0.2, 0.9, 0.8), contrast = factor(c("x", "x", "w", "w"), levels = c("x", "w", "none"))
    )
    fig <- pValueHistogram(df, split.by = "contrast")
    expect_equal(attr(fig, "table")$group, c("x", "w"))
    titles <- vapply(fig$x$layout$annotations, function(a) a$text, character(1))
    expect_match(titles[1], "^x")
    expect_match(titles[2], "^w")
    expect_gt(fig$x$layout$annotations[[2]]$x, fig$x$layout$annotations[[1]]$x)
})

test_that("the raw p-value is found, never the adjusted one, and other columns are refused", {
    expect_equal(.raw_p_col(edger_table()), "PValue")
    expect_equal(.raw_p_col(limma_table()), "P.Value")
    expect_null(.raw_p_col(data.frame(padj = 0.1, FDR = 0.2)))
    expect_error(pValueHistogram(data.frame(padj = 0.1)), "No raw p-value")
    expect_error(pValueHistogram(data.frame(p = c(0.1, 3))), "between 0 and 1")
    expect_error(pValueHistogram(data.frame(p = NA_real_)), "no p-values")
    expect_equal(.p_like_cols(data.frame(a = c(0, 1), b = c(0, 2), c = "x", d = NA_real_)), "a")
})

# ---- countDistributions ------------------------------------------------------

test_that("size factors match DESeq2 and edgeR", {
    m <- .count_matrix()
    ratio <- .size_factors(m, "ratio")
    expect_length(ratio, 6)
    expect_null(.size_factors(m, "none"))
    expect_error(.size_factors(m * outer(seq_len(300) %% 6, 0:5, `!=`), "ratio"), "choose TMM")

    skip_if_not_installed("DESeq2")
    expect_equal(ratio, unname(DESeq2::estimateSizeFactorsForMatrix(m)))
    skip_if_not_installed("edgeR")
    y <- edgeR::normLibSizes(edgeR::DGEList(m))
    eff <- y$samples$lib.size * y$samples$norm.factors
    expect_equal(.size_factors(m, "tmm"), eff / exp(mean(log(eff))))
    expect_equal(.object_size_factors(.as_count_se(y)), .size_factors(m, "tmm"))
})

test_that("an object's own size factors are offered only when it has them", {
    se <- .count_se()
    expect_false("object" %in% .count_norm_choices(se))
    expect_error(countDistributions(se, normalize = "object"), "no size factors")
    se$sizeFactor <- c(1, 2, 1, 1, 1, 1)
    expect_true("object" %in% .count_norm_choices(se))
    expect_equal(attr(countDistributions(se, normalize = "object"), "table")$size.factor, se$sizeFactor)
})

test_that("RLE is each log count less its gene's median, and normalising centres it", {
    m <- log2(.count_matrix() + 1)
    expect_equal(.rle_matrix(m), m - apply(m, 1, stats::median))
    expect_equal(.rle_matrix(m[, 1:5]), m[, 1:5] - apply(m[, 1:5], 1, stats::median))
    before <- attr(countDistributions(.count_se(), "rle", "none"), "table")$rle.median
    after <- attr(countDistributions(.count_se(), "rle", "ratio"), "table")$rle.median
    expect_gt(max(abs(before)), 0.5)
    expect_lt(max(abs(after)), 0.15)
})

test_that("boxes carry the quartiles and whiskers of a box plot", {
    set.seed(4)
    x <- cbind(a = c(stats::rnorm(99), 30), b = stats::rexp(100))
    s <- .box_stats(x)
    b <- graphics::boxplot(x, plot = FALSE, range = 1.5)$stats
    # Tukey's hinges are not quantiles, so only the parts that do agree.
    expect_equal(unname(s["median", ]), b[3, ])
    expect_equal(unname(s["q1", ]), unname(apply(x, 2, stats::quantile, 0.25)))
    reach <- s["q3", 1] + 1.5 * (s["q3", 1] - s["q1", 1])
    expect_equal(unname(s["high", 1]), max(x[x[, 1] <= reach, 1]))
    box <- traces(countDistributions(.count_se(), "box", compare = FALSE))[[1]]
    expect_equal(box$type, "box")
    expect_equal(box$orientation, "v")
    expect_length(box$median, 6)
})

test_that("each view draws before and after, coloured and ordered by group", {
    se <- .count_se()
    fig <- countDistributions(se, "box", color.by = "arm", colors = c(a = "#111111", b = "#222222"))
    tr <- traces(fig)
    expect_equal(vapply(tr, function(t) t$name, character(1)), c("a", "b", "a", "b"))
    expect_equal(vapply(tr, function(t) isTRUE(t$showlegend), logical(1)), c(TRUE, TRUE, FALSE, FALSE))
    expect_equal(tr[[1]]$fillcolor, "#111111")
    expect_equal(as.character(tr[[1]]$x), c("s2", "s4", "s6"))
    expect_equal(attr(fig, "table")$group, rep(c("a", "b"), each = 3))
    expect_equal(attr(countDistributions(se, color.by = "arm", order.by.group = FALSE), "table")$sample,
        paste0("s", 1:6))

    expect_length(traces(countDistributions(se, "density", color.by = "arm")), 12)
    expect_length(traces(countDistributions(se, "density", compare = FALSE)), 6)
    lib <- traces(countDistributions(se, "library"))
    expect_equal(as.numeric(lib[[1]]$y), unname(colSums(.count_matrix())) / 1e6)
    expect_equal(as.numeric(lib[[2]]$y), unname(colSums(.count_matrix() > 0)))
})

test_that("stacked panels share a scale and name the samples once, and RLE has a line at zero in each", {
    fig <- plotly::plotly_build(countDistributions(.count_se(), "rle", ncol = 1))
    expect_equal(fig$x$layout$yaxis2$matches, "y")
    expect_false(fig$x$layout$xaxis$showticklabels)
    expect_false(isFALSE(fig$x$layout$xaxis2$showticklabels))
    zero <- Filter(function(s) identical(s$y0, 0) && identical(s$y1, 0), fig$x$layout$shapes)
    expect_equal(vapply(zero, function(s) s$xref, character(1)), c("x domain", "x2 domain"))
    expect_equal(vapply(zero, function(s) s$yref, character(1)), c("y", "y2"))
})

test_that("counts are read from the containers workflows leave them in", {
    m <- .count_matrix()
    expect_equal(SummarizedExperiment::assay(.as_count_se(m)), m)
    expect_equal(dim(.as_count_se(as.data.frame(m))), dim(m))
    expect_error(.as_count_se("a"), "SummarizedExperiment")
    expect_error(countDistributions(m - 100), "negative")
    expect_error(countDistributions(m, min.count = 1e9), "enough counts")
    skip_if_not_installed("edgeR")
    y <- edgeR::DGEList(m, group = rep(1:2, 3), genes = data.frame(symbol = rownames(m)))
    se <- .as_count_se(y)
    expect_equal(SummarizedExperiment::assay(se, "counts"), m)
    expect_true(all(c("group", "lib.size", "norm.factors") %in% names(.se_coldata(se))))
    expect_equal(SummarizedExperiment::rowData(se)$symbol, rownames(m))
})

# ---- mean_variance -----------------------------------------------------------

test_that("the DESeq2 view reads what plotDispEsts() draws", {
    skip_if_not_installed("DESeq2")
    dds <- suppressMessages(DESeq2::DESeqDataSetFromMatrix(
        .count_matrix(), data.frame(arm = factor(rep(c("b", "a"), 3))), ~arm
    ))
    expect_equal(unname(.mv_views(dds)), "meansd")
    dds <- suppressMessages(DESeq2::estimateDispersions(DESeq2::estimateSizeFactors(dds)))
    rd <- SummarizedExperiment::rowData(dds)
    mv <- mean_variance(dds)
    expect_equal(attr(mv, "view"), "dispersion")
    final <- mv[mv$series != "Gene-wise", ]
    expect_equal(final$value, log10(rd$dispersion[match(final$gene, rownames(dds))]))
    expect_equal(final$mean, log10(rd$baseMean[match(final$gene, rownames(dds))]))
    outliers <- rownames(dds)[rd$dispOutlier %in% TRUE]
    expect_setequal(mv$gene[mv$series == "Outlier"], outliers)
    raw <- mv[mv$series == "Gene-wise", ]
    expect_equal(raw$value, log10(rd$dispGeneEst[match(raw$gene, rownames(dds))]))

    trend <- attr(mv, "trend")
    i <- which.min(abs(log10(rd$baseMean) - trend$x[5]))
    expect_equal(trend$y[5], log10(rd$dispFit[i]))
    expect_false(is.unsorted(trend$x))
    expect_gte(min(mean_variance(dds, min.disp = 0.01)$value), -2)
    # A transformed set is there to be checked, though it keeps the dispersions.
    expect_equal(unname(.mv_views(DESeq2::varianceStabilizingTransformation(dds))), "meansd")
})

test_that("the edgeR views match plotBCV() and plotQLDisp()", {
    skip_if_not_installed("edgeR")
    m <- .count_matrix()
    design <- stats::model.matrix(~ rep(1:2, 3))
    y <- edgeR::normLibSizes(edgeR::DGEList(m, genes = data.frame(symbol = toupper(rownames(m)))))
    expect_equal(unname(.mv_views(y)), "meansd")
    y <- edgeR::estimateDisp(y, design)
    bcv <- mean_variance(y)
    expect_equal(attr(bcv, "view"), "bcv")
    expect_equal(bcv$value, sqrt(y$tagwise.dispersion))
    expect_equal(bcv$mean, y$AveLogCPM)
    expect_equal(bcv$symbol, toupper(bcv$gene))
    expect_setequal(attr(bcv, "trend")$name, c("Trend", "Common"))

    grDevices::pdf(NULL)
    on.exit(grDevices::dev.off())
    for (legacy in c(FALSE, TRUE)) {
        fit <- edgeR::glmQLFit(y, design, legacy = legacy)
        drawn <- edgeR::plotQLDisp(fit)
        ql <- mean_variance(fit)
        expect_equal(ql$value[ql$series == "Raw"], unname(drawn$y))
        expect_equal(ql$mean[ql$series == "Raw"], unname(drawn$x))
        expect_equal(ql$value[ql$series == "Squeezed"], unname(fit$s2.post^(1 / 4)))
    }
})

test_that("the limma views match voom's own trend and plotSA()", {
    skip_if_not_installed("limma")
    m <- .count_matrix()
    m[1, ] <- 0
    design <- stats::model.matrix(~ rep(1:2, 3))
    v <- limma::voom(m, design, save.plot = TRUE)
    mv <- mean_variance(v)
    expect_equal(attr(mv, "view"), "voom")
    expect_equal(mv$value, unname(v$voom.xy$y))
    expect_false("g1" %in% mv$gene)
    expect_equal(unname(.mv_views(limma::voom(m, design))), "meansd")

    fit <- limma::lmFit(v, design)
    expect_error(mean_variance(fit), "no mean-variance trend")
    fit <- limma::eBayes(fit, trend = TRUE)
    sa <- mean_variance(fit)
    expect_equal(sa$value, sqrt(fit$sigma))
    expect_equal(sa$mean, unname(fit$Amean))
    # A prior shared by every gene is a level line.
    level <- attr(mean_variance(limma::eBayes(fit)), "trend")
    expect_equal(nrow(level), 2)
    expect_equal(level$y[1], level$y[2])
})

test_that("the mean-SD view matches vsn, and skips transforming values that are not counts", {
    set.seed(5)
    m <- matrix(stats::rnorm(3000, rep(stats::runif(500, 0, 10), 6)), 500)
    mv <- mean_variance(m)
    expect_equal(attr(mv, "labels")[1], "Rank of mean expression")
    expect_equal(mv$value, apply(m, 1, stats::sd))
    expect_equal(.se_default_transform(.as_count_se(m)), "none")
    expect_equal(.se_default_transform(.as_count_se(.count_matrix())), .se_default_transform())
    # Fractional counts, which DESeq2 refuses.
    expect_equal(.se_default_transform(.as_count_se(.count_matrix() + 0.5)), "log2cpm")
    expect_error(mean_variance(m, view = "voom"), "no 'voom' view")
    expect_error(mean_variance(lm(1 ~ 1)), "no mean-variance trend")

    skip_if_not_installed("vsn")
    v <- vsn::meanSdPlot(m, plot = FALSE)
    expect_equal(attr(mv, "trend")$x, v$rank)
    expect_equal(attr(mv, "trend")$y, unname(v$sd))
    v <- vsn::meanSdPlot(m, ranks = FALSE, plot = FALSE)
    expect_equal(attr(mean_variance(m, ranks = FALSE), "trend")$x, unname(v$quantile))
})

test_that("the layers add the trend and titles, in WebGL when the points are, and not over adjusted axes", {
    set.seed(6)
    frame <- mean_variance(matrix(stats::rnorm(300), 50))
    built <- function(type) {
        fig <- plotly::plot_ly(frame, x = ~mean, y = ~value, type = type, mode = "markers")
        title <- list(title = list(text = ""))
        plotly::plotly_build(plotly::layout(fig, xaxis = title, yaxis = title))
    }
    input <- list(x.by = "mean", y.by = "value", mv.trend = TRUE, mv.trend.color = "#123456")
    fig <- .mean_variance_layers(built("scatter"), frame, input, identity)
    line <- fig$x$data[[2]]
    expect_equal(line$type, "scatter")
    expect_equal(line$line$color, "#123456")
    expect_equal(fig$x$layout$yaxis$title$text, "Standard deviation")
    expect_equal(.mean_variance_layers(built("scattergl"), frame, input, identity)$x$data[[2]]$type, "scattergl")

    off <- function(...) .mean_variance_layers(built("scatter"), frame, utils::modifyList(input, list(...)), identity)
    expect_length(off(mv.trend = FALSE)$x$data, 1)
    expect_length(off(y.adjustment = "log2")$x$data, 1)
    expect_length(off(y.by = "gene")$x$data, 1)
    expect_length(off(split.by = "series")$x$data, 1)
})

test_that("a view, assay or transformation left over from another object falls back", {
    m <- .count_matrix()
    d <- list(mv.view = "voom", mv.assay = "exprs", mv.transform = "log2", mv.ranks = TRUE)
    expect_equal(attr(.mv_frame(m, d), "view"), "meansd")
    d <- .mv_defaults(m, list(mv.view = "dispersion", mv.transform = "log2"))
    expect_equal(d$mv.view, "meansd")
    expect_equal(d$mv.assay, "counts")
    expect_equal(.mv_defaults(NULL)$mv.view, "dispersion")
})

test_that("library sizes are drawn when no gene is counted in every sample", {
    m <- diag(50, 6)
    m <- rbind(m, m)
    dimnames(m) <- list(paste0("g", 1:12), paste0("s", 1:6))
    expect_error(countDistributions(m), "choose TMM")
    fig <- countDistributions(m, view = "library")
    expect_equal(attr(fig, "table")$library.size, rep(100, 6))
    expect_true(all(is.na(attr(fig, "table")$size.factor)))
})

test_that("genes without counts are left out of the mean-SD plot, whatever the transformation", {
    m <- rbind(.count_matrix(), matrix(0, 40, 6, dimnames = list(paste0("empty", 1:40), NULL)))
    for (transform in c("log2", "log2cpm", if (requireNamespace("DESeq2", quietly = TRUE)) "vst")) {
        points <- mean_variance(m, view = "meansd", transform = transform)
        expect_false(any(grepl("^empty", points$gene)), info = transform)
        expect_equal(nrow(points), sum(rowSums(m) > 0), info = transform)
    }
})
