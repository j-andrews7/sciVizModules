# Tests for the Kraken report reader and the taxonomySunburst module.

.report <- c(
    " 20.00\t20\t20\tU\t0\tunclassified",
    " 80.00\t80\t2\tR\t1\troot",
    " 78.00\t78\t1\tR1\t131567\t  cellular organisms",
    " 77.00\t77\t0\tD\t2\t    Bacteria",
    " 50.00\t50\t5\tP\t1239\t      Bacillota",
    " 45.00\t45\t10\tG\t1350\t        Enterococcus",
    " 35.00\t35\t35\tS\t1352\t          Enterococcus faecium",
    " 27.00\t27\t27\tP\t976\t      Bacteroidota"
)

.write_report <- function(lines, env = parent.frame()) {
    file <- .temp_report(env)
    writeLines(lines, file)
    file
}
.temp_report <- function(env) {
    file <- tempfile(fileext = ".report")
    do.call(on.exit, list(substitute(unlink(f), list(f = file)), add = TRUE), envir = env)
    file
}

test_that("a report is read with its hierarchy", {
    file <- .write_report(.report)
    x <- read_kraken_report(c(One = file))
    expect_identical(unique(x$sample), "One")
    expect_identical(x$name[7], "Enterococcus faecium")
    expect_identical(x$lineage[7], "1/131567/2/1239/1350/1352")
    expect_identical(x$lineage[8], "1/131567/2/976")
    expect_identical(x$lineage[1], "0")
    expect_equal(sum(x$taxon_reads), 100)

    expect_identical(unique(read_kraken_report(file)$sample), sub("[.]report$", "", basename(file)))
    expect_error(read_kraken_report("nope.txt"), "not found")
    expect_error(read_kraken_report(c(file, file), c("a", "a")), "unique sample name")
})

test_that("a minimizer report keeps its extra columns, and another file is refused", {
    eight <- vapply(strsplit(.report, "\t"), function(p) {
        paste(c(p[1:3], "100", "50", p[4:6]), collapse = "\t")
    }, character(1))
    x <- read_kraken_report(.write_report(eight))
    expect_identical(x$name[7], "Enterococcus faecium")
    expect_true(all(x$minimizers == 100 & x$distinct_minimizers == 50))

    # Read beside a standard report, only the shared columns are kept.
    both <- read_kraken_report(c(a = .write_report(eight), b = .write_report(.report)))
    expect_false("minimizers" %in% names(both))
    expect_identical(nrow(both), 16L)

    expect_error(read_kraken_report(.write_report("a,b,c")), "not a Kraken 2 report")
    expect_error(read_kraken_report(.write_report("a\tb\tc\td\te\tf")), "must be numbers")
})

test_that("direct reads become the feature table, so no read counts twice", {
    x <- read_kraken_report(c(One = .write_report(.report)))
    mb <- .mb_input(x)
    expect_equal(sum(mb$counts), 100)
    phylum <- .mb_agglomerate(mb, "Phylum")
    expect_equal(phylum["Bacillota", "One"], 50)
    expect_equal(phylum["Bacteroidota", "One"], 27)
    expect_equal(phylum["Unclassified", "One"], 23)

    # The filter table hands its text over as factors.
    x[] <- lapply(x, function(v) if (is.character(v)) factor(v) else v)
    expect_identical(.mb_input(x), mb)
})

test_that("the bundled reports add up", {
    x <- .kraken_example()
    for (d in split(x, x$sample)) {
        kids <- vapply(d$lineage, function(l) sum(d$clade_reads[dirname(d$lineage) == l]), numeric(1))
        expect_equal(d$clade_reads, d$taxon_reads + unname(kids))
    }
})

