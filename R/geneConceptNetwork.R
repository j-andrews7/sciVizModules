# Which genes geneConceptNetwork() names, as its control lists them.
.cnet_label_modes <- c(
    "Automatic" = "auto", "All" = "all", "In several terms" = "shared", "None" = "none"
)


#' Gene-concept network
#'
#' The genes behind enriched terms, as a network: each term is joined to its
#' genes, so genes that several terms share stand between them. This is the
#' plot of `enrichplot::cnetplot()`.
#'
#' @details
#' Terms that overlap heavily rest on the same genes, and should not be read as
#' separate findings.
#'
#' The genes come from clusterProfiler's results directly, or from a data frame
#' column with a usual name: `geneID`, `core_enrichment`, `leadingEdge` (fgsea,
#' as a list), `intersection` (g:Profiler), `Genes` (Enrichr, DAVID),
#' `Lead_genes` (GSEApy) and others, separated by slashes, commas, semicolons,
#' bars or spaces. A GSEA result lists the leading-edge genes only.
#'
#' With `label.genes = "auto"`, every gene is named when there are 60 or fewer,
#' and only those in several terms when there are more.
#'
#' The size of a term's node is its number of genes shown, by area.
#'
#' @param enrichment A clusterProfiler `enrichResult`, `gseaResult` or
#'   `compareClusterResult`, or a data frame with one row per term and a column
#'   of its genes. A list of `enrichment` and `fold.changes` is accepted too.
#' @param fold.changes A numeric vector of fold changes, or another statistic,
#'   named by gene as the terms list them. Default: a `gseaResult`'s ranked
#'   list, or none.
#' @param terms The terms to show, by name. Default: the `n.terms` most
#'   significant.
#' @param n.terms How many terms to show when `terms` is not given.
#' @param label.genes `"auto"`, `"all"`, `"shared"` or `"none"`; see Details.
#' @param label.terms Logical; write the terms' names in the network.
#' @param layout `"kk"` (Kamada-Kawai), `"fr"` (Fruchterman-Reingold) or
#'   `"circle"`.
#' @param colors Named colours for the terms, or `NULL`.
#' @param low.color,mid.color,high.color Colours of negative, zero and positive
#'   fold changes.
#' @param fold.limit The fold change drawn in the full colour; larger ones look
#'   the same. `NULL` takes the largest, which a single gene can set.
#' @param gene.color Colour of genes without a fold change.
#' @param gene.size Diameter of the genes' nodes.
#' @param label.size Font size of the gene names; terms are a little larger.
#' @param fold.name Title of the fold change colourbar. Default: `"log2 fold
#'   change"` for `fold.changes`, and `"Ranking statistic"` for the ranked list of
#'   a `gseaResult`, which can hold any statistic.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per gene: the
#'   number of terms it is in, its fold change and the terms.
#'
#' @import plotly
#' @seealso [geneConceptNetworkServer()], [enrichmentMap()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_ora)
#' data(airway_deseq2)
#' lfc <- setNames(airway_deseq2$log2FoldChange, airway_deseq2$symbol)
#' if (requireNamespace("igraph", quietly = TRUE)) {
#'     geneConceptNetwork(example_ora, lfc, n.terms = 4)
#' }
geneConceptNetwork <- function(enrichment, fold.changes = NULL, terms = NULL, n.terms = 5,
                               label.genes = c("auto", "all", "shared", "none"), label.terms = TRUE,
                               layout = c("kk", "fr", "circle"), colors = NULL,
                               low.color = "#2166AC", mid.color = "#F7F7F7", high.color = "#B2182B",
                               fold.limit = NULL, gene.color = "#B0B0B0", gene.size = 11, label.size = 10,
                               fold.name = NULL, main = NULL) {
    .assert_igraph("The gene-concept network")
    label.genes <- match.arg(label.genes)
    layout <- match.arg(layout)
    x <- .cnet_input(enrichment, fold.changes)
    sets <- .enrich_pick(x$sets, terms, n.terms)
    fold <- x$fold
    fold.name <- fold.name %||% if (x$ranked) "Ranking statistic" else "log<sub>2</sub> fold change"

    links <- data.frame(
        term = rep(sets$terms$term, lengths(sets$genes)), gene = unlist(sets$genes, use.names = FALSE),
        stringsAsFactors = FALSE
    )
    genes <- unique(links$gene)
    n_terms <- as.integer(table(factor(links$gene, levels = genes)))
    colors <- .term_colors(sets$terms$term, colors)

    # A gene can share a term's name, so the nodes are numbered.
    nt <- nrow(sets$terms)
    from <- match(links$term, sets$terms$term)
    to <- nt + match(links$gene, genes)
    g <- igraph::make_graph(as.vector(rbind(from, to)), n = nt + length(genes), directed = FALSE)
    size <- .node_sizes(sets$terms$count, c(14, 44))
    xy <- .network_layout(g, layout, c(size + 14, rep(gene.size + 10, length(genes))))
    term_xy <- xy[seq_len(nt), , drop = FALSE]
    gene_xy <- xy[nt + seq_along(genes), , drop = FALSE]

    value <- if (is.null(fold)) rep(NA_real_, length(genes)) else unname(fold[genes])
    named <- switch(label.genes,
        all = rep(TRUE, length(genes)), none = rep(FALSE, length(genes)), shared = n_terms > 1,
        auto = if (length(genes) <= 60) rep(TRUE, length(genes)) else n_terms > 1
    )

    edges <- lapply(seq_len(nt), function(i) {
        k <- from == i
        .edge_trace(
            term_xy[from[k], 1], term_xy[from[k], 2], xy[to[k], 1], xy[to[k], 2],
            colors[[i]], 1, 0.6, name = sets$terms$term[i], legendgroup = sets$terms$term[i], showlegend = FALSE
        )
    })
    hover <- sprintf("<b>%s</b><br>%s", genes, vapply(genes, function(g) {
        paste(links$term[links$gene == g], collapse = "<br>")
    }, character(1)))
    has <- is.finite(value)
    hover[has] <- sprintf("%s<br>%s: %.2f", hover[has], fold.name, value[has])
    gene_trace <- function(k, marker) {
        list(
            type = "scatter", mode = if (any(named[k])) "markers+text" else "markers",
            x = as.list(gene_xy[k, 1]), y = as.list(gene_xy[k, 2]), text = as.list(ifelse(named[k], genes[k], "")),
            textposition = "top center", textfont = list(size = label.size, color = "#333333"),
            hovertext = as.list(hover[k]), hoverinfo = "text", showlegend = FALSE, name = "Genes",
            marker = c(list(size = gene.size, opacity = 1, line = list(color = "#555555", width = 0.75)), marker),
            cliponaxis = FALSE
        )
    }
    nodes <- c(
        if (any(!has)) list(gene_trace(!has, list(color = gene.color))),
        if (any(has)) {
            list(gene_trace(has, c(
                list(color = as.list(value[has]), showscale = TRUE, colorbar = .node_colorbar(fold.name, TRUE)),
                .node_scale(value[has], low.color, mid.color, high.color, TRUE, na_to_null(fold.limit))
            )))
        }
    )
    hubs <- lapply(seq_len(nt), function(i) {
        tm <- sets$terms[i, ]
        list(
            type = "scatter", mode = if (isTRUE(label.terms)) "markers+text" else "markers",
            x = list(term_xy[i, 1]), y = list(term_xy[i, 2]), text = list(paste0("<b>", .wrap_term(tm$term), "</b>")),
            textposition = "middle center", textfont = list(size = label.size + 2, color = "#000000"),
            hovertext = list(.term_hover(tm, sets$p.name, sets$score.name)), hoverinfo = "text",
            name = tm$term, legendgroup = tm$term, showlegend = TRUE,
            marker = list(
                size = size[i], color = colors[[i]], opacity = 0.85, line = list(color = "#FFFFFF", width = 1)
            ),
            cliponaxis = FALSE
        )
    })

    fig <- .network_figure(c(edges, nodes, hubs), main)
    table <- data.frame(
        gene = genes, terms = n_terms, fold.change = value,
        in.terms = vapply(genes, function(g) paste(links$term[links$gene == g], collapse = "; "), character(1)),
        stringsAsFactors = FALSE
    )
    if (is.null(fold)) table$fold.change <- NULL
    table <- table[order(-table$terms, table$gene), ]
    rownames(table) <- NULL
    attr(fig, "table") <- table
    fig
}


