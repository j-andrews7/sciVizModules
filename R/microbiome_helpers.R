# Shared by the microbiome modules (taxaAbundanceBar, alphaDiversity,
# betaOrdination, rarefactionCurves): one reader for the containers a feature
# table comes in, and the diversity, distance and ordination calculations. They
# are computed here and tested equal to vegan's, so vegan is needed for NMDS only.


#' Read a microbiome experiment into counts, taxonomy and sample metadata
#'
#' Takes a `phyloseq` object, a `TreeSummarizedExperiment` (or any
#' `SummarizedExperiment` of features by samples), a data frame from
#' [read_kraken_report()], or a plain list with a `counts` matrix (features by
#' samples) and optional `taxonomy` and `samples` data frames. phyloseq objects
#' are read through their slots and TreeSummarizedExperiment ones through
#' SummarizedExperiment, so neither phyloseq nor mia is needed.
#'
#' @param x The input.
#' @param arg Argument name for error messages.
#' @return A list of class `"microbiome_data"`: `counts` (a numeric matrix,
#'   features by samples), `taxonomy` (a character data frame with one row per
#'   feature, possibly without columns) and `samples` (a data frame with one row
#'   per sample).
#'
#' @importFrom methods is slot
#' @author Jared Andrews
#' @rdname INTERNAL_mb_input
#' @keywords internal
.mb_input <- function(x, arg = "data") {
    if (inherits(x, "microbiome_data")) {
        return(x)
    }
    parts <- if (methods::is(x, "phyloseq")) {
        .mb_from_phyloseq(x)
    } else if (methods::is(x, "SummarizedExperiment")) {
        list(
            counts = as.matrix(SummarizedExperiment::assay(x, .mb_assay(x))),
            taxonomy = .mb_rowdata_taxonomy(x),
            samples = .se_coldata(x)
        )
    } else if (is.data.frame(x) && all(c("clade_reads", "taxon_reads", "lineage") %in% names(x))) {
        .kraken_counts(x)
    } else if (is.list(x) && !is.data.frame(x) && !is.null(x$counts)) {
        list(counts = as.matrix(x$counts), taxonomy = x$taxonomy, samples = x$samples)
    } else {
        stop("'", arg, "' must be a phyloseq object, a (Tree)SummarizedExperiment, a read_kraken_report() table, ",
            "or a list with a `counts` matrix of features by samples.", call. = FALSE)
    }
    .mb_build(parts$counts, parts$taxonomy, parts$samples)
}


#' Assemble and check a microbiome experiment
#'
#' @param counts A numeric matrix, features by samples.
#' @param taxonomy,samples Data frames matched to the matrix's rows and columns,
#'   by row name when they have the matrix's names and by position otherwise, or
#'   `NULL`.
#' @return A `"microbiome_data"` list; see [.mb_input()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_build
#' @keywords internal
.mb_build <- function(counts, taxonomy = NULL, samples = NULL) {
    if (!is.numeric(counts) && !is.logical(counts)) stop("The feature table must be numeric.", call. = FALSE)
    storage.mode(counts) <- "double"
    if (nrow(counts) == 0 || ncol(counts) == 0) stop("The feature table is empty.", call. = FALSE)
    if (anyNA(counts) || any(counts < 0)) {
        stop("The feature table holds missing or negative values; use the untransformed counts.", call. = FALSE)
    }
    if (is.null(rownames(counts))) rownames(counts) <- paste0("feature", seq_len(nrow(counts)))
    if (is.null(colnames(counts))) colnames(counts) <- paste0("sample", seq_len(ncol(counts)))

    matched <- function(df, ids, what) {
        if (is.null(df)) {
            return(data.frame(row.names = ids))
        }
        df <- as.data.frame(df, optional = TRUE)
        if (all(ids %in% rownames(df))) {
            return(df[ids, , drop = FALSE])
        }
        if (nrow(df) != length(ids)) {
            stop("The ", what, " table has ", nrow(df), " rows for ", length(ids), " ", what, "s.", call. = FALSE)
        }
        rownames(df) <- ids
        df
    }
    taxonomy <- matched(taxonomy, make.unique(rownames(counts)), "feature")
    taxonomy[] <- lapply(taxonomy, .mb_clean_taxon)
    structure(
        list(counts = counts, taxonomy = taxonomy, samples = matched(samples, colnames(counts), "sample")),
        class = c("microbiome_data", "list")
    )
}


