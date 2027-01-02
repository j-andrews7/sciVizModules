# scQC and barcodeRankPlot.

# 60 cells of two samples: five of the first and none of the second are poor.
.qc_cells <- function() {
    set.seed(4)
    sum <- round(2^c(stats::rnorm(25, 13, 0.3), stats::rnorm(5, 8, 0.2), stats::rnorm(30, 11, 0.3)))
    data.frame(
        sum = sum, detected = round(sum^0.8), subsets_Mito_percent = c(stats::runif(25, 2, 6), rep(40, 5),
            stats::runif(30, 2, 6)), sample = rep(c("a", "b"), each = 30), row.names = paste0("c", 1:60)
    )
}

traces <- function(fig) plotly::plotly_build(fig)$x$data
named <- function(fig, name) Filter(function(tr) identical(tr$name, name), traces(fig))

# ---- scQC --------------------------------------------------------------------

test_that("the cut-offs and the cells they mark are scuttle's", {
    skip_if_not_installed("scuttle")
    data("example_cell_qc", package = "sciVizModules", envir = environment())
    qc <- .qc_flag(example_cell_qc, sample.by = "sample", nmads = 3)
    same <- function(j, log, type) {
        ref <- scuttle::isOutlier(example_cell_qc[[qc$metrics[j]]], nmads = 3, type = type, log = log,
            batch = example_cell_qc$sample)
        expect_identical(unname(qc$flags[, j]), as.vector(ref))
        side <- if (type == "lower") "low" else "high"
        own <- qc$limits[qc$limits$metric == j & qc$limits$side == side, ]
        expect_equal(own$value, unname(attr(ref, "thresholds")[type, own$sample]))
    }
    expect_identical(qc$metrics, c("sum", "detected", "subsets_Mito_percent"))
    same(1, TRUE, "lower")
    same(2, TRUE, "lower")
    same(3, FALSE, "higher")
})

test_that("each sample has cut-offs of its own, and the tables count what they mark", {
    df <- .qc_cells()
    fig <- scQC(df, sample.by = "sample")
    cells <- attr(fig, "cells")
    expect_identical(which(cells$discard), 26:30)
    expect_match(cells$reason[26], "Library size; Detected genes; Mitochondrial share")
    table <- attr(fig, "table")
    expect_equal(table$discarded, c(5, 0))
    expect_equal(table$percent.discarded, c(100 / 6, 0))
    expect_lt(table$sum.low.cutoff[2], table$sum.low.cutoff[1])

    # Taken as one sample, the shallower one drags the cut-off down.
    pooled <- attr(scQC(df), "table")
    expect_equal(pooled$sample, "All cells")
    expect_lt(pooled$sum.low.cutoff, table$sum.low.cutoff[1])
})

test_that("a fixed cut-off replaces the MADs, and high sizes are marked on request", {
    df <- .qc_cells()
    df$sum[1] <- 1e6
    cells <- function(...) attr(scQC(df, sample.by = "sample", ...), "cells")
    expect_false(cells()$discard[1])
    expect_true(cells(flag.high = TRUE)$discard[1])
    expect_identical(cells(metrics = "sum", min.counts = 3000)$discard, df$sum < 3000)
    expect_identical(cells(metrics = "subsets_Mito_percent", max.percent = 5)$discard, df$subsets_Mito_percent > 5)
    expect_false(any(cells(metrics = "sum", min.counts = 1)$discard))
})

test_that("the violins draw a panel per metric, with the marked cells and cut-offs", {
    fig <- scQC(.qc_cells(), sample.by = "sample")
    expect_length(.sci_panel_axes(plotly::plotly_build(fig)), 3)
    marked <- named(fig, "Marked cell")
    expect_length(marked, 3)
    expect_length(marked[[1]]$x, 5)
    cut <- named(fig, "Cut-off")[[1]]
    expect_equal(as.numeric(cut$y)[c(1, 4)], attr(fig, "table")$sum.low.cutoff)
    expect_length(named(scQC(.qc_cells(), points = "none"), "Marked cell"), 0)
    expect_length(named(scQC(.qc_cells(), points = "all"), "Kept"), 3)

    # A cell without counts has no place on a log axis, so it sits at the bottom.
    empty <- .qc_cells()
    empty$sum[30] <- 0
    ys <- as.numeric(named(scQC(empty, metrics = "sum", sample.by = "sample"), "Marked cell")[[1]]$y)
    expect_equal(min(ys), min(empty$sum[empty$sum > 0]))
})

