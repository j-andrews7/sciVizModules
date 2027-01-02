# Smoke tests for the goFanPlot (GO enrichment sunburst) module.
#
# These exercise the public trio (`InputsUI`, `OutputUI`, `Server`), the `App()`
# factory, the core `goFanPlot()` function, and the column-detection helpers on
# the bundled `example_enrichment` dataset. Anything that needs the GOfan engine
# or an OrgDb annotation package is skipped/expected to error informatively when
# those dependencies are unavailable.

test_that("all goFanPlot functions are exported", {
    for (nm in c(
        "goFanPlot", "goFanPlotInputsUI", "goFanPlotOutputUI",
        "goFanPlotServer", "goFanPlotApp"
    )) {
        expect_true(nm %in% getNamespaceExports("sciVizModules"), info = nm)
    }
})

test_that("column-detection helpers pick sensible defaults from example_enrichment", {
    data(example_enrichment, package = "sciVizModules")

    expect_identical(.gofan_id_col(example_enrichment), "ID")
    expect_identical(.gofan_onto(example_enrichment), "BP")
    # The module detects the fill (colour) column from the shared p-value
    # candidate list, preferring "qvalue".
    expect_identical(
        .detect_column(
            example_enrichment,
            .enrichment_pval_candidates,
            numeric = TRUE
        ),
        "qvalue"
    )
})

test_that("terms missing from the data are never coloured as the most significant", {
    # The default for a p-value column leaves them out of the scale; 0 suits a count.
    default <- formals(goFanPlot)$fill.na.by.0
    value <- function(fill) eval(default, list(fill = fill), asNamespace("sciVizModules"))
    expect_false(value("qvalue"))
    expect_false(value("p.adjust"))
    expect_true(value("Count"))

    data(example_enrichment, package = "sciVizModules")
    switched_on <- function(...) {
        html <- as.character(goFanPlotInputsUI("g", example_enrichment, defaults = list(...)))
        grepl("checked", regmatches(html, regexpr("<input[^>]*g-fill.na.by.0[^>]*>", html)), fixed = TRUE)
    }
    expect_false(switched_on())
    expect_true(switched_on(fill = "Count"))
    expect_true(switched_on(fill.na.by.0 = TRUE))
})

test_that(".gofan_id_col detects GO-like values in non-ID columns", {
    df <- data.frame(
        term = c("GO:0006955", "GO:0002250"),
        score = c(1, 2),
        stringsAsFactors = FALSE
    )
    expect_identical(.gofan_id_col(df), "term")
})

test_that(".gofan_onto defaults to BP when no ontology column is present", {
    df <- data.frame(ID = "GO:0006955", qvalue = 0.01, stringsAsFactors = FALSE)
    expect_identical(.gofan_onto(df), "BP")
})

test_that(".resolve_orgdb errors informatively for a missing package", {
    expect_error(
        .resolve_orgdb("org.NotAReal.eg.db"),
        "org.NotAReal.eg.db"
    )
})

test_that("goFanPlot validates its inputs", {
    data(example_enrichment, package = "sciVizModules")

    # Missing columns are reported before any GOfan work is attempted.
    if (requireNamespace("GOfan", quietly = TRUE)) {
        expect_error(goFanPlot(example_enrichment, term.id = "not_a_col"), "not_a_col")
    } else {
        # Without GOfan the function should fail with a clear installation hint.
        expect_error(goFanPlot(example_enrichment), "GOfan")
    }
})

test_that("OutputUI builds a plotly output container", {
    ui <- goFanPlotOutputUI("test")
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list", "shiny.tag.function")))
})

test_that("InputsUI builds UI from example_enrichment", {
    data(example_enrichment, package = "sciVizModules")
    ui <- goFanPlotInputsUI("test", example_enrichment)
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list")))
})

test_that("InputsUI offers no shape-drawing controls for the sunburst", {
    # plotly's drawing tools need cartesian axes, so a sunburst has no use for them.
    data(example_enrichment, package = "sciVizModules")
    html <- as.character(goFanPlotInputsUI("test", example_enrichment))
    expect_true(grepl("test-download.format", html, fixed = TRUE))
    for (key in names(test_shape_inputs())) {
        expect_false(grepl(paste0("test-", key), html, fixed = TRUE), info = key)
    }
})
