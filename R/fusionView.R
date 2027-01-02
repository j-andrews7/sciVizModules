#' ProteinPaint gene fusion view
#'
#' Draws one gene fusion with the gene-fusion view of ProteinPaint (St. Jude
#' Children's Research Hospital; <https://proteinpaint.stjude.org>,
#' <https://github.com/stjude/proteinpaint>): the two partner proteins, the
#' retained parts, the junction and the protein domains, with a toggle to the
#' chimeric protein. Unlike most modules in this package this is not a plotly
#' figure - plotly has no protein fusion graphic - so it has no Figure Builder
#' support and no plotly export.
#'
#' @details
#' **Network dependency.** The view is drawn by ProteinPaint's own client,
#' loaded from `host` (`<host>/bin/proteinpaint.js`) the first time a view is
#' shown on a page, and the gene models and protein domains are fetched from
#' that server. It receives the genes, isoforms and breakpoints in `text`; for
#' data that must stay in house, give a local ProteinPaint server as `host`.
#' Nothing is bundled with the package, so the widget needs a network connection
#' to `host`, whose script runs in the page: use only a server you trust. If the
#' script cannot be loaded the element shows a short message
#' instead. ProteinPaint attaches its own stylesheets to the page when it loads.
#'
#' **Image export.** The view carries its own toolbar: "Toggle chimeric view",
#' "Protein domains" (the domain legend) and "SVG", which downloads the view as
#' an SVG image. That button is this widget's image export.
#'
#' **The fusion text.** `text` is ProteinPaint's comma-separated description of
#' one fusion: `gene5,isoform5,position5,gene3,isoform3,position3`, optionally
#' followed by the in-frame interstitial sequence's length in amino acids. Build
#' it with [fusion_text()]. `position.type` says what the positions are:
#' `"genomic"` (`chr:position`, 1-based, on `genome`), `"codon"` (the partner's
#' codon) or `"rna"` (a position along the transcript). Isoforms must be
#' unversioned Ensembl (`ENST...`) or RefSeq (`NM_...`) IDs known to the
#' ProteinPaint genome; an isoform it does not know is reported in the element
#' ("no match to isoform"), as is any other error ProteinPaint finds in the
#' text. The gene symbols shown are ProteinPaint's, looked up from the isoforms.
#'
#' ProteinPaint draws no read counts; [fusionReadSupport()] plots those, and the
#' fusionView module ([fusionViewServer()]) shows the two together.
#'
#' @param text The fusion, as ProteinPaint text (see Details and
#'   [fusion_text()]). `NULL`, `NA` or `""` shows a message instead.
#' @param genome ProteinPaint genome build, e.g. `"hg38"` or `"hg19"`.
#' @param position.type What the positions in `text` are: `"genomic"`,
#'   `"codon"` or `"rna"`.
#' @param host The ProteinPaint server.
#' @param width,height Widget size, as CSS units or numbers of pixels. The
#'   default height is `"auto"`, so the element grows to fit the view.
#' @param elementId Optional element id.
#'
#' @return A `proteinpaintFusion` htmlwidget.
#'
#' @references Zhou X, Edmonson MN, Wilkinson MR, et al. Exploring genomic
#'   alteration in pediatric cancer using ProteinPaint. *Nat Genet*.
#'   2016;48(1):4-6. \doi{10.1038/ng.3466}
#'
#' @importFrom htmlwidgets createWidget sizingPolicy
#' @seealso [fusion_text()], [fusionReadSupport()], [fusionViewServer()],
#'   [proteinpaintFusionOutput()]
#' @export
#' @author Jared Andrews
#' @examples
#' w <- fusionView("TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571")
#' # Drawing it needs a browser and a connection to the ProteinPaint server.
#' if (interactive()) w
#'
#' # ProteinPaint's own codon-position example, on hg19.
#' w19 <- fusionView("PAX5,NM_016734,201,JAK2,NM_004972,812", genome = "hg19", position.type = "codon")
fusionView <- function(text, genome = "hg38", position.type = "genomic", host = "https://proteinpaint.stjude.org",
                       width = NULL, height = NULL, elementId = NULL) {
    x <- .pp_widget_payload(text, genome, position.type, host)
    createWidget(
        "proteinpaintFusion", x,
        width = width, height = height, package = "sciVizModules", elementId = elementId,
        sizingPolicy = sizingPolicy(
            defaultWidth = "100%", defaultHeight = "auto", padding = 0,
            viewer.fill = FALSE, browser.fill = FALSE, knitr.figure = FALSE
        )
    )
}


