#' Default UI values for the MA plot module
#'
#' Computes the MA-specific defaults shared by the MA UI and the underlying
#' [VizModules::dittoViz_scatterPlotServer()]: mean abundance on the x-axis (on a
#' log10 scale for DESeq2's `baseMean`), log fold change on the y-axis, the
#' significance column used for grouping, the auto-generated `group` colouring,
#' and the significance / fold-change thresholds. Sharing this between the UI and
#' server keeps the initial state and the reset state identical.
#'
#' User-supplied `defaults` take precedence over the auto-detected values.
#'
#' @param data A differential-expression results data frame.
#' @param defaults An optional named list of user overrides.
#' @return A named list of scatter plot module defaults.
#'
#' @author Jacob Martin
#' @rdname INTERNAL_ma_defaults
#' @keywords internal
.ma_defaults <- function(data, defaults = NULL) {
    if (is.null(defaults)) defaults <- list()

    # Mean abundance ("A"): baseMean (DESeq2), logCPM (edgeR), AveExpr (limma-voom).
    abundance_names <- c("baseMean", "logCPM", "AveExpr", "logConc", "abundance", "AvgExpr")
    if (!is.null(data)) {
        defaults$x.by <- .de_column(data, defaults, "x.by", abundance_names,
            "a mean abundance column (e.g. 'baseMean', 'logCPM', 'AveExpr')")
        defaults$y.by <- .de_column(data, defaults, "y.by", .de_lfc_names,
            "an effect size column (e.g. 'log2FoldChange', 'logFC', 'LFC')")
        # Used for grouping only, not an axis.
        defaults$sig.by <- .de_column(data, defaults, "sig.by", .de_p_names,
            "a significance column (e.g. 'padj', 'FDR', 'adj.P.Val')")
    }

    # DESeq2 baseMean is conventionally shown on a log10 x-axis; edgeR/limma
    # abundance columns are already log-scaled, so only default to log10 for baseMean.
    if (!"x.adj.fxn" %in% names(defaults)) {
        defaults$x.adj.fxn <- if (identical(defaults$x.by, "baseMean")) "log10" else ""
    }

    .de_scatter_defaults(data, defaults)
}
