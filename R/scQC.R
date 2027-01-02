#' Per-cell quality control
#'
#' The library size, detected genes and mitochondrial share of each cell, with
#' the cells that lie too far from their sample's median marked for removal. The
#' cut-offs are those of `scuttle::isOutlier()` and `scrapper::quickRnaQc.se()`: a
#' number of median absolute deviations (MADs) from the median, set per sample.
#'
#' @details
#' A damaged cell has lost cytoplasmic RNA, so it has few counts and genes and a
#' high mitochondrial share. The metrics are checked accordingly:
#'
#' - Library size and detected genes are checked for low values, on the log
#'   scale, where they are close to symmetric. `flag.high` also marks high ones,
#'   which can be doublets but also large or active cells.
#' - Every other metric (mitochondrial or other percentages, a doublet score) is
#'   checked for high values, as it is.
#'
#' Library sizes and gene numbers have a log axis, so a cell with none is drawn at the
#' lowest value above zero; its hover text gives the true one. The scatter leaves out
#' a cut-off that differs between samples, which has no one place there.
#'
#' A cell is discarded when any metric marks it. `min.counts`, `min.features` and
#' `max.percent` replace the MAD-based cut-off of their metrics with a fixed one.
#'
#' The MAD rule assumes that most cells of a sample are intact. In a sample of
#' mostly damaged cells the median itself is off and few cells are marked, so
#' compare the samples' medians too. Cell types with little RNA (platelets,
#' neutrophils) or many mitochondria (cardiomyocytes) can be marked as a group;
#' check which cells go before discarding them.
#'
#' @param data A data frame with one row per cell, such as
#'   `scuttle::perCellQCMetrics()` returns, or an object whose cell metadata
#'   holds the metrics: a `SingleCellExperiment` after `scuttle::addPerCellQC()`
#'   or `scrapper::quickRnaQc.se()`, or a `Seurat` object. Without a library size
#'   there, a `SingleCellExperiment`'s metrics are computed from its counts.
#' @param metrics The metric columns to check. Default: the library size, the
#'   detected genes and the mitochondrial share, found by their usual names
#'   (scuttle, scrapper, Seurat, scanpy).
#' @param sample.by A column of samples, each with its own cut-offs, or `NULL`.
#' @param view `"violin"` for each metric's distribution per sample, or
#'   `"scatter"` for the first two metrics against each other, coloured by what
#'   marks each cell.
#' @param nmads The number of MADs from the median that marks a cell.
#' @param flag.high Logical; mark high library sizes and gene numbers too.
#' @param min.counts,min.features,max.percent Fixed cut-offs for the library
#'   size, the detected genes and the percentages, or `NULL` for the MAD rule.
#' @param points In the violin view, the cells drawn as points: `"flagged"`,
#'   `"all"` or `"none"`. At most 3,000 of each kind are drawn per metric, though
#'   all count.
#' @param colors Named colours of the samples (violin view) or of the reasons
#'   (scatter view), or `NULL`.
#' @param flag.color,cutoff.color Colours of the marked cells and the cut-offs in
#'   the violin view.
#' @param ncol The number of panel columns. Default: three, or one with more
#'   than eight samples.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per sample: its
#'   cells, and each metric's cut-off and marked cells. Attribute `"cells"` holds
#'   one row per cell with its metrics, whether to discard it, and why.
#'
#' @references McCarthy DJ et al. (2017). Scater: pre-processing, quality
#'   control, normalization and visualization of single-cell RNA-seq data in R.
#'   *Bioinformatics* 33, 1179-1186.
#'
#' @import plotly
#' @importFrom stats mad median
#' @seealso [scQCServer()], [barcodeRankPlot()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_cell_qc)
#' fig <- scQC(example_cell_qc, sample.by = "sample")
#' fig
#' attr(fig, "table")
#'
#' # The cells to keep.
#' cells <- attr(fig, "cells")
#' kept <- example_cell_qc[!cells$discard, ]
scQC <- function(data, metrics = NULL, sample.by = NULL, view = c("violin", "scatter"), nmads = 3,
                 flag.high = FALSE, min.counts = NULL, min.features = NULL, max.percent = NULL,
                 points = c("flagged", "all", "none"), colors = NULL, flag.color = "#D7191C",
                 cutoff.color = "#333333", ncol = NULL, main = NULL) {
    view <- match.arg(view)
    points <- match.arg(points)
    qc <- .qc_flag(
        data, metrics, sample.by, nmads, flag.high,
        fixed = list(counts = min.counts, features = min.features, percent = max.percent)
    )
    fig <- if (view == "violin") {
        .qc_violins(qc, points, colors, flag.color, cutoff.color, na_to_null(ncol))
    } else {
        .qc_scatter(qc, colors, cutoff.color)
    }
    fig <- layout(fig, title = list(text = main %||% ""))
    attr(fig, "table") <- qc$table
    attr(fig, "cells") <- qc$cells
    fig
}