#' Tidy taxon names
#'
#' Strips the rank prefixes of Greengenes, SILVA and QIIME 2 (`g__Blautia`,
#' `D_5__Blautia`) and names missing taxa `"Unclassified"`.
#'
#' @param x A vector of taxon names.
#' @return A character vector.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_clean_taxon
#' @keywords internal
.mb_clean_taxon <- function(x) {
    x <- trimws(sub("^([a-zA-Z]|D_[0-9]+)__", "", as.character(x)))
    x[is.na(x) | !nzchar(x)] <- "Unclassified"
    x
}


#' The parts of a phyloseq object, read through its slots
#'
#' @param x A `phyloseq` object.
#' @return `list(counts =, taxonomy =, samples =)`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_from_phyloseq
#' @keywords internal
.mb_from_phyloseq <- function(x) {
    otu <- methods::slot(x, "otu_table")
    counts <- matrix(as.numeric(otu), nrow(otu), dimnames = dimnames(otu))
    if (!isTRUE(methods::slot(otu, "taxa_are_rows"))) counts <- t(counts)

    tax <- methods::slot(x, "tax_table")
    taxonomy <- if (!is.null(tax)) {
        as.data.frame(matrix(as.character(tax), nrow(tax), dimnames = dimnames(tax)), optional = TRUE)
    }
    sam <- methods::slot(x, "sam_data")
    samples <- if (!is.null(sam)) {
        df <- as.data.frame(stats::setNames(methods::slot(sam, ".Data"), methods::slot(sam, "names")), optional = TRUE)
        rownames(df) <- methods::slot(sam, "row.names")
        df
    }
    list(counts = counts, taxonomy = taxonomy, samples = samples)
}


#' The count assay of a microbiome SummarizedExperiment
#'
#' @param x A `SummarizedExperiment`.
#' @return `"counts"` when present, otherwise the first assay.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_assay
#' @keywords internal
.mb_assay <- function(x) {
    a <- .se_default_assay(x)
    if (a %in% SummarizedExperiment::assayNames(x)) a else as.integer(a)
}


# The taxonomic ranks, highest first, as mia names them.
.mb_ranks <- c("domain", "superkingdom", "kingdom", "phylum", "class", "order", "family", "genus", "species", "strain")


#' The taxonomy columns of a SummarizedExperiment's row data
#'
#' @param x A `SummarizedExperiment`.
#' @return A data frame of the `rowData` columns named after a taxonomic rank,
#'   or `NULL` when there are none.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_rowdata_taxonomy
#' @keywords internal
.mb_rowdata_taxonomy <- function(x) {
    rd <- SummarizedExperiment::rowData(x)
    keep <- names(rd)[tolower(names(rd)) %in% .mb_ranks]
    if (!length(keep)) {
        return(NULL)
    }
    as.data.frame(rd[, keep, drop = FALSE], optional = TRUE)
}


#' Taxonomic ranks a microbiome experiment can be summarised at
#'
#' @param mb A [.mb_input()] result.
#' @return The taxonomy's columns, then `"Feature"` for the features themselves.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_rank_choices
#' @keywords internal
.mb_rank_choices <- function(mb) {
    c(names(mb$taxonomy), "Feature")
}


