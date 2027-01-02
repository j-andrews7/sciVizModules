#' Taxonomic composition of a Kraken 2 report
#'
#' An interactive view of where a sample's reads fall in the taxonomy, as
#' Krona draws it: nested rings (or icicle columns, or treemap tiles) from the
#' domains outwards, sized by reads and coloured by phylum. Click a taxon to zoom
#' into it, and the centre to zoom back out.
#'
#' @details
#' A taxon's size is the reads assigned to it or to anything below it, so a gap
#' in the ring outside a taxon is reads that could not be placed more precisely
#' (or taxa under `min.percent`). Reads are not cells: genome length and the
#' reference database both affect them, and Kraken classifies most reads of
#' some species only to genus. Bracken re-estimates the species level.
#'
#' @param data A data frame from [read_kraken_report()].
#' @param sample The sample to draw, or `NULL` for the first.
#' @param type `"sunburst"`, `"icicle"` or `"treemap"`.
#' @param min.percent Taxa below this percentage of the sample's reads are left
#'   out.
#' @param max.depth The number of levels shown at once; the rest appear on
#'   zooming in. `NULL` shows them all.
#' @param color.rank The rank whose taxa set the colours: `"D"` (domain),
#'   `"P"` (phylum), `"C"`, `"O"`, `"F"` or `"G"`. Taxa above it are grey, and
#'   those below it take its colour, lighter with each level.
#' @param main.ranks Logical; draw the eight main ranks only, leaving out
#'   Kraken's intermediate levels (`"P1"`, `"G2"`, ...).
#' @param unclassified Logical; include the reads Kraken could not classify.
#' @param colors Named vector of colours for the taxa at `color.rank`.
#' @param main Optional plot title.
#'
#' @return A `plotly` object (sunburst, icicle or treemap), with the taxa drawn
#'   (name, rank, reads and percentage) as attribute `"table"`.
#'
#' @import plotly
#' @seealso [read_kraken_report()], [taxonomySunburstServer()], [taxaAbundanceBarServer()]
#'   to compare samples
#' @export
#' @author Jared Andrews
#' @examples
#' files <- system.file("extdata", c("example_kraken_before.txt.gz", "example_kraken_after.txt.gz"),
#'     package = "sciVizModules")
#' reads <- read_kraken_report(files, sample.names = c("Before", "After"))
#' taxonomySunburst(reads, sample = "Before")
taxonomySunburst <- function(data, sample = NULL, type = c("sunburst", "icicle", "treemap"), min.percent = 0.1,
                             max.depth = NULL, color.rank = "P", main.ranks = TRUE, unclassified = TRUE,
                             colors = NULL, main = NULL) {
    type <- match.arg(type)
    nodes <- .kraken_nodes(data, sample, min.percent, main.ranks, unclassified, color.rank)
    groups <- unique(nodes$group[!is.na(nodes$group)])
    palette <- resolve_palette(groups, NULL, default_palettes()[["choices"]][["Defaults"]][["dittoColors"]], colors)

    base <- ifelse(is.na(nodes$group), "#BDBDBD", unlist(palette)[nodes$group])
    # Each level below the coloured rank is a step lighter.
    fill <- .lighten(base, pmin(0.12 * pmax(nodes$below, 0), 0.6))
    fill[nodes$id == "all"] <- "#FFFFFF"
    fill[nodes$taxid == "0"] <- "#E3E3E3"

    trace <- list(
        type = type,
        ids = nodes$id, labels = nodes$name, parents = nodes$parent, values = nodes$reads,
        branchvalues = "total", sort = TRUE,
        marker = list(colors = fill, line = list(color = "#FFFFFF", width = 0.5)),
        text = sprintf("%.1f%%", nodes$percent),
        textinfo = if (identical(type, "sunburst")) "label" else "label+text",
        hovertext = sprintf("%s<br>%s<br>%s reads (%.2f%%)<br>%s assigned to it directly",
            nodes$name, nodes$rank.name, format(nodes$reads, big.mark = ",", scientific = FALSE, trim = TRUE),
            nodes$percent,
            format(nodes$direct, big.mark = ",", scientific = FALSE, trim = TRUE)),
        hoverinfo = "text"
    )
    if (identical(type, "sunburst")) trace$insidetextorientation <- "auto"
    if (!is.null(na_to_null(max.depth))) trace$maxdepth <- as.integer(max.depth)

    fig <- do.call(plot_ly, trace)
    # One label size throughout, leaving out the labels that would not fit at it.
    fig <- layout(fig, title = list(text = main %||% ""), uniformtext = list(minsize = 9, mode = "hide"))
    table <- nodes[nodes$id != "all", c("name", "rank", "taxid", "reads", "direct", "percent")]
    rownames(table) <- NULL
    attr(fig, "table") <- table
    fig
}