#' Per-cell metrics as a data frame
#'
#' @param x As for [scQC()].
#' @param arg Argument name for error messages.
#' @return A data frame with one row per cell, its row names the cells'.
#'
#' @importFrom methods is slot
#' @importFrom Matrix colSums
#' @author Jared Andrews
#' @rdname INTERNAL_qc_frame
#' @keywords internal
.qc_frame <- function(x, arg = "data") {
    if (is.data.frame(x)) {
        return(as.data.frame(x))
    }
    if (methods::is(x, "Seurat")) {
        return(as.data.frame(methods::slot(x, "meta.data")))
    }
    if (methods::is(x, "DataFrame")) {
        return(as.data.frame(x, optional = TRUE))
    }
    if (!methods::is(x, "SummarizedExperiment")) {
        stop("'", arg, "' must be a data frame of per-cell metrics, or a SingleCellExperiment or Seurat object.",
            call. = FALSE)
    }
    meta <- .se_coldata(x)
    if (is.null(colnames(x))) rownames(meta) <- NULL
    if (any(.qc_kind(names(meta)) == "counts") || !"counts" %in% .se_assays(x)) {
        return(meta)
    }
    counts <- SummarizedExperiment::assay(x, "counts")
    own <- data.frame(sum = colSums(counts), detected = colSums(counts > 0))
    mito <- grepl("^mt-", rownames(x) %||% character(0), ignore.case = TRUE)
    if (any(mito)) own$subsets_Mito_percent <- 100 * colSums(counts[mito, , drop = FALSE]) / own$sum
    cbind(meta, own[setdiff(names(own), names(meta))])
}


#' What kind of metric a column is, by its name
#'
#' @param cols Column names.
#' @return `"counts"`, `"features"`, `"percent"` or `"other"` for each.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_kind
#' @keywords internal
.qc_kind <- function(cols) {
    is <- function(pattern) grepl(pattern, cols, ignore.case = TRUE)
    kind <- rep("other", length(cols))
    kind[is("percent|pct|frac|ratio|prop")] <- "percent"
    kind[is("^(detected|n_?features?(_|$)|n_?genes?(_|$)|genes_detected$)")] <- "features"
    kind[is("^(sum|total|n_?counts?|total_counts|n_?umis?|lib(rary)?[._]?size)$|^ncount_")] <- "counts"
    kind
}


#' The default metrics
#'
#' @param data A data frame.
#' @return Up to three columns: the first library size, the first number of
#'   detected genes and the first mitochondrial share.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_default_metrics
#' @keywords internal
.qc_default_metrics <- function(data) {
    cols <- .qc_metric_cols(data)
    kind <- .qc_kind(cols)
    mito <- cols[kind == "percent" & grepl("mito|mt", cols, ignore.case = TRUE)]
    unlist(lapply(list(cols[kind == "counts"], cols[kind == "features"], mito), utils::head, 1))
}


#' @rdname INTERNAL_qc_default_metrics
.qc_metric_cols <- function(data) {
    names(data)[vapply(data, is.numeric, logical(1))]
}


#' Readable names of metric columns
#'
#' @param cols Column names.
#' @return Labels, unique.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_labels
#' @keywords internal
.qc_labels <- function(cols) {
    kind <- .qc_kind(cols)
    out <- cols
    out[kind == "counts"] <- "Library size"
    out[kind == "features"] <- "Detected genes"
    mito <- kind == "percent" & grepl("mito|mt", cols, ignore.case = TRUE)
    out[mito] <- "Mitochondrial share"
    clash <- out %in% out[duplicated(out)]
    out[clash] <- cols[clash]
    out
}


