#' Read antimicrobial-resistance gene reports
#'
#' Reads the per-isolate tables of the common resistance-gene finders into one
#' tidy data frame with a row per gene hit: AMRFinderPlus (NCBI), ABRicate and
#' RGI (CARD). The tool is recognised from the column names. Files may be
#' gzip-compressed.
#'
#' @details
#' Each file is one isolate unless its table says otherwise: AMRFinderPlus run
#' with `--name` and ABRicate run on several assemblies both name the isolate in
#' their first column, so a concatenated table is read as it is.
#'
#' AMRFinderPlus renamed its columns in version 4 (`Gene symbol` became
#' `Element symbol`), and both versions are read.
#'
#' @param files Paths to reports, all from the same tool or not. Names, when
#'   given, become the isolate names of tables that do not carry their own.
#' @param isolates Isolate names, one per file, used in place of the names in
#'   the tables. Default: the table's own, then the names of `files`, then the
#'   file names without their extensions.
#' @return A data frame with `isolate`, `gene`, `product`, `class` (drug class),
#'   `type` (AMRFinderPlus: `"AMR"`, `"STRESS"` or `"VIRULENCE"`; otherwise
#'   `"AMR"`), `identity` and `coverage` (percent), `method`, `contig` and
#'   `tool`. Merge in columns describing the isolates (species, sequence type)
#'   to annotate them in [amrGenePresenceServer()].
#'
#' @seealso [amrGenePresenceServer()]
#' @export
#' @author Jared Andrews
#' @examples
#' hits <- read_amr(system.file("extdata", "example_amrfinder.tsv.gz", package = "sciVizModules"))
#' head(hits)
read_amr <- function(files, isolates = NULL) {
    missing <- files[!file.exists(files)]
    if (!length(files) || length(missing)) {
        stop("Report file(s) not found: ", paste(missing, collapse = ", "), call. = FALSE)
    }
    if (!is.null(isolates) && length(isolates) != length(files)) {
        stop("Give one isolate name per report.", call. = FALSE)
    }
    # Only what is known to be an extension goes, since isolate names hold dots.
    fallback <- names(files) %||% sub("[.](amrfinder(plus)?|abricate|rgi)$", "",
        sub("[.](tsv|csv|txt|tab|out)([.]gz)?$", "", basename(files), ignore.case = TRUE), ignore.case = TRUE)
    out <- lapply(seq_along(files), function(i) {
        raw <- read.delim(files[i], quote = "", comment.char = "", check.names = FALSE, colClasses = "character")
        tidy <- .amr_table(raw, basename(files[i]))
        if (!is.null(isolates)) {
            tidy$isolate <- rep(isolates[i], nrow(tidy))
        } else {
            tidy$isolate[is.na(tidy$isolate)] <- fallback[i]
        }
        tidy
    })
    out <- do.call(rbind, out)
    rownames(out) <- NULL
    out
}


# The column each tool names a field by, first match wins. Spaces and symbols
# become dots, as read.delim() writes them, before the names are compared.
.amr_columns <- list(
    AMRFinderPlus = list(
        isolate = "Name", gene = c("Element.symbol", "Gene.symbol"), product = c("Element.name", "Sequence.name"),
        class = "Class", type = c("Type", "Element.type"),
        identity = c("X..Identity.to.reference", "X..Identity.to.reference.sequence"),
        coverage = c("X..Coverage.of.reference", "X..Coverage.of.reference.sequence"),
        method = "Method", contig = "Contig.id"
    ),
    ABRicate = list(
        isolate = c("X.FILE", "FILE"), gene = "GENE", product = "PRODUCT", class = "RESISTANCE",
        identity = "X.IDENTITY", coverage = "X.COVERAGE", method = "DATABASE", contig = "SEQUENCE"
    ),
    RGI = list(
        gene = "Best_Hit_ARO", product = "AMR.Gene.Family", class = "Drug.Class", identity = "Best_Identities",
        coverage = "Percentage.Length.of.Reference.Sequence", method = "Cut_Off", contig = "Contig"
    )
)