test_that("the scatter colours cells by what marks them", {
    fig <- scQC(.qc_cells(), sample.by = "sample", view = "scatter")
    expect_identical(vapply(traces(fig), function(tr) tr$name, character(1)), c("Kept (55)", "Several (5)"))
    expect_equal(plotly::plotly_build(fig)$x$layout$xaxis$type, "log")
    expect_error(scQC(.qc_cells(), metrics = "sum", view = "scatter"), "two metrics")

    # A line is drawn for a cut-off that all the samples share, at its value: plotly
    # takes a shape's position on a log axis in data units.
    fixed <- scQC(.qc_cells(), sample.by = "sample", view = "scatter", min.counts = 1000)
    lines <- plotly::plotly_build(fixed)$x$layout$shapes
    expect_equal(lines[[1]]$x0, 1000)
})

test_that("sample names are under the lowest panel of each column only", {
    named_axes <- function(ncol) {
        layout <- plotly::plotly_build(scQC(.qc_cells(), sample.by = "sample", ncol = ncol))$x$layout
        axes <- layout[grep("^xaxis", names(layout))]
        !vapply(axes[order(names(axes))], function(a) isFALSE(a$showticklabels), logical(1), USE.NAMES = FALSE)
    }
    expect_identical(named_axes(3), c(TRUE, TRUE, TRUE))
    expect_identical(named_axes(2), c(FALSE, TRUE, TRUE))
    expect_identical(named_axes(1), c(FALSE, FALSE, TRUE))
})

test_that("the panels of a grid are equal in size", {
    fig <- plotly::plotly_build(scQC(.qc_cells(), sample.by = "sample", ncol = 3))
    widths <- vapply(.sci_panel_axes(fig), function(ref) {
        diff(as.numeric(fig$x$layout[[sub("^x", "xaxis", ref[1])]]$domain))
    }, numeric(1))
    expect_equal(widths, rep(widths[1], 3))
    expect_equal(sum(.even_panels(4, 0.02, 0.05)), 1)
    expect_null(.even_panels(1, 0.1, 0.1))
    expect_null(.even_panels(9, 0.1, 0.1))
})

test_that("log axes are labelled at round counts", {
    axis <- .qc_axis(.qc_flag(.qc_cells()), 1)
    expect_true(all(c(200, 1000, 5000) %in% axis$tickvals))
    expect_true("5,000" %in% axis$ticktext)
    expect_length(axis$ticktext, length(axis$tickvals))
    expect_equal(.qc_axis(.qc_flag(.qc_cells()), 3)$type, "linear")
})

test_that("metrics are read from objects, or worked out from the counts", {
    df <- .qc_cells()
    counts <- Matrix::rsparsematrix(20, 60, 0.4, rand.x = function(n) stats::rpois(n, 5) + 1)
    dimnames(counts) <- list(c("MT-ND1", "mt-Co1", paste0("g", 3:20)), rownames(df))
    sce <- SingleCellExperiment::SingleCellExperiment(list(counts = counts), colData = S4Vectors::DataFrame(df))
    expect_equal(.qc_frame(sce), df)
    expect_equal(.qc_frame(S4Vectors::DataFrame(df)), df)

    SummarizedExperiment::colData(sce) <- S4Vectors::DataFrame(sample = df$sample, row.names = rownames(df))
    own <- .qc_frame(sce)
    expect_equal(own$sum, unname(colSums(as.matrix(counts))))
    expect_equal(own$detected, unname(colSums(as.matrix(counts) > 0)))
    expect_equal(own$subsets_Mito_percent, unname(100 * colSums(as.matrix(counts)[1:2, ]) / own$sum))

    expect_identical(
        .qc_kind(c("nCount_RNA", "nFeature_RNA", "percent.mt", "pct_counts_mt", "total_counts", "n_genes_by_counts",
            "doublet_score")),
        c("counts", "features", "percent", "percent", "counts", "features", "other")
    )
})

