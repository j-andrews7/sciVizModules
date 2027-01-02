# Tests for the GWAS modules (manhattanPlot, gwasQQPlot) and their helpers.

test_that("all GWAS functions are exported", {
    for (m in c("manhattanPlot", "gwasQQPlot")) {
        for (suffix in c("InputsUI", "OutputUI", "Server", "App")) {
            expect_true(paste0(m, suffix) %in% getNamespaceExports("sciVizModules"), info = paste0(m, suffix))
        }
    }
})

test_that("columns are detected across the common naming styles", {
    qqman <- data.frame(SNP = "rs1", CHR = 1, BP = 10, P = 0.5)
    catalog <- data.frame(variant_id = "rs1", chromosome = 1, base_pair_location = 10, p_value = 0.5)
    plink <- data.frame(`#CHROM` = 1, POS = 10, ID = "rs1", P = 0.5, check.names = FALSE)
    expect_identical(unlist(.gwas_columns(qqman)), c(chr = "CHR", bp = "BP", p = "P", snp = "SNP"))
    expect_identical(unlist(.gwas_columns(catalog)),
        c(chr = "chromosome", bp = "base_pair_location", p = "p_value", snp = "variant_id"))
    expect_identical(unlist(.gwas_columns(plink)), c(chr = "#CHROM", bp = "POS", p = "P", snp = "ID"))
})

test_that("chromosomes are ordered naturally and laid end to end", {
    df <- data.frame(chr = c("chr2", "chrX", "chr10", "chr1", "chr1"), pos = c(5, 3, 1, 2, 8),
        p = c(0.1, 0.2, 0.3, 0.4, 2))
    out <- .gwas_prepare(df, "chr", "pos", "p", gap = 0)
    expect_identical(levels(out$manhattan.chr), c("1", "2", "10", "X"))
    # The p > 1 row is dropped, and positions increase along the genome.
    expect_identical(nrow(out), 4L)
    expect_false(is.unsorted(out$manhattan.x))
    expect_identical(names(attr(out, "centres")), c("1", "2", "10", "X"))
})

test_that("thinning keeps every significant variant and is reproducible", {
    data(example_gwas, package = "sciVizModules")
    thin1 <- .gwas_thin(example_gwas, "P", p.keep = 0.001, fraction = 0.1)
    thin2 <- .gwas_thin(example_gwas, "P", p.keep = 0.001, fraction = 0.1)
    expect_identical(thin1, thin2)
    expect_true(all(example_gwas$SNP[example_gwas$P < 0.001] %in% thin1$SNP))
    expect_lt(nrow(thin1), nrow(example_gwas) / 5)
    expect_identical(.gwas_thin(example_gwas, "P", 0.01, 1), example_gwas)
})

test_that("lambda GC and the QQ frame follow their definitions", {
    p <- stats::ppoints(1000)
    expect_equal(.gwas_lambda(p), 1, tolerance = 0.01)
    # Test statistics inflated by a factor give that factor back.
    inflated <- stats::pchisq(1.3 * stats::qchisq(p, 1, lower.tail = FALSE), 1, lower.tail = FALSE)
    expect_equal(.gwas_lambda(inflated), 1.3, tolerance = 0.01)

    data(example_gwas, package = "sciVizModules")
    qq <- .gwas_qq_frame(example_gwas, "P", "SNP")
    expect_equal(qq$qq.expected, -log10(stats::ppoints(nrow(example_gwas))))
    expect_equal(qq$qq.observed, -log10(sort(example_gwas$P)))
    expect_identical(qq$variant[1], example_gwas$SNP[which.min(example_gwas$P)])
    # The band runs out along the lower limit and back along the upper one. The
    # smallest of n uniform p-values has quantiles 1 - (1 - q)^(1 / n).
    band <- .gwas_qq_band(1000, 0.95)
    corners <- do.call(rbind, strsplit(strsplit(gsub("^M | Z$", "", band), " L ", fixed = TRUE)[[1]], ","))
    corners <- matrix(as.numeric(corners), ncol = 2)
    smallest <- -log10(1 - (1 - c(0.975, 0.025))^(1 / 1000))
    expect_equal(corners[c(1, nrow(corners)), 2], smallest, tolerance = 1e-4)
    expect_equal(corners[c(1, nrow(corners)), 1], rep(-log10(stats::ppoints(1000)[1]), 2), tolerance = 1e-4)
})