#' Mark the cells to discard
#'
#' @param data,metrics,sample.by,nmads,flag.high As for [scQC()].
#' @param fixed A list of fixed cut-offs, `counts`, `features` and `percent`.
#' @return A list with `values` (cells by metrics), `kind`, `labels`, `sample` (a
#'   factor), `flags` (cells by metrics), `limits` (a data frame of `metric`,
#'   `sample`, `side`, `value`), `status` (a factor of what marks each cell),
#'   `table` and `cells`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_flag
#' @keywords internal
.qc_flag <- function(data, metrics = NULL, sample.by = NULL, nmads = 3, flag.high = FALSE, fixed = list()) {
    data <- .qc_frame(data)
    metrics <- unique(metrics[nzchar(metrics)])
    if (!length(metrics)) metrics <- .qc_default_metrics(data)
    if (!length(metrics)) {
        stop("No quality metrics were found; choose numeric columns such as the library size.", call. = FALSE)
    }
    bad <- setdiff(metrics, .qc_metric_cols(data))
    if (length(bad)) stop("Not numeric columns of the data: ", paste(bad, collapse = ", "), ".", call. = FALSE)
    if (!nrow(data)) stop("There are no cells to plot.", call. = FALSE)
    nmads <- na_to_null(nmads) %||% 3

    sample <- if (nz_value(sample.by) && sample.by %in% names(data)) {
        .sample_factor(data[[sample.by]], keep.na = TRUE)
    } else {
        factor(rep("All cells", nrow(data)))
    }

    values <- as.matrix(data[metrics])
    kind <- .qc_kind(metrics)
    labels <- .qc_labels(metrics)
    flags <- matrix(FALSE, nrow(values), ncol(values), dimnames = list(NULL, labels))
    limits <- list()
    for (j in seq_along(metrics)) {
        size <- kind[j] %in% c("counts", "features")
        cut <- na_to_null(fixed[[kind[j]]])
        for (s in levels(sample)) {
            i <- which(sample == s)
            at <- .qc_limits(values[i, j], nmads, log = size, low = size, high = !size || isTRUE(flag.high))
            if (!is.null(cut)) at[[if (size) "low" else "high"]] <- cut
            flags[i, j] <- values[i, j] < at[["low"]] | values[i, j] > at[["high"]]
            keep <- is.finite(at)
            limits[[length(limits) + 1]] <- data.frame(
                metric = rep(j, sum(keep)), sample = rep(s, sum(keep)), side = names(at)[keep], value = at[keep]
            )
        }
    }
    flags[is.na(flags)] <- FALSE
    limits <- do.call(rbind, limits)

    marks <- rowSums(flags)
    status <- ifelse(marks == 0, "Kept", ifelse(marks > 1, "Several", labels[max.col(flags, ties.method = "first")]))
    status <- factor(status, levels = c("Kept", labels, "Several"))

    cells <- data.frame(cell = rownames(data), sample = sample, data[metrics], discard = marks > 0,
        reason = apply(flags, 1, function(f) paste(labels[f], collapse = "; ")), check.names = FALSE,
        row.names = NULL)
    list(
        values = values, metrics = metrics, kind = kind, labels = labels, sample = sample, flags = flags,
        limits = limits, status = status, table = .qc_table(values, metrics, sample, flags, limits), cells = cells
    )
}


#' Cut-offs a number of MADs from the median
#'
#' @param x One sample's values of a metric.
#' @param nmads The number of MADs.
#' @param log Logical; work on the log scale.
#' @param low,high Logical; whether low and high values are marked.
#' @return `c(low =, high =)`, infinite on a side that is not checked.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_limits
#' @keywords internal
.qc_limits <- function(x, nmads = 3, log = FALSE, low = TRUE, high = TRUE) {
    x <- x[!is.na(x)]
    if (!length(x)) {
        return(c(low = -Inf, high = Inf))
    }
    if (log) x <- log2(x)
    mid <- median(x)
    reach <- nmads * mad(x, center = mid)
    at <- c(low = mid - reach, high = mid + reach)
    if (log) at <- 2^at
    if (!low) at[["low"]] <- -Inf
    if (!high) at[["high"]] <- Inf
    at
}


