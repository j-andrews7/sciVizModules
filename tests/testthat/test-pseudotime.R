# pseudotimeExpression.

.trajectory <- function() {
    data("example_trajectory", package = "sciVizModules", envir = environment())
    example_trajectory
}

test_that("the spline, its band and R squared are lm()'s", {
    x <- .trajectory()
    time <- .pt_times(x)
    expect_identical(colnames(time), c("Lineage 1", "Lineage 2"))
    values <- .cell_expression(x, rownames(x), "logcounts")
    curves <- .pt_splines(values, time, df = 4, level = 0.9)
    for (l in colnames(time)) {
        d <- data.frame(t = time[, l], y = values["LineageA1", ])
        fit <- stats::lm(y ~ splines::ns(t, df = 4), d)
        own <- curves[curves$gene == "LineageA1" & curves$lineage == l, ]
        ref <- stats::predict(fit, data.frame(t = own$time), interval = "confidence", level = 0.9)
        expect_equal(unname(as.matrix(own[c("fit", "lower", "upper")])), unname(ref))
        expect_equal(own$r.squared[1], summary(fit)$r.squared)
        expect_equal(range(own$time), range(time[, l], na.rm = TRUE))
    }
})

test_that("a tradeSeq model in the object gives the curves of predictSmooth()", {
    skip_if_not_installed("tradeSeq")
    x <- .trajectory()[c("LineageA1", "Early1", "Constant1"), ]
    time <- cbind(x$slingPseudotime_1, x$slingPseudotime_2)
    weights <- (!is.na(time)) + 0
    time[is.na(time)] <- 0
    fit <- suppressWarnings(suppressMessages(tradeSeq::fitGAM(
        SummarizedExperiment::assay(x, "counts"), pseudotime = time, cellWeights = weights, nknots = 4, verbose = FALSE
    )))
    expect_true(.pt_has_model(fit))
    expect_false(.pt_has_model(x))
    curves <- .pt_data(fit, "LineageA1")$curves
    ref <- as.data.frame(tradeSeq::predictSmooth(fit, "LineageA1", nPoints = 400, tidy = TRUE))
    for (l in 1:2) {
        own <- curves[curves$lineage == paste("Lineage", l), ]
        r <- ref[ref$lineage == l, ]
        expect_equal(own$fit, log2(stats::approx(r$time, r$yhat, own$time, rule = 2)$y + 1), tolerance = 1e-3)
    }
    fig <- pseudotimeExpression(fit, c("LineageA1", "Early1"))
    expect_equal(nrow(attr(fig, "table")), 4)
    expect_null(attr(fig, "table")$r.squared)
})

test_that("each gene has a panel with a curve per lineage, the cells below them", {
    x <- .trajectory()
    fig <- plotly::plotly_build(pseudotimeExpression(x, c("Early1", "LineageA1")))
    expect_length(.sci_panel_axes(fig), 2)
    first <- Filter(function(tr) identical(tr$xaxis %||% "x", "x"), fig$x$data)
    expect_equal(vapply(first, function(tr) tr$mode, character(1))[1:3], rep("markers", 3))
    curves <- Filter(function(tr) identical(tr$mode, "lines") && !identical(tr$fill, "toself"), first)
    expect_setequal(vapply(curves, function(tr) tr$name, character(1)), c("Lineage 1", "Lineage 2"))

    # The cells of both lineages are shared, and drawn once.
    cells <- Filter(function(tr) identical(tr$mode, "markers"), first)
    n <- vapply(cells, function(tr) length(tr$x), integer(1))
    names(n) <- vapply(cells, function(tr) tr$name, character(1))
    inside <- !is.na(cbind(x$slingPseudotime_1, x$slingPseudotime_2))
    expect_equal(sum(n), sum(rowSums(inside) > 0))
    expect_equal(n[["Shared"]], sum(rowSums(inside) == 2))

    bands <- function(...) {
        fig <- plotly::plotly_build(pseudotimeExpression(x, "Early1", ...))
        sum(vapply(fig$x$data, function(tr) identical(tr$fill, "toself"), logical(1)))
    }
    expect_equal(bands(), 2)
    expect_equal(bands(show.band = FALSE), 0)
})

test_that("the table finds where each gene peaks", {
    table <- attr(pseudotimeExpression(.trajectory(), c("Early1", "Transient1", "LineageA1")), "table")
    peak <- stats::setNames(table$peak.pseudotime, paste(table$gene, table$lineage))
    expect_lt(peak[["Early1 Lineage 1"]], peak[["Transient1 Lineage 1"]])
    expect_lt(peak[["Transient1 Lineage 1"]], peak[["LineageA1 Lineage 1"]])
    rise <- table$highest.fit - table$lowest.fit
    expect_gt(rise[table$gene == "LineageA1" & table$lineage == "Lineage 1"],
        rise[table$gene == "LineageA1" & table$lineage == "Lineage 2"])
})