#' The rank summarised by default
#'
#' @param mb A [.mb_input()] result.
#' @return The phylum column when there is one, otherwise the first rank with
#'   more than one taxon, otherwise `"Feature"`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_default_rank
#' @keywords internal
.mb_default_rank <- function(mb) {
    ranks <- names(mb$taxonomy)
    phylum <- ranks[tolower(ranks) == "phylum"]
    varied <- ranks[vapply(mb$taxonomy, function(v) length(unique(v)) > 1, logical(1))]
    c(phylum, varied, "Feature")[1]
}


#' Sum a feature table over the taxa of one rank
#'
#' @param mb A [.mb_input()] result.
#' @param rank One of [.mb_rank_choices()].
#' @return A numeric matrix, taxa by samples.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_agglomerate
#' @keywords internal
.mb_agglomerate <- function(mb, rank) {
    if (!nz_value(rank) || !rank %in% .mb_rank_choices(mb)) {
        stop("'", rank, "' is not a taxonomic rank of the data.", call. = FALSE)
    }
    if (identical(rank, "Feature")) {
        return(mb$counts)
    }
    rowsum(mb$counts, group = mb$taxonomy[[rank]], reorder = FALSE)
}


#' Sample metadata with the sample names as a column, beside computed columns
#'
#' @param mb A [.mb_input()] result.
#' @param computed A data frame of computed per-sample columns, or `NULL`.
#' @return A data frame: `sample`, the computed columns, then the metadata. A
#'   metadata column whose name is taken gets a numeric suffix.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_sample_frame
#' @keywords internal
.mb_sample_frame <- function(mb, computed = NULL) {
    ids <- colnames(mb$counts)
    out <- data.frame(sample = ids, stringsAsFactors = FALSE)
    if (!is.null(computed)) out <- cbind(out, computed)
    meta <- mb$samples
    if (ncol(meta)) {
        nms <- utils::tail(make.unique(c(names(out), names(meta)), sep = "_"), ncol(meta))
        out <- cbind(out, stats::setNames(meta, nms))
    }
    rownames(out) <- NULL
    out
}


#' The sample-metadata column that groups samples by default
#'
#' @param mb A [.mb_input()] result, or `NULL`.
#' @return The first column of [.se_group_cols()], or `""`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_group_default
#' @keywords internal
.mb_group_default <- function(mb) {
    if (is.null(mb) || !ncol(mb$samples)) {
        return("")
    }
    c(.se_group_cols(mb$samples), "")[1]
}


#' A long table of taxon abundances for a stacked bar plot
#'
#' @param mb A [.mb_input()] result.
#' @param rank The rank to summarise at.
#' @param top.n The number of most abundant taxa (by mean relative abundance)
#'   kept; the rest are summed as `"Other"`.
#' @param sort `"abundance"` to order the samples by the most abundant taxon's
#'   share, or `"data"` to keep their order.
#' @return A data frame with `Sample` and `Taxon` (factors in plotting order),
#'   `Relative abundance` (the share of the sample's reads), `Reads`, and the
#'   sample metadata. The names are the plot's axis and legend titles.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_abundance_long
#' @keywords internal
.mb_abundance_long <- function(mb, rank, top.n = 10, sort = "abundance") {
    mat <- .mb_agglomerate(mb, rank)
    totals <- colSums(mat)
    if (all(totals == 0)) stop("Every sample is empty.", call. = FALSE)
    share <- sweep(mat, 2, ifelse(totals > 0, totals, 1), "/")

    # "Unclassified" is a gap in the taxonomy rather than a taxon, so it is
    # shown but does not take a place among the most abundant.
    ranked <- names(base::sort(rowMeans(share), decreasing = TRUE))
    named <- setdiff(ranked, "Unclassified")
    top <- utils::head(named, max(1L, as.integer(top.n)))
    label <- ifelse(rownames(mat) %in% c(top, "Unclassified"), rownames(mat), "Other")
    levels <- c(top, intersect(c("Other", "Unclassified"), label))

    count <- rowsum(mat, label)[levels, , drop = FALSE]
    rel <- rowsum(share, label)[levels, , drop = FALSE]
    samples <- colnames(mat)
    if (identical(sort, "abundance")) samples <- samples[order(rel[1, ], decreasing = TRUE)]

    long <- data.frame(
        Sample = factor(rep(colnames(count), each = nrow(count)), levels = samples),
        Taxon = factor(rep(rownames(count), times = ncol(count)), levels = levels),
        `Relative abundance` = as.vector(rel),
        Reads = as.vector(count),
        check.names = FALSE, stringsAsFactors = FALSE
    )
    meta <- mb$samples
    if (ncol(meta)) {
        names(meta) <- utils::tail(make.unique(c(names(long), names(meta)), sep = "_"), ncol(meta))
        long <- cbind(long, meta[as.character(long$Sample), , drop = FALSE])
    }
    rownames(long) <- NULL
    long
}