#' The taxa a taxonomy plot draws, each with its parent
#'
#' @param data A [read_kraken_report()] data frame, possibly with rows filtered
#'   out: a taxon whose parent is missing hangs from its nearest ancestor left.
#' @param sample,min.percent,main.ranks,unclassified,color.rank As for
#'   [taxonomySunburst()].
#' @return A data frame: `id`, `parent`, `name`, `rank`, `rank.name`, `taxid`,
#'   `reads`, `direct`, `percent`, `group` (its taxon at `color.rank`, or `NA`)
#'   and `below` (levels below that taxon). The first row is all the reads.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_kraken_nodes
#' @keywords internal
.kraken_nodes <- function(data, sample = NULL, min.percent = 0.1, main.ranks = TRUE, unclassified = TRUE,
                          color.rank = "P") {
    needed <- c("sample", "name", "rank", "taxid", "clade_reads", "taxon_reads", "lineage")
    if (!is.data.frame(data) || !all(needed %in% names(data))) {
        stop("The data must come from read_kraken_report().", call. = FALSE)
    }
    data <- .factors_to_text(data)
    sample <- if (nz_value(sample)) sample else data$sample[1]
    x <- data[data$sample %in% sample, , drop = FALSE]
    if (!nrow(x)) stop("There are no taxa to plot.", call. = FALSE)

    # All of the sample's reads: what was not classified, and everything under
    # the root. A filtered table may have lost the root, so fall back to its taxa.
    is_un <- x$taxid == "0"
    root <- x$clade_reads[x$rank %in% "R"]
    un_reads <- if (isTRUE(unclassified)) sum(x$clade_reads[is_un]) else 0
    paths <- strsplit(x$lineage, "/", fixed = TRUE)

    keep <- if (isTRUE(main.ranks)) x$rank %in% names(.kraken_ranks) else !x$rank %in% c("R", "U")
    keep <- keep | (is_un & isTRUE(unclassified))
    top <- keep & vapply(paths, function(p) !any(utils::head(p, -1) %in% x$taxid[keep]), logical(1))
    total <- if (length(root)) root[1] + un_reads else sum(x$clade_reads[top])
    if (total <= 0) stop("The sample has no classified reads.", call. = FALSE)
    percent <- x$clade_reads / total * 100
    keep <- keep & percent >= (na_to_null(min.percent) %||% 0) & x$clade_reads > 0
    if (!any(keep)) stop("No taxon reaches the minimum percentage.", call. = FALSE)

    kept <- x$taxid[keep]
    rank_of <- stats::setNames(x$rank, x$taxid)
    name_of <- stats::setNames(x$name, x$taxid)
    parent <- vapply(paths[keep], function(p) {
        up <- utils::head(p, -1)
        up <- up[up %in% kept]
        if (length(up)) up[length(up)] else "all"
    }, character(1))
    at_rank <- lapply(paths[keep], function(p) which(rank_of[p] %in% color.rank))
    group <- vapply(seq_along(at_rank), function(i) {
        if (length(at_rank[[i]])) name_of[[paths[keep][[i]][at_rank[[i]][1]]]] else NA_character_
    }, character(1))
    # Levels between the coloured taxon and this one, among those drawn.
    below <- vapply(seq_along(at_rank), function(i) {
        p <- paths[keep][[i]]
        if (length(at_rank[[i]])) sum(p[-seq_len(at_rank[[i]][1])] %in% kept) else 0L
    }, numeric(1))

    label <- function(rank) {
        code <- substr(rank, 1, 1)
        name <- ifelse(code %in% names(.kraken_ranks), .kraken_ranks[code], "Unclassified")
        ifelse(nchar(rank) > 1, paste("Below", tolower(name)), name)
    }
    taxa <- data.frame(
        id = kept, parent = parent, name = x$name[keep], rank = x$rank[keep], rank.name = unname(label(x$rank[keep])),
        taxid = kept, reads = x$clade_reads[keep], direct = x$taxon_reads[keep], percent = percent[keep],
        group = group, below = below, stringsAsFactors = FALSE
    )
    rbind(
        data.frame(id = "all", parent = "", name = sample, rank = "", rank.name = "All reads", taxid = "",
            reads = total, direct = 0, percent = 100, group = NA_character_, below = 0, stringsAsFactors = FALSE),
        taxa
    )
}


#' Mix colours with white
#'
#' @param colors A vector of colours.
#' @param amount How far towards white each goes, from 0 to 1.
#' @return Hex colours.
#'
#' @importFrom grDevices col2rgb rgb
#' @author Jared Andrews
#' @rdname INTERNAL_lighten
#' @keywords internal
.lighten <- function(colors, amount) {
    m <- col2rgb(colors)
    amount <- rep_len(amount, length(colors))
    m <- m + t(t(255 - m) * amount)
    rgb(t(round(m)), maxColorValue = 255)
}


#' Default inputs for the taxonomySunburst module
#'
#' @param data A [read_kraken_report()] data frame.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sunburst_defaults
#' @keywords internal
.sunburst_defaults <- function(data, defaults = NULL) {
    samples <- unique(as.character(data$sample))
    list(
        sample = get_default(defaults, "sample", c(samples, "")[1], function(x) x %in% samples),
        type = get_default(defaults, "type", "sunburst", function(x) x %in% c("sunburst", "icicle", "treemap")),
        min.percent = get_default(defaults, "min.percent", 0.1, is.numeric),
        max.depth = get_default(defaults, "max.depth", NA, is.numeric),
        color.rank = get_default(defaults, "color.rank", "P", function(x) x %in% names(.kraken_ranks)),
        main.ranks = get_default(defaults, "main.ranks", TRUE, is.logical),
        unclassified = get_default(defaults, "unclassified", TRUE, is.logical)
    )
}
