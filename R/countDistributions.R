# What countDistributions() can draw, as its View control lists them.
.count_views <- c(
    "Expression (boxes)" = "box",
    "Expression (densities)" = "density",
    "Relative log expression" = "rle",
    "Library size and genes detected" = "library"
)


#' Count distributions before and after normalisation
#'
#' The per-sample checks to make on a bulk count matrix before testing it: the
#' distribution of log counts as boxes or densities, relative log expression,
#' and library sizes with the number of genes detected.
#'
#' @details
#' Counts are shown as `log2(count + 1)` before normalisation, and as
#' `log2(count / size factor + 1)` after it. The size factors come from:
#' - `"ratio"`: the median ratio of each sample to the genes' geometric means,
#'   as [DESeq2::estimateSizeFactorsForMatrix()].
#' - `"tmm"`: library sizes times edgeR's TMM factors, over their geometric mean
#'   (needs edgeR).
#' - `"object"`: what the object carries, i.e. the `sizeFactor` of a
#'   `DESeqDataSet` or `SingleCellExperiment`, or the `lib.size` and
#'   `norm.factors` of a `DGEList`.
#' - `"none"`: no normalisation, so nothing is drawn after it.
#'
#' Relative log expression (RLE) is each gene's log count less its median across
#' samples. Once normalised, every box should sit on zero with a similar height.
#' A sample whose box is off zero is not brought in line by the size factors, and
#' a tall one differs from the others in many genes (Gandolfo and Speed 2018).
#'
#' Boxes are drawn from quartiles, with whiskers to the furthest value within 1.5
#' interquartile ranges, and without the points beyond, which number in the
#' thousands. Sample order follows `color.by` when `order.by.group` is on.
#'
#' @param object A `SummarizedExperiment` of counts (a `DESeqDataSet` will do),
#'   an edgeR `DGEList`, or a matrix with genes in rows and samples in columns.
#' @param view `"box"`, `"density"`, `"rle"` or `"library"`.
#' @param normalize Where the size factors come from: `"ratio"`, `"tmm"`,
#'   `"object"` or `"none"`; see Details.
#' @param compare Logical; show the counts before normalisation beside those
#'   after. Off, only the normalised counts are shown.
#' @param assay The assay to use. Default: `"counts"` when present, otherwise
#'   the first.
#' @param color.by A sample metadata column colouring the samples, or `NULL`.
#' @param order.by.group Logical; place the samples of a group side by side.
#' @param min.count Leave out genes with fewer counts than this in total.
#' @param colors Named colours for the values of `color.by`, or `NULL`.
#' @param ncol The number of panel columns.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per sample: its
#'   library size, genes detected, size factor, and the median and interquartile
#'   range of its RLE after normalisation.
#'
#' @references Gandolfo LC, Speed TP (2018). RLE plots: visualizing unwanted
#' variation in high dimensional data. *PLOS ONE* 13, e0191629.
#'
#' @import plotly
#' @seealso [countDistributionsServer()], [samplePCAServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' set.seed(1)
#' depth <- rep(c(20, 60), each = 3)
#' counts <- vapply(depth, function(d) rnbinom(500, mu = d, size = 2), numeric(500))
#' dimnames(counts) <- list(paste0("gene", 1:500), paste0("s", 1:6))
#' fig <- countDistributions(counts)
#' fig
#' attr(fig, "table")
countDistributions <- function(object, view = c("box", "density", "rle", "library"),
                               normalize = c("ratio", "tmm", "object", "none"), compare = TRUE, assay = NULL,
                               color.by = NULL, order.by.group = TRUE, min.count = 10, colors = NULL,
                               ncol = 2, main = NULL) {
    view <- match.arg(view)
    normalize <- match.arg(normalize)
    se <- .as_count_se(object)
    counts <- .se_transform(se, assay, "none")
    if (any(counts < 0, na.rm = TRUE)) {
        stop("Counts cannot be negative; choose an assay of counts.", call. = FALSE)
    }
    library.size <- colSums(counts, na.rm = TRUE)
    detected <- colSums(counts > 0, na.rm = TRUE)
    keep <- rowSums(counts) >= max(1, na_to_null(min.count) %||% 1)
    kept <- counts[keep %in% TRUE, , drop = FALSE]
    if (nrow(kept) < 2) stop("Fewer than two genes have enough counts; lower the minimum.", call. = FALSE)

    # Library sizes are drawn whether or not they can be normalised.
    sf <- if (view == "library") {
        tryCatch(.size_factors(kept, normalize, se), error = function(e) NULL)
    } else {
        .size_factors(kept, normalize, se)
    }
    raw <- log2(kept + 1)
    norm <- if (is.null(sf)) NULL else log2(t(t(kept) / sf) + 1)
    rle <- .rle_matrix(norm %||% raw)

    samples <- colnames(counts)
    group <- .count_groups(se, color.by)
    ord <- if (isTRUE(order.by.group) && !is.null(group)) order(as.integer(group)) else seq_along(samples)
    colors <- .count_colors(group, colors)

    stages <- if (is.null(norm)) {
        list("Before normalisation" = raw)
    } else if (isTRUE(compare)) {
        list("Before normalisation" = raw, "After normalisation" = norm)
    } else {
        list("After normalisation" = norm)
    }
    ncol <- na_to_null(ncol) %||% 2
    if (view == "library") {
        panels <- list(
            .count_bars(library.size / 1e6, "Library size (millions)", samples, group, ord, colors, TRUE),
            .count_bars(detected, "Genes detected", samples, group, ord, colors, FALSE)
        )
        fig <- .sci_panel_grid(.count_stacked(panels, ncol), ncol = ncol)
    } else {
        panels <- lapply(seq_along(stages), function(i) {
            m <- if (view == "rle") .rle_matrix(stages[[i]]) else stages[[i]]
            if (view == "density") {
                .count_densities(m, samples, group, ord, colors, i == 1)
            } else {
                title <- if (view == "rle") "Relative log<sub>2</sub> expression" else "log<sub>2</sub>(count + 1)"
                .count_boxes(m, title, samples, group, ord, colors, i == 1)
            }
        })
        if (view != "density") panels <- .count_stacked(panels, ncol)
        # Panels are compared, so those side by side share their y axis.
        fig <- .sci_panel_grid(panels,
            ncol = ncol, titles = names(stages), shareY = TRUE,
            margin = c(0.02, 0.02, 0.12, 0.12)
        )
        axes <- .sci_panel_axes(fig)
        # Stacked panels have a y axis each, kept on one scale.
        for (ref in setdiff(unique(vapply(axes, `[[`, character(1), 2)), "y")) {
            fig$x$layout[[sub("y", "yaxis", ref)]]$matches <- "y"
        }
        if (view == "rle") {
            fig$x$layout$shapes <- c(fig$x$layout$shapes, lapply(axes, function(ax) {
                list(
                    type = "line", x0 = 0, x1 = 1, xref = paste(ax[1], "domain"), y0 = 0, y1 = 0, yref = ax[2],
                    layer = "below", line = list(color = "#777777", dash = "dash", width = 1)
                )
            }))
        }
    }
    fig <- layout(fig, title = list(text = main %||% ""))

    box <- .box_stats(rle)
    table <- data.frame(
        sample = samples, library.size = library.size, genes.detected = detected,
        size.factor = sf %||% rep(NA_real_, length(samples)),
        rle.median = box["median", ], rle.iqr = box["q3", ] - box["q1", ], stringsAsFactors = FALSE
    )
    if (!is.null(group)) table <- cbind(table[1], group = as.character(group), table[-1])
    rownames(table) <- NULL
    attr(fig, "table") <- table[ord, , drop = FALSE]
    fig
}


