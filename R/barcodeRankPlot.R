#' Barcode rank plot
#'
#' The total count of every droplet barcode against its rank, the plot that
#' separates cells from empty droplets, with the knee and inflection points and
#' the barcodes called as cells.
#'
#' @details
#' The curve of a good run has a plateau of cells, a steep drop, and a lower
#' plateau of droplets holding only ambient RNA. The knee is where the drop
#' starts, and the inflection where it is steepest. They are found as
#' `DropletUtils::barcodeRanks()` (1.34) finds them.
#'
#' - **No clear drop**: cells and ambient RNA overlap, from a clogged run, much
#'   free RNA or few cells.
#' - **Cells called below the knee**: `DropletUtils::emptyDrops()` keeps barcodes
#'   with few counts whose profile differs from the ambient one. These may be
#'   small cells or damaged ones, so check them with [scQC()].
#'
#' Start from the unfiltered counts (`raw_feature_bc_matrix` of Cell Ranger). In
#' the filtered counts the empty droplets are gone, and so is the drop.
#'
#' @param data One row per barcode with its total count: the result of
#'   `DropletUtils::emptyDrops()` or `barcodeRanks()`, or another data frame. A
#'   numeric vector of totals, an unfiltered count matrix (sparse or dense) and a
#'   `SingleCellExperiment` of one are accepted too.
#' @param total.by The column of total counts. Default: found by its usual names.
#' @param sample.by A column of samples, drawn as one curve each, or `NULL`.
#' @param call.by A column that tells cells from empty droplets, or `NULL`: a
#'   false discovery rate, as in `emptyDrops()`, or `TRUE` for cells.
#' @param fdr The false discovery rate up to which a barcode counts as a cell.
#' @param lower Barcodes with this count or less are left out of the search for
#'   the knee and inflection points.
#' @param show.knee,show.inflection Logical; mark the points.
#' @param colors Named colours of the samples, or `NULL`.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per sample: its
#'   barcodes, those called as cells and their median count, the knee and
#'   inflection points and the barcodes at or above each.
#'
#' @references Lun ATL et al. (2019). EmptyDrops: distinguishing cells from empty
#'   droplets in droplet-based single-cell RNA sequencing data. *Genome Biology*
#'   20, 63.
#'
#' @import plotly
#' @seealso [barcodeRankPlotServer()], [scQC()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_droplets)
#' fig <- barcodeRankPlot(example_droplets, sample.by = "sample", call.by = "FDR")
#' fig
#' attr(fig, "table")
barcodeRankPlot <- function(data, total.by = NULL, sample.by = NULL, call.by = NULL, fdr = 0.01, lower = 100,
                            show.knee = TRUE, show.inflection = TRUE, colors = NULL, main = NULL) {
    data <- .barcode_frame(data)
    total.by <- if (nz_value(total.by)) total.by else .barcode_total_col(data)
    if (is.null(total.by) || !is.numeric(data[[total.by]])) {
        stop("No column of total counts was found; choose one.", call. = FALSE)
    }
    total <- data[[total.by]]
    called <- .barcode_calls(data, call.by, na_to_null(fdr) %||% 0.01)
    sample <- if (nz_value(sample.by) && sample.by %in% names(data)) {
        .sample_factor(data[[sample.by]])
    } else {
        factor(rep("All barcodes", length(total)))
    }
    ok <- !is.na(total) & !is.na(sample)
    if (!any(total[ok] > 0)) stop("There are no barcodes with counts to plot.", call. = FALSE)
    lower <- na_to_null(lower) %||% 100

    samples <- levels(droplevels(sample[ok]))
    palette <- resolve_palette(
        samples, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors
    )
    number <- function(x) format(round(x), big.mark = ",", scientific = FALSE, trim = TRUE)
    parts <- lapply(samples, function(s) {
        i <- which(ok & sample == s)
        calls <- if (!is.null(called)) called[i]
        list(
            curve = .barcode_curve(total[i], calls), points = .barcode_knee(total[i], lower),
            total = total[i], calls = calls
        )
    })
    names(parts) <- samples

    fig <- plot_ly()
    for (s in samples) {
        p <- parts[[s]]
        curve <- p$curve
        label <- if (is.null(p$calls)) s else sprintf("%s: %s cells", s, number(sum(p$calls)))
        hover <- sprintf("<b>%s</b><br>count %s<br>rank %s", s, number(curve$total), number(curve$rank))
        if (!is.null(p$calls)) {
            hover <- sprintf("%s<br>%s of %s barcodes with this count are cells", hover, number(curve$cells),
                number(curve$n))
        }
        fig <- add_trace(fig,
            type = "scatter", mode = "lines", x = curve$rank, y = curve$total, name = label, legendgroup = s,
            line = list(color = palette[[s]], width = 1.5), hoverinfo = "text", hovertext = hover,
            showlegend = is.null(p$calls), inherit = FALSE
        )
        some <- which(curve$cells > 0)
        if (length(some)) {
            # Paler where only some of the barcodes with that count are cells.
            fig <- add_trace(fig,
                type = "scatter", mode = "markers", x = curve$rank[some], y = curve$total[some], name = label,
                legendgroup = s, marker = list(
                    color = palette[[s]], size = 7, opacity = I(0.15 + 0.85 * (curve$cells / curve$n)[some])
                ), hoverinfo = "text", hovertext = hover[some], showlegend = TRUE, inherit = FALSE
            )
        }
    }
    marks <- list(knee = "diamond", inflection = "triangle-down")[c(isTRUE(show.knee), isTRUE(show.inflection))]
    for (m in names(marks)) {
        at <- vapply(parts, function(p) p$points[[m]], numeric(1))
        above <- vapply(names(parts), function(s) sum(parts[[s]]$total >= at[[s]]), numeric(1))
        for (s in names(at)[is.finite(at)]) {
            fig <- add_trace(fig,
                type = "scatter", mode = "lines", x = c(1, above[[s]]), y = c(at[[s]], at[[s]]), hoverinfo = "skip",
                line = list(color = palette[[s]], width = 1, dash = if (m == "knee") "dash" else "dot"),
                legendgroup = m, showlegend = FALSE, inherit = FALSE
            )
        }
        drawn <- names(at)[is.finite(at)]
        if (!length(drawn)) next
        fig <- add_trace(fig,
            type = "scatter", mode = "markers", x = unname(above[drawn]), y = unname(at[drawn]),
            name = c(knee = "Knee", inflection = "Inflection")[[m]], legendgroup = m,
            marker = list(
                symbol = marks[[m]], size = 11, color = unname(unlist(palette[drawn])),
                line = list(color = "#000000", width = 1.2)
            ),
            hoverinfo = "text", hovertext = sprintf("<b>%s, %s</b><br>count %s<br>%s barcodes at or above", drawn, m,
                number(at[drawn]), number(above[drawn])),
            showlegend = TRUE, inherit = FALSE
        )
    }
    fig <- layout(fig,
        title = list(text = main %||% ""),
        xaxis = list(title = list(text = "Barcode rank"), type = "log", zeroline = FALSE, dtick = 1,
            exponentformat = "power"),
        yaxis = list(title = list(text = "Total count"), type = "log", zeroline = FALSE, dtick = 1,
            exponentformat = "power")
    )
    attr(fig, "table") <- do.call(rbind, lapply(samples, function(s) {
        p <- parts[[s]]
        data.frame(
            sample = s, barcodes = length(p$total),
            cells = if (is.null(p$calls)) NA_integer_ else sum(p$calls),
            median.count.in.cells = if (any(p$calls)) stats::median(p$total[p$calls]) else NA_real_,
            knee = p$points[["knee"]], at.or.above.knee = sum(p$total >= p$points[["knee"]]),
            inflection = p$points[["inflection"]], at.or.above.inflection = sum(p$total >= p$points[["inflection"]]),
            stringsAsFactors = FALSE
        )
    }))
    fig
}


