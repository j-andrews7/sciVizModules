#' Default UI values for the volcano plot module
#'
#' Computes the volcano-specific defaults handed to both the volcano UI and the
#' underlying [VizModules::dittoViz_scatterPlotServer()]: the effect-size column
#' on the x-axis, the significance column on the y-axis (drawn as -log10), the
#' auto-generated `group` colouring, and the significance / fold-change
#' thresholds. Sharing this between the UI and server keeps the initial state and
#' the reset state identical.
#'
#' User-supplied `defaults` take precedence over the auto-detected values.
#'
#' @param data A differential-expression results data frame.
#' @param defaults An optional named list of user overrides.
#' @return A named list of scatter plot module defaults.
#'
#' @author Jacob Martin
#' @rdname INTERNAL_volcano_defaults
#' @keywords internal
.volcano_defaults <- function(data, defaults = NULL) {
    if (is.null(defaults)) defaults <- list()

    if (!is.null(data)) {
        defaults$x.by <- .de_column(data, defaults, "x.by", .de_lfc_names,
            "an effect size column (e.g. 'log2FoldChange', 'logFC', 'LFC')")
        defaults$y.by <- .de_column(data, defaults, "y.by", .de_p_names,
            "a significance column (e.g. 'padj', 'FDR', 'adj.P.Val')")
    }
    if (!"y.adj.fxn" %in% names(defaults)) defaults$y.adj.fxn <- "neg_log10"

    .de_scatter_defaults(data, defaults)
}
