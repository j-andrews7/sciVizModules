#' Read Kraken 2 or Bracken reports
#'
#' Reads one or more sample reports of Kraken 2 (`--report`) into a tidy data
#' frame with one row per taxon and sample. The standard six-column report, the
#' eight-column one of `--report-minimizer-data` and the re-estimated reports
#' Bracken writes in the same format (`-w`) are recognised. Files may be
#' gzip-compressed.
#'
#' @param files Paths to reports. Names, when given, become the sample names.
#' @param sample.names Sample names, one per file. Default: the names of
#'   `files`, or the file names without their extensions.
#' @return A data frame with `sample`, `name`, `rank` (Kraken's rank code, e.g.
#'   `"P"` for phylum or `"G1"` for a level below genus), `taxid`, `percent` (of
#'   the sample's reads), `clade_reads` (reads assigned to the taxon or anything
#'   below it), `taxon_reads` (reads assigned to the taxon itself), `depth` (its
#'   level in the tree) and `lineage` (the taxonomy IDs from the root down to the
#'   taxon, separated by `/`). An eight-column report adds `minimizers` and
#'   `distinct_minimizers`.
#'
#' @seealso [taxonomySunburst()], [taxaAbundanceBarServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' files <- system.file("extdata", c("example_kraken_before.txt.gz", "example_kraken_after.txt.gz"),
#'     package = "sciVizModules")
#' reads <- read_kraken_report(files, sample.names = c("Before", "After"))
#' head(reads)
read_kraken_report <- function(files, sample.names = NULL) {
    missing <- files[!file.exists(files)]
    if (!length(files) || length(missing)) {
        stop("Report file(s) not found: ", paste(missing, collapse = ", "), call. = FALSE)
    }
    sample.names <- sample.names %||% names(files) %||% sub("[.].*$", "", basename(files))
    if (length(sample.names) != length(files) || anyDuplicated(sample.names)) {
        stop("Give one unique sample name per report.", call. = FALSE)
    }
    parsed <- lapply(seq_along(files), function(i) .kraken_parse(files[i], sample.names[i]))
    cols <- Reduce(intersect, lapply(parsed, names))
    out <- do.call(rbind, lapply(parsed, function(d) d[cols]))
    rownames(out) <- NULL
    out
}


#' Parse one Kraken 2 report
#'
#' @param file Path to the report.
#' @param sample The sample's name.
#' @return A data frame; see [read_kraken_report()].
#'
#' @importFrom utils read.delim
#' @author Jared Andrews
#' @rdname INTERNAL_kraken_parse
#' @keywords internal
.kraken_parse <- function(file, sample) {
    raw <- tryCatch(
        read.delim(file, header = FALSE, quote = "", comment.char = "", colClasses = "character", fill = TRUE),
        error = function(e) NULL
    )
    if (is.null(raw) || !ncol(raw) %in% c(6, 8)) {
        stop("'", basename(file), "' is not a Kraken 2 report: expected 6 or 8 tab-separated columns.", call. = FALSE)
    }
    counts <- if (ncol(raw) == 8) {
        list(minimizers = as.numeric(raw[[4]]), distinct_minimizers = as.numeric(raw[[5]]))
    }
    tail <- raw[(ncol(raw) - 2):ncol(raw)]
    num <- suppressWarnings(lapply(raw[1:3], as.numeric))
    if (anyNA(unlist(num))) {
        stop("'", basename(file), "' is not a Kraken 2 report: its first three columns must be numbers.", call. = FALSE)
    }

    indent <- nchar(sub("^( *).*$", "\\1", tail[[3]])) %/% 2
    taxid <- trimws(tail[[2]])
    out <- data.frame(
        sample = sample,
        name = trimws(tail[[3]]),
        rank = trimws(tail[[1]]),
        taxid = taxid,
        percent = num[[1]],
        clade_reads = num[[2]],
        taxon_reads = num[[3]],
        depth = indent,
        lineage = .kraken_lineage(taxid, indent),
        stringsAsFactors = FALSE
    )
    if (!is.null(counts)) out <- cbind(out, counts)
    out
}


#' Lineages from a report's indentation
#'
#' @param taxid Taxonomy IDs, in report order.
#' @param depth Each taxon's indentation level.
#' @return `/`-separated taxonomy IDs from the root to each taxon.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_kraken_lineage
#' @keywords internal
.kraken_lineage <- function(taxid, depth) {
    path <- character(0)
    vapply(seq_along(taxid), function(i) {
        path <<- c(utils::head(path, depth[i]), taxid[i])
        paste(path, collapse = "/")
    }, character(1))
}


# Kraken's codes for the main ranks, highest first, and the names shown for them.
.kraken_ranks <- c(
    D = "Domain", K = "Kingdom", P = "Phylum", C = "Class", O = "Order", F = "Family", G = "Genus", S = "Species"
)


#' Feature table and taxonomy from Kraken reports
#'
#' The reads assigned directly to each taxon become its counts, so summing over
#' a rank gives that rank's reads without counting any twice.
#'
#' @param x A [read_kraken_report()] data frame.
#' @return `list(counts =, taxonomy =, samples =)`; see [.mb_input()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_kraken_counts
#' @keywords internal
.kraken_counts <- function(x) {
    if (!nrow(x)) stop("There are no taxa to plot.", call. = FALSE)
    x <- .factors_to_text(x)
    samples <- unique(x$sample)
    taxa <- x[!duplicated(x$taxid), , drop = FALSE]
    counts <- matrix(0, nrow(taxa), length(samples), dimnames = list(taxa$taxid, samples))
    counts[cbind(match(x$taxid, taxa$taxid), match(x$sample, samples))] <- x$taxon_reads

    names_of <- stats::setNames(taxa$name, taxa$taxid)
    rank_of <- stats::setNames(taxa$rank, taxa$taxid)
    paths <- strsplit(taxa$lineage, "/", fixed = TRUE)
    taxonomy <- as.data.frame(lapply(stats::setNames(names(.kraken_ranks), .kraken_ranks), function(code) {
        vapply(paths, function(p) {
            hit <- p[rank_of[p] %in% code]
            if (length(hit)) names_of[[hit[1]]] else NA_character_
        }, character(1))
    }), stringsAsFactors = FALSE)
    taxonomy <- taxonomy[vapply(taxonomy, function(v) !all(is.na(v)), logical(1))]
    keep <- rowSums(counts) > 0
    rownames(counts) <- rownames(taxonomy) <- make.unique(taxa$name)
    list(counts = counts[keep, , drop = FALSE], taxonomy = taxonomy[keep, , drop = FALSE], samples = NULL)
}


#' The bundled Kraken 2 example
#'
#' @return Two simulated reports, a stool sample before and after antibiotics,
#'   read with [read_kraken_report()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_kraken_example
#' @keywords internal
.kraken_example <- function() {
    files <- system.file("extdata", c("example_kraken_before.txt.gz", "example_kraken_after.txt.gz"),
        package = "sciVizModules")
    read_kraken_report(files, sample.names = c("Before", "After"))
}
