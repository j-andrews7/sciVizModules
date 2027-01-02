# geneConceptNetwork and enrichmentMap.

.toy_terms <- function() {
    data.frame(
        Description = c("alpha", "beta", "gamma", "delta"),
        p.adjust = c(0.01, 0.001, 0.02, 0.03),
        geneID = c("A/B/C/D", "A/B/C", "X/Y", "D/Z"),
        stringsAsFactors = FALSE
    )
}

test_that("terms are read most significant first, with their genes", {
    s <- .enrich_sets(.toy_terms())
    expect_equal(s$terms$term, c("beta", "alpha", "gamma", "delta"))
    expect_equal(s$genes$alpha, c("A", "B", "C", "D"))
    expect_equal(s$terms$count, c(3, 4, 2, 2))
    expect_equal(s$p.name, "p.adjust")
    expect_null(s$score.name)
})

test_that("gene lists are split on whichever separator the tool uses", {
    expect_equal(.split_genes(c("A/B", "C")), list(c("A", "B"), "C"))
    expect_equal(.split_genes(c("A;B", NA)), list(c("A", "B"), character(0)))
    expect_equal(.split_genes("A, B,A"), list(c("A", "B")))
    expect_equal(.split_genes("A|B"), list(c("A", "B")))
    expect_equal(.split_genes("A B"), list(c("A", "B")))
    expect_equal(.split_genes(list(c("A", NA), "B")), list("A", "B"))
    expect_equal(.split_genes(factor("A")), list("A"))
    # The separator is the one used most, since a name can hold another.
    expect_equal(.split_genes(c("A;B/C;D", "E;F")), list(c("A", "B/C", "D"), c("E", "F")))
    expect_equal(.split_genes("A / B"), list(c("A", "B")))
})

test_that("the common tools' tables are recognised", {
    fgsea <- data.frame(pathway = c("p1", "p2"), padj = c(0.1, 0.2), NES = c(1, -1), size = 5:6)
    fgsea$leadingEdge <- list(c("A", "B"), "C")
    s <- .enrich_sets(fgsea)
    expect_equal(s$terms$score, c(1, -1))
    expect_equal(s$terms$set.size, 5:6)
    expect_equal(s$genes$p1, c("A", "B"))

    enrichr <- data.frame(Term = "t", Adjusted.P.value = 0.1, P.value = 0.01, Genes = "A;B")
    expect_equal(.enrich_sets(enrichr)$genes$t, c("A", "B"))
    # g:Profiler from R and from its site.
    gost <- data.frame(term_id = "GO:1", term_name = "t", p_value = 0.1, intersection = "A,B")
    expect_equal(.enrich_sets(gost)$genes$t, c("A", "B"))
    expect_equal(.enrich_sets(gost)$terms$p, 0.1)
    site <- data.frame(source = "GO:BP", term_name = "t", term_id = "GO:1", adjusted_p_value = 0.1,
        intersections = "A,B")
    expect_equal(.enrich_sets(site)$terms$p, 0.1)

    expect_error(.enrich_sets(data.frame(Description = "a", p = 1)), "lists each term's genes")
    expect_error(.enrich_sets(data.frame(x = "a", geneID = "A")), "names the terms")
    expect_error(.enrich_sets(data.frame(Term = "a", geneID = "")), "No term has any genes")
    expect_error(.enrich_sets(1:3, "x"), "'x' must be|lists each term's genes")
})

test_that("a term in several groups is pooled, keeping the smallest p-value", {
    df <- data.frame(
        Cluster = c("up", "down", "up"), Description = c("a", "a", "b"), p.adjust = c(0.04, 0.01, 0.02),
        geneID = c("A/B", "B/C", "D")
    )
    s <- .enrich_sets(df)
    expect_equal(s$terms$term, c("a", "b"))
    expect_equal(s$terms$p, c(0.01, 0.02))
    expect_setequal(s$genes$a, c("A", "B", "C"))
    expect_equal(s$terms$group, c("down, up", "up"))
    expect_equal(as.character(.emap_groups(cbind(s$terms, cluster = NA), "group")), c("Several", "up"))
})

