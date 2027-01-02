# Tests for the microbiome modules (taxaAbundanceBar, alphaDiversity,
# betaOrdination, rarefactionCurves). Indices, distances and tests are checked
# against vegan, and the readers against phyloseq and TreeSummarizedExperiment,
# where those are installed.

test_that("diversity indices match vegan", {
    skip_if_not_installed("vegan")
    mb <- small_microbiome()
    x <- t(mb$counts)
    out <- alpha_diversity(mb, depth = 500)
    est <- vegan::estimateR(x)
    expect_equal(out$Observed, unname(vegan::specnumber(x)))
    expect_equal(out$Chao1, unname(est["S.chao1", ]))
    expect_equal(out$Shannon, unname(vegan::diversity(x)))
    expect_equal(out$Simpson, unname(vegan::diversity(x, "simpson")))
    expect_equal(out$InvSimpson, unname(vegan::diversity(x, "invsimpson")))
    expect_equal(out$Rarefied, as.numeric(vegan::rarefy(x, 500)))
    expect_identical(out$group, mb$samples$group)
})

test_that("diversity copes with empty samples, shallow samples and relative abundances", {
    mb <- small_microbiome()
    mb$counts[, 1] <- 0
    out <- alpha_diversity(mb)
    expect_true(is.na(out$Shannon[1]))
    expect_equal(out$Observed[1], 0)
    shallowest <- which.min(replace(out$Reads, 1, Inf))
    expect_equal(out$Rarefied[shallowest], out$Observed[shallowest])
    expect_true(all(is.na(alpha_diversity(mb, depth = 1e6)$Rarefied)))

    share <- small_microbiome()
    share$counts <- sweep(share$counts, 2, colSums(share$counts), "/")
    rel <- alpha_diversity(share)
    expect_true(all(is.na(rel$Chao1)))
    expect_equal(rel$Shannon, alpha_diversity(small_microbiome())$Shannon)
    expect_error(rarefactionCurves(share), "whole-number")
})

test_that("distances match vegan", {
    skip_if_not_installed("vegan")
    mb <- small_microbiome()
    x <- t(mb$counts)
    rel <- x / rowSums(x)
    same <- function(ours, theirs) expect_equal(as.vector(ours), as.vector(theirs))
    same(.mb_distance(mb$counts, "bray"), vegan::vegdist(rel, "bray"))
    same(.mb_distance(mb$counts, "bray", relative = FALSE), vegan::vegdist(x, "bray"))
    same(.mb_distance(mb$counts, "jaccard"), vegan::vegdist(rel, "jaccard"))
    same(.mb_distance(mb$counts, "jaccard.binary"), vegan::vegdist(x, "jaccard", binary = TRUE))
    same(.mb_distance(mb$counts, "aitchison"), vegan::vegdist(x, "aitchison", pseudocount = 1))
    same(.mb_distance(mb$counts, "hellinger"), dist(vegan::decostand(x, "hellinger")))
    expect_error(.mb_distance(cbind(mb$counts, empty = 0)), "empty")
})

test_that("PERMANOVA matches vegan's adonis2", {
    skip_if_not_installed("vegan")
    mb <- small_microbiome()
    d <- .mb_distance(mb$counts, "bray")
    ours <- .mb_permanova(d, mb$samples$group)
    theirs <- vegan::adonis2(d ~ group, data = mb$samples, permutations = 99)
    expect_equal(ours$r2, theirs$R2[1])
    expect_equal(ours$f, theirs$F[1])
    # The groups differ completely: only the 2 of 70 splits that match them do as well.
    expect_lt(ours$p, 0.06)
    expect_identical(ours, .mb_permanova(d, mb$samples$group))

    expect_null(.mb_permanova(d, rep("one", 8)))
    expect_null(.mb_permanova(d, letters[1:8]))
    expect_identical(.mb_permanova(d, replace(mb$samples$group, 1, NA))$n, 7L)
})