#' Expected richness of a sample at given sequencing depths
#'
#' The expected number of features in a random subsample without replacement
#' (Hurlbert 1971), as [vegan::rarefy()] computes it: exact, so it does not
#' depend on a random draw. Features of equal abundance share one term.
#'
#' @param x One sample's counts.
#' @param depths Subsample sizes. A depth beyond the sample's total gives `NA`.
#' @return A numeric vector, one richness per depth.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_rarefy
#' @keywords internal
.mb_rarefy <- function(x, depths) {
    runs <- rle(sort(x[x > 0]))
    total <- sum(x)
    vapply(depths, function(n) {
        if (n > total) {
            return(NA_real_)
        }
        rest <- total - runs$values
        absent <- ifelse(rest < n, 0, exp(lchoose(rest, n) - lchoose(total, n)))
        sum(runs$lengths * (1 - absent))
    }, numeric(1))
}


#' Stop unless a feature table holds counts
#'
#' @param counts The feature table.
#' @param what What needs them, for the message.
#' @return `TRUE`, invisibly.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_assert_counts
#' @keywords internal
.mb_assert_counts <- function(counts, what) {
    if (any(counts != round(counts))) {
        stop(what, " needs whole-number read counts, not relative or transformed abundances.", call. = FALSE)
    }
    invisible(TRUE)
}


#' Alpha diversity of each sample
#'
#' Richness, diversity and evenness indices for every sample of a microbiome
#' experiment, beside its sample metadata. The indices are computed in the
#' package and match vegan's `specnumber()`, `estimateR()`, `diversity()` and
#' `rarefy()`.
#'
#' @details
#' Observed richness and Chao1 rise with sequencing depth, so samples sequenced
#' to different depths are not comparable on them. `Rarefied` is the expected
#' richness at one common depth, computed exactly rather than from a random
#' subsample. Chao1 uses the bias-corrected form and needs singleton counts,
#' which denoisers such as DADA2 remove, so it should not be read on their
#' output.
#'
#' @param x A `phyloseq` object, a `TreeSummarizedExperiment` (or other
#'   `SummarizedExperiment` of features by samples), a [read_kraken_report()]
#'   table, or a list with a `counts` matrix (features by samples) and an
#'   optional `samples` data frame.
#' @param depth The depth for `Rarefied`. Default: the smallest sample's total.
#'   Samples with fewer reads get `NA`.
#' @return A data frame with one row per sample: `sample`, `Reads`, `Observed`,
#'   `Rarefied`, `Chao1`, `Shannon` (natural log), `Simpson` (1 - D),
#'   `InvSimpson`, `Evenness` (Pielou's J), and the sample metadata. For a table
#'   that is not whole-number counts, `Rarefied` and `Chao1` are `NA`.
#'
#' @seealso [alphaDiversityServer()], [beta_ordination()], [rarefactionCurves()]
#' @export
#' @author Jared Andrews
#' @examples
#' counts <- matrix(rpois(60, 5), 20, dimnames = list(NULL, c("a", "b", "c")))
#' alpha_diversity(list(counts = counts, samples = data.frame(group = c("x", "x", "y"))))
alpha_diversity <- function(x, depth = NULL) {
    mb <- .mb_input(x, "x")
    counts <- mb$counts
    totals <- colSums(counts)
    whole <- !any(counts != round(counts))
    positive <- totals[totals > 0]
    if (!length(positive)) stop("Every sample is empty.", call. = FALSE)
    depth <- na_to_null(depth) %||% min(positive)

    p <- sweep(counts, 2, ifelse(totals > 0, totals, 1), "/")
    observed <- colSums(counts > 0)
    shannon <- -colSums(ifelse(p > 0, p * log(p), 0))
    sum_sq <- colSums(p^2)
    f1 <- colSums(counts == 1)
    f2 <- colSums(counts == 2)
    empty <- totals == 0

    computed <- data.frame(
        Reads = totals,
        Observed = observed,
        Rarefied = if (whole) {
            vapply(seq_len(ncol(counts)), function(i) .mb_rarefy(counts[, i], depth), numeric(1))
        } else {
            NA_real_
        },
        Chao1 = if (whole) observed + f1 * (f1 - 1) / (2 * (f2 + 1)) else NA_real_,
        Shannon = ifelse(empty, NA, shannon),
        Simpson = ifelse(empty, NA, 1 - sum_sq),
        InvSimpson = ifelse(empty, NA, 1 / sum_sq),
        Evenness = ifelse(observed > 1, shannon / log(observed), NA)
    )
    .mb_sample_frame(mb, computed)
}

