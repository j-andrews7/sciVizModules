#' P-value histogram
#'
#' The histogram of the raw p-values of a differential test, the check to make
#' before correcting them: the tests of unaffected genes give uniform p-values,
#' so a sound analysis is flat with a peak near zero.
#'
#' @details
#' The dashed line is the height each bar would have if it held only the
#' estimated null tests: `pi0`, the share of true null hypotheses, is estimated
#' as the share of p-values above `lambda` over `1 - lambda` (Storey 2002, as
#' `qvalue::pi0est()` with one `lambda`). What stands above the line near zero is
#' the signal.
#'
#' Reading the shape:
#' - **Flat with a peak at zero**: as expected.
#' - **Flat throughout**: little or no difference between the groups.
#' - **A hump in the middle, or a slope towards one**: the test's variance is
#'   wrong, often from an unmodelled batch or paired design, and the adjusted
#'   p-values are not to be trusted.
#' - **Spikes in the upper half**: usually genes with very low counts, whose
#'   p-values take few values. They also inflate `pi0`. Filter them out: a
#'   DESeq2 table keeps them, and `baseMean > 10` is a usable cut-off.
#'
#' Use the raw p-values. Adjusted ones are not uniform under the null, so their
#' histogram says nothing.
#'
#' @param data A data frame of test results, one row per gene and test.
#' @param p.col The raw p-value column. Default: detected from the usual names
#'   (`pvalue`, `PValue`, `P.Value`, `p_val`, ...).
#' @param split.by A column with one panel per value (a contrast or cluster), or
#'   `NULL`.
#' @param bins The number of bins from 0 to 1. Bars start at zero, so the first
#'   holds the p-values below `1 / bins`.
#' @param show.null Logical; draw the null level and print `pi0`.
#' @param lambda The p-value above which tests are taken as null when estimating
#'   `pi0`.
#' @param alpha The threshold used in the returned table.
#' @param fill,null.color Colours of the bars and of the null line.
#' @param ncol The number of panel columns.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per panel: the
#'   number of tests, of missing p-values (genes DESeq2 did not test), of
#'   p-values under `alpha`, how many of them to expect from null tests alone,
#'   and `pi0`.
#'
#' @references Storey JD (2002). A direct approach to false discovery rates.
#'   *Journal of the Royal Statistical Society B* 64, 479-498.
#'
#' @import plotly
#' @seealso [pValueHistogramServer()], [volcanoPlotServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(airway_deseq2)
#' fig <- pValueHistogram(airway_deseq2)
#' fig
#' attr(fig, "table")
pValueHistogram <- function(data, p.col = NULL, split.by = NULL, bins = 20, show.null = TRUE, lambda = 0.5,
                            alpha = 0.05, fill = "#7BA0C4", null.color = "#B2182B", ncol = 2, main = NULL) {
    data <- .sci_require_df(data)
    p.col <- if (nz_value(p.col)) p.col else .raw_p_col(data)
    if (is.null(p.col) || !p.col %in% names(data)) {
        stop("No raw p-value column was found; choose one.", call. = FALSE)
    }
    p <- data[[p.col]]
    if (!is.numeric(p) || any(p < 0 | p > 1, na.rm = TRUE)) {
        stop("'", p.col, "' does not hold p-values between 0 and 1.", call. = FALSE)
    }
    bins <- max(2L, as.integer(na_to_null(bins) %||% 20))
    lambda <- min(max(na_to_null(lambda) %||% 0.5, 0), 0.95)
    alpha <- na_to_null(alpha) %||% 0.05

    group <- if (nz_value(split.by) && split.by %in% names(data)) {
        f <- data[[split.by]]
        if (is.factor(f)) droplevels(f) else factor(f, levels = unique(f[!is.na(f)]))
    } else {
        factor(rep("all", length(p)))
    }
    breaks <- seq(0, 1, length.out = bins + 1)
    stats <- lapply(levels(group), function(g) {
        x <- p[group %in% g]
        ok <- x[!is.na(x)]
        pi0 <- if (length(ok)) min(1, mean(ok >= lambda) / (1 - lambda)) else NA_real_
        list(
            counts = tabulate(findInterval(ok, breaks, rightmost.closed = TRUE), bins),
            row = data.frame(
                group = g, tests = length(ok), missing = sum(is.na(x)), below.alpha = sum(ok < alpha),
                expected.below.alpha = pi0 * length(ok) * alpha, pi0 = pi0, alpha = alpha, stringsAsFactors = FALSE
            )
        )
    })
    names(stats) <- levels(group)
    stats <- Filter(function(s) s$row$tests > 0, stats)
    if (!length(stats)) stop("There are no p-values to plot.", call. = FALSE)

    mid <- (utils::head(breaks, -1) + breaks[-1]) / 2
    range_text <- sprintf("%.3g to %.3g", utils::head(breaks, -1), breaks[-1])
    panels <- lapply(stats, function(s) {
        level <- s$row$pi0 * s$row$tests / bins
        fig <- plot_ly(
            x = mid, y = s$counts, type = "bar", width = 1 / bins, showlegend = FALSE,
            marker = list(color = fill, line = list(color = "#FFFFFF", width = 0.5)),
            hovertext = sprintf("p %s<br>%s tests", range_text,
                format(s$counts, big.mark = ",", scientific = FALSE, trim = TRUE)),
            hoverinfo = "text"
        )
        if (isTRUE(show.null)) {
            fig <- add_trace(fig,
                x = c(0, 1), y = c(level, level), type = "scatter", mode = "lines", inherit = FALSE,
                line = list(color = null.color, dash = "dash", width = 2), showlegend = FALSE,
                hovertext = sprintf("%.0f null tests expected per bar (pi0 = %.2f)", level, s$row$pi0),
                hoverinfo = "text"
            )
        }
        layout(fig,
            bargap = 0,
            xaxis = list(title = list(text = p.col), range = c(-0.01, 1.01), zeroline = FALSE),
            yaxis = list(title = list(text = "Tests"), rangemode = "tozero", zeroline = FALSE)
        )
    })

    titles <- vapply(names(stats), function(g) {
        s <- stats[[g]]$row
        paste(c(
            if (length(stats) > 1) g,
            if (isTRUE(show.null)) sprintf("\u03c0<sub>0</sub> = %.2f", s$pi0)
        ), collapse = ", ")
    }, character(1))
    fig <- .sci_panel_grid(panels, ncol = na_to_null(ncol) %||% 2, titles = titles)
    fig <- layout(fig, title = list(text = main %||% ""))

    table <- do.call(rbind, lapply(stats, function(s) s$row))
    rownames(table) <- NULL
    attr(fig, "table") <- table
    fig
}


