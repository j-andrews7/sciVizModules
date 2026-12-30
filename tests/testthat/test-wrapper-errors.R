# The VizModules servers read their data in observers, where an error ends the
# session. testServer() reports one as an error of its own, so a flush that
# returns is a session that survived.
expect_survives <- function(server, data, inputs = list()) {
    shiny::testServer(server, args = list(data = shiny::reactive(data)), expr = {
        suppressWarnings({
            do.call(session$setInputs, c(list(auto.update = TRUE), inputs))
            session$flushReact()
        })
        expect_false(session$isClosed())
    })
    invisible(NULL)
}

test_that("data a wrapper cannot plot leaves the session running", {
    gwas <- data.frame(CHR = character(0), BP = numeric(0), P = numeric(0), SNP = character(0))
    expect_survives(manhattanPlotServer, gwas, inputs = list(chr.col = "CHR", bp.col = "BP", p.col = "P"))
    expect_survives(gwasQQPlotServer, gwas, inputs = list(p.col = "P"))
    expect_survives(crisprScreenRankServer, data.frame(a = 1:3), inputs = list(metric = "lfc", fdr.threshold = 0.05))
    expect_survives(mutationalProfileServer, data.frame(a = 1:3))
    expect_survives(mutationalProfileServer, data.frame(MutationType = character(0), S1 = numeric(0)))
    results <- data.frame(log2FoldChange = numeric(0), padj = numeric(0), baseMean = numeric(0))
    cutoffs <- list(sig.thresh = 0.05, fc.thresh = 1)
    expect_survives(volcanoPlotServer, results, c(cutoffs, x.by = "log2FoldChange", y.by = "padj"))
    expect_survives(maPlotServer, results, c(cutoffs, x.by = "baseMean", y.by = "log2FoldChange", sig.by = "padj"))
    expect_survives(pcaBiplotServer, data.frame(a = 1:3))
    expect_survives(enrichmentDotPlotServer, data.frame(Description = character(0), pvalue = numeric(0)))
    for (server in list(taxaAbundanceBarServer, alphaDiversityServer, betaOrdinationServer)) {
        expect_survives(server, data.frame(a = 1:3))
        expect_survives(server, .kraken_example()[0, ])
        expect_survives(server, list(counts = matrix(0, 3, 5)))
    }
    expect_survives(meanVarianceServer, data.frame(a = "x"))
    expect_survives(meanVarianceServer, matrix(0, 5, 4), list(mv.view = "meansd", mv.transform = "log2"))
    expect_survives(spatialSpotPlotServer, data.frame(a = 1:3))
    nowhere <- SingleCellExperiment::SingleCellExperiment(
        list(counts = matrix(1, 2, 3, dimnames = list(c("a", "b"), 1:3))),
        colData = S4Vectors::DataFrame(x = NA_real_, y = 1:3)
    )
    expect_survives(spatialSpotPlotServer, nowhere, list(sp.color = "a", sp.image = FALSE))
})

test_that("a selection is read once the plot is drawn, and kept while the data report the same rows", {
    reads <- 0
    picked <- data.frame(curveNumber = 0L, pointNumber = 1L, x = 1, y = 2)
    local_mocked_bindings(event_data = function(...) {
        reads <<- reads + 1
        picked
    })
    drawn <- shiny::reactiveVal(FALSE)
    rows <- shiny::reactiveVal(1:3)
    shiny::testServer(function(input, output, session) {
        state <- .ditto_annotation_state(input, "src", drawn, NULL, function() list(as.integer(rows()), input$color.by))
    }, {
        session$setInputs(annotate.by = "cell.id", color.by = "a")
        expect_identical(reads, 0)

        drawn(TRUE)
        session$flushReact()
        expect_gt(reads, 0)
        expect_identical(state$selected(), picked)

        rows(c(1, 2, 3))
        session$flushReact()
        expect_identical(state$selected(), picked)

        session$setInputs(color.by = "b")
        expect_null(state$selected())
    })
})
