# gsvaHeatmap's preparation; the drawing is VizModules' heatmap module.

gsva_scores <- function() {
    data("example_gsva", package = "sciVizModules", envir = environment())
    example_gsva
}

test_that("the F tests equal R's own, with and without a blocking factor", {
    se <- gsva_scores()
    m <- SummarizedExperiment::assay(se)
    blocked <- .gs_test(m, se$dex, se$cell)
    expect_equal(blocked$p, unname(apply(m, 1, function(y) {
        stats::anova(stats::lm(y ~ se$cell), stats::lm(y ~ se$cell + se$dex))[2, 6]
    })))
    expect_equal(blocked$p.adjust, stats::p.adjust(blocked$p, "BH"))
    expect_equal(blocked$difference, unname(rowMeans(m[, se$dex == "trt"]) - rowMeans(m[, se$dex == "untrt"])))
    expect_equal(as.character(blocked$highest.in), ifelse(blocked$difference > 0, "trt", "untrt"))
    free <- .gs_test(m, se$cell)
    expect_equal(free$p, unname(apply(m, 1, function(y) stats::oneway.test(y ~ se$cell, var.equal = TRUE)$p.value)))
})

test_that("designs that cannot be tested give missing p-values, or say why", {
    m <- matrix(stats::rnorm(12), 3, dimnames = list(letters[1:3], NULL))
    expect_true(all(is.na(.gs_test(m[, 1:2], c("a", "b"))$p)))
    # The block and the group are the same split.
    expect_true(all(is.na(.gs_test(m, c("a", "a", "b", "b"), c(1, 1, 2, 2))$p)))
    expect_error(.gs_test(m, rep("a", 4)), "fewer than two values")
    left.out <- .gs_test(m, c("a", "a", "b", NA))
    expect_equal(left.out$p, .gs_test(m[, 1:3], c("a", "a", "b"))$p)
})

test_that("sets are ranked and cut as asked", {
    se <- gsva_scores()
    staged <- .se_stage(se, "es", "none")
    d <- .gs_defaults(se, list(gs.group = "dex", gs.block = "cell", gs.top.n = 10, gs.label.width = NA))
    expect_equal(d$gs.rank.by, "test")
    frame <- .gs_heatmap_data(staged, d)
    test <- .gs_test(staged$mat, se$dex, se$cell)
    expect_equal(frame$matrix$gene.set, rownames(test)[order(test$p)][1:10])
    expect_true(all(c("highest.in", "difference", "p.adjust") %in% names(frame$matrix)))
    expect_equal(names(frame$column_annotations), c("sample", "cell", "dex"))

    d$gs.padj.cutoff <- 0.05
    kept <- .gs_heatmap_data(staged, utils::modifyList(d, list(gs.top.n = 60)))$matrix
    expect_equal(nrow(kept), sum(test$p.adjust <= 0.05))
    expect_lt(nrow(kept), 60)
    d$gs.padj.cutoff <- 1e-12
    expect_error(.gs_heatmap_data(staged, d), "raise the cut-off")

    plain <- .gs_defaults(se)
    expect_equal(plain$gs.rank.by, "variance")
    v <- apply(staged$mat, 1, stats::var)
    plain$gs.label.width <- NA
    frame <- .gs_heatmap_data(staged, plain)
    expect_equal(frame$matrix$gene.set, names(sort(v, decreasing = TRUE))[1:40])
    expect_false("p.adjust" %in% names(frame$matrix))
})

test_that("scores with both signs get a scale centred on zero", {
    se <- gsva_scores()
    d <- .gs_defaults(se, list(gs.group = "dex"))
    h <- .gs_heat_defaults(.gs_heatmap_data(.se_stage(se, "es", "none"), d), d)
    expect_equal(h$min_value, -h$max_value)
    expect_equal(h$mid_value, 0)
    expect_equal(h$row_split_cols, "highest.in")
    expect_equal(h$column_annotations$c1$column, "dex")

    m <- abs(SummarizedExperiment::assay(se))
    plain <- .gs_defaults(.gs_input(m))
    h <- .gs_heat_defaults(.gs_heatmap_data(.se_stage(.gs_input(m), "scores", "none"), plain), plain)
    expect_null(h$mid_value)
    expect_null(h$row_split_by)
})

test_that("scores are read from a matrix and from a list with sample metadata", {
    m <- SummarizedExperiment::assay(gsva_scores())
    meta <- data.frame(arm = rep(1:2, 4), row.names = colnames(m))
    se <- .gs_input(list(scores = m, samples = meta[rev(seq_len(8)), , drop = FALSE]))
    expect_equal(se$arm, meta$arm)
    expect_error(.gs_input(list(scores = m, samples = meta[1:3, , drop = FALSE])), "no row for")
    rownames(meta) <- NULL
    expect_error(.gs_input(list(scores = m, samples = meta[1:3, , drop = FALSE])), "3 rows for 8 samples")
    expect_error(.gs_input(unname(m)), "named gene sets")
    expect_error(.gs_input("a"), "SummarizedExperiment")
})

test_that("long names are cut and stay unique", {
    x <- .shorten_labels(c("a long gene set name, one", "a long gene set name, two", "short"), 15)
    expect_equal(x, c("a long gene...", "a long gene....1", "short"))
    expect_equal(.shorten_labels(c("abc", "abc"), NA), c("abc", "abc.1"))
})

test_that("the server prepares the gene sets its inputs ask for", {
    skip_if_not_installed("ComplexHeatmap")
    skip_if_not_installed("InteractiveComplexHeatmap")
    se <- gsva_scores()
    seen <- NULL
    local_mocked_bindings(ComplexHeatmap_HeatmapServer = function(id, data, ...) seen <<- list(data = data, ...))
    shiny::testServer(function(input, output, session) gsvaHeatmapServer("g", reactive(se)), {
        session$setInputs(`g-auto.update` = TRUE, `g-gs.assay` = SummarizedExperiment::assayNames(se)[1],
            `g-gs.group` = "dex", `g-gs.block` = "cell", `g-gs.rank.by` = "test", `g-gs.top.n` = 4,
            `g-gs.padj.cutoff` = 1, `g-gs.label.width` = NA)
        frame <- seen$data()
        expect_equal(nrow(frame$matrix), 4)
        test <- .gs_test(SummarizedExperiment::assay(se), se$dex, se$cell)
        best <- rownames(se)[order(test$p)][1:4]
        expect_setequal(frame$matrix[[1]], best)
        expect_setequal(frame$column_annotations[[1]], colnames(se))
    })
})