test_that("input scQC cannot use is reported", {
    expect_error(scQC(1:3), "per-cell metrics")
    expect_error(scQC(data.frame(a = "x")), "No quality metrics")
    expect_error(scQC(.qc_cells(), metrics = "sample"), "Not numeric")
    expect_error(scQC(.qc_cells()[0, ]), "no cells")
})

test_that("crowded sample names are slanted unless the caller says otherwise", {
    data("example_cell_qc", package = "sciVizModules", envir = environment())
    expect_equal(.qc_base_defaults(example_cell_qc)$axis.tickangle.x, -45)
    expect_equal(.qc_base_defaults(example_cell_qc, list(view = "scatter"))$axis.tickangle.x, 0)
    expect_equal(.qc_base_defaults(example_cell_qc, list(axis.tickangle.x = 10))$axis.tickangle.x, 10)
    expect_equal(.qc_base_defaults(.qc_cells())$axis.tickangle.x, 0)
})

# ---- barcodeRankPlot ---------------------------------------------------------

# 200 cells well above 3,000 droplets of ambient RNA.
.droplets <- function() {
    set.seed(6)
    total <- c(stats::rnbinom(200, mu = 4000, size = 8), stats::rpois(3000, 40))
    data.frame(Total = total, FDR = c(rep(1e-4, 200), rep(NA, 3000)), sample = "run")
}

test_that("the knee and inflection are DropletUtils'", {
    skip_if_not_installed("DropletUtils", "1.34.0")
    data("example_droplets", package = "sciVizModules", envir = environment())
    runs <- c(split(example_droplets$Total, example_droplets$sample), list(.droplets()$Total))
    for (total in runs) {
        ref <- S4Vectors::metadata(DropletUtils::barcodeRanks(matrix(total, 1)))
        expect_equal(.barcode_knee(total), c(knee = ref$knee, inflection = ref$inflection))
    }
})

test_that("the curve holds every barcode, tied counts at their middle rank", {
    curve <- .barcode_curve(c(5, 9, 5, 0, 2, 5), c(TRUE, TRUE, FALSE, FALSE, FALSE, TRUE))
    expect_equal(curve$total, c(9, 5, 2))
    expect_equal(curve$rank, c(1, 3, 5))
    expect_equal(curve$cells, c(1, 2, 0))
    expect_equal(curve$n, c(1, 3, 1))
})

test_that("called cells are counted and drawn, by rate or by a logical", {
    df <- .droplets()
    fig <- barcodeRankPlot(df, call.by = "FDR", fdr = 0.001)
    table <- attr(fig, "table")
    expect_equal(table$cells, 200)
    expect_equal(table$barcodes, 3200)
    expect_equal(table$median.count.in.cells, stats::median(df$Total[1:200]))
    expect_equal(table$at.or.above.knee, sum(df$Total >= table$knee))
    expect_gt(table$knee, table$inflection)
    expect_length(named(fig, "All barcodes: 200 cells"), 2)

    # emptyDrops()'s Limited is logical, but not about which droplets are cells.
    df$Limited <- TRUE
    expect_identical(.barcode_call_cols(df), "FDR")

    df$is.cell <- df$FDR %in% 1e-4
    expect_equal(attr(barcodeRankPlot(df, call.by = "is.cell"), "table")$cells, 200)
    expect_equal(attr(barcodeRankPlot(df, call.by = "FDR", fdr = 1e-5), "table")$cells, 0)
    expect_true(is.na(attr(barcodeRankPlot(df), "table")$cells))
    expect_length(named(barcodeRankPlot(df, show.knee = FALSE), "Knee"), 0)
    expect_length(named(barcodeRankPlot(df, show.inflection = FALSE), "Inflection"), 0)
})

