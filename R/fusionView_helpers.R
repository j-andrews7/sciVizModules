# Column detection, defaults and row selection for the fusionView module.


# The column-mapping inputs, in the order the UI shows them.
.fusion_part_keys <- c("gene5.col", "isoform5.col", "breakpoint5.col", "gene3.col", "isoform3.col", "breakpoint3.col")
.fusion_column_keys <- c("fusion.col", "sample.col", "text.col", .fusion_part_keys)

# Column names each part is detected from, after .fusion_name_key(): the usual
# names in fusion caller output (STAR-Fusion, Arriba, FusionCatcher) and tables
# derived from it.
.fusion_column_names <- list(
    fusion.col = c("fusionname", "fusion", "fusions", "fusiongene", "fusionlabel", "fusionid"),
    sample.col = c("sample", "sampleid", "samplename", "sampleidentifier", "sampleidentity"),
    text.col = c("proteinpaint", "proteinpainttext", "pptext", "fusiontext"),
    gene5.col = c("gene5", "gene5p", "5gene", "5pgene", "leftgene", "gene1", "genea", "headgene", "fivepgene",
        "fiveprimegene"),
    isoform5.col = c("isoform5", "isoform5p", "transcript5", "transcript5p", "5isoform", "5pisoform", "5transcript",
        "5ptranscript", "leftisoform", "lefttranscript", "transcriptid1", "transcript1", "isoform1", "cdsleftid",
        "transcripta", "isoforma"),
    breakpoint5.col = c("breakpoint5", "breakpoint5p", "5breakpoint", "5pbreakpoint", "leftbreakpoint",
        "breakpoint1", "breakpointa", "position5", "pos5", "5position", "5pos"),
    gene3.col = c("gene3", "gene3p", "3gene", "3pgene", "rightgene", "gene2", "geneb", "tailgene", "threepgene",
        "threeprimegene"),
    isoform3.col = c("isoform3", "isoform3p", "transcript3", "transcript3p", "3isoform", "3pisoform", "3transcript",
        "3ptranscript", "rightisoform", "righttranscript", "transcriptid2", "transcript2", "isoform2", "cdsrightid",
        "transcriptb", "isoformb"),
    breakpoint3.col = c("breakpoint3", "breakpoint3p", "3breakpoint", "3pbreakpoint", "rightbreakpoint",
        "breakpoint2", "breakpointb", "position3", "pos3", "3position", "3pos")
)

# Words that mark a numeric column as read support, for the default bars.
.fusion_count_words <- c("junction", "spanning", "split", "discordant", "read", "frag", "support", "mates")


#' A column name reduced for matching
#'
#' @param x Column names.
#' @return Lower case, without any non-alphanumeric character. The `X.` that
#'   [utils::read.delim()] puts in place of a leading `#` goes too.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_name_key
#' @keywords internal
.fusion_name_key <- function(x) {
    gsub("[^a-z0-9]", "", tolower(sub("^X\\.", "", x)))
}


#' Detect a fusionView column from its name
#'
#' @param data The data frame.
#' @param key A column-mapping input id (`"fusion.col"`, `"gene5.col"`, ...).
#' @return The first column whose name matches, in the order of
#'   `.fusion_column_names[[key]]`, or `""`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_detect
#' @keywords internal
.fusion_detect <- function(data, key) {
    keys <- .fusion_name_key(names(data))
    for (want in .fusion_column_names[[key]]) {
        hit <- which(keys == want)
        if (length(hit)) {
            return(names(data)[hit[1]])
        }
    }
    ""
}


#' The numeric columns of a data frame
#'
#' @param data A data frame.
#' @return Column names.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_numeric_cols
#' @keywords internal
.fusion_numeric_cols <- function(data) {
    names(data)[vapply(data, is.numeric, logical(1))]
}


#' Fusion calls with a label for each fusion
#'
#' Arriba and others name the two genes but not the fusion.
#'
#' @param data A data frame of fusion calls.
#' @return `data`, with a first column `fusion` (`"TPM3::NTRK1"`) when it names both
#'   genes and has no column of labels. A gene that was not named is `"?"`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_table
#' @keywords internal
.fusion_table <- function(data) {
    data <- .sci_require_df(data)
    genes <- vapply(c("gene5.col", "gene3.col"), function(k) .fusion_detect(data, k), character(1))
    if (nzchar(.fusion_detect(data, "fusion.col")) || !all(nzchar(genes))) {
        return(data)
    }
    named <- function(x) {
        x <- as.character(x)
        ifelse(is.na(x) | x %in% c("", "."), "?", x)
    }
    cbind(fusion = paste(named(data[[genes[1]]]), named(data[[genes[2]]]), sep = "::"), data, stringsAsFactors = FALSE)
}


