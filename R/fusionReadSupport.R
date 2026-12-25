#' Read support for a gene fusion across samples
#'
#' Horizontal grouped bars of a fusion's read support in every sample carrying
#' it: one row per sample, one bar per count column (junction reads, spanning
#' fragments, ...), each bar labelled with its value. It is the read-count
#' companion to the ProteinPaint view ([fusionView()]), which draws none, and
#' the plotly half of the fusionView module.
#'
#' Rows are drawn top to bottom in the order of `data`. A sample with more than
#' one row (two breakpoints of the same fusion, say) gets one bar group per
#' row, its later rows labelled `"<sample> (2)"`, `"<sample> (3)"` and so on.
#' Missing counts draw no bar.
#'
#' @param data A data frame of fusion calls, typically the rows of one fusion.
#' @param sample.col The column naming each row's sample.
#' @param count.cols Numeric columns to draw, one bar each.
#' @param colors Optional named vector of colours for the count columns.
#' @param show.values Logical; label each bar with its value.
#' @param highlight Optional label of a row to set in bold (the fusionView
#'   module bolds the row its ProteinPaint view draws).
#' @param xlab The value axis title.
#' @param main Optional plot title.
#'
#' @return A `plotly` object, with the plotted table (the row `label`, the
#'   sample and the counts) attached as attribute `"table"`.
#'
#' @import plotly
#' @seealso [fusionView()], [fusionViewServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_fusions)
#' bcr_abl <- example_fusions[example_fusions$fusion == "BCR::ABL1", ]
#' fusionReadSupport(bcr_abl, "sample", c("junction_reads", "spanning_frags"))
fusionReadSupport <- function(data, sample.col, count.cols, colors = NULL, show.values = TRUE, highlight = NULL,
                              xlab = "Read support", main = NULL) {
    data <- as.data.frame(data)
    if (!nz_value(sample.col) || !sample.col %in% names(data)) {
        stop("Choose a sample column.", call. = FALSE)
    }
    count.cols <- intersect(count.cols, names(data))
    count.cols <- count.cols[vapply(data[count.cols], is.numeric, logical(1))]
    if (length(count.cols) == 0) {
        stop("Choose at least one numeric count column.", call. = FALSE)
    }
    if (nrow(data) == 0) {
        stop("There are no calls to plot.", call. = FALSE)
    }

    labels <- .fusion_row_labels(data[[sample.col]])
    palette <- resolve_palette(
        count.cols, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors
    )

    fig <- plot_ly()
    for (col in count.cols) {
        # A missing count draws no bar; leaving it out spares plotly's warning.
        keep <- is.finite(data[[col]])
        values <- data[[col]][keep]
        args <- list(
            fig,
            type = "bar", orientation = "h", x = values, y = labels[keep], name = col,
            marker = list(color = palette[[col]]), cliponaxis = FALSE,
            hovertext = paste0(labels[keep], "<br>", col, ": ", .fusion_value_labels(values)),
            hoverinfo = "text"
        )
        if (isTRUE(show.values)) {
            args$text <- .fusion_value_labels(values)
            args$textposition <- "outside"
        }
        fig <- do.call(add_trace, args)
    }

    fig <- layout(
        fig,
        barmode = "group",
        title = list(text = main %||% ""),
        xaxis = list(title = list(text = xlab), rangemode = "tozero", zeroline = FALSE),
        yaxis = .fusion_label_axis(labels, highlight)
    )

    table <- data.frame(label = labels, sample = as.character(data[[sample.col]]), stringsAsFactors = FALSE)
    table <- cbind(table, data[count.cols])
    rownames(table) <- NULL
    attr(fig, "table") <- table
    fig
}


#' Unique row labels for the read-support bars
#'
#' @param samples The sample of each row.
#' @return The samples as character, a sample's second and later rows suffixed
#'   `" (2)"`, `" (3)"`, ...
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_row_labels
#' @keywords internal
.fusion_row_labels <- function(samples) {
    samples <- as.character(samples)
    samples[is.na(samples)] <- "NA"
    k <- stats::ave(seq_along(samples), samples, FUN = seq_along)
    ifelse(k > 1, paste0(samples, " (", k, ")"), samples)
}


#' Bar labels for counts
#'
#' @param x Numeric values.
#' @return Whole numbers as such, others to three significant digits, missing
#'   values as `""`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_value_labels
#' @keywords internal
.fusion_value_labels <- function(x) {
    out <- ifelse(
        is.finite(x) & abs(x - round(x)) < 1e-9,
        format(round(x), scientific = FALSE, trim = TRUE, big.mark = ","),
        vapply(x, function(v) format(signif(v, 3), scientific = FALSE, trim = TRUE), character(1))
    )
    out[is.na(x)] <- ""
    out
}


#' The category axis of the read-support bars
#'
#' Rows top to bottom in data order, with the highlighted one in bold.
#'
#' @param labels The row labels, in data order.
#' @param highlight The label to set in bold, or `NULL`.
#' @return A plotly axis list.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_label_axis
#' @keywords internal
.fusion_label_axis <- function(labels, highlight = NULL) {
    axis <- list(
        title = list(text = ""), type = "category", categoryorder = "array", categoryarray = rev(labels),
        automargin = TRUE
    )
    if (length(highlight) == 1 && !is.na(highlight) && highlight %in% labels) {
        axis$tickmode <- "array"
        axis$tickvals <- labels
        axis$ticktext <- ifelse(labels == highlight, paste0("<b>", labels, "</b>"), labels)
    }
    axis
}
