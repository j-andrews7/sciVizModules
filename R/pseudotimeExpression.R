#' Gene expression along pseudotime
#'
#' The expression of chosen genes in cells ordered along one or more lineages,
#' with a smooth curve per lineage, or a heatmap of the curves of many genes.
#'
#' @details
#' **Lineages.** Each lineage is a metadata column of pseudotimes, and a cell
#' belongs to it when it has a value there. That is how `slingshot::slingshot()`
#' leaves them, as `slingPseudotime_1` and so on, which are found by name. Any
#' other numeric column can be used, such as monocle3's or scanpy's pseudotime
#' stored in the metadata; missing and infinite values are cells outside the
#' lineage. A cell in several lineages, before they part, is drawn once at its
#' mean pseudotime.
#'
#' **Curves.** `smoother` sets where they come from:
#'
#' - `"spline"`: a natural cubic spline with `df` degrees of freedom, fitted by
#'   least squares to the lineage's cells, with the confidence band of its mean.
#' - `"tradeseq"`: the curves of the negative binomial model `tradeSeq::fitGAM()`
#'   left in the object, as `tradeSeq::plotSmoothers()` draws them. The cells' own
#'   counts are divided by the model's offsets, and both are drawn as
#'   log2(count + 1). With covariates in the model, the curves are those of a cell
#'   with the first cell's values. tradeSeq itself is not needed. Models with
#'   conditions are not supported.
#'
#' **Heatmap.** Each gene is scaled to the mean and standard deviation of its own
#' curves, so one that hardly changes fills the colour range as well. Compare its
#' `lowest.fit` and `highest.fit` in the table before reading a pattern into it.
#'
#' **What the band leaves out.** The pseudotime was computed from the expression
#' of these same cells, so genes follow it even where there is no real process,
#' and the band treats it as known. The curves describe the data; to test genes,
#' use a method made for it, and treat its p-values as a ranking.
#'
#' @param object A `SingleCellExperiment` (or `Seurat`) object with pseudotimes in
#'   its cell metadata, or the result of `tradeSeq::fitGAM()`.
#' @param genes The genes to draw.
#' @param pseudotime Metadata columns, one per lineage. Default: those slingshot
#'   makes, or the first column named like a pseudotime.
#' @param assay The assay of expression values. Default: `"logcounts"`, or the
#'   first there is.
#' @param color.by A metadata column to colour the cells by, or `NULL` for their
#'   lineage.
#' @param view `"curves"` for a panel per gene, or `"heatmap"` for the curves of
#'   all genes, scaled per gene and in the order of their peaks.
#' @param smoother `"spline"` or `"tradeseq"`. Default: the model in the object if
#'   there is one.
#' @param df Degrees of freedom of the spline.
#' @param show.points,show.band Logical; draw the cells and the confidence band. At
#'   most 3,000 cells are drawn per panel, though all count.
#' @param level The confidence level of the band.
#' @param colors Named colours of the lineages (and of the values of `color.by`),
#'   or `NULL`. Cells in several lineages are called `"Shared"`.
#' @param point.size,line.width Size of the cells and width of the curves.
#' @param low.color,mid.color,high.color Colours of the heatmap.
#' @param ncol The number of panel columns.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per gene and
#'   lineage: the cells, the lowest and highest fitted values, the pseudotime of
#'   the highest, and for splines the share of variance explained.
#'
#' @references Van den Berge K et al. (2020). Trajectory-based differential
#'   expression analysis for single-cell sequencing data. *Nature Communications*
#'   11, 1201.
#'
#' @import plotly
#' @seealso [pseudotimeExpressionServer()], [VizModules::linePlot()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_trajectory)
#' pseudotimeExpression(example_trajectory, c("Early1", "LineageA1", "LineageB1"))
#'
#' # All its genes, in the order they peak.
#' pseudotimeExpression(example_trajectory, rownames(example_trajectory), view = "heatmap")
pseudotimeExpression <- function(object, genes, pseudotime = NULL, assay = NULL, color.by = NULL,
                                 view = c("curves", "heatmap"), smoother = NULL, df = 4, show.points = TRUE,
                                 show.band = TRUE, level = 0.95, colors = NULL, point.size = 4, line.width = 3,
                                 low.color = "#2166AC", mid.color = "#F7F7F7", high.color = "#B2182B", ncol = 3,
                                 main = NULL) {
    view <- match.arg(view)
    parts <- .pt_data(object, genes, pseudotime, assay, smoother, df, level)
    if (view == "heatmap") {
        fig <- .pt_heatmap(parts, low.color, mid.color, high.color)
    } else {
        fig <- .pt_curves(parts, .pt_cell_groups(object, parts, color.by), show.points, show.band, colors,
            na_to_null(point.size) %||% 4, na_to_null(line.width) %||% 3, na_to_null(ncol) %||% 3)
    }
    fig <- layout(fig, title = list(text = main %||% ""))
    attr(fig, "table") <- parts$table
    fig
}