#' Barcodes as a data frame
#'
#' @param x As for [barcodeRankPlot()].
#' @param arg Argument name for error messages.
#' @return A data frame with one row per barcode.
#'
#' @importFrom methods is
#' @importFrom Matrix colSums
#' @author Jared Andrews
#' @rdname INTERNAL_barcode_frame
#' @keywords internal
.barcode_frame <- function(x, arg = "data") {
    if (is.data.frame(x)) {
        return(as.data.frame(x))
    }
    if (methods::is(x, "DataFrame")) {
        return(as.data.frame(x, optional = TRUE))
    }
    if (is.numeric(x) && is.null(dim(x))) {
        return(data.frame(total = as.vector(x)))
    }
    meta <- NULL
    if (methods::is(x, "SummarizedExperiment")) {
        meta <- .se_coldata(x)
        if (is.null(colnames(x))) rownames(meta) <- NULL
        x <- .se_assay(x)
    }
    if (length(dim(x)) != 2) {
        stop("'", arg, "' must be a data frame of barcodes, their total counts, a count matrix or a ",
            "SingleCellExperiment.", call. = FALSE)
    }
    out <- data.frame(total = unname(colSums(x)))
    if (length(meta)) out <- cbind(out, meta[setdiff(names(meta), "total")])
    out
}


#' Find the columns of a barcode table
#'
#' @param data A data frame.
#' @return A column name, or `NULL`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_barcode_total_col
#' @keywords internal
.barcode_total_col <- function(data) {
    .detect_column(data, c("Total", "total", "sum", "nCount_RNA", "total_counts", "nUMI", "umi", "count"),
        numeric = TRUE)
}


#' @rdname INTERNAL_barcode_total_col
.barcode_call_cols <- function(data) {
    p <- .p_like_cols(data)
    # `Limited` in emptyDrops() output is about the precision of the p-value.
    c(setdiff(names(data)[vapply(data, is.logical, logical(1))], "Limited"), p[!p %in% c("PValue", "p.value")])
}