test_that("the ordination matches cmdscale, and NMDS reports its stress", {
    mb <- small_microbiome()
    ord <- beta_ordination(mb, "bray", n.axes = 3)
    fit <- cmdscale(ord$distance, k = 3, eig = TRUE)
    expect_equal(unname(as.matrix(ord$points[paste0("Axis", 1:3)])), unname(fit$points))
    expect_equal(ord$variance[["Axis1"]], fit$eig[1] / sum(fit$eig[fit$eig > 0]) * 100)
    expect_null(ord$stress)
    expect_identical(ord$points$group, mb$samples$group)

    phylum <- beta_ordination(mb, "bray", rank = "Phylum")
    expect_equal(as.vector(phylum$distance), as.vector(.mb_distance(rowsum(mb$counts, mb$taxonomy$Phylum), "bray")))
    expect_error(beta_ordination(list(counts = mb$counts[, 1:3])), "four samples")

    skip_if_not_installed("vegan")
    nmds <- beta_ordination(mb, method = "NMDS")
    expect_true(is.numeric(nmds$stress))
    expect_null(nmds$variance)
})

test_that("every container is read to the same experiment", {
    mb <- small_microbiome()
    plain <- .mb_input(mb)
    expect_identical(unique(plain$taxonomy$Phylum), c("P1", "P2", "P3"))

    se <- SummarizedExperiment::SummarizedExperiment(
        list(counts = mb$counts), rowData = mb$taxonomy, colData = mb$samples
    )
    expect_equal(.mb_input(se)$counts, plain$counts)
    expect_equal(.mb_input(se)$taxonomy, plain$taxonomy)
    expect_equal(as.data.frame(.mb_input(se)$samples), plain$samples)

    skip_if_not_installed("TreeSummarizedExperiment")
    tse <- methods::as(methods::as(se, "SingleCellExperiment"), "TreeSummarizedExperiment")
    expect_equal(.mb_input(tse)$counts, plain$counts)
})

test_that("a phyloseq object is read whichever way its table is stored", {
    skip_if_not_installed("phyloseq")
    mb <- small_microbiome()
    plain <- .mb_input(mb)
    tax <- phyloseq::tax_table(as.matrix(mb$taxonomy))
    sam <- phyloseq::sample_data(mb$samples)
    rows <- phyloseq::phyloseq(phyloseq::otu_table(mb$counts, taxa_are_rows = TRUE), tax, sam)
    cols <- phyloseq::phyloseq(phyloseq::otu_table(t(mb$counts), taxa_are_rows = FALSE), tax, sam)
    for (ps in list(rows, cols)) {
        got <- .mb_input(ps)
        expect_equal(got$counts, plain$counts)
        expect_equal(got$taxonomy, plain$taxonomy)
        expect_equal(as.data.frame(got$samples), plain$samples)
    }
    bare <- .mb_input(phyloseq::otu_table(mb$counts, taxa_are_rows = TRUE) |>
        (\(o) phyloseq::phyloseq(o, sam))())
    expect_identical(.mb_rank_choices(bare), "Feature")
})

test_that("unusable experiments are refused with a reason", {
    mb <- small_microbiome()
    expect_error(.mb_input(mtcars), "must be a phyloseq")
    expect_error(.mb_input(list(counts = mb$counts - 5)), "negative")
    expect_error(.mb_input(list(counts = mb$counts, samples = mb$samples[1:3, ])), "no row for s4")
    # A misspelt row name does not switch the table to matching by position.
    typo <- mb$samples[8:1, ]
    rownames(typo)[1] <- "s8x"
    expect_error(.mb_input(list(counts = mb$counts, samples = typo)), "no row for s8")
    unnamed <- data.frame(group = mb$samples$group)
    expect_identical(.mb_input(list(counts = mb$counts, samples = unnamed))$samples$group, unnamed$group)
    expect_error(.mb_input(list(counts = mb$counts[0, ])), "empty")
})

