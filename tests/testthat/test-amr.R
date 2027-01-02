# Tests for the resistance-gene readers and the amrGenePresence module.

.amr_file <- function(columns, values) {
    file <- tempfile(fileext = ".tsv")
    writeLines(c(paste(columns, collapse = "\t"), vapply(values, paste, "", collapse = "\t")), file)
    file
}

test_that("AMRFinderPlus tables of both column styles are read", {
    v4 <- .amr_file(
        c("Protein id", "Contig id", "Element symbol", "Element name", "Type", "Class", "Method",
            "% Coverage of reference", "% Identity to reference"),
        list(c("NA", "c1", "blaTEM-1", "TEM-1", "AMR", "BETA-LACTAM", "EXACTX", "100.00", "99.50"),
            c("NA", "c2", "iutA", "receptor", "VIRULENCE", "NA", "BLASTX", "97.10", "95.00"))
    )
    v3 <- .amr_file(
        c("Name", "Contig id", "Gene symbol", "Sequence name", "Element type", "Class", "Method",
            "% Coverage of reference sequence", "% Identity to reference sequence"),
        list(c("iso7", "c1", "oqxB", "efflux", "AMR", "PHENICOL/QUINOLONE", "EXACTX", "88.00", "99.00"))
    )
    on.exit(unlink(c(v4, v3)))
    x <- read_amr(c(first = v4, second = v3))
    expect_identical(x$isolate, c("first", "first", "iso7"))
    expect_identical(x$gene, c("blaTEM-1", "iutA", "oqxB"))
    expect_identical(x$class, c("Beta-lactam", "Other", "Phenicol/quinolone"))
    expect_identical(x$type, c("AMR", "VIRULENCE", "AMR"))
    expect_equal(x$identity, c(99.5, 95, 99))
    expect_equal(x$coverage, c(100, 97.1, 88))
    expect_identical(unique(x$tool), "AMRFinderPlus")
    expect_identical(unique(read_amr(v3, isolates = "renamed")$isolate), "renamed")
})

test_that("ABRicate and RGI tables are read", {
    abricate <- .amr_file(
        c("#FILE", "SEQUENCE", "START", "END", "STRAND", "GENE", "COVERAGE", "COVERAGE_MAP", "GAPS", "%COVERAGE",
            "%IDENTITY", "DATABASE", "ACCESSION", "PRODUCT", "RESISTANCE"),
        list(c("dir/iso1.fasta", "c1", "1", "9", "+", "tet(A)", "1-9/9", "===", "0/0", "100.00", "99.90", "ncbi",
            "X", "efflux", "TETRACYCLINE"))
    )
    rgi <- .amr_file(
        c("ORF_ID", "Contig", "Cut_Off", "Best_Hit_ARO", "Best_Identities", "Drug Class", "AMR Gene Family",
            "Percentage Length of Reference Sequence"),
        list(c("o1", "c9", "Strict", "acrB", "99.0",
            "fluoroquinolone antibiotic; tetracycline antibiotic; penam", "RND", "100.0"))
    )
    on.exit(unlink(c(abricate, rgi)))
    a <- read_amr(abricate)
    expect_identical(c(a$isolate, a$gene, a$class, a$tool), c("iso1", "tet(A)", "Tetracycline", "ABRicate"))
    expect_equal(c(a$identity, a$coverage), c(99.9, 100))
    r <- read_amr(c(isoR = rgi))
    expect_identical(c(r$isolate, r$gene, r$class, r$method), c("isoR", "acrB", "Multiple classes", "Strict"))
    expect_equal(r$identity, 99)
})

test_that("other tables and missing files are refused", {
    bad <- .amr_file(c("a", "b"), list(c("1", "2")))
    on.exit(unlink(bad))
    expect_error(read_amr(bad), "not an AMRFinderPlus")
    expect_error(read_amr("nope.tsv"), "not found")
    expect_error(read_amr(bad, isolates = c("a", "b")), "one isolate name")
})

