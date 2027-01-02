.emap_similarities <- c("Jaccard index" = "jaccard", "Overlap coefficient" = "overlap")
.emap_label_modes <- c("Clusters' top terms" = "clusters", "All terms" = "all", "None" = "none")


#' Enrichment map
#'
#' Enriched terms as a network, joined where they share genes, so the many
#' redundant terms of an enrichment analysis gather into a few groups. This is
#' the plot of `enrichplot::emapplot()`.
#'
#' @details
#' Two terms are joined when the similarity of their gene lists reaches
#' `min.similarity`, and wider lines are more similar. The Jaccard index is the
#' genes in both over the genes in either, as `enrichplot::pairwise_termsim()`
#' has it. The overlap coefficient divides by the smaller list instead, so a term
#' whose genes are all within a broader one's scores 1.
#'
#' The gene lists are the genes behind each term's enrichment that the table
#' lists (see [geneConceptNetwork()] for the columns read), not the terms' full
#' gene sets.
#'
#' Clusters are the communities of this network, found by greedy modularity
#' ([igraph::cluster_fast_greedy()]) and named by their most significant term.
#' They depend on `min.similarity`, so use them to read the map; they are not a
#' test.
#'
#' A term found in several groups (`compareCluster()`) is one node, with the
#' genes of all of them and its smallest p-value. Coloured by group, it is
#' `"Several"`.
#'
#' @param data A data frame with one row per term and a column of its genes, or
#'   a clusterProfiler `enrichResult`, `gseaResult` or `compareClusterResult`.
#' @param n.terms The number of most significant terms to show.
#' @param similarity `"jaccard"` or `"overlap"`.
#' @param min.similarity The similarity from which two terms are joined.
#' @param color.by `"cluster"`, `"p"` (the `-log10` p-value), `"score"` (the
#'   normalised enrichment score) or `"group"`.
#' @param label `"clusters"` to name each cluster's most significant term and
#'   the terms in none, `"all"` or `"none"`.
#' @param layout `"kk"`, `"fr"` or `"circle"`, as in [geneConceptNetwork()].
#' @param colors Named colours for the clusters or groups, or `NULL`.
#' @param low.color,mid.color,high.color Colours of the node values. Scores run
#'   from `low.color` through `mid.color` at zero to `high.color`, and p-values
#'   from `mid.color` to `high.color`.
#' @param edge.color Colour of the edges.
#' @param node.size Diameter of the largest term's node, in pixels. Node areas
#'   are in proportion to the number of genes.
#' @param label.size Font size of the labels.
#' @param main Optional plot title.
#'
#' @return A `plotly` object. Attribute `"table"` holds one row per term (its
#'   cluster, genes, p-value and number of links), and `"links"` one row per
#'   edge (the two terms, their shared genes and similarity).
#'
#' @references Merico D, Isserlin R, Stueker O, Emili A, Bader GD (2010).
#' Enrichment Map: a network-based method for gene-set enrichment visualization
#' and interpretation. *PLOS ONE* 5, e13984.
#'
#' @import plotly
#' @seealso [enrichmentMapServer()], [geneConceptNetwork()], [enrichmentDotPlotServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' data(example_ora)
#' if (requireNamespace("igraph", quietly = TRUE)) {
#'     fig <- enrichmentMap(example_ora, n.terms = 30)
#'     fig
#'     head(attr(fig, "links"))
#' }
enrichmentMap <- function(data, n.terms = 30, similarity = c("jaccard", "overlap"), min.similarity = 0.2,
                          color.by = c("cluster", "p", "score", "group"), label = c("clusters", "all", "none"),
                          layout = c("kk", "fr", "circle"), colors = NULL,
                          low.color = "#2166AC", mid.color = "#F7F7F7", high.color = "#B2182B",
                          edge.color = "#B8B8B8", node.size = 40, label.size = 11, main = NULL) {
    .assert_igraph("The enrichment map")
    similarity <- match.arg(similarity)
    color.by <- match.arg(color.by)
    label <- match.arg(label)
    layout <- match.arg(layout)
    map <- .emap_graph(data, n.terms, similarity, min.similarity)
    terms <- map$terms
    links <- map$links
    color.by <- if (color.by %in% .emap_color_choices(map)) color.by else "cluster"

    size <- .node_sizes(terms$count, c(6, na_to_null(node.size) %||% 40))
    lead <- !duplicated(terms$cluster) | is.na(terms$cluster)
    named <- switch(label, all = rep(TRUE, nrow(terms)), none = rep(FALSE, nrow(terms)), clusters = lead)
    xy <- .network_layout(map$graph, layout, size + ifelse(named, 24, 6))
    hover <- vapply(seq_len(nrow(terms)), function(i) .term_hover(terms[i, ], map$p.name, map$score.name),
        character(1))

    # A trace has one line width, so similarities are drawn in four steps.
    edges <- list()
    if (nrow(links)) {
        step <- cut(links$similarity, c(-Inf, 0.25, 0.5, 0.75, Inf), labels = FALSE, right = FALSE)
        edges <- lapply(sort(unique(step)), function(s) {
            k <- links[step == s, ]
            .edge_trace(xy[k$from, 1], xy[k$from, 2], xy[k$to, 1], xy[k$to, 2], edge.color, s, 0.7,
                name = "Links", showlegend = FALSE)
        })
    }
    node_trace <- function(k, marker, name = "Terms", legend = FALSE) {
        list(
            type = "scatter", mode = if (any(named[k])) "markers+text" else "markers",
            x = as.list(xy[k, 1]), y = as.list(xy[k, 2]),
            text = as.list(ifelse(named[k], .wrap_term(terms$term[k]), "")),
            textposition = "top center", textfont = list(size = label.size, color = "#222222"),
            hovertext = as.list(hover[k]), hoverinfo = "text", name = name, legendgroup = name, showlegend = legend,
            marker = utils::modifyList(
                list(size = as.list(size[k]), opacity = 0.9, line = list(color = "#FFFFFF", width = 1)), marker
            ),
            cliponaxis = FALSE
        )
    }

    if (color.by %in% c("cluster", "group")) {
        group <- .emap_groups(terms, color.by)
        colors <- .term_colors(levels(group), colors)
        nodes <- lapply(levels(group), function(g) {
            node_trace(group == g, list(color = colors[[g]]), .wrap_term(g, 32), TRUE)
        })
    } else {
        value <- if (color.by == "p") .neg_log10_p(terms$p) else terms$score
        ok <- is.finite(value)
        title <- if (color.by == "p") sprintf("-log<sub>10</sub><br>%s", map$p.name) else map$score.name
        nodes <- c(
            if (any(!ok)) list(node_trace(!ok, list(color = "#B0B0B0"))),
            if (any(ok)) {
                list(node_trace(ok, c(
                    list(color = as.list(value[ok]), showscale = TRUE, colorbar = .node_colorbar(title),
                        line = list(color = "#555555", width = 0.75)),
                    .node_scale(value[ok], low.color, mid.color, high.color, color.by == "score")
                )))
            }
        )
    }

    counts <- range(terms$count)
    fig <- .network_figure(c(edges, nodes), main, sprintf(
        "Node area: genes per term (%s). Lines join terms with a similarity of %s or more.",
        if (diff(counts) > 0) paste(counts, collapse = " to ") else counts[1], format(map$min.similarity)
    ))
    table <- data.frame(
        term = terms$term, cluster = terms$cluster, genes = terms$count, p = terms$p, score = terms$score,
        group = terms$group, links = tabulate(c(links$from, links$to), nrow(terms)), stringsAsFactors = FALSE
    )
    names(table)[names(table) == "p"] <- map$p.name %||% "p"
    names(table)[names(table) == "score"] <- map$score.name %||% "score"
    table <- table[!vapply(table, function(v) all(is.na(v)), logical(1)) | names(table) == "cluster"]
    attr(fig, "table") <- table
    attr(fig, "links") <- data.frame(
        term.1 = terms$term[links$from], term.2 = terms$term[links$to],
        shared.genes = links$shared, similarity = links$similarity, stringsAsFactors = FALSE
    )
    fig
}