#' Put bulk counts in a SummarizedExperiment
#'
#' @param x A `SummarizedExperiment`, an edgeR `DGEList`, or a numeric matrix or
#'   data frame with genes in rows.
#' @param arg Argument name for the error message.
#' @return A `SummarizedExperiment`. A `DGEList`'s `samples` become its
#'   `colData`, `lib.size` and `norm.factors` included.
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_as_count_se
#' @keywords internal
.as_count_se <- function(x, arg = "object") {
    if (methods::is(x, "SummarizedExperiment")) {
        return(x)
    }
    if (methods::is(x, "DGEList")) {
        genes <- x[["genes"]]
        se <- SummarizedExperiment::SummarizedExperiment(
            assays = list(counts = x[["counts"]]),
            colData = S4Vectors::DataFrame(x[["samples"]], check.names = FALSE)
        )
        if (!is.null(genes)) SummarizedExperiment::rowData(se) <- S4Vectors::DataFrame(genes, check.names = FALSE)
        return(se)
    }
    mat <- if (is.data.frame(x) || is.matrix(x) || methods::is(x, "Matrix")) as.matrix(x)
    if (is.null(mat) || !is.numeric(mat)) {
        stop("'", arg, "' must be a SummarizedExperiment, a DGEList or a numeric matrix.", call. = FALSE)
    }
    SummarizedExperiment::SummarizedExperiment(assays = list(counts = mat))
}


