# Shared by geneConceptNetwork() and enrichmentMap(): reading each term's genes
# from an enrichment result, laying out a graph, and drawing its parts.

# Columns the common tools list a term's genes in, first match wins.
.enrich_gene_candidates <- c(
    "geneID", "core_enrichment", "leadingEdge", "leading_edge", "Lead_genes", "ledge_genes",
    "intersection", "intersections", "overlap_genes", "overlapGenes", "userId",
    "Genes", "genes", "Gene", "gene_symbols", "inputGenes", "preferredNames"
)

.network_layouts <- c("Kamada-Kawai" = "kk", "Fruchterman-Reingold" = "fr", "Circle" = "circle")


#' Read an enrichment result's terms and their genes
#'
#' @param x A clusterProfiler `enrichResult`, `gseaResult` or
#'   `compareClusterResult`, or a data frame with one row per term and a column
#'   of its genes, as text or a list.
#' @param arg Argument name for error messages.
#' @return A list with `terms`, a data frame with one row per term, most
#'   significant first (`id`, `term`, `p`, `score`, `count`, `set.size`,
#'   `group`), `genes`, a list of character vectors named by `id`, `p.name` and
#'   `score.name`, the columns used, and `fold`, a `gseaResult`'s gene
#'   statistics by gene name. A term found in several groups is one row, with
#'   the genes of all of them and the smallest p-value.
#'
#' @importFrom methods is slot
#' @author Jared Andrews
#' @rdname INTERNAL_enrich_sets
#' @keywords internal
.enrich_sets <- function(x, arg = "data") {
    fold <- NULL
    if (methods::is(x, "compareClusterResult")) {
        x <- methods::slot(x, "compareClusterResult")
    } else if (methods::is(x, "gseaResult")) {
        fold <- .gsea_gene_stats(x)
        x <- methods::slot(x, "result")
    } else if (methods::is(x, "enrichResult")) {
        x <- methods::slot(x, "result")
    }
    if (!is.data.frame(x)) x <- tryCatch(as.data.frame(x), error = function(e) NULL)
    if (is.null(x)) {
        stop("'", arg, "' must be a clusterProfiler result or a data frame of enriched terms.", call. = FALSE)
    }
    gene_col <- .detect_column(x, .enrich_gene_candidates)
    if (is.null(gene_col)) {
        stop("No column lists each term's genes. Expected one of ",
            paste(utils::head(.enrich_gene_candidates, 8), collapse = ", "), ", ...", call. = FALSE)
    }
    term_col <- .enrich_term_col(x)
    if (is.null(term_col)) stop("No column names the terms (Description, Term, pathway, ...).", call. = FALSE)
    p_col <- .enrich_pval_col(x)
    score_col <- .detect_column(x, c("NES", "nes", "enrichmentScore", "zscore", "z.score"), numeric = TRUE)
    group_col <- .detect_column(x, setdiff(c(
        "Cluster", "cluster", "group", "Group", "comparison", "Comparison", "contrast", "Contrast",
        "Direction", "direction"
    ), term_col))
    size_col <- .detect_column(x, c("setSize", "size", "term_size"), numeric = TRUE)

    genes <- .split_genes(x[[gene_col]])
    term <- as.character(x[[term_col]])
    keep <- !is.na(term) & lengths(genes) > 0
    if (!any(keep)) stop("No term has any genes listed in '", gene_col, "'.", call. = FALSE)
    x <- x[keep, , drop = FALSE]
    genes <- genes[keep]
    term <- term[keep]

    p <- if (is.null(p_col)) rep(NA_real_, nrow(x)) else x[[p_col]]
    ord <- order(p, -lengths(genes), na.last = TRUE)
    rows <- split(ord, factor(term[ord], levels = unique(term[ord])))
    first <- vapply(rows, `[`, integer(1), 1)
    pooled <- lapply(rows, function(i) unique(unlist(genes[i], use.names = FALSE)))
    terms <- data.frame(
        id = names(rows), term = names(rows), p = p[first],
        score = if (is.null(score_col)) NA_real_ else x[[score_col]][first],
        count = lengths(pooled, use.names = FALSE),
        set.size = if (is.null(size_col)) NA_real_ else x[[size_col]][first],
        group = if (is.null(group_col)) {
            NA_character_
        } else {
            vapply(rows, function(i) paste(sort(unique(as.character(x[[group_col]][i]))), collapse = ", "),
                character(1))
        },
        stringsAsFactors = FALSE
    )
    rownames(terms) <- NULL
    list(terms = terms, genes = pooled, p.name = p_col, score.name = score_col, group.name = group_col, fold = fold)
}