test_that("the Manhattan layers label chromosomes and draw both significance lines", {
    fig <- plotly::plotly_build(plotly::plot_ly(x = 1:2, y = 1:2, type = "scatter", mode = "markers"))
    centres <- c(`1` = 100, `2` = 300)
    input <- list(x.by = "manhattan.x", y.by = "P", p.col = "P", y.adj.fxn = "neg_log10",
        sig.threshold = 5e-8, suggestive.threshold = 1e-5)
    out <- .manhattan_layers(fig, centres, input, identity)
    expect_identical(out$x$layout$xaxis$ticktext, c("1", "2"))
    expect_identical(out$x$layout$xaxis$title$text, "Chromosome")
    expect_equal(vapply(out$x$layout$shapes, `[[`, 0, "y0"), -log10(c(5e-8, 1e-5)))

    # A blank suggestive threshold draws only the genome-wide line; a split or
    # a different y column leaves the axes alone.
    one <- .manhattan_layers(fig, centres, utils::modifyList(input, list(suggestive.threshold = NA)), identity)
    expect_length(one$x$layout$shapes, 1)
    split <- .manhattan_layers(fig, centres, utils::modifyList(input, list(split.by = "CHR")), identity)
    expect_null(split$x$layout$xaxis$ticktext)
    other_y <- .manhattan_layers(fig, centres, utils::modifyList(input, list(y.by = "BP")), identity)
    expect_length(other_y$x$layout$shapes, 0)
})

test_that("the QQ layers add the band and lambda GC only on the QQ axes", {
    fig <- plotly::plotly_build(plotly::plot_ly(x = 1:2, y = 1:2, type = "scatter", mode = "markers"))
    input <- list(x.by = "qq.expected", y.by = "qq.observed", show.band = TRUE, ci.level = 0.95, show.lambda = TRUE)
    out <- .gwas_qq_layers(fig, 1000, 1.05, input, identity)
    expect_identical(out$x$layout$shapes[[1]]$type, "path")
    expect_match(out$x$layout$annotations[[1]]$text, "1.050")
    expect_identical(out$x$layout$xaxis$title$text, "Expected -log10(p)")
    # Without colour inputs the band keeps its grey fill.
    expect_identical(out$x$layout$shapes[[1]]$fillcolor, plotly::toRGB("#7F7F7F", 0.25))

    styled <- .gwas_qq_layers(fig, 1000, 1.05, c(input, band.color = "#1B9E77", band.opacity = 0.5), identity)
    expect_identical(styled$x$layout$shapes[[1]]$fillcolor, plotly::toRGB("#1B9E77", 0.5))
    expect_identical(.gwas_band_fill("not a colour", 3), plotly::toRGB("#7F7F7F", 1))

    off <- .gwas_qq_layers(fig, 1000, 1.05, utils::modifyList(input, list(y.adj.fxn = "log10")), identity)
    expect_length(off$x$layout$shapes, 0)
})

