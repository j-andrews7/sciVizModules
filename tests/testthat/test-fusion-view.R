# Tests for the fusionView module: the ProteinPaint text builder, the widget
# (structure only; the ProteinPaint client is remote and never loaded here),
# the read-support plot, the column detection and row choice, and the server.

fusion_inputs <- function(...) {
    utils::modifyList(c(list(
        auto.update = TRUE, fusion.col = "fusion", sample.col = "sample", text.col = "",
        gene5.col = "gene5", isoform5.col = "isoform5", breakpoint5.col = "breakpoint5",
        gene3.col = "gene3", isoform3.col = "isoform3", breakpoint3.col = "breakpoint3",
        count.cols = c("junction_reads", "spanning_frags"), fusion = "TPM3::NTRK1", view.sample = "Sample_01",
        genome = "hg38", position.type = "genomic", host = "https://proteinpaint.stjude.org",
        show.values = TRUE, download.format = "png"
    ), test_axes_inputs(), test_legend_inputs()), list(...))
}

fusions <- function() {
    data("example_fusions", package = "sciVizModules", envir = environment())
    example_fusions
}

tpm3_ntrk1 <- "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"

test_that("all fusionView functions are exported", {
    for (name in c(
        "fusionView", "fusion_text", "fusionReadSupport", "proteinpaintFusionOutput", "renderProteinpaintFusion",
        "fusionViewInputsUI", "fusionViewOutputUI", "fusionViewServer", "fusionViewApp"
    )) {
        expect_true(name %in% getNamespaceExports("sciVizModules"), info = name)
    }
})

# ---- fusion_text() -------------------------------------------------------------

test_that("fusion_text() builds ProteinPaint text and strips isoform versions", {
    expect_identical(
        fusion_text("TPM3", "ENST00000651641.1", "chr1:154170400", "NTRK1", "ENST00000524377.7", "chr1:156874571"),
        tpm3_ntrk1
    )
    expect_identical(
        fusion_text("PAX5", "NM_016734.3", 201, "JAK2", "NM_004972.4", 812),
        "PAX5,NM_016734,201,JAK2,NM_004972,812"
    )
    # Only Ensembl and RefSeq versions are stripped.
    expect_identical(.pp_unversioned(c("ENST1.2", "XM_12.1", "NR_5.10", "uc001abc.1", "ENST1")),
        c("ENST1", "XM_12", "NR_5", "uc001abc.1", "ENST1"))
})

test_that("fusion_text() reads STAR-Fusion style genes and breakpoints", {
    expect_identical(
        fusion_text(" TPM3^ENSG00000143549.20", "ENST00000651641.1", "chr1:154170400:-",
            "NTRK1^ENSG00000198400.13", "ENST00000524377.7", "chr1:156874571:+"),
        tpm3_ntrk1
    )
})

test_that("fusion_text() gives NA for a missing or malformed part, and recycles", {
    out <- fusion_text("PAX5", c("NM_016734", NA, "", ".", "NA", "NM_1,NM_2"), 201, "JAK2", "NM_004972", 812)
    expect_identical(out[1], "PAX5,NM_016734,201,JAK2,NM_004972,812")
    expect_true(all(is.na(out[-1])))
    expect_length(out, 6)

    # Numeric positions are written in full.
    expect_identical(fusion_text("A", "NM_1", 1e5, "B", "NM_2", 123456789), "A,NM_1,100000,B,NM_2,123456789")
    expect_identical(fusion_text(character(0), character(0), character(0), character(0), character(0),
        character(0)), character(0))
    expect_error(fusion_text(c("A", "B", "C"), c("x", "y"), 1, "B", "NM_2", 2), "same length")
    expect_identical(fusion_text("A", "NM_1", 10, "B", "NM_2", 20, interstitial = 1:2),
        c("A,NM_1,10,B,NM_2,20,1", "A,NM_1,10,B,NM_2,20,2"))
})