# The indices alpha_diversity() returns, in order.
.mb_alpha_indices <- c("Reads", "Observed", "Rarefied", "Chao1", "Shannon", "Simpson", "InvSimpson", "Evenness")


# Distances offered between samples.
.mb_distances <- c(
    "Bray-Curtis" = "bray", "Jaccard (abundance)" = "jaccard", "Jaccard (presence)" = "jaccard.binary",
    "Aitchison" = "aitchison", "Hellinger" = "hellinger", "Euclidean" = "euclidean"
)


#' Distances between samples
#'
#' As [vegan::vegdist()] defines them.
#'
#' @param counts A feature table, features by samples.
#' @param method One of `.mb_distances`.
#' @param relative Logical; divide each sample by its total first. Ignored for
#'   the presence, Aitchison and Hellinger distances, which do not depend on it.
#' @param pseudocount Added to the counts before the Aitchison distance's
#'   centred log-ratio.
#' @return A `dist` object.
#'
#' @importFrom stats dist as.dist
#' @author Jared Andrews
#' @rdname INTERNAL_mb_distance
#' @keywords internal
.mb_distance <- function(counts, method = "bray", relative = TRUE, pseudocount = 1) {
    x <- t(counts)
    totals <- rowSums(x)
    if (any(totals == 0)) {
        stop("Sample(s) with no reads have no composition to compare: ",
            paste(rownames(x)[totals == 0], collapse = ", "), ".", call. = FALSE)
    }
    if (isTRUE(relative) && method %in% c("bray", "jaccard", "euclidean")) x <- x / totals
    if (identical(method, "jaccard.binary")) x <- (x > 0) * 1

    if (method %in% c("bray", "jaccard", "jaccard.binary")) {
        manhattan <- as.matrix(dist(x, method = "manhattan"))
        sums <- rowSums(x)
        bray <- manhattan / outer(sums, sums, "+")
        d <- if (identical(method, "bray")) bray else 2 * bray / (1 + bray)
        return(as.dist(d))
    }
    x <- switch(method,
        aitchison = {
            logged <- log(x + pseudocount)
            logged - rowMeans(logged)
        },
        hellinger = sqrt(x / totals),
        euclidean = x,
        stop("Unknown distance '", method, "'.", call. = FALSE)
    )
    dist(x)
}