#' Put a resistance-gene table in one shape
#'
#' @param raw A report as read, or a [read_amr()] table, which is returned as it is.
#' @param file The file's name, for messages.
#' @return A data frame; see [read_amr()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_table
#' @keywords internal
.amr_table <- function(raw, file = "The table") {
    raw <- as.data.frame(raw)
    if (all(c("isolate", "gene") %in% names(raw))) {
        # Columns describing the isolates keep their level order.
        return(.factors_to_text(raw, c("isolate", "gene", "product", "class", "type", "method", "contig", "tool")))
    }
    nm <- make.names(names(raw))
    tool <- if (any(c("Element.symbol", "Gene.symbol") %in% nm)) {
        "AMRFinderPlus"
    } else if (all(c("GENE", "RESISTANCE") %in% nm)) {
        "ABRicate"
    } else if ("Best_Hit_ARO" %in% nm) {
        "RGI"
    } else {
        stop("'", file, "' is not an AMRFinderPlus, ABRicate or RGI report.", call. = FALSE)
    }
    field <- function(key) {
        col <- match(.amr_columns[[tool]][[key]], nm)
        col <- col[!is.na(col)]
        if (length(col)) as.character(raw[[col[1]]]) else rep(NA_character_, nrow(raw))
    }
    number <- function(key) suppressWarnings(as.numeric(sub("%$", "", field(key))))
    isolate <- field("isolate")
    if (identical(tool, "ABRicate")) isolate <- sub("[.](fa|fna|fasta|gbk|gbff)([.]gz)?$", "", basename(isolate))

    data.frame(
        isolate = isolate,
        gene = trimws(field("gene")),
        product = field("product"),
        class = .amr_class(field("class")),
        type = if (identical(tool, "AMRFinderPlus")) field("type") else rep("AMR", nrow(raw)),
        identity = number("identity"),
        coverage = number("coverage"),
        method = field("method"),
        contig = field("contig"),
        tool = rep(tool, nrow(raw)),
        stringsAsFactors = FALSE
    )
}


#' Tidy drug-class names
#'
#' @param x Class names as a tool writes them: upper case and separated by `/`
#'   (AMRFinderPlus) or `;` (ABRicate, RGI), with RGI's trailing "antibiotic".
#' @return The names in sentence case. A gene conferring resistance to more than
#'   two classes is `"Multiple classes"`, and one without a class `"Other"`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_class
#' @keywords internal
.amr_class <- function(x) {
    parts <- strsplit(as.character(x), "[;/]")
    vapply(parts, function(p) {
        p <- trimws(sub(" antibiotic$", "", trimws(gsub("_", " ", p))))
        p <- unique(p[!is.na(p) & nzchar(p) & !p %in% c("NA", "n/a", "-")])
        if (!length(p)) {
            return("Other")
        }
        if (length(p) > 2) {
            return("Multiple classes")
        }
        p <- tolower(p)
        p[1] <- paste0(toupper(substr(p[1], 1, 1)), substr(p[1], 2, nchar(p[1])))
        paste(p, collapse = "/")
    }, character(1))
}


#' Build the gene-by-isolate heatmap data for the amrGenePresence module
#'
#' @param data A [read_amr()] table, or a tool's own.
#' @param value `"presence"` (1 or 0) or `"identity"` (percent identity of the
#'   best hit, 0 when absent and `NA` when no hit has one, as those
#'   AMRFinderPlus finds with an HMM do).
#' @param types Element types to keep, or `NULL` for all.
#' @param min.identity,min.coverage Hits below either percentage are dropped;
#'   a hit without the value is kept.
#' @param min.isolates Genes found in fewer isolates are dropped.
#' @param accessory Logical; drop genes found in every isolate.
#' @return A [.heatmap_frame()] result: genes by isolates, with each gene's class
#'   and isolate count as row annotations, and each isolate's gene count and any
#'   column that is constant within isolates as column annotations.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_heatmap_data
#' @keywords internal
.amr_heatmap_data <- function(data, value = "presence", types = NULL, min.identity = 0, min.coverage = 0,
                              min.isolates = 1, accessory = FALSE) {
    hits <- .amr_table(data)
    if (!nrow(hits)) stop("There are no gene hits to plot.", call. = FALSE)
    isolates <- unique(as.character(hits$isolate))
    meta <- .amr_isolate_columns(hits, isolates)

    # An isolate left with no hits is a result (nothing found), so it stays.
    keep <- rep(TRUE, nrow(hits))
    if (length(types) && "type" %in% names(hits)) keep <- keep & hits$type %in% types
    passes <- function(col, cutoff) {
        if (!col %in% names(hits) || is.null(cutoff) || is.na(cutoff)) {
            return(TRUE)
        }
        is.na(hits[[col]]) | hits[[col]] >= cutoff
    }
    keep <- keep & passes("identity", min.identity) & passes("coverage", min.coverage)
    hits <- hits[keep & !is.na(hits$gene) & nzchar(hits$gene), , drop = FALSE]
    if (!nrow(hits)) stop("No gene hits pass the filters.", call. = FALSE)

    genes <- unique(as.character(hits$gene))
    mat <- matrix(0, length(genes), length(isolates), dimnames = list(genes, isolates))
    score <- if (identical(value, "identity") && "identity" %in% names(hits)) hits$identity else rep(1, nrow(hits))
    cell <- cbind(match(hits$gene, genes), match(hits$isolate, isolates))
    # Several hits of one gene in an isolate count once, by the best.
    o <- order(score, na.last = FALSE)
    mat[cell[o, , drop = FALSE]] <- score[o]
    found <- mat != 0 | is.na(mat)

    n <- rowSums(found)
    show <- n >= (na_to_null(min.isolates) %||% 1)
    if (isTRUE(accessory)) show <- show & n < length(isolates)
    if (!any(show)) stop("No gene is found in that many isolates.", call. = FALSE)
    mat <- mat[show, , drop = FALSE]
    found <- found[show, , drop = FALSE]

    class <- if ("class" %in% names(hits)) as.character(hits$class)[match(rownames(mat), hits$gene)] else "Other"
    class[is.na(class)] <- "Other"
    meta$genes.found <- unname(colSums(found))
    .heatmap_frame(
        mat, col.meta = meta, label = "gene",
        row.annotations = data.frame(class = class, isolates = unname(n[show]), stringsAsFactors = FALSE),
        key = "isolate"
    )
}