test_that("fusion_text() appends a whole interstitial length and rejects others", {
    out <- fusion_text("A", "NM_1", 10, "B", "NM_2", 20, interstitial = c(3, NA, 2.5))
    expect_identical(out, c("A,NM_1,10,B,NM_2,20,3", "A,NM_1,10,B,NM_2,20", NA))
    expect_error(fusion_text(c("A", "B", "C"), "NM_1", 10, "B", "NM_2", 20, interstitial = 1:2), "same length")
})

# ---- The widget ----------------------------------------------------------------

test_that("fusionView() returns a proteinpaintFusion widget with the ProteinPaint arguments", {
    w <- fusionView(tpm3_ntrk1)
    expect_s3_class(w, c("proteinpaintFusion", "htmlwidget"))
    expect_identical(w$x, list(
        text = tpm3_ntrk1, genome = "hg38", positionType = "genomic", host = "https://proteinpaint.stjude.org"
    ))
    expect_identical(w$sizingPolicy$defaultHeight, "auto")

    codon <- fusionView("PAX5,NM_016734,201,JAK2,NM_004972,812", genome = "hg19", position.type = "codon",
        host = "https://example.org/pp/")
    expect_identical(codon$x$positionType, "codon")
    expect_identical(codon$x$genome, "hg19")
    expect_identical(codon$x$host, "https://example.org/pp")

    # No text: nothing to draw, and no null for the widget to misread.
    for (none in list(NULL, NA, "", "  ")) expect_false("text" %in% names(fusionView(none)$x))

    expect_error(fusionView(tpm3_ntrk1, position.type = "protein"))
    expect_error(fusionView(tpm3_ntrk1, host = "proteinpaint.stjude.org"), "URL")
    expect_error(fusionView(tpm3_ntrk1, genome = ""), "genome")
})

test_that("the widget's script loads ProteinPaint itself, and bundles nothing", {
    js <- system.file("htmlwidgets", "proteinpaintFusion.js", package = "sciVizModules")
    expect_true(nzchar(js))
    src <- paste(readLines(js), collapse = "\n")
    expect_match(src, "/bin/proteinpaint.js", fixed = TRUE)
    expect_match(src, "runproteinpaint", fixed = TRUE)
    expect_length(htmlwidgets::getDependency("proteinpaintFusion", "sciVizModules"), 2)

    out <- as.character(proteinpaintFusionOutput("pp"))
    expect_match(out, 'id="pp"', fixed = TRUE)
    expect_match(out, "proteinpaintFusion html-widget", fixed = TRUE)
    expect_match(out, "height:auto", fixed = TRUE)
    expect_s3_class(renderProteinpaintFusion(fusionView(tpm3_ntrk1)), "shiny.render.function")
})

# ---- fusionReadSupport() -------------------------------------------------------

test_that("fusionReadSupport() draws one horizontal bar per count column and sample", {
    d <- fusions()
    bcr <- d[d$fusion == "BCR::ABL1", ]
    fig <- fusionReadSupport(bcr, "sample", c("junction_reads", "spanning_frags"), main = "BCR::ABL1")
    built <- plotly::plotly_build(fig)

    expect_length(built$x$data, 2)
    for (i in 1:2) {
        tr <- built$x$data[[i]]
        expect_identical(tr$type, "bar")
        expect_identical(tr$orientation, "h")
    }
    expect_identical(built$x$data[[1]]$name, "junction_reads")
    expect_identical(as.numeric(built$x$data[[1]]$x), as.numeric(bcr$junction_reads))
    expect_identical(as.character(built$x$data[[1]]$text), as.character(bcr$junction_reads))
    expect_identical(built$x$layout$barmode, "group")
    expect_identical(built$x$layout$title$text, "BCR::ABL1")

    # A sample with two calls gets two rows, top to bottom in data order.
    table <- attr(fig, "table")
    expect_identical(table$label, c("Sample_03", "Sample_03 (2)", "Sample_06", "Sample_08"))
    expect_identical(table$sample, bcr$sample)
    expect_identical(built$x$layout$yaxis$categoryarray, rev(table$label))
    expect_null(built$x$layout$yaxis$ticktext)
})