#' Ordinate the samples of a microbiome experiment
#'
#' Computes distances between samples and places them on axes, by principal
#' coordinates analysis (PCoA, [stats::cmdscale()]) or non-metric
#' multidimensional scaling (NMDS, `vegan::metaMDS()`).
#'
#' @param x As for [alpha_diversity()].
#' @param distance `"bray"` (Bray-Curtis), `"jaccard"`, `"jaccard.binary"`
#'   (presence or absence), `"aitchison"` (Euclidean distance of centred
#'   log-ratios), `"hellinger"` or `"euclidean"`, as in `vegan::vegdist()`.
#' @param method `"PCoA"` or `"NMDS"` (needs vegan).
#' @param relative Logical; convert each sample to proportions before the
#'   Bray-Curtis, Jaccard and Euclidean distances, so sequencing depth does not
#'   drive them.
#' @param rank A taxonomic rank to sum the features over first, or `NULL` for
#'   the features themselves.
#' @param n.axes The number of axes to keep.
#' @return A list with `points` (a data frame: `sample`, `Axis1`, `Axis2`, ...,
#'   and the sample metadata), `distance` (the `dist` object), `method`,
#'   `variance` (PCoA: each axis's share, in percent, of the sum of the positive
#'   eigenvalues) and `stress` (NMDS).
#'
#' @importFrom stats cmdscale
#' @seealso [betaOrdinationServer()], [alpha_diversity()]
#' @export
#' @author Jared Andrews
#' @examples
#' counts <- matrix(rpois(120, 5), 20, dimnames = list(NULL, letters[1:6]))
#' ord <- beta_ordination(list(counts = counts, samples = data.frame(group = rep(c("x", "y"), 3))))
#' ord$points
#' round(ord$variance, 1)
beta_ordination <- function(x, distance = "bray", method = c("PCoA", "NMDS"), relative = TRUE, rank = NULL,
                            n.axes = 5) {
    method <- match.arg(method)
    mb <- .mb_input(x, "x")
    counts <- if (nz_value(rank)) .mb_agglomerate(mb, rank) else mb$counts
    n <- ncol(counts)
    if (n < 4) stop("At least four samples are needed for an ordination.", call. = FALSE)
    d <- .mb_distance(counts, distance, relative)

    variance <- NULL
    stress <- NULL
    if (identical(method, "PCoA")) {
        fit <- suppressWarnings(cmdscale(d, k = min(n.axes, n - 1), eig = TRUE))
        pts <- fit$points
        variance <- fit$eig[seq_len(ncol(pts))] / sum(fit$eig[fit$eig > 0]) * 100
    } else {
        if (!requireNamespace("vegan", quietly = TRUE)) {
            stop("NMDS needs the vegan package: install.packages('vegan').", call. = FALSE)
        }
        fit <- with_stable_seed(vegan::metaMDS(d, k = min(n.axes, 2), trace = 0, autotransform = FALSE))
        pts <- fit$points
        stress <- fit$stress
    }
    axes <- paste0("Axis", seq_len(ncol(pts)))
    pts <- as.data.frame(unclass(pts)[, seq_along(axes), drop = FALSE])
    names(pts) <- axes
    list(
        points = .mb_sample_frame(mb, pts), distance = d, method = method,
        variance = if (!is.null(variance)) stats::setNames(variance, axes), stress = stress
    )
}