#' Check that an object carries a pseudotime
#'
#' @param x As `object` for [pseudotimeExpression()].
#' @param arg Argument name for error messages.
#' @return `x`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_input
#' @keywords internal
.pt_input <- function(x, arg = "data") {
    .assert_ditto_object(x, arg)
    if (!.pt_has_model(x) && !length(.pt_time_cols(x))) {
        stop("'", arg, "' has no numeric cell metadata to use as a pseudotime.", call. = FALSE)
    }
    x
}


#' Find the pseudotimes of an object
#'
#' @param object A `SingleCellExperiment` or `Seurat` object.
#' @return `.pt_time_cols()` names every numeric metadata column, and
#'   `.pt_default_cols()` those that hold lineages. `.pt_has_model()` tells whether
#'   the object carries a `tradeSeq::fitGAM()` fit without conditions.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_time_cols
#' @keywords internal
.pt_time_cols <- function(object) {
    metas <- .ditto_metas(object)
    metas[vapply(metas, function(m) is.numeric(.ditto_meta_values(object, m)), logical(1))]
}


#' @rdname INTERNAL_pt_time_cols
.pt_default_cols <- function(object) {
    cols <- .pt_time_cols(object)
    sling <- grep("^slingPseudotime_[0-9]+$", cols, value = TRUE)
    if (length(sling)) {
        return(sling)
    }
    utils::head(grep("pseudotime|^dpt|latent_time", cols, value = TRUE, ignore.case = TRUE), 1)
}


#' @rdname INTERNAL_pt_time_cols
.pt_has_model <- function(object) {
    if (!methods::is(object, "SummarizedExperiment")) {
        return(FALSE)
    }
    cells <- SummarizedExperiment::colData(object)
    genes <- SummarizedExperiment::rowData(object)
    if (!"tradeSeq" %in% names(cells) || !"tradeSeq" %in% names(genes)) {
        return(FALSE)
    }
    fit <- cells[["tradeSeq"]]
    all(c("X", "dm") %in% names(fit)) && "beta" %in% names(genes[["tradeSeq"]]) && is.null(fit[["conditions"]])
}