test_that("fusionReadSupport() bolds a highlighted row, labels values and skips missing counts", {
    d <- data.frame(s = c("a", "b"), n = c(3, NA), f = c(0.12345, 2), stringsAsFactors = FALSE)
    built <- plotly::plotly_build(fusionReadSupport(d, "s", c("n", "f"), highlight = "b"))
    expect_identical(built$x$layout$yaxis$ticktext, c("a", "<b>b</b>"))
    # The missing count draws no bar.
    expect_identical(as.character(built$x$data[[1]]$text), "3")
    expect_identical(as.character(built$x$data[[1]]$y), "a")
    expect_identical(as.character(built$x$data[[2]]$text), c("0.123", "2"))

    plain <- plotly::plotly_build(fusionReadSupport(d, "s", "n", show.values = FALSE))
    expect_null(plain$x$data[[1]]$text)

    expect_error(fusionReadSupport(d, "nope", "n"), "sample column")
    expect_error(fusionReadSupport(d, "s", "s"), "numeric count")
    expect_error(fusionReadSupport(d[0, ], "s", "n"), "no calls")
})

# ---- Column detection, defaults and the drawn row ---------------------------------

test_that("the example data's columns, fusion and sample are detected", {
    d <- .fusion_defaults(fusions())
    expect_identical(d$fusion.col, "fusion")
    expect_identical(d$sample.col, "sample")
    expect_identical(d$text.col, "")
    expect_identical(unlist(d[.fusion_part_keys], use.names = FALSE),
        c("gene5", "isoform5", "breakpoint5", "gene3", "isoform3", "breakpoint3"))
    expect_identical(d$count.cols, c("junction_reads", "spanning_frags"))
    # TPM3::NTRK1 and BCR::ABL1 are each called in three samples; TPM3::NTRK1 comes first.
    expect_identical(d$fusion, "TPM3::NTRK1")
    expect_identical(d$view.sample, "Sample_01")

    d <- .fusion_defaults(fusions(), list(fusion = "BCR::ABL1", count.cols = "FFPM", host = "not a url"))
    expect_identical(d$fusion, "BCR::ABL1")
    expect_identical(d$view.sample, "Sample_03")
    expect_identical(d$count.cols, "FFPM")
    expect_identical(d$host, "https://proteinpaint.stjude.org")
    # A value its control would not accept falls back.
    expect_identical(.fusion_defaults(fusions(), list(fusion = "NOPE::NOPE", sample.col = "nope"))$fusion,
        "TPM3::NTRK1")
})

test_that("STAR-Fusion and Arriba column names are detected", {
    star <- data.frame(
        `#FusionName` = "TPM3--NTRK1", JunctionReadCount = 5L, SpanningFragCount = 2L, LeftGene = "TPM3^ENSG1",
        LeftBreakpoint = "chr1:154170400:-", RightGene = "NTRK1^ENSG2", RightBreakpoint = "chr1:156874571:+",
        FFPM = 0.1, CDS_LEFT_ID = "ENST00000651641.1", CDS_RIGHT_ID = "ENST00000524377.7", Sample = "S1",
        check.names = FALSE
    )
    d <- .fusion_defaults(star)
    expect_identical(
        unlist(d[c("fusion.col", "sample.col", .fusion_part_keys)], use.names = FALSE),
        c("#FusionName", "Sample", "LeftGene", "CDS_LEFT_ID", "LeftBreakpoint", "RightGene", "CDS_RIGHT_ID",
            "RightBreakpoint")
    )
    expect_identical(d$count.cols, c("JunctionReadCount", "SpanningFragCount"))
    expect_identical(.fusion_texts(star, d), tpm3_ntrk1)

    arriba <- data.frame(
        `#gene1` = "TPM3", gene2 = "NTRK1", breakpoint1 = "1:154170400", breakpoint2 = "1:156874571",
        split_reads1 = 3L, split_reads2 = 4L, discordant_mates = 6L, transcript_id1 = "ENST1",
        transcript_id2 = "ENST2", check.names = FALSE
    )
    d <- .fusion_defaults(arriba)
    expect_identical(unlist(d[.fusion_part_keys], use.names = FALSE),
        c("#gene1", "transcript_id1", "breakpoint1", "gene2", "transcript_id2", "breakpoint2"))
    expect_identical(d$count.cols, c("split_reads1", "split_reads2"))
})