# Raw p-value columns of the common testing tools, first match wins. Adjusted
# ones are left out on purpose.
.raw_p_candidates <- c("pvalue", "PValue", "P.Value", "p_val", "pval", "p.value", "Pvalue", "P.value", "P", "p")


#' Detect a raw p-value column
#'
#' @param data A data frame.
#' @return The column's name, or `NULL`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_raw_p_col
#' @keywords internal
.raw_p_col <- function(data) {
    .detect_column(data, .raw_p_candidates, numeric = TRUE)
}


#' Numeric columns that could hold p-values
#'
#' @param data A data frame.
#' @return The names of the numeric columns whose values all lie in 0 to 1.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_p_like_cols
#' @keywords internal
.p_like_cols <- function(data) {
    names(data)[vapply(data, function(x) {
        is.numeric(x) && any(!is.na(x)) && all(x >= 0 & x <= 1, na.rm = TRUE)
    }, logical(1))]
}


#' Sizes that make the panels of a grid equal
#'
#' [plotly::subplot()] takes the margins out of each panel's share, so an inner
#' panel, with two, would be smaller than an outer one.
#'
#' @param n The number of rows or columns.
#' @param before,after The margin on each side of a panel.
#' @return Shares that add up to 1, or `NULL` when the margins leave no room.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_even_panels
#' @keywords internal
.even_panels <- function(n, before, after) {
    size <- (1 - (n - 1) * (before + after)) / n
    if (n < 2 || size <= 0) {
        return(NULL)
    }
    rep(size, n) + c(0, rep(before, n - 1)) + c(rep(after, n - 1), 0)
}