#' The ProteinPaint servers the module may draw from
#'
#' A server's script runs in the app's own page, so the app decides which are used,
#' and never a visitor.
#'
#' @param defaults The module's defaults, whose `host` holds one or more URLs or a
#'   reactive returning them.
#' @return The usable URLs, or the public server when there are none.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_hosts
#' @keywords internal
.fusion_hosts <- function(defaults = NULL) {
    given <- defaults[["host"]]
    if (is.reactive(given)) given <- tryCatch(given(), error = function(e) NULL)
    hosts <- unique(unlist(lapply(given, .pp_host)))
    if (length(hosts)) hosts else .pp_default_host
}


#' Default inputs for the fusionView module
#'
#' Shared by [fusionViewInputsUI()] and [fusionViewServer()] (its Reset) so the
#' initial and reset states agree. Columns are detected from their names (see
#' [.fusion_detect()]); the bars default to up to two numeric read-support
#' columns (junction, spanning, split or discordant reads or fragments); the
#' fusion to the one called in the most samples; and the sample to the one whose
#' row of it [.fusion_pick()] would draw. Values in `defaults` win where their
#' control accepts them.
#'
#' @param data The data frame.
#' @param defaults A named list of user defaults, or `NULL`. Reactive entries
#'   are read at their current value.
#' @return A named list of defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_defaults
#' @keywords internal
.fusion_defaults <- function(data, defaults = NULL) {
    data <- as.data.frame(data)
    cols <- names(data)
    num <- .fusion_numeric_cols(data)
    is_col <- function(v) is.character(v) && length(v) == 1 && v %in% cols
    is_col_or_none <- function(v) is.character(v) && length(v) == 1 && v %in% c("", cols)

    d <- list()
    char <- setdiff(cols, num)
    parts <- vapply(.fusion_part_keys, function(k) .fusion_detect(data, k), character(1))
    d$fusion.col <- get_default(defaults, "fusion.col", .fusion_or(.fusion_detect(data, "fusion.col"), char[1]), is_col)
    d$sample.col <- get_default(
        defaults, "sample.col", .fusion_or(
            .fusion_detect(data, "sample.col"), setdiff(char, c(d$fusion.col, parts))[1]
        ), is_col
    )
    for (key in c("text.col", .fusion_part_keys)) {
        d[[key]] <- get_default(defaults, key, .fusion_detect(data, key), is_col_or_none)
    }

    counts <- num[grepl(paste(.fusion_count_words, collapse = "|"), .fusion_name_key(num))]
    if (length(counts) == 0) counts <- num
    d$count.cols <- get_default(defaults, "count.cols", utils::head(counts, 2), function(v) {
        is.character(v) && all(v %in% num)
    })

    labels <- .fusion_labels(data, d$fusion.col)
    d$fusion <- get_default(defaults, "fusion", .fusion_default_label(data, d$fusion.col, d$sample.col),
        function(v) is.character(v) && length(v) == 1 && v %in% labels)
    rows <- .fusion_view_rows(data, d, d$fusion)
    samples <- .fusion_view_samples(rows, d$sample.col)
    picked <- .fusion_pick(rows, d$sample.col, d$count.cols[1])
    d$view.sample <- get_default(
        defaults, "view.sample", if (is.na(picked)) "" else as.character(rows[[d$sample.col]][picked]),
        function(v) is.character(v) && length(v) == 1 && v %in% samples
    )

    d$genome <- get_default(defaults, "genome", "hg38", function(v) is.character(v) && length(v) == 1 && nzchar(v))
    d$position.type <- get_default(defaults, "position.type", "genomic", function(v) {
        is.character(v) && length(v) == 1 && v %in% .pp_position_types
    })
    d$host <- isolate(.fusion_hosts(defaults))[1]
    d$show.values <- get_default(defaults, "show.values", TRUE, is.logical)
    d
}


#' The first usable value
#'
#' @param x,y Character scalars.
#' @return `x` when it is a non-blank string, else `y`, else `""`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_or
#' @keywords internal
.fusion_or <- function(x, y) {
    if (nz_value(x)) x else if (nz_value(y)) y else ""
}


#' The fusion labels of a data frame
#'
#' @param data The data frame.
#' @param fusion.col The fusion label column.
#' @return The distinct non-missing labels, sorted.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_labels
#' @keywords internal
.fusion_labels <- function(data, fusion.col) {
    if (!nz_value(fusion.col) || !fusion.col %in% names(data)) {
        return(character(0))
    }
    x <- as.character(data[[fusion.col]])
    sort(unique(x[!is.na(x) & nzchar(x)]))
}