test_that("a text column wins over the part columns", {
    d <- fusions()
    d$pp <- "A,NM_1,1,B,NM_2,2"
    cols <- utils::modifyList(.fusion_defaults(d), list(text.col = "pp"))
    expect_identical(unique(.fusion_texts(d, cols)), "A,NM_1,1,B,NM_2,2")
    expect_identical(.fusion_defaults(d, list(text.col = "pp"))$text.col, "pp")
})

test_that("the drawn row is the requested sample's, else the best supported drawable one", {
    rows <- data.frame(
        sample = c("a", "b", "b", "c"), reads = c(5, 9, 12, NA),
        .text = c("t1", "t2", "t3", "t4"), stringsAsFactors = FALSE
    )
    expect_identical(.fusion_pick(rows, "sample", "reads"), 3L)
    expect_identical(.fusion_pick(rows, "sample", "reads", "a"), 1L)
    expect_identical(.fusion_pick(rows, "sample", "reads", "c"), 4L)
    # A sample with no drawable row of this fusion (a stale selection) falls back.
    expect_identical(.fusion_pick(rows, "sample", "reads", "zzz"), 3L)
    rows$.text[3] <- NA
    expect_identical(.fusion_pick(rows, "sample", "reads"), 2L)
    expect_identical(.fusion_view_samples(rows, "sample"), c("a", "b", "c"))
    rows$.text <- NA_character_
    expect_true(is.na(.fusion_pick(rows, "sample", "reads")))
    expect_identical(.fusion_view_samples(rows, "sample"), character(0))
})

# ---- The module ----------------------------------------------------------------

test_that("the module UI carries the mapping and view inputs, and the output both views", {
    html <- as.character(fusionViewInputsUI("f", fusions(), defaults = list(fusion = "BCR::ABL1")))
    for (id in c(.fusion_column_keys, "count.cols", "fusion", "view.sample", "genome", "position.type", "host",
        "show.values", "palette.selection")) {
        expect_match(html, paste0('id="f-', id, '"'), fixed = TRUE, info = id)
    }
    for (tab in c("Data", "Columns", "Aesthetics", "Legend", "Axes", "Lines", "Plotly")) {
        expect_match(html, paste0('data-value="', tab, '"'), fixed = TRUE, info = tab)
    }
    # Only BCR::ABL1's samples are offered.
    expect_match(html, "Sample_06", fixed = TRUE)
    expect_no_match(html, "Sample_07", fixed = TRUE)

    out <- as.character(fusionViewOutputUI("f"))
    expect_match(out, 'id="f-proteinpaint"', fixed = TRUE)
    expect_match(out, 'id="f-fusionView"', fixed = TRUE)
})