#' Which barcodes are cells
#'
#' @param data,call.by,fdr As for [barcodeRankPlot()].
#' @return A logical vector without missing values, or `NULL` with no `call.by`.
#'   Barcodes `emptyDrops()` did not test have no rate, and are not cells.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_barcode_calls
#' @keywords internal
.barcode_calls <- function(data, call.by = NULL, fdr = 0.01) {
    if (!nz_value(call.by) || !call.by %in% names(data)) {
        return(NULL)
    }
    x <- data[[call.by]]
    if (!is.numeric(x) && !is.logical(x)) {
        stop("'", call.by, "' is neither a false discovery rate nor TRUE and FALSE.", call. = FALSE)
    }
    out <- if (is.logical(x)) x else x <= fdr
    out %in% TRUE
}


#' A sample's barcode rank curve
#'
#' @param total Total counts.
#' @param calls Which are cells, or `NULL`.
#' @return A data frame with one row per distinct count, highest first: `total`,
#'   `rank` (the mean rank of its barcodes), `n` barcodes and `cells` among them.
#'   Rows that would fall on the same spot of the plot are dropped, except where
#'   cells and empty droplets meet.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_barcode_curve
#' @keywords internal
.barcode_curve <- function(total, calls = NULL) {
    if (is.null(calls)) calls <- rep(FALSE, length(total))
    calls <- calls[total > 0]
    total <- total[total > 0]
    ord <- order(total, decreasing = TRUE)
    runs <- rle(total[ord])
    n <- runs$lengths
    end <- cumsum(n)
    cells <- diff(c(0, cumsum(calls[ord])[end]))
    out <- data.frame(total = runs$values, rank = end - (n - 1) / 2, n = n, cells = cells)
    spot <- paste(round(300 * log10(out$total)), round(300 * log10(out$rank)))
    out[!duplicated(spot) | (out$cells > 0 & out$cells < out$n), , drop = FALSE]
}


#' Knee and inflection points of a barcode rank curve
#'
#' The method of `DropletUtils::barcodeRanks()`: a window of one unit of length
#' slides along the log-log curve. The inflection lies in the steepest window
#' before the first one that bends upwards, and the knee in the window before it
#' whose ends are closest together, which is where the curve turns most.
#'
#' @param total Total counts.
#' @param lower,exclude.from Counts up to `lower`, and the first `exclude.from`
#'   barcodes, are left out.
#' @param window The window's length.
#' @param gradient The slope below which a window that bends upwards ends the
#'   search.
#' @return `c(knee =, inflection =)`, missing with fewer than two distinct counts
#'   to search.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_barcode_knee
#' @keywords internal
.barcode_knee <- function(total, lower = 100, exclude.from = 50, window = 1, gradient = -1) {
    runs <- rle(sort(total, decreasing = TRUE))
    rank <- cumsum(runs$lengths) - (runs$lengths - 1) / 2
    keep <- runs$values > lower & rank > exclude.from
    if (sum(keep) < 2) {
        return(c(knee = NA_real_, inflection = NA_real_))
    }
    y <- log10(runs$values[keep])
    x <- log10(rank[keep])
    along <- cumsum(c(0, sqrt(diff(x)^2 + diff(y)^2)))
    start <- which(along + window <= along[length(along)])
    if (!length(start)) {
        return(c(knee = 10^y[length(y)], inflection = 10^y[length(y)]))
    }
    place <- function(at) {
        list(x = stats::approx(along, x, at, ties = "ordered")$y, y = stats::approx(along, y, at, ties = "ordered")$y)
    }
    end <- place(along[start] + window)
    mid <- place(along[start] + window / 2)
    slope <- (end$y - y[start]) / (end$x - x[start])
    above <- mid$y > slope * (mid$x - end$x) + end$y
    gap <- sqrt((x[start] - end$x)^2 + (y[start] - end$y)^2)

    elbow <- which(!above & slope < gradient)[1]
    if (is.na(elbow)) {
        steepest <- which.min(slope)
        knees <- which(above)
    } else {
        steepest <- which.min(slope[seq_len(findInterval(mid$x[elbow], x[start]))])
        knees <- which(above[seq_len(elbow)])
    }
    knee <- if (length(knees)) knees[which.min(gap[knees])] else steepest
    c(knee = 10^mid$y[knee], inflection = 10^mid$y[steepest])
}


#' Default inputs for the barcodeRankPlot module
#'
#' @param data A [.barcode_frame()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_br_defaults
#' @keywords internal
.br_defaults <- function(data, defaults = NULL) {
    numeric <- .qc_metric_cols(data)
    calls <- .barcode_call_cols(data)
    likely <- grep("^sample", .sci_discrete_cols(data), value = TRUE, ignore.case = TRUE)
    list(
        total.by = get_default(defaults, "total.by", .barcode_total_col(data) %||% c(numeric, "")[1],
            function(x) x %in% numeric),
        sample.by = get_default(defaults, "sample.by", c(likely, "")[1], function(x) x %in% c("", names(data))),
        call.by = get_default(defaults, "call.by", c(intersect("FDR", calls), "")[1], function(x) x %in% c("", calls)),
        fdr = get_default(defaults, "fdr", 0.01, is.numeric),
        lower = get_default(defaults, "lower", 100, is.numeric),
        show.knee = get_default(defaults, "show.knee", TRUE, is.logical),
        show.inflection = get_default(defaults, "show.inflection", TRUE, is.logical)
    )
}
