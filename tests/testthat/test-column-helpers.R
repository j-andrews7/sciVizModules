# Unit tests for the shared column-detection helpers (enrichment_helpers.R).
#
# These target the pure, deterministic internal primitives used across the
# differential-expression, enrichment, and dose-response modules.

test_that(".detect_column returns the first matching candidate in priority order", {
    df <- data.frame(padj = 1, FDR = 1, other = "x")
    expect_identical(
        .detect_column(df, c("FDR", "padj")),
        "FDR"
    )
    expect_identical(
        .detect_column(df, c("padj", "FDR")),
        "padj"
    )
})

test_that(".detect_column returns NULL when nothing matches", {
    df <- data.frame(a = 1, b = 2)
    expect_null(.detect_column(df, c("x", "y", "z")))
})

test_that(".detect_column honours the numeric requirement", {
    df <- data.frame(score = c("a", "b"), value = c(1, 2), stringsAsFactors = FALSE)
    expect_null(.detect_column(df, "score", numeric = TRUE))
    expect_identical(
        .detect_column(df, c("score", "value"), numeric = TRUE),
        "value"
    )
})

test_that(".detect_column skips excluded columns", {
    df <- data.frame(ID = "GO:1", Description = "term", stringsAsFactors = FALSE)
    expect_identical(
        .detect_column(df, c("ID", "Description"), exclude = "ID"),
        "Description"
    )
})

test_that("a cleared or missing input takes the module's default", {
    vals <- .sci_fill_inputs(list(a = NA, b = NA_real_, c = NULL, d = 0, e = "", f = c(NA, 1)),
        list(a = 1, b = 2, c = 3, d = 4, e = "x", f = 5))
    # Shiny reports an emptied numericInput() as NA; a blank select is a choice.
    expect_identical(vals[c("a", "b", "d", "e", "f")], list(a = 1, b = 2, d = 0, e = "", f = c(NA, 1)))
})