test_that("clusterProfiler's classes are read through their slots", {
    skip_if_not_installed("DOSE")
    res <- .toy_terms()
    res$ID <- res$Description
    x <- methods::new(methods::getClass("enrichResult", where = asNamespace("DOSE")), result = res)
    expect_equal(.enrich_sets(x)$genes$gamma, c("X", "Y"))

    gsea <- data.frame(ID = "s", Description = "s", NES = 2, p.adjust = 0.1, core_enrichment = "GENE1/GENE2")
    g <- methods::new(methods::getClass("gseaResult", where = asNamespace("DOSE")),
        result = gsea, geneList = c(`1` = 2.5, `2` = -1, `3` = 0), readable = TRUE,
        gene2Symbol = c(`1` = "GENE1", `2` = "GENE2")
    )
    s <- .enrich_sets(g)
    expect_equal(s$fold, c(GENE1 = 2.5, GENE2 = -1, `3` = 0))
    expect_equal(s$terms$score, 2)
})

test_that("similarities match enrichplot's Jaccard index and the overlap coefficient", {
    genes <- list(a = c("A", "B", "C", "D"), b = c("A", "B"), c = "X")
    j <- .term_similarity(genes, "jaccard")
    expect_equal(j$shared[1, 2], 2)
    expect_equal(j$similarity[1, 2], 0.5)
    expect_equal(j$similarity[1, 3], 0)
    expect_equal(.term_similarity(genes, "overlap")$similarity[1, 2], 1)

    skip_if_not_installed("enrichplot")
    skip_if_not_installed("DOSE")
    data("example_ora", package = "sciVizModules", envir = environment())
    res <- utils::head(example_ora[example_ora$Cluster == "Repressed", ], 25)
    rownames(res) <- res$ID
    x <- methods::new(methods::getClass("enrichResult", where = asNamespace("DOSE")),
        result = res, pvalueCutoff = 1, qvalueCutoff = 1, pAdjustMethod = "BH", ontology = "BP",
        geneSets = stats::setNames(.split_genes(res$geneID), res$ID)
    )
    theirs <- enrichplot::pairwise_termsim(x, method = "JC", showCategory = 25)@termsim
    ours <- .term_similarity(stats::setNames(.split_genes(res$geneID), res$Description))$similarity
    upper <- upper.tri(theirs)
    expect_equal(ours[upper], unname(theirs[upper]))
})

test_that("the enrichment map joins similar terms, and names clusters by their best term", {
    skip_if_not_installed("igraph")
    fig <- enrichmentMap(.toy_terms(), min.similarity = 0.2)
    links <- attr(fig, "links")
    # alpha-beta share 3 of 4 genes; alpha-delta 1 of 5.
    expect_equal(links$similarity, c(0.75, 0.2))
    expect_equal(links$shared.genes, c(3, 1))
    tab <- attr(fig, "table")
    expect_equal(tab$term, c("beta", "alpha", "gamma", "delta"))
    expect_equal(tab$cluster, c("beta", "beta", NA, "beta"))
    expect_equal(tab$links, c(1, 2, 0, 1))
    expect_true("p.adjust" %in% names(tab))
    expect_false("score" %in% names(tab))

    strict <- enrichmentMap(.toy_terms(), min.similarity = 0.5)
    expect_equal(nrow(attr(strict, "links")), 1)
    alone <- enrichmentMap(.toy_terms(), min.similarity = 1)
    expect_equal(nrow(attr(alone, "links")), 0)
    expect_true(all(is.na(attr(alone, "table")$cluster)))
})

test_that("node areas follow gene counts, and the layout is the same every time", {
    skip_if_not_installed("igraph")
    size <- .node_sizes(c(4, 16), c(1, 40))
    expect_equal(size[2] / size[1], 2)
    set.seed(1)
    before <- stats::runif(1)
    set.seed(1)
    a <- enrichmentMap(.toy_terms(), color.by = "p")
    expect_equal(stats::runif(1), before)
    b <- enrichmentMap(.toy_terms(), color.by = "p")
    expect_equal(a$x$data, b$x$data)
    nodes <- a$x$data[[length(a$x$data)]]
    expect_equal(unlist(nodes$marker$color), -log10(c(0.001, 0.01, 0.02, 0.03)))
    expect_error(enrichmentMap(.toy_terms()[0, ]), "No term")
})

test_that("nodes in one place are pushed apart", {
    xy <- rbind(c(0, 0), c(0, 0), c(0.001, 0), c(1, 1))
    out <- .spread_nodes(xy, 30)
    px <- sweep(out, 2, c(330, 250), `*`)
    expect_gt(min(stats::dist(px)), 29)
    expect_equal(out[4, ], c(1, 1))
    expect_equal(.spread_nodes(xy[1, , drop = FALSE], 30), xy[1, , drop = FALSE])
})