#' Expression and curves along pseudotime
#'
#' @param object,genes,pseudotime,assay,smoother,df,level As for
#'   [pseudotimeExpression()].
#' @return A list with `time` (cells by lineages, missing outside a lineage),
#'   `values` (genes by cells), `curves` (a data frame of `gene`, `lineage`,
#'   `time`, `fit`, `lower` and `upper`), `table` and the axis title `label`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_data
#' @keywords internal
.pt_data <- function(object, genes, pseudotime = NULL, assay = NULL, smoother = NULL, df = 4, level = 0.95) {
    .pt_input(object, "object")
    genes <- unique(genes[nzchar(genes)])
    unknown <- setdiff(genes, .ditto_genes(object))
    if (length(unknown)) {
        stop("Not among the object's genes: ", paste(utils::head(unknown, 5), collapse = ", "), ".", call. = FALSE)
    }
    if (!length(genes)) stop("Choose one or more genes.", call. = FALSE)
    if (!nz_value(smoother)) smoother <- if (.pt_has_model(object)) "tradeseq" else "spline"
    smoother <- match.arg(smoother, c("spline", "tradeseq"))

    if (smoother == "tradeseq") {
        if (!.pt_has_model(object)) stop("The object carries no tradeSeq model without conditions.", call. = FALSE)
        out <- .pt_model(object, genes)
    } else {
        time <- .pt_times(object, pseudotime)
        assay <- .pt_assay(object, assay)
        values <- .cell_expression(object, genes, assay)
        out <- list(
            time = time, values = values, label = sprintf("Expression (%s)", assay),
            curves = .pt_splines(values, time, na_to_null(df) %||% 4, na_to_null(level) %||% 0.95)
        )
    }
    if (!nrow(out$curves)) {
        stop("No lineage has enough cells with different pseudotimes for a curve.", call. = FALSE)
    }
    out$table <- .pt_table(out)
    out
}


#' @rdname INTERNAL_pt_data
.pt_times <- function(object, pseudotime = NULL) {
    pseudotime <- pseudotime[nzchar(pseudotime)]
    if (!length(pseudotime)) pseudotime <- .pt_default_cols(object)
    if (!length(pseudotime)) stop("Choose a metadata column of pseudotimes.", call. = FALSE)
    bad <- setdiff(pseudotime, .pt_time_cols(object))
    if (length(bad)) stop("Not numeric cell metadata: ", paste(bad, collapse = ", "), ".", call. = FALSE)
    time <- vapply(pseudotime, function(p) as.numeric(.ditto_meta_values(object, p)), numeric(ncol(object)))
    time <- matrix(time, ncol = length(pseudotime), dimnames = list(colnames(object), .pt_lineage_names(pseudotime)))
    time[!is.finite(time)] <- NA
    time
}


#' @rdname INTERNAL_pt_data
.pt_lineage_names <- function(pseudotime) {
    sub("^slingPseudotime_([0-9]+)$", "Lineage \\1", pseudotime)
}


#' @rdname INTERNAL_pt_data
.pt_assay <- function(object, assay = NULL) {
    choices <- .cell_assays(object)
    if (nz_value(assay)) {
        if (!assay %in% choices) stop("There is no assay '", assay, "'.", call. = FALSE)
        return(assay)
    }
    c(intersect(c("logcounts", "normcounts"), choices), choices)[1]
}


#' Assays and expression values of a cell object
#'
#' @param object A `SummarizedExperiment` or `Seurat` object.
#' @param genes Genes.
#' @param assay One of `.cell_assays(object)`. A Seurat object's normalised values
#'   are used, whatever its assay.
#' @return Assay names, and a dense matrix of genes by cells.
#'
#' @importFrom methods is slot
#' @author Jared Andrews
#' @rdname INTERNAL_cell_expression
#' @keywords internal
.cell_expression <- function(object, genes, assay) {
    if (methods::is(object, "Seurat")) {
        out <- vapply(genes, function(g) as.numeric(dittoSeq::gene(g, object, assay = assay)), numeric(ncol(object)))
        return(t(matrix(out, ncol = length(genes), dimnames = list(colnames(object), genes))))
    }
    as.matrix(.se_assay(object, assay)[genes, , drop = FALSE])
}


#' @rdname INTERNAL_cell_expression
.cell_assays <- function(object) {
    if (methods::is(object, "Seurat")) {
        return(unique(c(methods::slot(object, "active.assay"), names(methods::slot(object, "assays")))))
    }
    .se_assays(object)
}