test_that("the heatmap scales each gene over all its curves and orders them by peak", {
    fig <- plotly::plotly_build(pseudotimeExpression(.trajectory(), c("LineageB1", "Early1", "Transient1"),
        view = "heatmap"))
    expect_length(fig$x$data, 2)
    expect_identical(as.character(fig$x$data[[1]]$y), c("LineageB1", "Transient1", "Early1"))
    z <- cbind(fig$x$data[[1]]$z, fig$x$data[[2]]$z)
    expect_equal(unname(rowMeans(z)), rep(0, 3))
    expect_equal(unname(apply(z, 1, stats::sd)), rep(1, 3))
    expect_equal(fig$x$layout$coloraxis$cmax, max(abs(z)))
    # The first gene is at the top, where it peaks at the start.
    expect_equal(which.max(z[3, ]) %% 60, 1)
})

test_that("cells take the colours of a metadata column", {
    x <- .trajectory()
    groups <- .pt_cell_groups(x, list(time = .pt_times(x)), "cluster")
    expect_setequal(levels(groups), as.character(unique(x$cluster)))
    fig <- plotly::plotly_build(pseudotimeExpression(x, "Early1", color.by = "cluster",
        colors = c("Lineage 1" = "#123456", Stem = "#654321")))
    pick <- function(name) Filter(function(tr) identical(tr$name, name), fig$x$data)
    expect_equal(pick("Stem")[[1]]$marker$color, "#654321", ignore_attr = TRUE)
    line <- Filter(function(tr) !identical(tr$fill, "toself"), pick("Lineage 1"))[[1]]
    expect_match(line$line$color, "123456|18, *52, *86")
})

test_that("input pseudotimeExpression cannot use is reported", {
    x <- .trajectory()
    expect_error(pseudotimeExpression(x, "nope"), "Not among")
    expect_error(pseudotimeExpression(x, character(0)), "one or more genes")
    expect_error(pseudotimeExpression(x, "Early1", pseudotime = "cluster"), "Not numeric")
    expect_error(pseudotimeExpression(x, "Early1", assay = "nope"), "no assay")
    expect_error(pseudotimeExpression(x, "Early1", smoother = "tradeseq"), "no tradeSeq model")
    expect_error(pseudotimeExpression(x[, 1:4], "Early1"), "enough cells")
    bare <- x
    SummarizedExperiment::colData(bare) <- SummarizedExperiment::colData(x)["cluster"]
    expect_error(.pt_input(bare), "pseudotime")
})

test_that("columns named for a pseudotime are found when slingshot's are absent", {
    x <- .trajectory()
    SummarizedExperiment::colData(x) <- S4Vectors::DataFrame(depth = 1, dpt_pseudotime = x$slingPseudotime_1)
    expect_identical(.pt_default_cols(x), "dpt_pseudotime")
    expect_identical(unique(attr(pseudotimeExpression(x, "Early1"), "table")$lineage), "dpt_pseudotime")
})

test_that("the curves of a tradeSeq model with covariates are those of one cell, as predictSmooth()'s", {
    skip_if_not_installed("tradeSeq")
    x <- .trajectory()[c("LineageA1", "Early1"), ]
    x <- x[, !is.na(x$slingPseudotime_1)]
    batch <- stats::model.matrix(~ rep(c("a", "b"), length.out = ncol(x)))
    counts <- SummarizedExperiment::assay(x, "counts")
    counts[, batch[, 2] == 1] <- counts[, batch[, 2] == 1] * 4
    fit <- suppressWarnings(suppressMessages(tradeSeq::fitGAM(
        counts, U = batch, pseudotime = matrix(x$slingPseudotime_1), cellWeights = matrix(1, ncol(x)), nknots = 4,
        verbose = FALSE
    )))
    own <- .pt_data(fit, "LineageA1")$curves
    ref <- as.data.frame(tradeSeq::predictSmooth(fit, "LineageA1", nPoints = 400, tidy = TRUE))
    expect_equal(own$fit, log2(stats::approx(ref$time, ref$yhat, own$time, rule = 2)$y + 1), tolerance = 1e-3)
})

test_that("an unknown smoother is refused", {
    data(example_trajectory, package = "sciVizModules")
    expect_error(pseudotimeExpression(example_trajectory, rownames(example_trajectory)[1], smoother = "loess"),
        "should be one of")
})

test_that("continuous metadata are not taken for groups, and unnamed cells keep their hover text", {
    data(example_trajectory, package = "sciVizModules")
    gene <- rownames(example_trajectory)[1]
    example_trajectory$continuous <- seq_len(ncol(example_trajectory)) / 7
    expect_error(pseudotimeExpression(example_trajectory, gene, color.by = "continuous"), "is continuous")

    colnames(example_trajectory) <- NULL
    fig <- plotly::plotly_build(pseudotimeExpression(example_trajectory, gene))
    points <- Filter(function(tr) identical(tr$mode, "markers") && length(tr$x) > 1, fig$x$data)
    expect_match(unlist(lapply(points, function(tr) tr$hovertext)), "^cell [0-9]+<br>")
})