#' @rdname INTERNAL_qc_flag
#' @param values,sample,flags,limits Parts of the result.
.qc_table <- function(values, metrics, sample, flags, limits) {
    out <- data.frame(sample = levels(sample), cells = as.vector(table(sample)), stringsAsFactors = FALSE)
    count <- function(x) as.vector(tapply(x, sample, sum))
    for (j in seq_along(metrics)) {
        out[[paste0(metrics[j], ".median")]] <- as.vector(tapply(values[, j], sample, median, na.rm = TRUE))
        for (side in c("low", "high")) {
            l <- limits[limits$metric == j & limits$side == side, ]
            if (nrow(l)) out[[paste0(metrics[j], ".", side, ".cutoff")]] <- l$value[match(out$sample, l$sample)]
        }
        out[[paste0(metrics[j], ".marked")]] <- count(flags[, j])
    }
    out$discarded <- count(rowSums(flags) > 0)
    out$percent.discarded <- 100 * out$discarded / out$cells
    out
}


#' The outline of a violin
#'
#' Drawn from the density of all the cells, so the browser gets a few hundred
#' points rather than every cell.
#'
#' @param v Values, on the scale of the axis.
#' @param at The violin's position.
#' @param width Half its greatest width.
#' @return A list of `x` and `y`, or `NULL` when the values do not vary.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_violin_outline
#' @keywords internal
.violin_outline <- function(v, at, width = 0.42) {
    v <- v[is.finite(v)]
    if (length(unique(v)) < 2) {
        return(NULL)
    }
    d <- stats::density(v, from = min(v), to = max(v), n = 128)
    w <- width * d$y / max(d$y)
    list(x = c(at - w, rev(at + w), at - w[1]), y = c(d$x, rev(d$x), d$x[1]))
}


#' Draw the views of scQC
#'
#' @param qc A [.qc_flag()] result.
#' @param points,colors,flag.color,cutoff.color,ncol As for [scQC()].
#' @return A `plotly` figure.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_qc_views
#' @keywords internal
.qc_violins <- function(qc, points, colors, flag.color, cutoff.color, ncol) {
    samples <- levels(qc$sample)
    palette <- resolve_palette(
        samples, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors
    )
    number <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
    place <- as.integer(qc$sample)
    jitter <- with_stable_seed(stats::runif(length(place), -0.3, 0.3))
    first_flagged <- which(colSums(qc$flags) > 0)[1]

    panels <- lapply(seq_along(qc$metrics), function(j) {
        log <- qc$kind[j] %in% c("counts", "features")
        v <- .qc_drawn(qc, j)
        limits <- qc$limits[qc$limits$metric == j, ]
        flagged <- qc$flags[, j]
        fig <- plot_ly()
        for (s in seq_along(samples)) {
            x <- v[place == s]
            shape <- .violin_outline(if (log) log10(x) else x, s)
            if (is.null(shape)) next
            own <- limits[limits$sample == samples[s], ]
            text <- paste(c(
                sprintf("<b>%s</b>: %s cells", samples[s], number(length(x))),
                sprintf("median %s", number(signif(median(qc$values[place == s, j], na.rm = TRUE), 4))),
                sprintf("%s cut-off %s", own$side, number(signif(own$value, 4))),
                sprintf("%s marked", number(sum(flagged[place == s])))
            ), collapse = "<br>")
            fig <- add_trace(fig,
                type = "scatter", mode = "lines", x = shape$x, y = if (log) 10^shape$y else shape$y,
                fill = "toself", fillcolor = palette[[samples[s]]], line = list(color = "#4D4D4D", width = 0.8),
                hoveron = "fills", hoverinfo = "text", text = text, name = samples[s], showlegend = FALSE,
                inherit = FALSE
            )
            mid <- median(x, na.rm = TRUE)
            fig <- add_trace(fig,
                type = "scatter", mode = "lines", x = s + c(-0.13, 0.13), y = c(mid, mid),
                line = list(color = "#FFFFFF", width = 2.5), hoverinfo = "skip", showlegend = FALSE, inherit = FALSE
            )
        }
        drawn <- list(
            if (points == "all") list(i = which(!flagged), name = "Kept", color = "#7F7F7F", size = 3),
            if (points != "none") list(i = which(flagged), name = "Marked cell", color = flag.color, size = 4)
        )
        for (p in Filter(function(p) length(p$i) > 0, drawn)) {
            i <- .some_points(p$i)
            fig <- add_trace(fig,
                type = "scatter", mode = "markers", x = place[i] + jitter[i], y = v[i],
                marker = list(color = p$color, size = p$size, opacity = 0.7), name = p$name, legendgroup = p$name,
                showlegend = j == (if (p$name == "Kept") 1 else first_flagged),
                hoverinfo = "text", hovertext = sprintf("%s<br>%s: %s", qc$cells$cell[i], qc$metrics[j],
                    number(signif(qc$values[i, j], 4))), inherit = FALSE
            )
        }
        if (nrow(limits)) {
            at <- match(limits$sample, samples)
            fig <- add_trace(fig,
                type = "scatter", mode = "lines", x = as.vector(rbind(at - 0.45, at + 0.45, NA)),
                y = as.vector(rbind(limits$value, limits$value, NA)), name = "Cut-off", legendgroup = "Cut-off",
                line = list(color = cutoff.color, width = 1.8, dash = "dash"), showlegend = j == 1,
                hoverinfo = "skip", inherit = FALSE
            )
        }
        layout(fig,
            xaxis = list(
                tickmode = "array", tickvals = seq_along(samples), ticktext = samples, title = list(text = ""),
                range = c(0.4, length(samples) + 0.6), zeroline = FALSE
            ),
            yaxis = .qc_axis(qc, j)
        )
    })
    titles <- sprintf("%s<br>%s marked", qc$labels, number(colSums(qc$flags)))
    ncol <- ncol %||% (if (length(samples) > 8) 1 else 3)
    .sci_panel_grid(.count_stacked(panels, ncol), ncol = ncol, titles = titles)
}