#' Spline curves of expression along each lineage
#'
#' One least-squares fit per lineage, of all the genes at once.
#'
#' @param values Expression, genes by cells.
#' @param time Pseudotimes, cells by lineages.
#' @param df Degrees of freedom of the natural cubic spline.
#' @param level The confidence level.
#' @param n The number of points per curve.
#' @return A data frame of `gene`, `lineage`, `time`, `fit`, `lower`, `upper` and
#'   `r.squared`. Lineages with too few distinct pseudotimes are left out.
#'
#' @importFrom splines ns
#' @author Jared Andrews
#' @rdname INTERNAL_pt_splines
#' @keywords internal
.pt_splines <- function(values, time, df = 4, level = 0.95, n = 100) {
    df <- max(1, round(df))
    level <- min(max(level, 0.5), 0.999)
    curves <- lapply(colnames(time), function(l) {
        ok <- which(!is.na(time[, l]))
        t <- time[ok, l]
        if (length(unique(t)) < df + 2) {
            return(NULL)
        }
        basis <- ns(t, df = df)
        q <- qr(cbind(1, basis))
        y <- t(values[, ok, drop = FALSE])
        at <- seq(min(t), max(t), length.out = n)
        design <- cbind(1, stats::predict(basis, at))
        fit <- design %*% qr.coef(q, y)
        rss <- colSums(qr.resid(q, y)^2)
        free <- length(ok) - q$rank
        # The rows of design times the inverse of R give each point's leverage.
        leverage <- sqrt(colSums(backsolve(qr.R(q), t(design[, q$pivot, drop = FALSE]), transpose = TRUE)^2))
        reach <- stats::qt((1 + level) / 2, free) * outer(leverage, sqrt(rss / free))
        total <- colSums(sweep(y, 2, colMeans(y))^2)
        genes <- rownames(values)
        data.frame(
            gene = rep(genes, each = n), lineage = l, time = rep(at, length(genes)), fit = as.vector(fit),
            lower = as.vector(fit - reach), upper = as.vector(fit + reach),
            r.squared = rep(ifelse(total > 0, 1 - rss / total, NA_real_), each = n), stringsAsFactors = FALSE
        )
    })
    do.call(rbind, curves) %||% data.frame()
}


#' Curves of a tradeSeq model
#'
#' `fitGAM()` keeps the model's design matrix and coefficients, so its curves at
#' the cells' own pseudotimes need no more than their product. They are the
#' expected counts of a cell with the mean offset and, as in tradeSeq, the
#' covariates of the first cell.
#'
#' @param object,genes As for [pseudotimeExpression()].
#' @return As [.pt_data()], without the table.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_model
#' @keywords internal
.pt_model <- function(object, genes) {
    cells <- SummarizedExperiment::colData(object)
    dm <- as.data.frame(cells[["tradeSeq"]][["dm"]], optional = TRUE)
    design <- as.matrix(cells[["tradeSeq"]][["X"]])
    beta <- SummarizedExperiment::rowData(object)[["tradeSeq"]][["beta"]]
    # A tibble holding a matrix, or the matrix.
    if (is.list(beta)) beta <- beta[[1]]
    beta <- as.matrix(beta)
    rownames(beta) <- rownames(object)
    # Each cell's own covariates (`U` of fitGAM()) would put jumps in the curves.
    fixed <- !grepl("[0-9]\\):l[1-9]", colnames(design))
    design[, fixed] <- rep(design[1, fixed], each = nrow(design))
    offset <- dm[[grep("offset", names(dm))[1]]]
    lineages <- sort(as.integer(sub("^t", "", grep("^t[0-9]+$", names(dm), value = TRUE))))
    names <- paste("Lineage", lineages)

    crv <- as.data.frame(cells[["crv"]], optional = TRUE)
    time <- as.matrix(crv[grep("^pseudotime", names(crv))])
    weight <- as.matrix(crv[grep("^cellWeights", names(crv))])
    time[weight <= 0] <- NA
    dimnames(time) <- list(colnames(object), names)

    counts <- as.matrix(SummarizedExperiment::assay(object, "counts")[genes, , drop = FALSE])
    values <- log2(sweep(counts, 2, exp(offset - mean(offset)), "/") + 1)
    curves <- do.call(rbind, lapply(seq_along(lineages), function(k) {
        i <- which(dm[[paste0("l", lineages[k])]] == 1)
        i <- i[order(dm[[paste0("t", lineages[k])]][i])]
        # A few hundred cells draw the curve as well as all of them.
        i <- i[unique(round(seq(1, length(i), length.out = min(length(i), 200))))]
        fit <- log2(exp(design[i, , drop = FALSE] %*% t(beta[genes, , drop = FALSE]) + mean(offset)) + 1)
        data.frame(
            gene = rep(genes, each = length(i)), lineage = names[k],
            time = rep(dm[[paste0("t", lineages[k])]][i], length(genes)), fit = as.vector(fit),
            lower = NA_real_, upper = NA_real_, r.squared = NA_real_, stringsAsFactors = FALSE
        )
    }))
    # Genes whose model did not converge have no coefficients.
    curves <- curves[!is.na(curves$fit), , drop = FALSE]
    list(time = time, values = values, curves = curves, label = "log<sub>2</sub>(normalised count + 1)")
}