#' Size factors of a count matrix
#'
#' @param counts A count matrix, genes by samples.
#' @param method As `normalize` in [countDistributions()].
#' @param se The experiment `counts` came from, for `"object"`.
#' @return One factor per sample, or `NULL` for `"none"`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_size_factors
#' @keywords internal
.size_factors <- function(counts, method = "ratio", se = NULL) {
    switch(method,
        none = NULL,
        object = {
            sf <- .object_size_factors(se)
            if (is.null(sf)) stop("The object carries no size factors; choose another normalisation.", call. = FALSE)
            sf
        },
        tmm = {
            if (!requireNamespace("edgeR", quietly = TRUE)) {
                stop("TMM factors need edgeR: BiocManager::install('edgeR').", call. = FALSE)
            }
            .effective_size(colSums(counts) * edgeR::normLibSizes(counts, method = "TMM"))
        },
        ratio = {
            logs <- log(counts)
            ref <- rowMeans(logs)
            ok <- is.finite(ref)
            if (!any(ok)) {
                stop("Every gene has a zero in some sample, so there is no gene to take ratios to; ",
                    "choose TMM.", call. = FALSE)
            }
            sf <- apply(logs[ok, , drop = FALSE] - ref[ok], 2, function(x) exp(stats::median(x)))
            unname(sf)
        }
    )
}


#' Size factors from effective library sizes
#'
#' @param lib Effective library sizes.
#' @return `lib` over its geometric mean.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_effective_size
#' @keywords internal
.effective_size <- function(lib) unname(lib / exp(mean(log(lib))))


#' The size factors an experiment carries
#'
#' @param se A `SummarizedExperiment`.
#' @return One factor per sample, or `NULL` when it has none.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_object_size_factors
#' @keywords internal
.object_size_factors <- function(se) {
    if (is.null(se)) {
        return(NULL)
    }
    cd <- .se_coldata(se)
    sf <- if (is.numeric(cd[["sizeFactor"]])) {
        cd[["sizeFactor"]]
    } else if (is.numeric(cd[["lib.size"]]) && is.numeric(cd[["norm.factors"]])) {
        .effective_size(cd[["lib.size"]] * cd[["norm.factors"]])
    }
    if (is.null(sf) || anyNA(sf) || any(sf <= 0)) NULL else unname(sf)
}


#' Normalisations an experiment can be shown with
#'
#' @param se A `SummarizedExperiment`.
#' @return A named character vector of choices.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_norm_choices
#' @keywords internal
.count_norm_choices <- function(se) {
    c(
        "Median of ratios (DESeq2)" = "ratio",
        if (requireNamespace("edgeR", quietly = TRUE)) c("TMM (edgeR)" = "tmm"),
        if (!is.null(.object_size_factors(se))) c("The object's own" = "object"),
        "None" = "none"
    )
}


#' Relative log expression
#'
#' @param mat Log values, genes by samples.
#' @return `mat` less each gene's median.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_rle_matrix
#' @keywords internal
.rle_matrix <- function(mat) {
    n <- ncol(mat)
    # Each row sorted in one pass, which a per-row median() is far slower than.
    sorted <- matrix(mat[order(row(mat), mat)], ncol = n, byrow = TRUE)
    mid <- (sorted[, floor((n + 1) / 2)] + sorted[, ceiling((n + 1) / 2)]) / 2
    mat - mid
}