test_that("the heatmap data hold presence or the best identity, after the filters", {
    hits <- data.frame(
        isolate = c("i1", "i1", "i1", "i2", "i3"), gene = c("g1", "g1", "g2", "g1", "g3"),
        class = c("A", "A", "B", "A", "A"), type = c("AMR", "AMR", "AMR", "AMR", "STRESS"),
        identity = c(90, 99, 80, 95, 100), coverage = c(100, 50, 100, NA, 100), ward = c("x", "x", "x", "y", "y"),
        bed = 1:5, stringsAsFactors = FALSE
    )
    m <- function(frame) {
        out <- as.matrix(frame$matrix[c("i1", "i2", "i3")])
        rownames(out) <- frame$matrix$gene
        out
    }
    presence <- .amr_heatmap_data(hits)
    expect_equal(m(presence)["g1", ], c(i1 = 1, i2 = 1, i3 = 0))
    expect_identical(presence$matrix$isolates, c(2, 1, 1))
    expect_equal(presence$column_annotations$genes.found, c(2, 1, 1))
    # `ward` is one value per isolate; `bed` is not.
    expect_true("ward" %in% names(presence$column_annotations))
    expect_false("bed" %in% names(presence$column_annotations))

    expect_equal(m(.amr_heatmap_data(hits, "identity"))["g1", ], c(i1 = 99, i2 = 95, i3 = 0))
    # The better hit covers too little; one with no coverage recorded is kept.
    expect_equal(m(.amr_heatmap_data(hits, "identity", min.coverage = 60))["g1", ], c(i1 = 90, i2 = 95, i3 = 0))
    # An isolate whose hits are all filtered out stays, with nothing found.
    amr <- .amr_heatmap_data(hits, types = "AMR")
    expect_identical(unname(colSums(m(amr))), c(2, 1, 0))
    expect_identical(.amr_heatmap_data(hits, min.isolates = 2)$matrix$gene, "g1")
    all_have <- rbind(hits, transform(hits[5, ], gene = "g1"))
    expect_false("g1" %in% .amr_heatmap_data(all_have, accessory = TRUE)$matrix$gene)

    # The gallery's filter table hands over factors; an annotation keeps its levels.
    factors <- hits
    factors[] <- lapply(hits, function(x) if (is.character(x)) factor(x) else x)
    factors$ward <- factor(hits$ward, levels = c("y", "x"))
    from_factors <- .amr_heatmap_data(factors)
    expect_identical(from_factors$matrix, presence$matrix)
    expect_identical(levels(from_factors$column_annotations$ward), c("y", "x"))

    expect_error(.amr_heatmap_data(hits[0, ]), "no gene hits")
    expect_error(.amr_heatmap_data(hits, min.identity = 101), "pass the filters")
    expect_error(.amr_heatmap_data(hits, min.isolates = 9), "many isolates")
})

test_that("drug classes are tidied", {
    expect_identical(
        .amr_class(c("BETA-LACTAM", "AMINOGLYCOSIDE/QUINOLONE", NA, "", "NA", "a antibiotic; b; c")),
        c("Beta-lactam", "Aminoglycoside/quinolone", "Other", "Other", "Other", "Multiple classes")
    )
})

test_that("the module drives the wrapped heatmap", {
    for (p in .heatmap_pkgs) skip_if_not_installed(p)
    hits <- .amr_example()
    seen <- NULL
    local_mocked_bindings(ComplexHeatmap_HeatmapServer = function(id, data, defaults = NULL, ...) {
        seen <<- list(data = data, defaults = defaults)
        data
    })
    shiny::testServer(function(input, output, session) amrGenePresenceServer("t", reactive(hits)), {
        session$setInputs(`t-auto.update` = TRUE, `t-amr.value` = "identity", `t-amr.types` = "AMR",
            `t-amr.min.identity` = 0, `t-amr.min.coverage` = 0, `t-amr.min.isolates` = 1, `t-amr.accessory` = FALSE)
        frame <- seen$data()
        expect_false("iutA" %in% frame$matrix$gene)
        expect_identical(nrow(frame$column_annotations), 18L)
        expect_gt(max(frame$matrix[["ISO01"]]), 1)
        session$setInputs(`t-amr.types` = c("AMR", "VIRULENCE"))
        expect_true("iutA" %in% seen$data()$matrix$gene)
    })
    expect_identical(seen$defaults$row_split_cols, "class")
    expect_true(inherits(amrGenePresenceInputsUI("t", hits), c("shiny.tag", "shiny.tag.list")))
})

test_that("isolate names keep the dots in a file's name", {
    dir <- tempfile()
    dir.create(dir)
    on.exit(unlink(dir, recursive = TRUE))
    columns <- c("Contig id", "Element symbol", "Element name", "Type", "Class", "Method",
        "% Coverage of reference", "% Identity to reference")
    row <- c("c1", "blaTEM-1", "TEM-1", "AMR", "BETA-LACTAM", "EXACTX", "100.00", "99.50")
    files <- file.path(dir, c("E.coli_01.tsv", "E.coli_02.amrfinder.tsv", "GCF_000005845.2.txt"))
    for (f in files) writeLines(c(paste(columns, collapse = "\t"), paste(row, collapse = "\t")), f)
    expect_identical(read_amr(files)$isolate, c("E.coli_01", "E.coli_02", "GCF_000005845.2"))
})

test_that("a gene found without an identity is neither absent nor a perfect match", {
    hits <- data.frame(
        isolate = c("i1", "i1", "i2", "i2", "i3"), gene = c("blaA", "tetA", "blaA", "blaA", "tetA"),
        identity = c(NA, 95, NA, 90, 80), class = "x", stringsAsFactors = FALSE
    )
    frame <- .amr_heatmap_data(hits, value = "identity")
    m <- frame$matrix
    rownames(m) <- m$gene
    # The best hit with a value wins over one without.
    expect_identical(unlist(m["blaA", c("i1", "i2", "i3")], use.names = FALSE), c(NA, 90, 0))
    # Both still count as found.
    expect_equal(m$isolates[m$gene == "blaA"], 2)
    expect_equal(frame$column_annotations$genes.found, c(2, 1, 1))

    presence <- .amr_heatmap_data(hits, value = "presence")$matrix
    expect_identical(presence$i1[presence$gene == "blaA"], 1)
    expect_identical(.amr_heat_defaults(frame)$na_col, "#E3B778")
})
