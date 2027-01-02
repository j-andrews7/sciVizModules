#' Debounced read of a free-text module input
#'
#' [shiny::textInput()] and [shiny::textAreaInput()] report to the server on
#' every keystroke, so a plot reading one directly is rebuilt once per
#' character -- and for a list of gene names or an expression, most of those
#' characters are a state the plot cannot use. [shiny::debounce()] collapses a
#' burst of typing into one rebuild once the user pauses. It emits its initial
#' value immediately, so startup is unaffected.
#'
#' Create the result **once**, in the module server body. Creating it inside
#' another reactive rebuilds the timer on every invalidation, which defeats it.
#' Select, numeric, checkbox and slider inputs report discrete choices and need
#' nothing.
#'
#' A key backed by the reactive-defaults store follows the store rather than the
#' client input, matching what [VizModules::setup_auto_update_logic()] does for
#' an ordinary `isolate_fn(input$key)` read.
#'
#' @param input The Shiny `input` object from inside `moduleServer()`.
#' @param key Character string -- the input's id, without namespacing.
#' @param params Optional reactive-defaults store from
#'   [VizModules::setup_reactive_defaults()], or `NULL`.
#' @param millis Debounce delay in milliseconds. 500-800 is a good range; the
#'   more expensive the plot, the longer the delay earns its keep.
#'
#' @return A [shiny::reactive()] yielding the input's debounced value.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sci_debounced_input
#' @keywords internal
.sci_debounced_input <- function(input, key, params = NULL, millis = 700) {
    debounce(
        reactive({
            if (!is.null(params) && params$has(key)) params$get(key) else input[[key]]
        }),
        millis
    )
}


#' Turn a table's factor columns into text
#'
#' The filter table that feeds the data-frame modules in [sciModuleGalleryApp()]
#' and [VizModules::createModuleApp()] turns every text column into a factor,
#' which `strsplit()` and `nzchar()` refuse. A reader that takes text apart
#' passes its table through this first.
#'
#' @param df A data frame.
#' @param cols Names of the columns to convert; those not in `df` are ignored.
#' @return `df` with those columns as character vectors where they were factors.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_factors_to_text
#' @keywords internal
.factors_to_text <- function(df, cols = names(df)) {
    for (col in intersect(cols, names(df))) {
        if (is.factor(df[[col]])) df[[col]] <- as.character(df[[col]])
    }
    df
}


#' Columns fit to colour, shape or group by
#'
#' [VizModules::discrete_choices()] (the categorical columns
#' [VizModules::facet_check()] accepts, plus the logical columns and any named
#' in `keep`), in data order, for any input [as.data.frame()] accepts. A column
#' of IDs or gene names would otherwise ask for one colour, shape or group per
#' row, which can bring an app down.
#'
#' @param data A data frame (or anything [as.data.frame()] accepts).
#' @param numeric Whether to also keep numeric columns with fewer than
#'   `max.levels` distinct values, e.g. a dose.
#' @param max.levels Columns with this many or more distinct values are left
#'   out. Passed to [VizModules::discrete_choices()].
#' @param keep Column names to keep whatever their size, such as the column a
#'   caller named in `defaults`. Passed to [VizModules::discrete_choices()].
#' @return A character vector of column names.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sci_discrete_cols
#' @keywords internal
.sci_discrete_cols <- function(data, numeric = FALSE, max.levels = 50, keep = NULL) {
    if (is.null(data)) {
        return(character(0))
    }
    data <- as.data.frame(data)
    if (ncol(data) == 0) {
        return(character(0))
    }
    nm <- names(data)
    ok <- nm %in% discrete_choices(data, max.levels = max.levels, keep = keep)
    if (isTRUE(numeric)) {
        ok <- ok | vapply(data, function(x) is.numeric(x) && length(unique(x[!is.na(x)])) < max.levels, logical(1))
    }
    nm[ok]
}


#' A column of samples as a factor whose levels can all be drawn
#'
#' @param x A vector.
#' @param keep.na Logical; whether missing values are a level of their own.
#' @return A factor of the levels present, where an empty name is `"(blank)"` and
#'   a kept missing value `"NA"`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sample_factor
#' @keywords internal
.sample_factor <- function(x, keep.na = FALSE) {
    x <- if (is.factor(x)) droplevels(x) else factor(x)
    levels(x)[!nzchar(levels(x))] <- "(blank)"
    if (keep.na && anyNA(x)) {
        x <- addNA(x)
        levels(x)[is.na(levels(x))] <- "NA"
    }
    x
}


#' Fill inputs that have not reported yet
#'
#' A wrapper reads its own inputs before its UI may exist (or an empty
#' `numericInput()` reports `NA`); each such value falls back to the module's
#' default.
#'
#' @param vals A named list of input values.
#' @param fallback A named list of defaults covering the same names.
#' @return `vals`, with `NULL` and `NA` entries replaced from `fallback`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sci_fill_inputs
#' @keywords internal
.sci_fill_inputs <- function(vals, fallback) {
    for (k in names(vals)) {
        v <- vals[[k]]
        # Shiny reports an emptied numericInput() as a logical NA.
        if (is.null(v) || (is.atomic(v) && length(v) == 1 && is.na(v))) vals[k] <- list(fallback[[k]])
    }
    vals
}


#' -log10 of p-values, with zeros drawn at the smallest value above zero
#'
#' A p-value of 0 is either too small for a double to hold or, from a
#' permutation test, less than one in the number of permutations. Its -log10 is
#' infinite, which no axis or colour scale can show.
#'
#' @param p Numeric p-values.
#' @return Their -log10, zeros sharing the largest finite one.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_neg_log10_p
#' @keywords internal
.neg_log10_p <- function(p) {
    above <- p[!is.na(p) & p > 0]
    -log10(pmax(p, if (length(above)) min(above) else .Machine$double.xmin))
}


#' Put a sample table in the order of the samples it describes
#'
#' Matched by row name when the table's row names are the samples' and by
#' position when it has none of them. A table that names only some of the samples
#' is an error, since either reading would describe some samples wrongly.
#'
#' @param df A data frame with one row per sample (or feature).
#' @param ids The sample names, in order.
#' @param what What a row is, for the error messages.
#' @return `df` with one row per `ids`, in order and named by them.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_match_rows
#' @keywords internal
.match_rows <- function(df, ids, what = "sample") {
    df <- as.data.frame(df, optional = TRUE)
    found <- ids %in% rownames(df)
    # Numbered rows are not names, though a sample may be called "1".
    if (all(found)) {
        df <- df[match(ids, rownames(df)), , drop = FALSE]
    } else if (any(found) && .row_names_info(df) > 0) {
        absent <- ids[!found]
        stop("The ", what, " table has no row for ", paste(utils::head(absent, 5), collapse = ", "),
            if (length(absent) > 5) ", ...", ". Name its rows after every ", what,
            ", or drop its row names to match by position.", call. = FALSE)
    } else if (nrow(df) != length(ids)) {
        stop("The ", what, " table has ", nrow(df), " rows for ", length(ids), " ", what, "s.", call. = FALSE)
    }
    if (!anyDuplicated(ids)) rownames(df) <- ids
    df
}


#' Numbers from a column that may hold them as a factor
#'
#' `as.numeric()` gives a factor's codes, not the numbers it shows.
#'
#' @param x A vector.
#' @return A numeric vector.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_as_number
#' @keywords internal
.as_number <- function(x) {
    if (is.factor(x)) x <- as.character(x)
    as.numeric(x)
}