#' Shiny bindings for the ProteinPaint fusion widget
#'
#' Output and render functions for using [fusionView()] within Shiny
#' applications and interactive R Markdown documents. The fusionView module
#' uses these; they are exported for apps that want the ProteinPaint view on its
#' own.
#'
#' @param outputId Output variable to read from.
#' @param width,height Must be a valid CSS unit (like `"100%"`, `"400px"`,
#'   `"auto"`) or a number, which will be coerced to a string and have `"px"`
#'   appended. The default height, `"auto"`, lets the element grow to fit the view.
#' @param expr An expression that returns a [fusionView()] widget.
#' @param env The environment in which to evaluate `expr`.
#' @param quoted Is `expr` a quoted expression (with [quote()])? This is useful
#'   if you want to save an expression in a variable.
#'
#' @return `proteinpaintFusionOutput()` returns the output element;
#'   `renderProteinpaintFusion()` a render function.
#'
#' @importFrom htmlwidgets shinyWidgetOutput shinyRenderWidget
#' @seealso [fusionView()]
#' @name proteinpaintFusion-shiny
#' @export
#' @author Jared Andrews
#' @examples
#' proteinpaintFusionOutput("fusion")
#' if (interactive()) {
#'     library(shiny)
#'     shinyApp(
#'         fluidPage(proteinpaintFusionOutput("fusion")),
#'         function(input, output, session) {
#'             output$fusion <- renderProteinpaintFusion(fusionView(
#'                 "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"
#'             ))
#'         }
#'     )
#' }
proteinpaintFusionOutput <- function(outputId, width = "100%", height = "auto") {
    shinyWidgetOutput(outputId, "proteinpaintFusion", width, height, package = "sciVizModules", fill = FALSE)
}


#' @rdname proteinpaintFusion-shiny
#' @export
renderProteinpaintFusion <- function(expr, env = parent.frame(), quoted = FALSE) {
    if (!quoted) {
        expr <- substitute(expr)
    }
    shinyRenderWidget(expr, proteinpaintFusionOutput, env, quoted = TRUE)
}


#' Build ProteinPaint gene fusion text
#'
#' Assembles the comma-separated text ProteinPaint's gene-fusion view takes
#' (see [fusionView()]): `gene5,isoform5,breakpoint5,gene3,isoform3,breakpoint3`
#' and, when given, the interstitial length. Vectorised over its arguments
#' (length-one arguments are recycled), so it builds one text per row of a
#' table of fusion calls.
#'
#' The parts are cleaned up the way fusion callers tend to report them:
#' whitespace is trimmed; anything from a `^` on is dropped from a gene
#' (STAR-Fusion's `TPM3^ENSG00000143549.20`); version suffixes are stripped from
#' Ensembl and RefSeq IDs (`ENST00000651641.1` becomes `ENST00000651641`,
#' `NM_004327.4` becomes `NM_004327`), since ProteinPaint matches isoforms
#' exactly; a trailing strand is dropped from a breakpoint (`chr1:154170400:-`
#' becomes `chr1:154170400`); and numeric breakpoints are written in full, not
#' in scientific notation. Breakpoints are otherwise passed on as given, so they
#' must already be in the form the view's position type expects: `chr:position`
#' (1-based) for genomic positions, a single integer for codon or RNA positions.
#'
#' @param gene5,isoform5,breakpoint5 The 5' (N-terminal) partner's gene symbol,
#'   isoform (transcript ID) and breakpoint.
#' @param gene3,isoform3,breakpoint3 The 3' (C-terminal) partner's.
#' @param interstitial Optional length, in amino acids, of an in-frame
#'   interstitial sequence between the partners. `NULL`, `NA` or blank adds
#'   nothing.
#'
#' @return A character vector with one text per element, `NA` where any of
#'   the six parts is missing (`NA`, blank, `"."` or `"NA"`) or contains a comma,
#'   or the interstitial length is not a whole number.
#'
#' @seealso [fusionView()]
#' @export
#' @author Jared Andrews
#' @examples
#' fusion_text("TPM3", "ENST00000651641.1", "chr1:154170400",
#'     "NTRK1", "ENST00000524377.7", "chr1:156874571")
#'
#' # STAR-Fusion style columns.
#' fusion_text("TPM3^ENSG00000143549.20", "ENST00000651641.1", "chr1:154170400:-",
#'     "NTRK1^ENSG00000198400.13", "ENST00000524377.7", "chr1:156874571:+")
#'
#' # Codon positions, with a missing isoform in the second row.
#' fusion_text("PAX5", c("NM_016734", NA), 201, "JAK2", "NM_004972", 812)
fusion_text <- function(gene5, isoform5, breakpoint5, gene3, isoform3, breakpoint3, interstitial = NULL) {
    parts <- list(gene5, isoform5, breakpoint5, gene3, isoform3, breakpoint3)
    if (min(lengths(parts)) == 0) {
        return(character(0))
    }
    n <- max(lengths(parts), length(interstitial))
    if (any(!c(lengths(parts), if (length(interstitial)) length(interstitial)) %in% c(1L, n))) {
        stop("The fusion parts and 'interstitial' must all have the same length (or length one).", call. = FALSE)
    }
    parts <- lapply(parts, function(p) rep_len(.pp_part(p), n))
    genes <- c(1, 4)
    isoforms <- c(2, 5)
    breakpoints <- c(3, 6)
    for (i in genes) parts[[i]] <- sub("\\^.*$", "", parts[[i]])
    for (i in isoforms) parts[[i]] <- .pp_unversioned(parts[[i]])
    for (i in breakpoints) parts[[i]] <- sub(":[+-]$", "", parts[[i]])
    parts <- lapply(parts, function(p) {
        p[!is.na(p) & (!nzchar(p) | grepl(",", p, fixed = TRUE))] <- NA_character_
        p
    })

    out <- do.call(paste, c(parts, list(sep = ",")))
    missing <- Reduce(`|`, lapply(parts, is.na))

    if (length(interstitial)) {
        aa <- rep_len(.pp_part(interstitial), n)
        given <- !is.na(aa)
        whole <- grepl("^[0-9]+$", aa)
        out[given & whole] <- paste0(out[given & whole], ",", aa[given & whole])
        missing <- missing | (given & !whole)
    }
    out[missing] <- NA_character_
    out
}