test_that("the servers hand the scatter module prepared data and a fig.fn hook", {
    data(example_gwas, package = "sciVizModules")
    captured <- colors <- NULL
    local_mocked_bindings(
        dittoViz_scatterPlotServer = function(id, data, hide.inputs, hide.tabs, defaults, fig.fn) {
            captured <<- list(defaults = defaults, fig.fn = fig.fn, data = data, hide.tabs = hide.tabs)
        }
    )
    shiny::testServer(manhattanPlotServer, args = list(data = shiny::reactive(example_gwas)), expr = {
        session$setInputs(auto.update = TRUE, chr.col = "CHR", bp.col = "BP", p.col = "P", thin = TRUE, thin.p = 0.01,
            thin.fraction = 0.25)
        prepared <- captured$data()
        expect_true(all(c("manhattan.x", "manhattan.chr") %in% names(prepared)))
        expect_lt(nrow(prepared), nrow(example_gwas))
        colors <<- captured$defaults$color.panel()
    })
    expect_true(is.function(captured$fig.fn))
    expect_identical(captured$defaults$x.by, "manhattan.x")
    expect_identical(captured$defaults$y.adj.fxn, "neg_log10")
    expect_false(captured$defaults$legend.show)
    # Two alternating colours, one per chromosome, following the data.
    expect_length(colors, 22)
    expect_length(unique(colors), 2)
    expect_false(any(.manhattan_keys %in% names(captured$defaults)))
    # Marginals of genomic position and of expected quantiles say nothing.
    expect_identical(captured$hide.tabs, c("Trajectory", "Marginals"))

    shiny::testServer(gwasQQPlotServer, args = list(data = shiny::reactive(example_gwas)), expr = {
        session$setInputs(auto.update = TRUE, p.col = "P", snp.col = "SNP", thin = FALSE)
        expect_identical(nrow(captured$data()), nrow(example_gwas))
    })
    expect_identical(captured$defaults$abline.slopes, "1")
    expect_identical(captured$hide.tabs, c("Trajectory", "Facet", "Marginals"))
})

test_that("a Manhattan plot builds end to end through the scatter module", {
    data(example_gwas, package = "sciVizModules")
    df <- .gwas_prepare(example_gwas, "CHR", "BP", "P")
    centres <- attr(df, "centres")
    built <- build_scatter_figure(df,
        fig.fn = function(fig, input, isolate_fn) .manhattan_layers(fig, centres, input, isolate_fn),
        inputs = test_scatter_inputs(x.by = "manhattan.x", y.by = "P", y.adj.fxn = "neg_log10",
            color.by = "manhattan.chr", p.col = "P", sig.threshold = 5e-8, suggestive.threshold = 1e-5,
            webgl = FALSE)
    )
    expect_identical(built$x$layout$xaxis$ticktext, names(centres))
    texts <- vapply(built$x$layout$annotations, function(a) as.character(a$text %||% ""), "")
    expect_true(all(c("Chromosome", "-log10(p)") %in% texts))
    expect_true(any(vapply(built$x$layout$shapes, function(s) isTRUE(all.equal(s$y0, -log10(5e-8))), logical(1))))
})

test_that("the UIs build from detected columns and explain missing ones", {
    data(example_gwas, package = "sciVizModules")
    expect_true(inherits(manhattanPlotInputsUI("m", example_gwas), c("shiny.tag", "shiny.tag.list")))
    expect_true(inherits(gwasQQPlotInputsUI("q", example_gwas), c("shiny.tag", "shiny.tag.list")))
    expect_error(manhattanPlotInputsUI("m", data.frame(a = 1, b = 2)), "Could not detect")
})

test_that("the GWAS layers stay in the plot's panel beside marginal plots", {
    data("example_gwas", package = "sciVizModules", envir = environment())
    d <- .manhattan_defaults(example_gwas, NULL)
    prep <- .gwas_prepare(example_gwas, d$chr.col, d$bp.col, d$p.col)
    hook <- function(fig, input, isolate_fn) .manhattan_layers(fig, c(a = 1), input, isolate_fn)
    fig <- build_scatter_figure(prep, hook, test_scatter_inputs(
        x.by = "manhattan.x", y.by = d$p.col, y.adj.fxn = "neg_log10", p.col = d$p.col,
        sig.threshold = 5e-8, suggestive.threshold = 1e-5, marginal.x = "density", marginal.y = "density"
    ))
    expect_lt(fig$x$layout$xaxis$domain[2], 1)
    lines <- Filter(function(s) identical(s$type, "line") && !is.null(s$line$dash), fig$x$layout$shapes)
    expect_length(lines, 2)
    expect_true(all(vapply(lines, function(s) identical(s$xref, "x domain"), logical(1))))

    plain <- plotly::plotly_build(plotly::plot_ly(x = 1:3, y = 1:3, type = "scatter", mode = "markers"))
    input <- list(
        x.by = "qq.expected", y.by = "qq.observed", show.band = FALSE, show.lambda = TRUE, ci.level = 0.95
    )
    label <- .gwas_qq_layers(plain, 100, 1.02, input, identity)$x$layout$annotations[[1]]
    expect_identical(c(label$xref, label$yref), c("x domain", "y domain"))
})