#' @rdname INTERNAL_qc_views
.qc_scatter <- function(qc, colors, cutoff.color) {
    if (length(qc$metrics) < 2) stop("The scatter needs two metrics.", call. = FALSE)
    status <- droplevels(qc$status)
    palette <- .qc_status_colors(levels(qc$status), colors)
    shown <- vapply(1:2, function(j) {
        paste0(qc$metrics[j], ": ", format(signif(qc$values[, j], 4), big.mark = ",", scientific = FALSE, trim = TRUE))
    }, character(nrow(qc$values)))
    hover <- sprintf("%s<br>%s<br>%s<br>%s<br>%s", qc$cells$cell, qc$sample, matrix(shown, ncol = 2)[, 1],
        matrix(shown, ncol = 2)[, 2], ifelse(qc$cells$discard, paste("Marked:", qc$cells$reason), "Kept"))
    drawn <- cbind(.qc_drawn(qc, 1), .qc_drawn(qc, 2))
    fig <- plot_ly()
    for (s in levels(status)) {
        i <- which(status == s)
        fig <- add_trace(fig,
            type = if (nrow(qc$values) > 5000) "scattergl" else "scatter", mode = "markers",
            x = drawn[i, 1], y = drawn[i, 2],
            name = sprintf("%s (%s)", s, format(length(i), big.mark = ",", scientific = FALSE)),
            marker = list(color = palette[[s]], size = 5, opacity = 0.75), hoverinfo = "text", hovertext = hover[i],
            showlegend = TRUE, inherit = FALSE
        )
    }
    # A cut-off the samples do not share has no one place on the plot.
    lines <- lapply(1:2, function(j) {
        l <- unique(qc$limits[qc$limits$metric == j, c("side", "value")])
        l <- l[!l$side %in% l$side[duplicated(l$side)], ]
        # plotly places a shape on a log axis by its value, not the value's log.
        lapply(l$value, function(at) {
            line <- list(type = "line", line = list(color = cutoff.color, width = 1.5, dash = "dash"))
            if (j == 1) {
                c(line, list(x0 = at, x1 = at, y0 = 0, y1 = 1, xref = "x", yref = "y domain"))
            } else {
                c(line, list(x0 = 0, x1 = 1, y0 = at, y1 = at, xref = "x domain", yref = "y"))
            }
        })
    })
    layout(fig, xaxis = .qc_axis(qc, 1), yaxis = .qc_axis(qc, 2), shapes = unlist(lines, recursive = FALSE))
}


#' Where a metric's cells are drawn
#'
#' @param qc A [.qc_flag()] result.
#' @param j Which metric.
#' @return Its values. A log axis has no place for zero, so there a cell without
#'   counts goes to the lowest value above it.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_drawn
#' @keywords internal
.qc_drawn <- function(qc, j) {
    v <- qc$values[, j]
    if (qc$kind[j] %in% c("counts", "features") && any(v > 0, na.rm = TRUE)) {
        v[v %in% 0] <- min(v[v > 0], na.rm = TRUE)
    }
    v
}