#' Arrange panels in a grid, each with a title above it
#'
#' @param panels A list of `plotly` figures with their own axis titles.
#' @param ncol The number of columns.
#' @param titles One title per panel; an empty one is left out.
#' @param margin Space between panels, as [plotly::subplot()] takes it.
#' @param outer.titles Logical; keep the axis titles on the outer panels only, for
#'   panels that all have the same axes.
#' @param ... Passed to [plotly::subplot()].
#' @return A `plotly` figure. The titles are annotations at the top left of each
#'   panel's area.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_sci_panel_grid
#' @keywords internal
.sci_panel_grid <- function(panels, ncol = 2, titles = NULL, margin = c(0.05, 0.05, 0.09, 0.09),
                            outer.titles = FALSE, ...) {
    n <- length(panels)
    ncol <- max(1L, min(as.integer(ncol), n))
    nrow <- ceiling(n / ncol)
    # subplot() fills whole rows, so it can use fewer columns than asked for.
    ncol <- ceiling(n / nrow)
    margin <- rep_len(margin, 4)
    if (isTRUE(outer.titles)) {
        panels <- lapply(seq_len(n), function(i) {
            fig <- plotly_build(panels[[i]])
            if (i + ncol <= n) fig$x$layout$xaxis$title <- list(text = "")
            if ((i - 1) %% ncol > 0) fig$x$layout$yaxis$title <- list(text = "")
            fig
        })
    }
    fig <- if (n == 1) {
        plotly_build(panels[[1]])
    } else {
        subplot(unname(panels),
            nrows = nrow, titleX = TRUE, titleY = TRUE, margin = margin,
            widths = .even_panels(ncol, margin[1], margin[2]), heights = .even_panels(nrow, margin[3], margin[4]), ...
        )
    }
    if (is.null(titles)) {
        return(fig)
    }
    axes <- .sci_panel_axes(fig)
    domain <- function(ref) fig$x$layout[[sub("^([xy])", "\\1axis", ref)]]$domain %||% c(0, 1)
    notes <- lapply(which(nzchar(titles)), function(i) {
        list(
            text = titles[[i]], x = domain(axes[[i]][1])[1], y = domain(axes[[i]][2])[2],
            xref = "paper", yref = "paper", xanchor = "left", yanchor = "bottom", showarrow = FALSE,
            align = "left", font = list(size = 13)
        )
    })
    fig$x$layout$annotations <- c(fig$x$layout$annotations, notes)
    fig
}


#' The axes of a figure's panels
#'
#' @param fig A built figure.
#' @return A list of `c(xaxis, yaxis)` pairs, in the order `subplot()` numbered
#'   the panels.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sci_panel_axes
#' @keywords internal
.sci_panel_axes <- function(fig) {
    unique(lapply(fig$x$data, function(tr) c(tr$xaxis %||% "x", tr$yaxis %||% "y")))
}


#' Default inputs for the pValueHistogram module
#'
#' @param data The test results.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_ph_defaults
#' @keywords internal
.ph_defaults <- function(data, defaults = NULL) {
    valid <- .p_like_cols(data)
    list(
        p.col = get_default(defaults, "p.col", .raw_p_col(data) %||% c(valid, "")[1], function(x) x %in% valid),
        split.by = get_default(defaults, "split.by", "", function(x) x %in% c("", names(data))),
        bins = get_default(defaults, "bins", 20, is.numeric),
        show.null = get_default(defaults, "show.null", TRUE, is.logical),
        lambda = get_default(defaults, "lambda", 0.5, is.numeric),
        alpha = get_default(defaults, "alpha", 0.05, is.numeric),
        fill = get_default(defaults, "fill", "#7BA0C4", is.character),
        null.color = get_default(defaults, "null.color", "#B2182B", is.character),
        ncol = get_default(defaults, "ncol", 2, is.numeric)
    )
}
