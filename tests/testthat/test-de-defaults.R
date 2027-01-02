# Unit tests for the volcano and MA plot default helpers
# (volcanoPlot_helpers.R, maPlot_helpers.R and de_scatter_helpers.R).
#
# These exercise the pure default-computation and colour helpers that back the
# differential-expression modules, using the bundled airway results and
# tables laid out as edgeR and limma write them.

test_that(".volcano_defaults detects DESeq2 effect-size and significance columns", {
    data(airway_deseq2, package = "sciVizModules")
    d <- .volcano_defaults(airway_deseq2)
    expect_identical(d$x.by, "log2FoldChange")
    expect_identical(d$y.by, "padj")
    expect_identical(d$color.by, "group")
    expect_identical(d$y.adj.fxn, "neg_log10")
    expect_equal(d$sig.thresh, 0.05)
    expect_equal(d$fc.thresh, 0)
})

test_that("the volcano and MA defaults find each tool's adjusted p-value", {
    data(airway_deseq2, package = "sciVizModules")
    tools <- list(padj = airway_deseq2, FDR = edger_table(), adj.P.Val = limma_table())
    for (column in names(tools)) {
        expect_identical(.volcano_defaults(tools[[column]])$y.by, column)
        expect_identical(.ma_defaults(tools[[column]])$sig.by, column)
    }
})

test_that("the volcano and MA defaults prefer an adjusted p-value to a raw one", {
    df <- data.frame(baseMean = 1, logFC = 1, p = 0.01, pval = 0.01)
    expect_identical(.volcano_defaults(df)$y.by, "pval")
    for (column in c("padj", "FDR", "adj.P.Val", "svalue")) {
        df[[column]] <- 0.05
        expect_identical(.volcano_defaults(df)$y.by, column)
        expect_identical(.ma_defaults(df)$sig.by, column)
        df[[column]] <- NULL
    }
    df$adj.p <- 0.05
    expect_identical(.volcano_defaults(df)$y.by, "adj.p")
})

test_that(".volcano_defaults lets user-supplied defaults take precedence", {
    data(airway_deseq2, package = "sciVizModules")
    d <- .volcano_defaults(
        airway_deseq2,
        defaults = list(sig.thresh = 0.01, x.by = "log2FoldChange")
    )
    expect_equal(d$sig.thresh, 0.01)
    expect_identical(d$x.by, "log2FoldChange")
})

test_that(".volcano_defaults errors when no effect-size column is present", {
    df <- data.frame(padj = 0.1, symbol = "A")
    expect_error(.volcano_defaults(df), "effect size")
})

test_that(".volcano_defaults errors when no significance column is present", {
    df <- data.frame(log2FoldChange = 1, symbol = "A")
    expect_error(.volcano_defaults(df), "significance")
})

test_that(".de_group_colors returns a named Up/Down/n.s. colour vector", {
    cols <- .de_group_colors(list())
    expect_named(cols, c("Up", "Down", "n.s."))
    expect_identical(unname(cols), c("red", "blue", "lightgray"))

    custom <- .de_group_colors(
        list(color.up = "darkred", color.down = "navy", color.ns = "grey80")
    )
    expect_identical(unname(custom), c("darkred", "navy", "grey80"))
})

test_that(".ma_defaults detects abundance, effect-size, and significance columns", {
    data(airway_deseq2, package = "sciVizModules")
    d <- .ma_defaults(airway_deseq2)
    expect_identical(d$x.by, "baseMean")
    expect_identical(d$y.by, "log2FoldChange")
    expect_identical(d$sig.by, "padj")
    # DESeq2 baseMean should default to a log10 x-axis.
    expect_identical(d$x.adj.fxn, "log10")
})

test_that(".ma_defaults leaves the x-axis alone for pre-logged abundance (edgeR)", {
    d <- .ma_defaults(edger_table())
    expect_identical(d$x.by, "logCPM")
    expect_identical(d$x.adj.fxn, "")
})

test_that(".ma_defaults errors when a required column is missing", {
    expect_error(
        .ma_defaults(data.frame(logFC = 1, padj = 0.1)),
        "mean abundance"
    )
})

test_that("a gene whose adjusted p-value underflows to zero stays on the volcano", {
    df <- data.frame(log2FoldChange = c(3, -2, 0.1, 1), padj = c(0, 1e-10, 0.5, NA), row.names = paste0("g", 1:4))
    plotted <- NULL
    local_mocked_bindings(dittoViz_scatterPlotServer = function(id, data, ...) plotted <<- data)
    shiny::testServer(volcanoPlotServer, args = list(data = shiny::reactive(df)), expr = {
        session$setInputs(auto.update = TRUE, x.by = "log2FoldChange", y.by = "padj", y.adj.fxn = "neg_log10",
            sig.thresh = 0.05, fc.thresh = 1)
        d <- plotted()
        expect_identical(as.character(d$group), c("Up", "Down", "n.s.", "n.s."))
        expect_true(all(is.finite(-log10(d$padj))))
        expect_equal(which.max(-log10(d$padj)), 1)
        # A cleared threshold means its default, not no genes.
        session$setInputs(sig.thresh = NA, fc.thresh = NA)
        expect_identical(as.character(plotted()$group), c("Up", "Down", "n.s.", "n.s."))
    })
})

test_that("a column called group in the caller's table is kept", {
    df <- data.frame(log2FoldChange = c(3, -2), padj = c(0.01, 0.01), group = c("mine", "yours"))
    d <- .de_add_group(df, "log2FoldChange", "padj")
    expect_identical(d$group.1, df$group)
    expect_identical(as.character(d$group), c("Up", "Down"))
})

test_that("the DE defaults follow a dataset with other column names", {
    seen <- NULL
    data <- shiny::reactiveVal(NULL)
    local_mocked_bindings(dittoViz_scatterPlotServer = function(id, data, ..., defaults) seen <<- defaults)
    shiny::testServer(volcanoPlotServer, args = list(data = data), expr = {
        session$flushReact()
        expect_identical(seen$x.by(), "")
        data(edger_table())
        session$flushReact()
        expect_identical(c(seen$x.by(), seen$y.by()), c("logFC", "FDR"))
        data(limma_table())
        session$flushReact()
        expect_identical(c(seen$x.by(), seen$y.by()), c("logFC", "adj.P.Val"))
    })
})

test_that("a gene exactly at the fold-change cut-off is called, as in deHeatmap", {
    df <- data.frame(id = letters[1:5], lfc = c(1, -1, 0.9, 0, 2), p = c(0.01, 0.01, 0.01, 0.01, 0.2))
    expect_identical(as.character(.de_add_group(df, "lfc", "p", 0.05, 1)$group),
        c("Up", "Down", "n.s.", "n.s.", "n.s."))
    # Without a cut-off, a gene that does not change is in neither direction.
    expect_identical(as.character(.de_add_group(df, "lfc", "p", 0.05, 0)$group), c("Up", "Down", "Up", "n.s.", "n.s."))
    expect_setequal(.de_select(df, df$id, padj.col = "p", lfc.col = "lfc", lfc.cutoff = 1, id.col = "id")$id,
        c("a", "b"))
})