#' Hover text of a term's node
#'
#' @param tm One row of [.enrich_sets()]'s `terms`.
#' @param p.name,score.name The columns its p-value and score came from.
#' @return The text.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_term_hover
#' @keywords internal
.term_hover <- function(tm, p.name = NULL, score.name = NULL) {
    paste(c(
        paste0("<b>", tm$term, "</b>"),
        paste0(tm$count, " genes", if (is.finite(tm$set.size)) sprintf(" (set size %s)", tm$set.size)),
        if (is.finite(tm$p)) paste0(p.name, ": ", format(tm$p, digits = 3)),
        if (is.finite(tm$score)) paste0(score.name, ": ", format(tm$score, digits = 3)),
        if (!is.na(tm$group)) tm$group
    ), collapse = "<br>")
}


#' Read the gene-concept network's input
#'
#' @param x As `enrichment` in [geneConceptNetwork()].
#' @param fold.changes As there; wins over what `x` carries.
#' @param arg Argument name for error messages.
#' @return A list with `sets`, a [.enrich_sets()] result, `fold`, a named
#'   numeric vector or `NULL`, and `ranked`, whether that is a `gseaResult`'s
#'   ranked list.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_cnet_input
#' @keywords internal
.cnet_input <- function(x, fold.changes = NULL, arg = "enrichment") {
    if (inherits(x, "cnet_input")) {
        return(x)
    }
    if (is.list(x) && !is.data.frame(x) && !isS4(x) && !is.null(x[["enrichment"]])) {
        fold.changes <- fold.changes %||% x[["fold.changes"]]
        x <- x[["enrichment"]]
    }
    sets <- .enrich_sets(x, arg)
    ranked <- is.null(fold.changes) && !is.null(sets$fold)
    fold <- fold.changes %||% sets$fold
    if (!is.null(fold)) {
        if (!is.numeric(fold) || is.null(names(fold))) {
            stop("'fold.changes' must be a numeric vector named by gene.", call. = FALSE)
        }
        # Several features can share a symbol; the largest change is the one shown.
        fold <- fold[is.finite(fold) & !is.na(names(fold))]
        fold <- fold[order(-abs(fold))]
        fold <- fold[!duplicated(names(fold))]
        if (!any(names(fold) %in% unlist(sets$genes))) {
            warning("None of the fold changes' names are among the terms' genes, so genes are not coloured. ",
                "Name them with the identifiers the terms list.", call. = FALSE)
            fold <- NULL
        }
    }
    structure(list(sets = sets, fold = fold, ranked = ranked), class = "cnet_input")
}