#' The most recurrent fusion
#'
#' @param data The data frame.
#' @param fusion.col,sample.col The fusion label and sample columns.
#' @return The label called in the most samples (in the most rows when there is
#'   no sample column), the first in the data on a tie; `""` when there is none.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_default_label
#' @keywords internal
.fusion_default_label <- function(data, fusion.col, sample.col = NULL) {
    if (!length(.fusion_labels(data, fusion.col))) {
        return("")
    }
    x <- as.character(data[[fusion.col]])
    keep <- !is.na(x) & nzchar(x)
    unit <- if (nz_value(sample.col) && sample.col %in% names(data)) {
        as.character(data[[sample.col]])
    } else {
        seq_along(x)
    }
    first <- unique(x[keep])
    n <- vapply(first, function(f) length(unique(unit[keep & x == f])), integer(1))
    first[which.max(n)]
}


#' The ProteinPaint text of each row
#'
#' @param data The data frame.
#' @param cols A list naming the columns: `text.col`, else the six part columns
#'   (see [fusionViewInputsUI()]).
#' @return A character vector, `NA` for rows without a usable text.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_texts
#' @keywords internal
.fusion_texts <- function(data, cols) {
    n <- nrow(data)
    if (nz_value(cols$text.col) && cols$text.col %in% names(data)) {
        return(.pp_part(data[[cols$text.col]]) %||% rep(NA_character_, n))
    }
    part_cols <- unlist(lapply(.fusion_part_keys, function(k) cols[[k]] %||% ""))
    if (n == 0 || !all(part_cols %in% names(data))) {
        return(rep(NA_character_, n))
    }
    do.call(fusion_text, unname(lapply(part_cols, function(col) data[[col]])))
}


#' The rows of one fusion, with their texts
#'
#' @param data The data frame.
#' @param cols A list naming the columns (`fusion.col`, `sample.col`, and the
#'   text or part columns).
#' @param fusion The fusion label.
#' @return The fusion's rows, in data order, with `.text` (the ProteinPaint
#'   text, or `NA`) added. No rows when the label or columns are not usable.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_view_rows
#' @keywords internal
.fusion_view_rows <- function(data, cols, fusion) {
    data <- as.data.frame(data)
    fusion.col <- cols$fusion.col
    if (!nz_value(fusion.col) || !fusion.col %in% names(data) || !nz_value(fusion)) {
        rows <- data[0, , drop = FALSE]
    } else {
        rows <- data[!is.na(data[[fusion.col]]) & as.character(data[[fusion.col]]) == fusion, , drop = FALSE]
    }
    rows$.text <- .fusion_texts(rows, cols)
    rows
}


#' The samples whose row of a fusion can be drawn
#'
#' @param rows Rows from [.fusion_view_rows()].
#' @param sample.col The sample column.
#' @return The distinct samples with a usable text, in data order.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_view_samples
#' @keywords internal
.fusion_view_samples <- function(rows, sample.col) {
    if (!nz_value(sample.col) || !sample.col %in% names(rows) || !nrow(rows)) {
        return(character(0))
    }
    x <- as.character(rows[[sample.col]])
    unique(x[!is.na(rows$.text) & !is.na(x)])
}


#' Which row of a fusion the ProteinPaint view draws
#'
#' Among the rows with a usable text, the requested sample's (when it has one),
#' and of those the one with the largest value of the first count column; ties
#' and missing counts go to the earlier row. A sample with no drawable row of
#' this fusion counts as no request, so a stale selection left over from another
#' fusion falls back to the default.
#'
#' @param rows Rows from [.fusion_view_rows()].
#' @param sample.col The sample column.
#' @param count.col The column ranking the rows (the first count column), or
#'   `NULL`.
#' @param sample The requested sample, or `NULL`.
#' @return A row index into `rows`, or `NA` when no row has a usable text.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_pick
#' @keywords internal
.fusion_pick <- function(rows, sample.col, count.col = NULL, sample = NULL) {
    usable <- which(!is.na(rows$.text))
    if (!length(usable)) {
        return(NA_integer_)
    }
    if (nz_value(sample) && nz_value(sample.col) && sample.col %in% names(rows)) {
        theirs <- usable[as.character(rows[[sample.col]][usable]) %in% sample]
        if (length(theirs)) usable <- theirs
    }
    if (nz_value(count.col) && count.col %in% names(rows) && is.numeric(rows[[count.col]])) {
        value <- rows[[count.col]][usable]
        value[is.na(value)] <- -Inf
        usable <- usable[order(-value, usable)]
    }
    usable[1]
}