#' Summarise the curves
#'
#' @param parts A [.pt_data()] result.
#' @return A data frame with one row per gene and lineage.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_table
#' @keywords internal
.pt_table <- function(parts) {
    curves <- parts$curves
    key <- factor(paste(curves$gene, curves$lineage), unique(paste(curves$gene, curves$lineage)))
    out <- do.call(rbind, lapply(split(curves, key), function(d) {
        data.frame(
            gene = d$gene[1], lineage = d$lineage[1], cells = sum(!is.na(parts$time[, d$lineage[1]])),
            lowest.fit = min(d$fit), highest.fit = max(d$fit), peak.pseudotime = d$time[which.max(d$fit)],
            r.squared = d$r.squared[1], stringsAsFactors = FALSE
        )
    }))
    rownames(out) <- NULL
    if (all(is.na(out$r.squared))) out$r.squared <- NULL
    out
}


#' What the cells are coloured by
#'
#' @param object,color.by As for [pseudotimeExpression()].
#' @param parts A [.pt_data()] result, or a list with its `time`.
#' @return A factor with one value per cell; `NA` for a cell in no lineage.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_cell_groups
#' @keywords internal
.pt_cell_groups <- function(object, parts, color.by = NULL) {
    inside <- !is.na(parts$time)
    lineages <- colnames(parts$time)
    if (nz_value(color.by) && color.by %in% .ditto_metas(object)) {
        x <- .ditto_meta_values(object, color.by)
        # Each value would be a colour, a trace and a legend entry of its own.
        if (is.numeric(x) && length(unique(x)) > 50) {
            stop("'", color.by, "' is continuous. Colour the cells by a column of groups.", call. = FALSE)
        }
        x <- if (is.factor(x)) droplevels(x) else factor(x)
        x[rowSums(inside) == 0] <- NA
        return(droplevels(x))
    }
    many <- rowSums(inside)
    x <- ifelse(many > 1, "Shared", lineages[max.col(inside, ties.method = "first")])
    x[many == 0] <- NA
    factor(x, levels = c(lineages, if (any(many > 1)) "Shared"))
}