# The public ProteinPaint server.
.pp_default_host <- "https://proteinpaint.stjude.org"

# The genomes and position types the module offers.
.pp_genomes <- c("hg38", "hg19")
.pp_position_types <- c("Genomic (chr:position)" = "genomic", "Codon" = "codon", "RNA position" = "rna")


#' The data a ProteinPaint fusion widget is sent
#'
#' @inheritParams fusionView
#' @return A list of `text` (or `NULL`), `genome`, `positionType` and `host`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pp_widget_payload
#' @keywords internal
.pp_widget_payload <- function(text, genome = "hg38", position.type = "genomic", host = .pp_default_host) {
    text <- .pp_part(text)
    text <- if (length(text) && !is.na(text[1])) text[1] else NULL
    position.type <- match.arg(position.type, unname(.pp_position_types))
    if (!is.character(genome) || length(genome) != 1 || !nzchar(genome)) {
        stop("'genome' must be a single genome name, e.g. \"hg38\".", call. = FALSE)
    }
    host <- .pp_host(host)
    if (is.null(host)) {
        stop("'host' must be the URL of a ProteinPaint server.", call. = FALSE)
    }
    # A missing text is left out rather than sent as null, which the widget reads as "nothing to draw".
    Filter(Negate(is.null), list(text = text, genome = genome, positionType = position.type, host = host))
}


#' Normalise a ProteinPaint host URL
#'
#' @param host A URL, possibly with trailing slashes.
#' @return The URL without trailing slashes, or `NULL` when it is not an
#'   http(s) URL.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pp_host
#' @keywords internal
.pp_host <- function(host) {
    host <- trimws(as.character(host %||% "")[1])
    if (is.na(host) || !grepl("^https?://[^[:space:]]+$", host)) {
        return(NULL)
    }
    sub("/+$", "", host)
}


#' One part of a fusion text, as trimmed character
#'
#' @param x A vector.
#' @return A character vector, `NA` for missing, blank, `"."` or `"NA"` values.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pp_part
#' @keywords internal
.pp_part <- function(x) {
    if (is.null(x)) {
        return(character(0))
    }
    out <- if (is.numeric(x)) {
        vapply(x, format, character(1), scientific = FALSE, trim = TRUE, digits = 15)
    } else {
        trimws(as.character(x))
    }
    out[is.na(x) | out %in% c("", ".", "NA")] <- NA_character_
    out
}


#' Strip Ensembl and RefSeq version suffixes
#'
#' @param x Transcript IDs.
#' @return The IDs without a `.<version>` suffix where they are Ensembl
#'   (`ENS...`) or RefSeq (`NM_`, `NR_`, `XM_`, `XR_`) IDs; others unchanged.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pp_unversioned
#' @keywords internal
.pp_unversioned <- function(x) {
    sub("^((ENS[A-Z]*[0-9]+)|([NX][MR]_[0-9]+))\\.[0-9]+$", "\\1", x)
}