test_that("the GWAS layers add no traces, so a restyle stays a layout-only update", {
    plain <- plotly::plotly_build(plotly::plot_ly(x = 1:3, y = 1:3, type = "scatter", mode = "markers"))
    input <- list(
        x.by = "manhattan.x", y.by = "P", p.col = "P", y.adj.fxn = "neg_log10",
        sig.threshold = 5e-8, suggestive.threshold = 1e-5
    )
    expect_identical(.manhattan_layers(plain, c(a = 1), input, identity)$x$data, plain$x$data)
})

test_that("variants with a p-value of zero are kept, at the top", {
    df <- data.frame(CHR = c(1, 1, 2), BP = c(5, 9, 3), P = c(0.5, 0, 1e-8), SNP = c("a", "b", "c"))
    m <- .gwas_prepare(df, "CHR", "BP", "P")
    expect_setequal(m$SNP, df$SNP)
    expect_true(all(is.finite(-log10(m$P))))
    expect_identical(m$SNP[which.min(m$P)], "b")
    qq <- .gwas_qq_frame(df, "P", "SNP")
    expect_identical(nrow(qq), 3L)
    expect_identical(qq$variant[which.max(qq$qq.observed)], "b")
    expect_true(all(is.finite(qq$qq.observed)))
})

test_that("1 and chr1 are one chromosome", {
    df <- data.frame(CHR = c("1", "chr1", "chr2", "X"), BP = c(1, 2, 1, 1), P = 0.5)
    m <- .gwas_prepare(df, "CHR", "BP", "P")
    expect_identical(levels(m$manhattan.chr), c("1", "2", "X"))
    expect_identical(sum(m$manhattan.chr == "1"), 2L)
})

test_that("REGENIE's output is read as it comes", {
    # read.table() turns its #CHROM into X.CHROM, and it reports -log10(p) only.
    regenie <- data.frame(CHROM = c(1, 1), GENPOS = c(10, 20), ID = c("rs1", "rs2"), LOG10P = c(400, 2))
    d <- .gwas_table(regenie)
    expect_equal(d$P, c(0, 0.01))
    expect_identical(.gwas_columns(d)[c("chr", "bp", "p")], list(chr = "CHROM", bp = "GENPOS", p = "P"))
    expect_identical(.gwas_columns(data.frame(X.CHROM = 1, POS = 1, P = 1))$chr, "X.CHROM")
    expect_identical(nrow(.gwas_prepare(d, "CHROM", "GENPOS", "P")), 2L)
})

test_that("the wrapped defaults and Reset use the data on show", {
    data(example_gwas, package = "sciVizModules")
    other <- stats::setNames(example_gwas[1:200, c("CHR", "BP", "P", "SNP")], c("chrom", "pos", "pval", "rsid"))
    seen <- list()
    sent <- list()
    local_mocked_bindings(
        dittoViz_scatterPlotServer = function(id, data, ..., defaults) seen <<- list(data = data, defaults = defaults),
        update_viz_select = function(session, inputId, ..., selected) sent[[inputId]] <<- selected
    )
    data <- shiny::reactiveVal(example_gwas)
    shiny::testServer(manhattanPlotServer, args = list(data = data), expr = {
        session$setInputs(auto.update = TRUE, chr.col = "CHR", bp.col = "BP", p.col = "P", snp.col = "SNP",
            thin = FALSE, thin.p = NA, thin.fraction = NA)
        expect_identical(seen$defaults$y.by(), "P")
        # Another study, before its columns have been chosen.
        data(other)
        session$flushReact()
        expect_identical(nrow(seen$data()), 200L)
        expect_identical(seen$defaults$y.by(), "pval")
        session$setInputs(reset = 1)
        expect_identical(unname(unlist(sent[c("chr.col", "bp.col", "p.col", "snp.col")])),
            c("chrom", "pos", "pval", "rsid"))
    })
})