#' Draw the views of pseudotimeExpression
#'
#' @param parts A [.pt_data()] result.
#' @param groups A [.pt_cell_groups()] result.
#' @param show.points,show.band,colors,point.size,line.width,ncol,low.color,mid.color,high.color
#'   As for [pseudotimeExpression()].
#' @return A `plotly` figure.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_pt_views
#' @keywords internal
.pt_curves <- function(parts, groups, show.points, show.band, colors, point.size, line.width, ncol) {
    lineages <- unique(parts$curves$lineage)
    palette <- .pt_colors(union(colnames(parts$time), levels(groups)), colors)
    genes <- intersect(rownames(parts$values), parts$curves$gene)
    x <- rowMeans(parts$time, na.rm = TRUE)
    drawn <- if (isTRUE(show.points)) .some_points(which(!is.na(groups))) else integer(0)
    band <- isTRUE(show.band) && !anyNA(parts$curves$lower)

    panels <- lapply(seq_along(genes), function(g) {
        d <- parts$curves[parts$curves$gene == genes[g], ]
        lines <- plotly_build(VizModules::linePlot(
            d,
            x = "time", y = "fit", palette.selection = palette[lineages], colour.group.by = "lineage",
            plot.mode = "lines", x.title = "Pseudotime", y.title = parts$label, error.type = "columns",
            error.lower = if (band) "lower", error.upper = if (band) "upper", error.bar = FALSE,
            error.ribbon = band
        ))
        for (i in seq_along(lines$x$data)) {
            tr <- lines$x$data[[i]]
            if (is.null(tr$legendgroup) && !is.null(tr$name)) lines$x$data[[i]]$legendgroup <- tr$name
            if (identical(tr$fill, "toself")) next
            lines$x$data[[i]]$line$width <- line.width
            lines$x$data[[i]]$showlegend <- g == 1
            lines$x$data[[i]]$hovertemplate <- paste0("%{x:.3~g}, %{y:.3~f}<extra>", tr$name, "</extra>")
        }
        cells <- lapply(levels(droplevels(groups[drawn])), function(s) {
            i <- drawn[groups[drawn] == s]
            list(
                type = "scatter", mode = "markers", x = unname(x[i]), y = unname(parts$values[genes[g], i]), name = s,
                legendgroup = paste("cells", s), showlegend = g == 1 && !s %in% lineages, hoverinfo = "text",
                hovertext = sprintf("%s<br>%s<br>%.3g, %.3g", colnames(parts$values)[i] %||% paste("cell", i), s, x[i],
                    parts$values[genes[g], i]),
                marker = list(color = palette[[s]], size = point.size, opacity = 0.5), xaxis = "x", yaxis = "y"
            )
        })
        # The cells first, so the curves are drawn over them.
        lines$x$data <- c(cells, lines$x$data)
        lines
    })
    fig <- .sci_panel_grid(panels,
        ncol = ncol, titles = if (length(genes) > 1) genes else "", margin = c(0.025, 0.025, 0.07, 0.07),
        outer.titles = TRUE
    )
    if (length(genes) == 1) {
        fig$x$layout$yaxis$title <- list(text = paste0(genes, ", ", sub("^Expression", "expression", parts$label)))
    }
    layout(fig, showlegend = TRUE)
}