#' Split a column of gene lists
#'
#' @param x A list column, or strings with genes separated by a slash, a
#'   semicolon, a comma or a vertical bar, whichever the column uses most, as a
#'   gene's own name can hold one of the others, or else by spaces.
#' @return A list of character vectors without blanks or repeats.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_split_genes
#' @keywords internal
.split_genes <- function(x) {
    if (!is.list(x)) {
        x <- as.character(x)
        x[is.na(x)] <- ""
        used <- vapply(c("/", ";", ",", "|"), function(s) sum(nchar(x) - nchar(gsub(s, "", x, fixed = TRUE))), 0)
        x <- strsplit(x, if (any(used > 0)) names(which.max(used)) else " ", fixed = TRUE)
    }
    lapply(x, function(g) {
        g <- trimws(as.character(g))
        unique(g[!is.na(g) & nzchar(g)])
    })
}


#' Gene statistics of a gseaResult, by the names its terms list
#'
#' `setReadable()` turns the genes of the terms into symbols but leaves the
#' ranked list as it was, with the pairs in `gene2Symbol`.
#'
#' @param x A `gseaResult`.
#' @return A named numeric vector.
#'
#' @importFrom methods slot slotNames
#' @author Jared Andrews
#' @rdname INTERNAL_gsea_gene_stats
#' @keywords internal
.gsea_gene_stats <- function(x) {
    stats <- methods::slot(x, "geneList")
    readable <- "readable" %in% methods::slotNames(x) && isTRUE(methods::slot(x, "readable"))
    map <- if (readable) methods::slot(x, "gene2Symbol")
    if (length(map)) {
        symbols <- unname(map[names(stats)])
        names(stats) <- ifelse(is.na(symbols), names(stats), symbols)
    }
    stats
}


#' Choose the terms a network shows
#'
#' @param sets A [.enrich_sets()] result.
#' @param terms Term names, or `NULL` for the most significant.
#' @param n The number of terms when `terms` is `NULL`.
#' @return `sets` with only those terms.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_enrich_pick
#' @keywords internal
.enrich_pick <- function(sets, terms = NULL, n = 5) {
    keep <- if (length(terms) && any(terms %in% sets$terms$term)) {
        sets$terms$term %in% terms
    } else {
        seq_len(nrow(sets$terms)) <= max(1, na_to_null(n) %||% 5)
    }
    sets$terms <- sets$terms[keep, , drop = FALSE]
    sets$genes <- sets$genes[keep]
    sets
}


#' Require igraph
#'
#' @param what What needs it, for the message.
#' @return `NULL`, invisibly.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_assert_igraph
#' @keywords internal
.assert_igraph <- function(what) {
    if (!requireNamespace("igraph", quietly = TRUE)) {
        stop(what, " needs igraph to place its nodes: install.packages('igraph').", call. = FALSE)
    }
    invisible(NULL)
}


#' Lay out a graph
#'
#' Each connected part is laid out on its own and the parts packed together, so
#' unconnected nodes do not push the rest into a corner. The same graph always
#' gets the same layout. Nodes that would cover each other, such as two terms
#' with the same genes, are pushed apart.
#'
#' @param g An `igraph` graph.
#' @param layout `"kk"`, `"fr"` or `"circle"`.
#' @param size The nodes' diameters in pixels, with any room to leave around them.
#' @return A two-column matrix of coordinates, each scaled to -1 to 1.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_network_layout
#' @keywords internal
.network_layout <- function(g, layout = "kk", size = 0) {
    if (layout == "circle") {
        return(.unit_square(igraph::layout_in_circle(g)))
    }
    place <- if (layout == "fr") igraph::layout_with_fr else igraph::layout_with_kk
    xy <- with_stable_seed(
        if (igraph::is_connected(g)) place(g) else igraph::layout_components(g, layout = place)
    )
    .unit_square(.spread_nodes(.unit_square(xy), size))
}