test_that("abundances keep the top taxa and pool the rest", {
    mb <- .mb_input(small_microbiome())
    long <- .mb_abundance_long(mb, "Genus", top.n = 3)
    expect_identical(nlevels(long$Taxon), 4L)
    expect_identical(utils::tail(levels(long$Taxon), 1), "Other")
    expect_equal(as.vector(tapply(long$`Relative abundance`, long$Sample, sum)), rep(1, 8))
    expect_equal(sum(long$Reads), sum(mb$counts))
    # Samples run from the most of the top taxon to the least.
    top <- long[long$Taxon == levels(long$Taxon)[1], ]
    expect_false(is.unsorted(-top$`Relative abundance`[order(top$Sample)]))
    expect_identical(levels(.mb_abundance_long(mb, "Genus", 3, "data")$Sample), colnames(mb$counts))
    expect_true("group" %in% names(long))

    # A gap in the taxonomy is drawn, but is not one of the top taxa.
    mb$taxonomy$Genus[1:20] <- "Unclassified"
    gaps <- .mb_abundance_long(mb, "Genus", top.n = 2)
    expect_identical(levels(gaps$Taxon)[3:4], c("Other", "Unclassified"))
})

test_that("rarefaction curves run to each sample's total and end at its richness", {
    mb <- small_microbiome()
    fig <- rarefactionCurves(mb, color.by = "group", n.points = 10)
    built <- plotly::plotly_build(fig)$x
    expect_length(built$data, 8)
    expect_identical(sum(vapply(built$data, function(tr) isTRUE(tr$showlegend), logical(1))), 2L)
    first <- built$data[[1]]
    expect_equal(max(first$x), sum(mb$counts[, 1]))
    expect_equal(max(first$y), sum(mb$counts[, 1] > 0))
    expect_equal(built$layout$shapes[[1]]$x0, min(colSums(mb$counts)))

    table <- attr(fig, "table")
    expect_equal(table$observed, unname(colSums(mb$counts > 0)))
    expect_identical(table$group, mb$samples$group)
    expect_equal(max(plotly::plotly_build(rarefactionCurves(mb, max.depth = 300))$x$data[[1]]$x), 300)

    skip_if_not_installed("vegan")
    expect_equal(table$richness.at.common.depth, as.numeric(vegan::rarefy(t(mb$counts), min(colSums(mb$counts)))))
})

test_that("the ordination note goes in the emptiest corner", {
    expect_identical(.emptiest_corner(c(0, 0.1, 1), c(1, 0.95, 0)), list(x = "right", y = "top"))
    expect_identical(.emptiest_corner(c(0.5, 0.5), c(0.5, 0.5)), list(x = "left", y = "top"))
    expect_identical(.emptiest_corner(c(0, 1, 0), c(1, 1, 0)), list(x = "right", y = "bottom"))
})

test_that("the ordination's layers title the axes and report the test", {
    ord <- beta_ordination(small_microbiome())
    test <- c(.mb_permanova(ord$distance, ord$points$group), by = "group")
    fig <- plotly::plotly_build(plotly::plot_ly(ord$points, x = ~Axis1, y = ~Axis2, type = "scatter", mode = "markers"))
    fig$x$layout$annotations <- list(list(text = "kept"))
    input <- list(x.by = "Axis1", y.by = "Axis2")
    out <- .beta_ordination_layers(fig, ord, test, input, identity)$x$layout
    expect_match(out$xaxis$title$text, "^PCoA 1 \\([0-9.]+%\\)$")
    expect_identical(out$annotations[[1]]$text, "kept")
    expect_match(out$annotations[[2]]$text, "PERMANOVA by group")

    faceted <- .beta_ordination_layers(fig, ord, test, c(input, split.by = "group"), identity)
    expect_identical(faceted$x$layout$annotations, fig$x$layout$annotations)
})