#' @rdname INTERNAL_pt_views
.pt_heatmap <- function(parts, low.color, mid.color, high.color) {
    curves <- parts$curves
    lineages <- unique(curves$lineage)
    genes <- unique(curves$gene)
    n <- 60
    # Every curve at the same number of steps, from its lineage's start to its end.
    grid <- lapply(lineages, function(l) {
        d <- curves[curves$lineage == l, ]
        at <- seq(min(d$time), max(d$time), length.out = n)
        z <- vapply(genes, function(g) {
            one <- d[d$gene == g, ]
            if (nrow(one) < 2) rep(NA_real_, n) else stats::approx(one$time, one$fit, at, ties = "ordered")$y
        }, numeric(n))
        list(at = at, z = t(z))
    })
    all <- do.call(cbind, lapply(grid, function(g) g$z))
    centre <- rowMeans(all, na.rm = TRUE)
    spread <- apply(all, 1, stats::sd, na.rm = TRUE)
    spread[!is.finite(spread) | spread < 1e-8] <- 1
    peak <- apply((all - centre) / spread, 1, function(z) (which.max(z) - 1) %% n)
    # The first gene goes on top, and a plotly axis starts at the bottom.
    ord <- rev(order(peak))
    limit <- max(abs((all - centre) / spread), na.rm = TRUE)

    panels <- lapply(seq_along(grid), function(k) {
        z <- ((grid[[k]]$z - centre) / spread)[ord, , drop = FALSE]
        fig <- plot_ly(
            type = "heatmap", x = grid[[k]]$at, y = genes[ord], z = z, coloraxis = "coloraxis",
            hovertemplate = paste0(
                "<b>%{y}</b><br>", lineages[k], ", pseudotime %{x:.3~g}<br>z %{z:.2f}<extra></extra>"
            )
        )
        layout(fig,
            xaxis = list(title = list(text = "Pseudotime"), zeroline = FALSE, showgrid = FALSE),
            yaxis = list(title = list(text = ""), type = "category", showgrid = FALSE, showticklabels = k == 1)
        )
    })
    fig <- .sci_panel_grid(panels, ncol = length(panels), titles = lineages, margin = 0.02)
    fig$x$layout$coloraxis <- list(
        cmin = -limit, cmax = limit, cmid = 0,
        colorscale = list(list(0, low.color), list(0.5, mid.color), list(1, high.color)),
        colorbar = list(title = list(text = "z-score"), len = 0.6)
    )
    fig
}


#' Colours of lineages and cell groups
#'
#' @param groups Names, the lineages first.
#' @param colors Named colours that win, or `NULL`.
#' @return A named list of colours. `"Shared"` is grey.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_colors
#' @keywords internal
.pt_colors <- function(groups, colors = NULL) {
    own <- setdiff(groups, "Shared")
    out <- as.list(resolve_palette(
        own, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors
    ))
    names(out) <- own
    if ("Shared" %in% groups) out[["Shared"]] <- as.list(colors)[["Shared"]] %||% "#A6A6A6"
    unlist(out)[groups]
}


.pt_views <- c("Curve per gene" = "curves", "Heatmap" = "heatmap")


#' Default inputs for the pseudotimeExpression module
#'
#' @param object A [.pt_input()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pt_defaults
#' @keywords internal
.pt_defaults <- function(object, defaults = NULL) {
    genes <- .ditto_genes(object)
    times <- .pt_time_cols(object)
    smoothers <- .pt_smoothers(object)
    list(
        genes = get_default(defaults, "genes", utils::head(genes, 3), function(x) all(x %in% genes)),
        pseudotime = get_default(defaults, "pseudotime", .pt_default_cols(object), function(x) all(x %in% times)),
        assay = get_default(defaults, "assay", .pt_assay(object), function(x) x %in% .cell_assays(object)),
        color.by = get_default(defaults, "color.by", "", function(x) x %in% c("", .ditto_metas(object))),
        view = get_default(defaults, "view", "curves", function(x) x %in% .pt_views),
        smoother = get_default(defaults, "smoother", unname(smoothers[1]), function(x) x %in% smoothers),
        df = get_default(defaults, "df", 4, is.numeric),
        show.points = get_default(defaults, "show.points", TRUE, is.logical),
        show.band = get_default(defaults, "show.band", TRUE, is.logical),
        level = get_default(defaults, "level", 0.95, is.numeric),
        point.size = get_default(defaults, "point.size", 4, is.numeric),
        line.width = get_default(defaults, "line.width", 3, is.numeric),
        low.color = get_default(defaults, "low.color", "#2166AC", is.character),
        mid.color = get_default(defaults, "mid.color", "#F7F7F7", is.character),
        high.color = get_default(defaults, "high.color", "#B2182B", is.character),
        ncol = get_default(defaults, "ncol", 3, is.numeric)
    )
}


#' @rdname INTERNAL_pt_defaults
.pt_smoothers <- function(object) {
    c(
        if (.pt_has_model(object)) c("tradeSeq model" = "tradeseq"),
        if (length(.pt_time_cols(object))) c("Spline" = "spline")
    )
}