#' PERMANOVA of one grouping
#'
#' The share of the variation in a distance matrix explained by a grouping of
#' the samples, tested by permuting the labels (Anderson 2001), as
#' `vegan::adonis2()` does for a single factor. The permutations use a fixed
#' seed, so the p-value is the same each time the plot is drawn.
#'
#' @param d A `dist` object.
#' @param group The samples' groups. Samples without one are left out.
#' @param permutations The number of permutations.
#' @return A list with `r2`, `f`, `p`, `groups` and `n`, or `NULL` when there
#'   are fewer than two groups or no replication.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_permanova
#' @keywords internal
.mb_permanova <- function(d, group, permutations = 999) {
    keep <- !is.na(group)
    d2 <- as.matrix(d)[keep, keep, drop = FALSE]^2
    g <- as.integer(factor(as.character(group[keep])))
    n <- length(g)
    k <- length(unique(g))
    if (k < 2 || k >= n) {
        return(NULL)
    }
    # Within-group sum of squares: each group's squared distances over its size.
    within <- function(labels) {
        z <- diag(k)[labels, , drop = FALSE]
        sum(colSums(z * (d2 %*% z)) / (2 * colSums(z)))
    }
    total <- sum(d2) / (2 * n)
    ssw <- within(g)
    pseudo_f <- function(w) ((total - w) / (k - 1)) / (w / (n - k))
    f <- pseudo_f(ssw)
    null <- with_stable_seed(vapply(seq_len(permutations), function(i) pseudo_f(within(sample(g))), numeric(1)))
    list(
        r2 = (total - ssw) / total, f = f, p = (sum(null >= f - sqrt(.Machine$double.eps)) + 1) / (permutations + 1),
        groups = k, n = n
    )
}


#' Build a standalone Shiny app for a microbiome module
#'
#' [.sci_object_app()] over a named list of experiments, previewing each one's
#' sample metadata.
#'
#' @param inputs_ui_fn,output_ui_fn,server_fn The module's functions.
#' @param object_list A named list of experiments; see [.mb_input()].
#' @param title Page title.
#' @param defaults,hide.inputs,hide.tabs Passed to the module.
#' @return A [shiny::shinyApp()] object.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_module_app
#' @keywords internal
.mb_module_app <- function(inputs_ui_fn, output_ui_fn, server_fn, object_list, title,
                           defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    .sci_object_app(
        inputs_ui_fn, output_ui_fn, server_fn, object_list, title,
        validate = function(x) .mb_input(x, "object_list element"),
        preview = .mb_preview,
        select_label = "Select Experiment:",
        preview_title = "Sample Metadata",
        preview_note = "Read-only preview of the experiment's samples.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}


#' Samples of a microbiome experiment, for a read-only preview
#'
#' @param x An experiment; see [.mb_input()].
#' @return A data frame: `sample`, `Reads` and the sample metadata.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_preview
#' @keywords internal
.mb_preview <- function(x) {
    mb <- .mb_input(x)
    .mb_sample_frame(mb, data.frame(Reads = colSums(mb$counts)))
}


#' The example microbiome experiment: GlobalPatterns, as phyloseq ships it
#'
#' 16S rRNA profiles of 26 samples from eight environments and a mock community
#' (Caporaso et al. 2011).
#'
#' @return A `phyloseq` object.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_mb_example
#' @keywords internal
.mb_example <- function() {
    if (!requireNamespace("phyloseq", quietly = TRUE)) {
        stop("The example experiment ships with the phyloseq package: BiocManager::install('phyloseq').",
            call. = FALSE)
    }
    env <- new.env(parent = emptyenv())
    utils::data("GlobalPatterns", package = "phyloseq", envir = env)
    env$GlobalPatterns
}


#' The initial value of an object module's data, when it can be read
#'
#' A wrapper of a VizModules module works its defaults out from the first
#' dataset, which may not exist when the server is constructed.
#'
#' @param data The data reactive.
#' @param prepare A function applied to the value.
#' @return `prepare(data())`, or `NULL`.
#'
#' @import shiny
#' @author Jared Andrews
#' @rdname INTERNAL_sci_initial_data
#' @keywords internal
.sci_initial_data <- function(data, prepare = identity) {
    tryCatch(isolate({
        x <- data()
        if (is.null(x)) NULL else prepare(x)
    }), error = function(e) NULL)
}