#' Columns describing the isolates of a resistance-gene table
#'
#' @param hits A [read_amr()] table with any columns merged in.
#' @param isolates The isolates, in order.
#' @return A data frame with one row per isolate: every further column holding
#'   one value per isolate.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_isolate_columns
#' @keywords internal
.amr_isolate_columns <- function(hits, isolates) {
    own <- c("isolate", "gene", "product", "class", "type", "identity", "coverage", "method", "contig", "tool")
    extra <- setdiff(names(hits), own)
    id <- match(as.character(hits$isolate), isolates)
    constant <- vapply(extra, function(col) {
        length(unique(id)) == nrow(unique(data.frame(id, as.character(hits[[col]]))))
    }, logical(1))
    first <- match(isolates, as.character(hits$isolate))
    out <- hits[first, extra[constant], drop = FALSE]
    rownames(out) <- isolates
    out
}


#' The bundled resistance-gene example
#'
#' @return Simulated AMRFinderPlus output for 18 hospital isolates of three
#'   species, read with [read_amr()], with each isolate's species and ward.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_example
#' @keywords internal
.amr_example <- function() {
    dir <- system.file("extdata", package = "sciVizModules")
    hits <- read_amr(file.path(dir, "example_amrfinder.tsv.gz"))
    isolates <- read.delim(file.path(dir, "example_amr_isolates.tsv"), stringsAsFactors = FALSE)
    cbind(hits, isolates[match(hits$isolate, isolates$isolate), c("species", "ward")], row.names = NULL)
}


#' Default inputs for the amrGenePresence module
#'
#' @param data The gene hits, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_defaults
#' @keywords internal
.amr_defaults <- function(data, defaults = NULL) {
    types <- .amr_types(data)
    list(
        amr.value = get_default(defaults, "amr.value", "presence", function(x) x %in% c("presence", "identity")),
        amr.types = get_default(defaults, "amr.types", if ("AMR" %in% types) "AMR" else types,
            function(x) is.null(data) || all(x %in% types)),
        amr.min.identity = get_default(defaults, "amr.min.identity", 0, is.numeric),
        amr.min.coverage = get_default(defaults, "amr.min.coverage", 0, is.numeric),
        amr.min.isolates = get_default(defaults, "amr.min.isolates", 1, is.numeric),
        amr.accessory = get_default(defaults, "amr.accessory", FALSE, is.logical)
    )
}

.amr_keys <- c("amr.value", "amr.types", "amr.min.identity", "amr.min.coverage", "amr.min.isolates", "amr.accessory")


#' The element types in a resistance-gene table
#'
#' @param data The gene hits, or `NULL`.
#' @return The distinct types.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_types
#' @keywords internal
.amr_types <- function(data) {
    if (is.null(data)) {
        return(character(0))
    }
    types <- .amr_table(data)$type
    sort(unique(types[!is.na(types)]))
}


#' Heatmap defaults for the amrGenePresence module
#'
#' @param frame A [.amr_heatmap_data()] result.
#' @param defaults The caller's defaults.
#' @return Defaults for the wrapped heatmap module.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_amr_heat_defaults
#' @keywords internal
.amr_heat_defaults <- function(frame, defaults = NULL) {
    meta <- frame$column_annotations[-1]
    base <- list(
        name = "Gene", scale = "None", low_color = "#F2F2F2", mid_color = "#8DA9C4", high_color = "#13315C",
        na_col = "#E3B778",
        clustering_distance_rows = "binary", clustering_distance_columns = "binary",
        show_row_dend = FALSE,
        row_split_by = "Annotation", row_split_cols = "class", show_row_slice_titles = FALSE,
        row_annotations = list(r1 = list(column = "class", side = "Left")), row_names_fontsize = 9,
        column_names_fontsize = 9,
        column_annotations = .heatmap_annotation_rows(.se_annotation_default(meta))
    )
    .heatmap_defaults(frame, defaults, base[!vapply(base, is.null, logical(1))], wrapper.keys = .amr_keys)
}