test_that("the server draws the selected sample's call and follows a change of fusion", {
    shiny::testServer(fusionViewServer, args = list(id = "f", data = shiny::reactive(fusions())), {
        suppressWarnings(do.call(session$setInputs, fusion_inputs(fusion = "BCR::ABL1", view.sample = "Sample_03")))
        ret <- session$returned
        expect_named(ret, c("selected", "text", "source"))

        # Sample_03 carries both junctions; its better supported one (e14a2) is drawn.
        expect_identical(nrow(ret$selected()), 1L)
        expect_identical(ret$selected()$breakpoint5, "chr22:23290413")
        expect_identical(ret$text(), "BCR,ENST00000305877,chr22:23290413,ABL1,ENST00000318560,chr9:130854064")

        built <- plotly::plotly_build(suppressWarnings(generate_plot()))
        expect_length(built$x$data, 2)
        expect_identical(built$x$layout$yaxis$ticktext[1], "<b>Sample_03</b>")
        expect_identical(attr(generate_plot(), "table")$fusion[1], "BCR::ABL1")
        expect_identical(ret$source()$stats$label, c("Sample_03", "Sample_03 (2)", "Sample_06", "Sample_08"))

        session$setInputs(view.sample = "Sample_06")
        expect_identical(ret$selected()$sample, "Sample_06")
        expect_identical(plotly::plotly_build(suppressWarnings(generate_plot()))$x$layout$yaxis$ticktext[3],
            "<b>Sample_06</b>")

        # A new fusion draws its default sample, not the stale one.
        session$setInputs(fusion = "EML4::ALK")
        expect_identical(ret$selected()$sample, "Sample_02")
        expect_identical(ret$selected()$breakpoint5, "chr2:42295516")
        expect_identical(attr(generate_plot(), "table")$sample, c("Sample_02", "Sample_05"))

        # The widget is sent the drawn call's text.
        expect_match(output$proteinpaint, "chr2:42295516", fixed = TRUE)
    })
})

test_that("calls without a drawable text are skipped, and none leaves a message", {
    d <- fusions()
    d$isoform5[d$sample == "Sample_01"] <- NA
    shiny::testServer(fusionViewServer, args = list(id = "f", data = shiny::reactive(d)), {
        suppressWarnings(do.call(session$setInputs, fusion_inputs(view.sample = "Sample_07")))
        expect_identical(session$returned$selected()$sample, "Sample_07")
        session$setInputs(fusion = "BCR::ABL1")
        session$setInputs(fusion = "TPM3::NTRK1")
        # Sample_01 has the most reads but no isoform; Sample_07 is next.
        expect_identical(session$returned$selected()$sample, "Sample_07")

        session$setInputs(isoform5.col = "")
        expect_null(session$returned$selected())
        expect_null(session$returned$text())
        expect_match(output$proteinpaint, "isoforms and breakpoints", fixed = TRUE)
        # The read-support plot still draws.
        expect_length(plotly::plotly_build(suppressWarnings(generate_plot()))$x$data, 2)
    })
})

test_that("a parent drives the fusion and sample through reactive defaults", {
    fusion <- shiny::reactiveVal("TPM3::NTRK1")
    sample <- shiny::reactiveVal("Sample_07")
    shiny::testServer(fusionViewServer, args = list(
        id = "f", data = shiny::reactive(fusions()), defaults = list(fusion = fusion, view.sample = sample)
    ), {
        suppressWarnings(do.call(session$setInputs, fusion_inputs()))
        ret <- session$returned
        expect_identical(ret$selected()$sample, "Sample_07")

        fusion("BCR::ABL1")
        sample("Sample_08")
        session$flushReact()
        expect_identical(ret$selected()$sample, "Sample_08")
        expect_identical(attr(generate_plot(), "table")$fusion[1], "BCR::ABL1")

        # A driven sample that does not carry the new fusion gives way to its default.
        fusion("EML4::ALK")
        session$flushReact()
        expect_identical(ret$selected()$sample, "Sample_02")

        sample("Sample_05")
        session$flushReact()
        expect_identical(ret$selected()$breakpoint5, "chr2:42264731")

        # One that does not carry the current fusion is ignored.
        sample("Sample_01")
        session$flushReact()
        expect_identical(ret$selected()$sample, "Sample_05")
    })
})