#' The axis of a metric
#'
#' A log axis is labelled at 1, 2 and 5 times each power of ten.
#'
#' @param qc A [.qc_flag()] result.
#' @param j Which metric.
#' @return A list for [plotly::layout()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_axis
#' @keywords internal
.qc_axis <- function(qc, j) {
    out <- list(title = list(text = qc$metrics[j]), zeroline = FALSE, type = "linear", exponentformat = "none")
    v <- qc$values[, j]
    v <- v[v > 0 & is.finite(v)]
    if (!qc$kind[j] %in% c("counts", "features") || !length(v)) {
        return(out)
    }
    out$type <- "log"
    powers <- 10^seq(floor(log10(min(v))), ceiling(log10(max(v))))
    at <- if (length(powers) > 5) powers else sort(as.vector(outer(c(1, 2, 5), powers)))
    out[c("tickmode", "tickvals")] <- list("array", at)
    out$ticktext <- format(at, big.mark = ",", trim = TRUE, scientific = FALSE, drop0trailing = TRUE)
    out
}


#' Colours of the reasons a cell is marked for
#'
#' @param status The reasons, `"Kept"` first.
#' @param colors Named colours that win, or `NULL`.
#' @return Named colours.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_status_colors
#' @keywords internal
.qc_status_colors <- function(status, colors = NULL) {
    own <- c("#C8C8C8", "#E69F00", "#009E73", "#D7191C", "#0072B2", "#CC79A7", "#8C564B")
    out <- stats::setNames(rep_len(own, length(status)), status)
    out[["Several"]] <- "#000000"
    set <- intersect(names(colors), status)
    out[set] <- unlist(colors[set])
    out
}


.qc_views <- c("Distribution per sample" = "violin", "Library size and genes" = "scatter")
.qc_points <- c("Marked cells" = "flagged", "All cells" = "all", "None" = "none")


#' Add the scQC module's own shared-tab defaults to the user's
#'
#' Side by side, the names of more than a few samples need slanted labels. UI and
#' server both start from these.
#'
#' @param data A data frame, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The combined defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_base_defaults
#' @keywords internal
.qc_base_defaults <- function(data, defaults = NULL) {
    if (is.null(data)) {
        return(as.list(defaults))
    }
    d <- .qc_defaults(data, defaults)
    samples <- if (nz_value(d$sample.by)) unique(as.character(data[[d$sample.by]])) else ""
    crowded <- d$view == "violin" && sum(nchar(samples) + 2) > 24
    utils::modifyList(list(axis.tickangle.x = if (crowded) -45 else 0), as.list(defaults))
}


#' Default inputs for the scQC module
#'
#' @param data A [.qc_frame()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_qc_defaults
#' @keywords internal
.qc_defaults <- function(data, defaults = NULL) {
    cols <- .qc_metric_cols(data)
    discrete <- .sci_discrete_cols(data)
    likely <- grep("^(sample|orig\\.ident|batch|donor)", discrete, value = TRUE, ignore.case = TRUE)
    blank_or_number <- function(x) is.na(x) || is.numeric(x)
    list(
        metrics = get_default(defaults, "metrics", .qc_default_metrics(data), function(x) all(x %in% cols)),
        sample.by = get_default(defaults, "sample.by", c(likely, "")[1], function(x) x %in% c("", names(data))),
        view = get_default(defaults, "view", "violin", function(x) x %in% .qc_views),
        nmads = get_default(defaults, "nmads", 3, is.numeric),
        flag.high = get_default(defaults, "flag.high", FALSE, is.logical),
        min.counts = get_default(defaults, "min.counts", NA, blank_or_number),
        min.features = get_default(defaults, "min.features", NA, blank_or_number),
        max.percent = get_default(defaults, "max.percent", NA, blank_or_number),
        points = get_default(defaults, "points", "flagged", function(x) x %in% .qc_points),
        flag.color = get_default(defaults, "flag.color", "#D7191C", is.character),
        cutoff.color = get_default(defaults, "cutoff.color", "#333333", is.character),
        ncol = get_default(defaults, "ncol", NA, blank_or_number)
    )
}