test_that("counts are read from a vector, a matrix or an object", {
    m <- Matrix::Matrix(matrix(c(3, 0, 1, 2, 0, 0), 2), sparse = TRUE)
    expect_equal(.barcode_frame(m)$total, c(3, 3, 0))
    expect_equal(.barcode_frame(c(4, 2))$total, c(4, 2))
    sce <- SingleCellExperiment::SingleCellExperiment(list(counts = m),
        colData = S4Vectors::DataFrame(batch = c("a", "a", "b")))
    expect_equal(.barcode_frame(sce), data.frame(total = c(3, 3, 0), batch = c("a", "a", "b")))
    expect_error(barcodeRankPlot(list(1)), "count matrix")
    expect_error(barcodeRankPlot(data.frame(a = "x")), "total counts")
    expect_error(barcodeRankPlot(data.frame(total = c(0, 0))), "no barcodes")
    expect_error(barcodeRankPlot(data.frame(total = 1:3, b = "x"), call.by = "b"), "neither")
})

test_that("a run with too few barcodes for a knee is still drawn", {
    fig <- barcodeRankPlot(data.frame(total = c(500, 300, 200)))
    expect_true(is.na(attr(fig, "table")$knee))
    expect_length(named(fig, "Knee"), 0)
})

test_that("a cell without counts is drawn at the lowest value, and its hover says zero", {
    df <- data.frame(sum = c(0, 100, 200, 400), detected = c(0, 50, 80, 90), row.names = paste0("c", 1:4))
    points <- function(fig) {
        Filter(function(tr) identical(tr$mode, "markers"), plotly::plotly_build(fig)$x$data)
    }
    scatter <- points(scQC(df, view = "scatter"))
    x <- unlist(lapply(scatter, function(tr) tr$x))
    hover <- unlist(lapply(scatter, function(tr) tr$hovertext))
    expect_equal(sort(as.numeric(x)), c(100, 100, 200, 400))
    expect_match(hover[grepl("^c1<", hover)], "sum: 0<br>detected: 0<br>")

    violin <- points(scQC(df, points = "all"))
    hover <- unlist(lapply(violin, function(tr) tr$hovertext))
    expect_setequal(hover[grepl("^c1<", hover)], c("c1<br>sum: 0", "c1<br>detected: 0"))
})

test_that("samples without a name, and repeated barcodes, are drawn", {
    df <- data.frame(sum = c(1:20 * 100), detected = 1:20 * 10, sample = rep(c("", "b"), 10))
    expect_setequal(as.character(attr(scQC(df, sample.by = "sample"), "table")$sample), c("(blank)", "b"))
    ranks <- barcodeRankPlot(data.frame(total = c(500:1, 400:1), sample = rep(c("", "b"), c(500, 400))),
        sample.by = "sample")
    expect_setequal(as.character(attr(ranks, "table")$sample), c("(blank)", "b"))
    expect_identical(levels(.sample_factor(c("a", NA), keep.na = TRUE)), c("a", "NA"))
    expect_identical(levels(.sample_factor(c("a", NA))), "a")

    counts <- matrix(1:8, 2, dimnames = list(c("g1", "g2"), c("AAA", "CCC", "AAA", "GGG")))
    x <- SingleCellExperiment::SingleCellExperiment(list(counts = counts),
        colData = S4Vectors::DataFrame(sample = rep(c("s1", "s2"), each = 2)))
    cells <- attr(scQC(x, metrics = "sum"), "cells")
    expect_identical(cells$cell, c("AAA", "CCC", "AAA.1", "GGG"))
    expect_equal(cells$sum, colSums(counts), ignore_attr = TRUE)
})

test_that("an assay without a name is read by its position", {
    counts <- matrix(rep(1:50, 4), 2)
    x <- SummarizedExperiment::SummarizedExperiment(list(counts))
    expect_equal(.barcode_frame(x)$total, colSums(counts))
    expect_identical(.se_assay(x, "1"), SummarizedExperiment::assay(x, 1))
})