test_that("nodes hang from their nearest drawn ancestor", {
    x <- read_kraken_report(c(One = .write_report(.report)))
    n <- .kraken_nodes(x, min.percent = 0)
    expect_identical(n$id[1], "all")
    expect_equal(n$reads[1], 100)
    parent <- stats::setNames(n$parent, n$name)
    expect_identical(parent[["Bacteria"]], "all")
    expect_identical(parent[["Enterococcus faecium"]], "1350")
    expect_identical(n$group[n$name == "Enterococcus faecium"], "Bacillota")
    expect_equal(n$below[n$name == "Enterococcus faecium"], 2)
    # No taxon is larger than what holds it, which plotly draws as nothing.
    for (id in n$id) expect_lte(sum(n$reads[n$parent == id]), n$reads[n$id == id])

    every <- .kraken_nodes(x, min.percent = 0, main.ranks = FALSE)
    expect_true("cellular organisms" %in% every$name)

    classified <- .kraken_nodes(x, min.percent = 0, unclassified = FALSE)
    expect_equal(classified$reads[1], 80)
    expect_false("unclassified" %in% classified$name)
    expect_equal(classified$percent[classified$name == "Bacteria"], 77 / 80 * 100)

    big <- .kraken_nodes(x, min.percent = 40)
    expect_setequal(big$name, c("One", "Bacteria", "Bacillota", "Enterococcus"))
})

test_that("rows filtered out of the table leave a drawable tree", {
    x <- read_kraken_report(c(One = .write_report(.report)))
    gone <- .kraken_nodes(x[!x$name %in% c("root", "Bacillota"), ], min.percent = 0)
    expect_identical(gone$parent[gone$name == "Enterococcus"], "2")
    for (id in gone$id) expect_lte(sum(gone$reads[gone$parent == id]), gone$reads[gone$id == id])
    expect_error(.kraken_nodes(x[0, ]), "no taxa")
    expect_error(.kraken_nodes(mtcars), "read_kraken_report")
    expect_error(.kraken_nodes(x, min.percent = 101), "minimum percentage")
})

test_that("the plot is a tree of the chosen type, coloured by rank", {
    x <- .kraken_example()
    for (type in c("sunburst", "icicle", "treemap")) {
        tr <- plotly::plotly_build(taxonomySunburst(x, "After", type))$x$data[[1]]
        expect_identical(tr$type, type)
        expect_identical(as.vector(tr$branchvalues), "total")
    }
    fig <- taxonomySunburst(x, "Before", colors = c(Bacteroidota = "#102030"), max.depth = 3)
    tr <- plotly::plotly_build(fig)$x$data[[1]]
    expect_equal(tr$maxdepth, 3)
    colour <- stats::setNames(tr$marker$colors, tr$labels)
    expect_identical(colour[["Bacteroidota"]], "#102030")
    expect_false(colour[["Bacteroides"]] == "#102030")
    expect_identical(colour[["Bacteria"]], "#BDBDBD")
    expect_true(all(c("name", "rank", "reads", "percent") %in% names(attr(fig, "table"))))
})

test_that("colours mix towards white", {
    expect_identical(.lighten(c("#000000", "red"), c(0, 1)), c("#000000", "#FFFFFF"))
    expect_identical(.lighten("#000000", 0.5), "#808080")
})

test_that("the server draws the sample chosen, without axis inputs", {
    shiny::testServer(taxonomySunburstServer, args = list(id = "m", data = shiny::reactive(.kraken_example())), {
        session$setInputs(
            auto.update = TRUE, sample = "After", type = "icicle", min.percent = 1, max.depth = NA, color.rank = "P",
            main.ranks = TRUE, unclassified = TRUE, download.format = "png"
        )
        built <- plotly::plotly_build(generate_plot())$x
        expect_identical(built$data[[1]]$type, "icicle")
        expect_identical(built$data[[1]]$labels[1], "After")
        expect_gt(nrow(plot_source_reactive()$stats), 5)
    })
    html <- as.character(taxonomySunburstInputsUI("m", .kraken_example()))
    expect_no_match(html, "m-axis.showline", fixed = TRUE)
})