test_that("the microbiome wrappers hand the base modules what they computed", {
    mb <- small_microbiome()
    seen <- list()
    capture <- function(id, data, ...) {
        seen <<- list(data = data, args = list(...))
        data
    }
    local_mocked_bindings(
        plotthis_BarPlotServer = capture, dittoViz_yPlotServer = capture, dittoViz_scatterPlotServer = capture
    )
    shiny::testServer(function(input, output, session) taxaAbundanceBarServer("t", reactive(mb)), {
        session$setInputs(`t-auto.update` = TRUE, `t-ta.rank` = "Genus", `t-ta.top.n` = 2, `t-ta.sort` = "data")
        expect_identical(nlevels(seen$data()$Taxon), 3L)
        # A rank another dataset had gives way to this one's.
        session$setInputs(`t-ta.rank` = "Species")
        expect_true(all(levels(seen$data()$Taxon) %in% c("P1", "P2", "P3", "Other")))
    })
    expect_identical(seen$args$defaults$facet.by, "group")
    expect_identical(seen$args$defaults$palette.colours[["Other"]], "#BDBDBD")

    shiny::testServer(function(input, output, session) alphaDiversityServer("t", reactive(mb)), {
        session$setInputs(`t-auto.update` = TRUE, `t-ad.depth` = 100)
        expect_equal(seen$data()$Rarefied, alpha_diversity(mb, 100)$Rarefied)
    })
    shiny::testServer(function(input, output, session) betaOrdinationServer("t", reactive(mb)), {
        session$setInputs(
            `t-auto.update` = TRUE, `t-bo.distance` = "hellinger", `t-bo.method` = "PCoA", `t-bo.rank` = "Phylum",
            `t-bo.relative` = TRUE
        )
        expect_equal(seen$data()$Axis1, beta_ordination(mb, "hellinger", rank = "Phylum")$points$Axis1)
    })
    expect_true(is.function(seen$args$fig.fn))
})

test_that("each microbiome module builds its inputs", {
    mb <- small_microbiome()
    for (fn in list(taxaAbundanceBarInputsUI, alphaDiversityInputsUI, betaOrdinationInputsUI,
        rarefactionCurvesInputsUI)) {
        expect_true(inherits(fn("m", mb), c("shiny.tag", "shiny.tag.list")))
    }
})

test_that("a taxon named Other joins the pool, and repeated sample names are told apart", {
    mb <- small_microbiome()
    mb$taxonomy$Genus[mb$taxonomy$Genus == "g__G1"] <- "g__Other"
    x <- .mb_input(mb)
    long <- .mb_abundance_long(x, "Genus", top.n = 3)
    expect_identical(sum(levels(long$Taxon) == "Other"), 1L)
    expect_false("Other" %in% levels(long$Taxon)[1:3])
    expect_equal(as.vector(tapply(long$`Relative abundance`, long$Sample, sum)), rep(1, 8))

    # Nothing is left to pool but the taxon itself.
    all <- .mb_abundance_long(x, "Genus", top.n = 20)
    own <- colSums(x$counts[x$taxonomy$Genus == "Other", ])
    pooled <- all[all$Taxon == "Other", ]
    expect_equal(pooled$Reads, unname(own[as.character(pooled$Sample)]))

    counts <- matrix(1:6, 2, dimnames = list(c("f1", "f2"), c("s", "s", "t")))
    expect_identical(colnames(.mb_input(list(counts = counts))$counts), c("s", "s.1", "t"))
})

test_that("the Aitchison pseudocount suits the table", {
    counts <- small_microbiome()$counts
    counts[1:3, 1] <- 0
    clr <- function(x, pseudo) {
        logged <- log(t(x) + pseudo)
        dist(logged - rowMeans(logged))
    }
    expect_equal(as.vector(.mb_distance(counts, "aitchison")), as.vector(clr(counts, 1)))

    # Proportions are far below 1, which would swamp them.
    share <- sweep(counts, 2, colSums(counts), "/")
    d <- .mb_distance(share, "aitchison")
    expect_equal(as.vector(d), as.vector(clr(share, min(share[share > 0]) / 2)))
    expect_gt(cor(as.vector(d), as.vector(.mb_distance(counts, "aitchison"))), 0.9)

    skip_if_not_installed("vegan")
    expect_equal(as.vector(.mb_distance(share, "aitchison", pseudocount = 0.01)),
        as.vector(vegan::vegdist(t(share), "aitchison", pseudocount = 0.01)))
})

test_that("a depth below one read is refused", {
    mb <- small_microbiome()
    expect_error(alpha_diversity(mb, depth = -5), "1 read or more")
    expect_error(rarefactionCurves(mb, max.depth = 0), "2 reads or more")
    expect_false(anyNA(alpha_diversity(mb, depth = NA)$Rarefied))
})