#' Box plot statistics per column
#'
#' @param mat A numeric matrix.
#' @return A matrix with rows `low`, `q1`, `median`, `q3` and `high`, the
#'   whiskers reaching the furthest value within 1.5 interquartile ranges.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_box_stats
#' @keywords internal
.box_stats <- function(mat) {
    apply(mat, 2, function(x) {
        x <- x[is.finite(x)]
        q <- stats::quantile(x, c(0.25, 0.5, 0.75), names = FALSE)
        reach <- 1.5 * (q[3] - q[1])
        c(low = min(x[x >= q[1] - reach]), q1 = q[1], median = q[2], q3 = q[3], high = max(x[x <= q[3] + reach]))
    })
}


#' Sample groups of an experiment
#'
#' @param se A `SummarizedExperiment`.
#' @param color.by A sample metadata column, or `NULL`.
#' @return A factor with one value per sample, missing values as `"NA"`, or
#'   `NULL`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_groups
#' @keywords internal
.count_groups <- function(se, color.by = NULL) {
    meta <- .se_coldata(se)
    if (!nz_value(color.by) || !color.by %in% names(meta)) {
        return(NULL)
    }
    x <- meta[[color.by]]
    levels <- if (is.factor(x)) levels(droplevels(x)) else sort(unique(x[!is.na(x)]))
    x <- as.character(x)
    levels <- c(as.character(levels), if (anyNA(x)) "NA")
    x[is.na(x)] <- "NA"
    factor(x, levels = levels)
}


#' Colours of the sample groups
#'
#' @param group A factor from [.count_groups()], or `NULL`.
#' @param colors Named colours, or `NULL`.
#' @return Colours named by group, or one colour when there are no groups.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_colors
#' @keywords internal
.count_colors <- function(group, colors = NULL) {
    if (is.null(group)) {
        return("#5B7FA6")
    }
    resolve_palette(levels(group), NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors)
}


#' Split the samples into one trace per group
#'
#' @param group,ord,colors As the drawing functions take them.
#' @param n The number of samples.
#' @return A list of `list(name =, i =, color =)`, `i` the samples in order.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_traces
#' @keywords internal
.count_traces <- function(group, ord, colors, n) {
    if (is.null(group)) {
        return(list(list(name = "Samples", i = ord, color = colors[[1]])))
    }
    lapply(levels(group), function(g) {
        list(name = g, i = ord[group[ord] %in% g], color = colors[[g]])
    })
}


#' Sample axis for the box and bar panels
#'
#' @param samples Sample names, in the order drawn.
#' @return A plotly axis specification.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_sample_axis
#' @keywords internal
.count_sample_axis <- function(samples) {
    list(
        title = list(text = ""), type = "category", categoryorder = "array", categoryarray = samples,
        tickangle = -45, automargin = TRUE
    )
}


#' Name the samples once in each column of panels
#'
#' @param panels The panels, all with the same samples in the same order.
#' @param ncol The number of panel columns.
#' @return The panels, with sample names only where no other panel is below.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_count_stacked
#' @keywords internal
.count_stacked <- function(panels, ncol) {
    n <- length(panels)
    # The columns .sci_panel_grid() ends up with.
    across <- ceiling(n / ceiling(n / max(1, ncol)))
    upper <- which(seq_len(n) + across <= n)
    panels[upper] <- lapply(panels[upper], function(p) layout(p, xaxis = list(showticklabels = FALSE)))
    panels
}