test_that("the gene-concept network joins terms to genes and colours genes by fold change", {
    skip_if_not_installed("igraph")
    lfc <- c(A = 1, A = -3, B = 0.5, Z = 2, other = 9)
    fig <- geneConceptNetwork(.toy_terms(), lfc, terms = c("alpha", "delta"), fold.limit = 2)
    tab <- attr(fig, "table")
    expect_setequal(tab$gene, c("A", "B", "C", "D", "Z"))
    expect_equal(tab$gene[1], "D")
    expect_equal(tab$terms[1], 2)
    # The larger of a symbol's two values.
    expect_equal(tab$fold.change[tab$gene == "A"], -3)
    expect_true(is.na(tab$fold.change[tab$gene == "C"]))
    colored <- Filter(function(t) !is.null(t$marker$colorscale), fig$x$data)
    expect_length(colored, 1)
    expect_equal(colored[[1]]$marker$cmax, 2)
    legend <- vapply(Filter(function(t) isTRUE(t$showlegend), fig$x$data), function(t) t$name, character(1))
    expect_equal(legend, c("alpha", "delta"))

    plain <- geneConceptNetwork(.toy_terms(), n.terms = 1)
    expect_false("fold.change" %in% names(attr(plain, "table")))
    expect_warning(.cnet_input(.toy_terms(), c(q = 1)), "not coloured")
    expect_error(.cnet_input(.toy_terms(), 1:3), "named by gene")
})

test_that("gene labels follow the mode, and a gene may share a term's name", {
    skip_if_not_installed("igraph")
    df <- data.frame(Term = c("A", "B"), p = c(0.1, 0.2), geneID = c("A/B/C", "C/D"))
    labels <- function(mode) {
        fig <- geneConceptNetwork(df, label.genes = mode)
        genes <- Filter(function(t) identical(t$name, "Genes"), fig$x$data)[[1]]
        x <- unlist(genes$text)
        x[nzchar(x)]
    }
    expect_equal(labels("all"), c("A", "B", "C", "D"))
    expect_equal(labels("auto"), c("A", "B", "C", "D"))
    expect_equal(labels("shared"), "C")
    expect_length(labels("none"), 0)
})

test_that("a term keeps its colour as others come and go, and a new one takes a free colour", {
    first <- .term_colors(c("a", "b", "c"))
    expect_equal(anyDuplicated(first), 0)
    then <- .term_colors(c("b", "d", "c"), first)
    expect_equal(then[c("b", "c")], first[c("b", "c")])
    expect_false(then[["d"]] %in% first[c("b", "c")])
    expect_equal(.term_colors(c("Not in a cluster", "a"))[["Not in a cluster"]], "#A6A6A6")
    expect_equal(.term_colors("Several", c(Several = "#000000"))[["Several"]], "#000000")
    expect_length(.term_colors(paste0("t", 1:100)), 100)
})

test_that("the colourbar names the statistic, and only what it can colour is coloured", {
    skip_if_not_installed("igraph")
    title <- function(fig) {
        bars <- lapply(fig$x$data, function(tr) tr$marker$colorbar$title$text)
        unlist(bars)
    }
    sets <- .toy_terms()
    genes <- unique(unlist(.enrich_sets(sets)$genes))
    lfc <- stats::setNames(seq(-2, 2, length.out = length(genes)), genes)
    expect_match(title(geneConceptNetwork(sets, lfc)), "fold change")
    expect_identical(title(geneConceptNetwork(sets, lfc, fold.name = "t")), "t")

    # A gseaResult's ranked list can hold any statistic.
    if (!methods::isClass("gseaResult")) {
        methods::setClass("gseaResult", methods::representation(result = "data.frame", geneList = "numeric"),
            where = environment())
    }
    if (setequal(methods::slotNames("gseaResult"), c("result", "geneList"))) {
        sets$core_enrichment <- sets$geneID
        gsea <- methods::new("gseaResult", result = sets, geneList = lfc)
        expect_identical(title(geneConceptNetwork(gsea)), "Ranking statistic")
    }

    # A limit of 0 has no scale, so it is taken as none given.
    expect_equal(.node_scale(c(-1, 3), "a", "b", "c", TRUE, 0)$cmax, 3)
    # No term has a score to colour by.
    sets$NES <- NA_real_
    expect_no_warning(plotly::plotly_build(enrichmentMap(sets, color.by = "score")))
})