#' The terms, links and clusters of an enrichment map
#'
#' @param data,n.terms,similarity,min.similarity As for [enrichmentMap()].
#' @return The [.enrich_sets()] result for the terms shown, with `cluster` added
#'   to `terms`, and `links` (`from`, `to`, `shared`, `similarity`), the
#'   `igraph` `graph` and the `min.similarity` used.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_emap_graph
#' @keywords internal
.emap_graph <- function(data, n.terms = 30, similarity = "jaccard", min.similarity = 0.2) {
    cut <- min(max(na_to_null(min.similarity) %||% 0.2, 0.01), 1)
    sets <- .enrich_pick(.enrich_sets(data), n = na_to_null(n.terms) %||% 30)
    sim <- .term_similarity(sets$genes, similarity)
    pairs <- which(upper.tri(sim$similarity) & sim$similarity >= cut, arr.ind = TRUE)
    links <- data.frame(
        from = pairs[, 1], to = pairs[, 2], shared = sim$shared[pairs], similarity = sim$similarity[pairs]
    )
    n <- nrow(sets$terms)
    g <- igraph::make_empty_graph(n, directed = FALSE)
    if (nrow(links)) g <- igraph::add_edges(g, as.vector(t(links[c("from", "to")])), similarity = links$similarity)

    member <- if (nrow(links)) {
        igraph::membership(igraph::cluster_fast_greedy(g, weights = links$similarity))
    } else {
        seq_len(n)
    }
    member <- as.integer(member)
    # Terms come most significant first, so a cluster's first is its best.
    lead <- sets$terms$term[match(member, member)]
    sets$terms$cluster <- ifelse(tabulate(member, n)[member] > 1, lead, NA_character_)
    c(sets, list(links = links, graph = g, min.similarity = cut))
}