#' Scale coordinates to a square from -1 to 1
#'
#' @param xy A two-column matrix.
#' @return The matrix, each column running from -1 to 1, or all 0 when it does
#'   not vary.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_unit_square
#' @keywords internal
.unit_square <- function(xy) {
    for (j in 1:2) {
        r <- range(xy[, j])
        xy[, j] <- if (diff(r) < 1e-9) 0 else (xy[, j] - r[1]) / diff(r) * 2 - 1
    }
    xy
}


#' Push overlapping nodes apart
#'
#' @param xy Coordinates from -1 to 1.
#' @param size Diameters in pixels, for a plot about 800 pixels wide and 600
#'   high.
#' @param steps The most rounds of pushing.
#' @return The coordinates, no longer confined to -1 to 1.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_spread_nodes
#' @keywords internal
.spread_nodes <- function(xy, size, steps = 100) {
    n <- nrow(xy)
    if (n < 2) {
        return(xy)
    }
    scale <- c(330, 250)
    px <- sweep(xy, 2, scale, `*`)
    r <- rep_len(size, n) / 2
    need <- outer(r, r, `+`)
    for (i in seq_len(steps)) {
        dx <- outer(px[, 1], px[, 1], `-`)
        dy <- outer(px[, 2], px[, 2], `-`)
        d <- sqrt(dx^2 + dy^2)
        over <- pmax(need - d, 0)
        diag(over) <- 0
        if (max(over) < 0.5) break
        # Two nodes in one place have no direction to go in, so each pair is given one.
        same <- which(d < 1e-6 & over > 0, arr.ind = TRUE)
        if (nrow(same)) {
            angle <- (same[, 1] + same[, 2]) * 2.4
            side <- sign(same[, 1] - same[, 2])
            dx[same] <- side * cos(angle)
            dy[same] <- side * sin(angle)
            d[same] <- 1
        }
        diag(d) <- 1
        px[, 1] <- px[, 1] + rowSums(over * dx / d) / 2
        px[, 2] <- px[, 2] + rowSums(over * dy / d) / 2
    }
    sweep(px, 2, scale, `/`)
}


#' Marker diameters with areas in proportion to a count
#'
#' @param n Counts.
#' @param range The diameters, in pixels, of the smallest and largest marker
#'   allowed.
#' @return One diameter per count. The largest count gets the largest.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_node_sizes
#' @keywords internal
.node_sizes <- function(n, range = c(8, 40)) {
    pmax(range[1], range[2] * sqrt(n / max(n)))
}


#' Wrap a term's name for a label
#'
#' @param x Term names.
#' @param width The most characters per line.
#' @return `x` with `<br>` line breaks.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_wrap_term
#' @keywords internal
.wrap_term <- function(x, width = 24) {
    vapply(x, function(s) paste(strwrap(s, width), collapse = "<br>"), character(1), USE.NAMES = FALSE)
}


#' A bare plotly figure for a network
#'
#' @param traces A list of plotly traces.
#' @param title The plot title, or `NULL`.
#' @param note A line of text under the network, or `NULL`.
#' @return A built `plotly` figure without axes.
#'
#' @import plotly
#' @author Jared Andrews
#' @rdname INTERNAL_network_figure
#' @keywords internal
.network_figure <- function(traces, title = NULL, note = NULL) {
    axis <- list(visible = FALSE, range = c(-1.18, 1.18), showgrid = FALSE, zeroline = FALSE, title = list(text = ""))
    fig <- plotly_build(plot_ly(type = "scatter", mode = "markers"))
    fig$x$data <- lapply(traces, function(tr) c(tr, list(xaxis = "x", yaxis = "y")))
    fig$x$layout <- utils::modifyList(fig$x$layout, list(
        xaxis = axis, yaxis = axis, title = list(text = title %||% ""), hovermode = "closest",
        legend = list(itemsizing = "constant"), margin = list(l = 10, r = 10, t = 40, b = 30)
    ))
    if (!is.null(note)) {
        fig$x$layout$annotations <- list(list(
            text = note, x = 0, y = 0, xref = "paper", yref = "paper", xanchor = "left", yanchor = "top",
            showarrow = FALSE, font = list(size = 11, color = "#666666")
        ))
    }
    fig
}


#' Edges as one line trace
#'
#' @param x0,y0,x1,y1 End points.
#' @param color,width,opacity The line's look.
#' @param ... Further trace attributes.
#' @return A plotly trace.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_edge_trace
#' @keywords internal
.edge_trace <- function(x0, y0, x1, y1, color, width, opacity = 1, ...) {
    list(
        type = "scatter", mode = "lines", hoverinfo = "skip", opacity = opacity,
        x = as.vector(rbind(x0, x1, NA)), y = as.vector(rbind(y0, y1, NA)),
        line = list(color = color, width = width), ...
    )
}


