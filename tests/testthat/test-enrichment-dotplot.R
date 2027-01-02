# Smoke tests for the enrichmentDotPlot module.
#
# These exercise the public trio (`InputsUI`, `OutputUI`, `Server`), the `App()`
# factory, the enrichment data preparation helpers, and the bundled
# `example_enrichment` dataset. Anything that needs the VizModules/plotthis
# engine is skipped when those dependencies are unavailable.

test_that("all enrichmentDotPlot functions are exported", {
    for (suffix in c("InputsUI", "OutputUI", "Server", "App")) {
        expect_true(paste0("enrichmentDotPlot", suffix) %in% getNamespaceExports("sciVizModules"), info = suffix)
    }
})

test_that("example_enrichment has the expected structure", {
    data(example_enrichment, package = "sciVizModules")
    expect_s3_class(example_enrichment, "data.frame")
    expect_true(all(c("Cluster", "Description", "GeneRatio", "pvalue", "p.adjust") %in%
        names(example_enrichment)))
    expect_gt(nrow(example_enrichment), 0)
})

test_that(".prepare_enrichment augments enrichment data with sensible mappings", {
    prep <- .prepare_enrichment(example_enrichment)

    expect_true(is.numeric(prep$data$GeneRatio))
    expect_true("neg_log10_pvalue" %in% names(prep$data))
    expect_identical(prep$mapping$y, "Description")
    expect_identical(prep$mapping$x, "Cluster")
    expect_identical(prep$mapping$size, "GeneRatio")
    expect_identical(prep$mapping$fill, "neg_log10_pvalue")
})

test_that(".prepare_enrichment creates a grouping column when none exists", {
    single <- example_enrichment[
        example_enrichment$Cluster == "Upregulated",
        c("ID", "Description", "GeneRatio", "pvalue", "p.adjust", "Count")
    ]
    prep <- .prepare_enrichment(single)
    expect_true("Group" %in% names(prep$data))
    expect_identical(prep$mapping$x, "Group")
})

test_that(".parse_ratio converts fraction strings to numeric ratios", {
    expect_equal(.parse_ratio(c("8/196", "1/2")), c(8 / 196, 0.5))
    expect_equal(.parse_ratio(c(0.5, 0.25)), c(0.5, 0.25))
    expect_true(is.na(.parse_ratio("not_a_ratio")))
})

test_that("OutputUI builds a plotly output container", {
    ui <- enrichmentDotPlotOutputUI("test")
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list", "shiny.tag.function")))
})

test_that("InputsUI builds UI from example_enrichment", {
    skip_if_not_installed("plotthis")
    ui <- enrichmentDotPlotInputsUI("test", example_enrichment)
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list")))
})

test_that("the size scale starts at zero, and a signed score is sized by its magnitude", {
    data(example_enrichment, package = "sciVizModules")
    prep <- .prepare_enrichment(example_enrichment)
    expect_identical(prep$mapping$size.scale.min, 0)
    expect_identical(.enrich_defaults(NULL, prep$mapping)$size.scale.min, 0)
    # A caller's own limit or Size By wins.
    expect_identical(.enrich_defaults(list(size.scale.min = 0.05), prep$mapping)$size.scale.min, 0.05)
    expect_null(.enrich_defaults(list(size.by = "Count"), prep$mapping)$size.scale.min)

    gsea <- data.frame(Description = c("a", "b", "c"), NES = c(-1.8, 1.2, 2.1), pvalue = c(0.01, 0.02, 0.03))
    nes <- .prepare_enrichment(gsea)
    expect_identical(nes$mapping$size, "abs_NES")
    expect_equal(nes$data$abs_NES, abs(gsea$NES))
    expect_identical(nes$mapping$size.scale.min, 0)
    # The sign goes on the x-axis, unless the table has groups of its own.
    expect_identical(nes$mapping$x, "Direction")
    expect_identical(as.character(nes$data$Direction), c("NES < 0", "NES > 0", "NES > 0"))
    gsea$Cluster <- c("a", "b", "b")
    expect_identical(.prepare_enrichment(gsea)$mapping$x, "Cluster")
    # A ratio is still preferred.
    gsea$GeneRatio <- c("1/10", "2/10", "3/10")
    expect_identical(.prepare_enrichment(gsea)$mapping$size, "GeneRatio")
})

test_that("a p-value of zero is drawn as the most significant", {
    expect_equal(.neg_log10_p(c(0, 1e-5, 0.1, NA)), c(5, 5, 1, NA))
    expect_equal(.neg_log10_p(0), -log10(.Machine$double.xmin))

    data(example_enrichment, package = "sciVizModules")
    example_enrichment[[.enrich_pval_col(example_enrichment)]][3] <- 0
    d <- .prepare_enrichment(example_enrichment)$data
    expect_identical(nrow(d), nrow(example_enrichment))
    expect_equal(d$neg_log10_pvalue[3], max(d$neg_log10_pvalue))
})

test_that("the p-value column is found under each tool's name for it", {
    adjusted <- c("Adjusted.P.value", "Adjusted P-value", "FDR.q.val", "FDR q-val", "adjusted_p_value", "p_value")
    for (column in adjusted) {
        df <- stats::setNames(data.frame("t", 0.5, 0.01), c("Term", "P.value", column))
        expect_identical(.enrich_pval_col(df), column)
    }
    expect_identical(.enrich_pval_col(data.frame(Term = "t", P.value = 0.5)), "P.value")

    # Enrichr's overlap is the genes found of the genes in the term.
    enrichr <- data.frame(Term = c("a", "b"), Overlap = c("3/120", "6/60"), Adjusted.P.value = c(0.01, 0.02))
    expect_equal(.prepare_enrichment(enrichr)$data$Overlap, c(0.025, 0.1))
})

test_that("the dot plot's columns follow a table from another tool", {
    data(example_enrichment, package = "sciVizModules")
    gsea <- data.frame(pathway = c("a", "b"), NES = c(1.5, -2), padj = c(0.01, 0.02), size = c(10, 20))
    seen <- NULL
    supplied <- shiny::reactiveVal(example_enrichment)
    local_mocked_bindings(plotthis_DotPlotServer = function(id, data, ..., defaults) seen <<- defaults)
    shiny::testServer(function(input, output, session) enrichmentDotPlotServer("e", supplied), {
        session$flushReact()
        first <- .prepare_enrichment(example_enrichment)$mapping
        expect_identical(c(seen$x.data(), seen$y.data(), seen$size.by()), c(first$x, first$y, first$size))
        supplied(gsea)
        session$flushReact()
        expect_identical(c(seen$x.data(), seen$y.data(), seen$size.by()), c("Direction", "pathway", "abs_NES"))
        # A filter that leaves nothing keeps the choices.
        supplied(gsea[0, ])
        session$flushReact()
        expect_identical(seen$y.data(), "pathway")
    })
})