#' Similarity of gene lists
#'
#' @param genes A list of character vectors without repeats.
#' @param method `"jaccard"` or `"overlap"`.
#' @return A list of two square matrices, `shared` (genes in both) and
#'   `similarity`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_term_similarity
#' @keywords internal
.term_similarity <- function(genes, method = "jaccard") {
    all <- unique(unlist(genes, use.names = FALSE))
    m <- matrix(0, length(genes), length(all))
    m[cbind(rep(seq_along(genes), lengths(genes)), match(unlist(genes, use.names = FALSE), all))] <- 1
    shared <- tcrossprod(m)
    n <- diag(shared)
    whole <- if (method == "overlap") outer(n, n, pmin) else outer(n, n, `+`) - shared
    list(shared = shared, similarity = shared / whole)
}


#' What an enrichment map's nodes can be coloured by
#'
#' @param x A [.enrich_sets()] or [.emap_graph()] result, or `NULL`.
#' @return A named character vector of choices.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_emap_color_choices
#' @keywords internal
.emap_color_choices <- function(x) {
    if (is.null(x)) {
        return(c("Cluster" = "cluster"))
    }
    c(
        "Cluster" = "cluster",
        if (!is.null(x$p.name)) stats::setNames("p", paste0("-log10 ", x$p.name)),
        if (!is.null(x$score.name)) stats::setNames("score", x$score.name),
        if (!is.null(x$group.name)) stats::setNames("group", x$group.name)
    )
}


#' The groups an enrichment map's nodes are coloured by
#'
#' @param terms The map's terms.
#' @param color.by `"cluster"` or `"group"`.
#' @return A factor; clusters from the most significant, then the unclustered
#'   terms, or the groups, then the terms in several.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_emap_groups
#' @keywords internal
.emap_groups <- function(terms, color.by) {
    if (color.by == "cluster") {
        x <- ifelse(is.na(terms$cluster), "Not in a cluster", terms$cluster)
        last <- "Not in a cluster"
    } else {
        x <- ifelse(is.na(terms$group), "NA", ifelse(grepl(", ", terms$group, fixed = TRUE), "Several", terms$group))
        last <- c("Several", "NA")
    }
    seen <- unique(x)
    factor(x, levels = c(setdiff(seen, last), intersect(last, seen)))
}


#' Default inputs for the enrichmentMap module
#'
#' @param x A [.enrich_sets()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_emap_defaults
#' @keywords internal
.emap_defaults <- function(x, defaults = NULL) {
    list(
        n.terms = get_default(defaults, "n.terms", 30, is.numeric),
        similarity = get_default(defaults, "similarity", "jaccard", function(v) v %in% .emap_similarities),
        min.similarity = get_default(defaults, "min.similarity", 0.2, is.numeric),
        color.by = get_default(defaults, "color.by", "cluster", function(v) v %in% .emap_color_choices(x)),
        label = get_default(defaults, "label", "clusters", function(v) v %in% .emap_label_modes),
        layout = get_default(defaults, "layout", "kk", function(v) v %in% .network_layouts),
        low.color = get_default(defaults, "low.color", "#2166AC", is.character),
        mid.color = get_default(defaults, "mid.color", "#F7F7F7", is.character),
        high.color = get_default(defaults, "high.color", "#B2182B", is.character),
        edge.color = get_default(defaults, "edge.color", "#B8B8B8", is.character),
        node.size = get_default(defaults, "node.size", 40, is.numeric),
        label.size = get_default(defaults, "label.size", 11, is.numeric)
    )
}