test_that("the ProteinPaint view re-renders only when its text, genome, position type or host changes", {
    renders <- 0
    real <- .fusion_widget
    local_mocked_bindings(.fusion_widget = function(args) {
        renders <<- renders + 1
        real(args)
    })
    hosts <- list(host = c("https://proteinpaint.stjude.org", "https://example.org/pp/"))
    args <- list(id = "f", data = shiny::reactive(fusions()), defaults = hosts)
    shiny::testServer(fusionViewServer, args = args, {
        suppressWarnings(do.call(session$setInputs, fusion_inputs()))
        output$proteinpaint
        n <- renders
        expect_gte(n, 1)

        # Styling, the plot's own settings, and another sample with the same text.
        suppressWarnings(session$setInputs(title.font.size = 30, show.values = FALSE, axis.tickfont.size.y = 8))
        session$setInputs(count.cols = "FFPM", view.sample = "Sample_04")
        output$proteinpaint
        expect_identical(session$returned$selected()$sample, "Sample_04")
        expect_identical(renders, n)

        session$setInputs(genome = "hg19")
        output$proteinpaint
        expect_identical(renders, n + 1)

        session$setInputs(host = "https://example.org/pp")
        expect_match(output$proteinpaint, "https://example.org/pp\"", fixed = TRUE)
        expect_identical(renders, n + 2)

        session$setInputs(fusion = "EML4::ALK")
        output$proteinpaint
        expect_identical(renders, n + 3)
    })
})

test_that("with Auto Update off, the view and plot wait for Update", {
    shiny::testServer(fusionViewServer, args = list(id = "f", data = shiny::reactive(fusions())), {
        suppressWarnings(do.call(session$setInputs, fusion_inputs()))
        session$setInputs(auto.update = FALSE, update = 0)
        session$setInputs(fusion = "BCR::ABL1")
        expect_identical(session$returned$selected()$fusion, "TPM3::NTRK1")
        session$setInputs(update = 1)
        expect_identical(session$returned$selected()$fusion, "BCR::ABL1")
        expect_identical(attr(generate_plot(), "table")$fusion[1], "BCR::ABL1")
    })
})

test_that("only the ProteinPaint servers the app names are used", {
    public <- "https://proteinpaint.stjude.org"
    expect_identical(.fusion_hosts(), public)
    expect_identical(.fusion_hosts(list(host = c("https://a.org/", "nope", "https://a.org"))), "https://a.org")
    expect_identical(shiny::isolate(.fusion_hosts(list(host = shiny::reactive("https://b.org")))), "https://b.org")
    # A server's script runs in the page, so one the browser asks for is not loaded.
    args <- list(id = "f", data = shiny::reactive(fusions()), defaults = list(host = "https://a.org"))
    shiny::testServer(fusionViewServer, args = args, {
        suppressWarnings(do.call(session$setInputs, fusion_inputs()))
        for (asked in c("https://elsewhere.example", public, "")) {
            session$setInputs(host = asked)
            expect_match(output$proteinpaint, "\"host\":\"https://a.org\"", fixed = TRUE)
        }
    })
})

test_that("a table that names the genes but not the fusion is labelled from them", {
    # As read.delim() reads Arriba's fusions.tsv.
    arriba <- data.frame(
        X.gene1 = c("TPM3", "TPM3", "BCR"), gene2 = c("NTRK1", ".", "ABL1"),
        breakpoint1 = c("1:154170400", "1:1", "22:1"), breakpoint2 = c("1:156874571", "1:2", "9:1"),
        split_reads1 = c(5, 1, 8), discordant_mates = c(2, 0, 4), sample = c("a", "a", "b")
    )
    df <- .fusion_table(arriba)
    expect_identical(df$fusion, c("TPM3::NTRK1", "TPM3::?", "BCR::ABL1"))
    d <- .fusion_defaults(df)
    expect_identical(unlist(d[c("fusion.col", "sample.col", "gene5.col", "gene3.col")], use.names = FALSE),
        c("fusion", "sample", "X.gene1", "gene2"))
    expect_identical(.fusion_table(fusions()), fusions())
    expect_match(as.character(fusionViewInputsUI("f", arriba)), "BCR::ABL1", all = FALSE)
})