#' The example enrichment with its genes' fold changes
#'
#' @return A list with `enrichment` (`example_ora`) and `fold.changes`, the
#'   DESeq2 fold changes of `airway_deseq2` by symbol.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_ora_example
#' @keywords internal
.ora_example <- function() {
    res <- .sci_example_data("airway_deseq2")
    list(
        enrichment = .sci_example_data("example_ora"),
        fold.changes = stats::setNames(res$log2FoldChange, res$symbol)
    )
}


#' Default inputs for the geneConceptNetwork module
#'
#' @param x A [.cnet_input()] result.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_cnet_defaults
#' @keywords internal
.cnet_defaults <- function(x, defaults = NULL) {
    terms <- x$sets$terms$term
    list(
        terms = get_default(defaults, "terms", character(0), function(v) all(v %in% terms)),
        n.terms = get_default(defaults, "n.terms", 5, is.numeric),
        label.genes = get_default(defaults, "label.genes", "auto", function(v) v %in% .cnet_label_modes),
        label.terms = get_default(defaults, "label.terms", TRUE, is.logical),
        layout = get_default(defaults, "layout", "kk", function(v) v %in% .network_layouts),
        low.color = get_default(defaults, "low.color", "#2166AC", is.character),
        mid.color = get_default(defaults, "mid.color", "#F7F7F7", is.character),
        high.color = get_default(defaults, "high.color", "#B2182B", is.character),
        fold.limit = get_default(defaults, "fold.limit", NA, function(v) is.na(v) || (is.numeric(v) && v > 0)),
        gene.color = get_default(defaults, "gene.color", "#B0B0B0", is.character),
        gene.size = get_default(defaults, "gene.size", 11, is.numeric),
        label.size = get_default(defaults, "label.size", 10, is.numeric)
    )
}