#' A symmetric or one-sided colour scale for node values
#'
#' @param values Numeric values.
#' @param low,mid,high Colours. Values on both sides of zero run from `low`
#'   through `mid` at zero to `high`; others from `mid` to `high`.
#' @param diverging Logical; whether the values have a sign.
#' @param limit For signed values, the one drawn in the full colour, or `NULL`
#'   or 0 for the largest.
#' @return A list of plotly marker attributes: `colorscale`, `cmin`, `cmax`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_node_scale
#' @keywords internal
.node_scale <- function(values, low, mid, high, diverging, limit = NULL) {
    v <- values[is.finite(values)]
    if (diverging) {
        top <- if (is.null(limit) || limit == 0) max(abs(v), 1e-6) else abs(limit)
        list(colorscale = list(list(0, low), list(0.5, mid), list(1, high)), cmin = -top, cmax = top)
    } else {
        r <- range(v)
        if (diff(r) < 1e-9) r <- r + c(-0.5, 0.5)
        list(colorscale = list(list(0, mid), list(1, high)), cmin = r[1], cmax = r[2])
    }
}


#' The colourbar of a network's node values
#'
#' @param title Its title.
#' @param legend Logical; whether the plot has a legend, below which it goes.
#' @return A plotly `colorbar`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_node_colorbar
#' @keywords internal
.node_colorbar <- function(title, legend = FALSE) {
    list(
        title = list(text = title), len = if (legend) 0.4 else 0.6, thickness = 15, x = 1.02, xanchor = "left",
        y = if (legend) 0.05 else 0.5, yanchor = if (legend) "bottom" else "middle"
    )
}


#' Colours for terms, clusters and groups of terms
#'
#' @param groups The names to colour.
#' @param given Named colours that win, or `NULL`.
#' @param used Colours to leave out while others remain.
#' @return Colours named by group, from the default palette in order; the names
#'   used for terms in no cluster or in several groups are grey.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_term_colors
#' @keywords internal
.term_colors <- function(groups, given = NULL, used = NULL) {
    palette <- toupper(default_palettes()[["choices"]][["Defaults"]][["dittoColors"]])
    given <- given[names(given) %in% groups]
    grey <- setdiff(intersect(c("Not in a cluster", "Several", "NA"), groups), names(given))
    rest <- setdiff(groups, c(names(given), grey))
    free <- setdiff(palette, toupper(c(given, used)))
    if (length(free) < length(rest)) free <- palette
    out <- c(given, stats::setNames(rep("#A6A6A6", length(grey)), grey),
        stats::setNames(rep_len(free, length(rest)), rest))
    out[groups]
}


#' The colour picker of a module whose groups are enriched terms
#'
#' Which terms or clusters are shown changes with the module's other inputs. One
#' that stays keeps its colour, and one that is new takes a colour not in use,
#' where the shared picker would start the palette over and repeat one.
#'
#' @param input,output,session,params As a [.sci_plot_server()] `setup` gets them.
#' @param groups A reactive returning the names to colour.
#' @param defaults The module's defaults.
#' @param label The picker's label.
#' @return A `state` list: `palette_groups`, `palette_store`, and
#'   `palette.defaults`, for [VizModules::reset_group_colors()].
#'
#' @import shiny
#' @author Jared Andrews
#' @rdname INTERNAL_term_palette_state
#' @keywords internal
.term_palette_state <- function(input, output, session, params, groups, defaults, label) {
    given <- default_group_colors(defaults, "palette.colours")
    seeded <- list(palette.colours = reactive({
        lv <- groups()
        current <- unlist(input$palette.colours)
        .term_colors(lv, c(given[!names(given) %in% names(current)], current[names(current) %in% lv]))
    }))
    store <- setup_group_colors(input, "palette.colours", groups, "#A6A6A6", seeded, params)
    output$palette.selection <- .sci_palette_picker_ui(input, session, groups, store, "#A6A6A6", seeded, label)
    list(
        palette_groups = groups, palette_store = store,
        palette.defaults = list(palette.colours = reactive(.term_colors(groups(), given)))
    )
}