#' One panel of per-sample boxes
#'
#' @param mat Values, genes by samples.
#' @param title The y axis title.
#' @param samples,group,ord,colors The sample names, their groups, their order,
#'   and the group colours.
#' @param legend Logical; give the traces legend entries.
#' @return A `plotly` figure.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_count_boxes
#' @keywords internal
.count_boxes <- function(mat, title, samples, group, ord, colors, legend = TRUE) {
    s <- unname(.box_stats(mat)) # low, q1, median, q3, high
    fig <- plot_ly()
    for (tr in .count_traces(group, ord, colors, length(samples))) {
        fig <- add_trace(fig,
            type = "box", orientation = "v", x = samples[tr$i], name = tr$name, legendgroup = tr$name,
            q1 = s[2, tr$i], median = s[3, tr$i], q3 = s[4, tr$i],
            lowerfence = s[1, tr$i], upperfence = s[5, tr$i],
            showlegend = legend && !is.null(group), line = list(color = "#333333", width = 1),
            fillcolor = tr$color, marker = list(color = tr$color), inherit = FALSE
        )
    }
    layout(fig,
        xaxis = .count_sample_axis(samples[ord]),
        yaxis = list(title = list(text = title), zeroline = FALSE)
    )
}


#' One panel of per-sample densities
#'
#' @inheritParams .count_boxes
#' @return A `plotly` figure.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_count_densities
#' @keywords internal
.count_densities <- function(mat, samples, group, ord, colors, legend = TRUE) {
    fig <- plot_ly()
    for (tr in .count_traces(group, ord, colors, length(samples))) {
        for (k in seq_along(tr$i)) {
            i <- tr$i[k]
            d <- stats::density(mat[is.finite(mat[, i]), i], n = 256, from = 0)
            fig <- add_trace(fig,
                type = "scatter", mode = "lines", x = d$x, y = d$y, name = tr$name, legendgroup = tr$name,
                showlegend = legend && k == 1 && !is.null(group), line = list(color = tr$color, width = 1.5),
                text = samples[i], hovertemplate = paste0(samples[i], "<br>%{x:.2f}<extra></extra>"),
                inherit = FALSE
            )
        }
    }
    layout(fig,
        xaxis = list(title = list(text = "log<sub>2</sub>(count + 1)"), zeroline = FALSE),
        yaxis = list(title = list(text = "Density"), rangemode = "tozero", zeroline = FALSE)
    )
}


#' One panel of per-sample bars
#'
#' @inheritParams .count_boxes
#' @param values One value per sample.
#' @return A `plotly` figure.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_count_bars
#' @keywords internal
.count_bars <- function(values, title, samples, group, ord, colors, legend = TRUE) {
    fig <- plot_ly()
    for (tr in .count_traces(group, ord, colors, length(samples))) {
        fig <- add_trace(fig,
            type = "bar", orientation = "v", x = samples[tr$i], y = unname(values[tr$i]),
            name = tr$name, legendgroup = tr$name, showlegend = legend && !is.null(group),
            marker = list(color = tr$color),
            hovertemplate = "%{x}<br>%{y:,.4~g}<extra></extra>", inherit = FALSE
        )
    }
    layout(fig,
        barmode = "stack",
        xaxis = .count_sample_axis(samples[ord]),
        yaxis = list(title = list(text = title), rangemode = "tozero", zeroline = FALSE)
    )
}


#' Default inputs for the countDistributions module
#'
#' @param se A `SummarizedExperiment`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_cd_defaults
#' @keywords internal
.cd_defaults <- function(se, defaults = NULL) {
    meta <- .se_coldata(se)
    norms <- .count_norm_choices(se)
    first <- .se_annotation_default(meta, 1)
    list(
        view = get_default(defaults, "view", "box", function(x) x %in% .count_views),
        normalize = get_default(defaults, "normalize", "ratio", function(x) x %in% norms),
        compare = get_default(defaults, "compare", TRUE, is.logical),
        assay = get_default(defaults, "assay", .se_default_assay(se), function(x) x %in% .se_assays(se)),
        color.by = get_default(defaults, "color.by", c(first, "")[1], function(x) x %in% c("", names(meta))),
        order.by.group = get_default(defaults, "order.by.group", TRUE, is.logical),
        min.count = get_default(defaults, "min.count", 10, is.numeric),
        ncol = get_default(defaults, "ncol", 2, is.numeric)
    )
}


#' Add the countDistributions module's own shared-tab defaults to the user's
#'
#' Sample names need slanted labels. UI and server both start from these.
#'
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The combined defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_cd_base_defaults
#' @keywords internal
.cd_base_defaults <- function(defaults = NULL) {
    utils::modifyList(list(axis.tickangle.x = -45), as.list(defaults))
}
