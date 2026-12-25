# GWAS, CRISPR Screens and Methylation Arrays

This guide covers four genome-wide analyses and the files or objects
they produce.

| Analysis | Output | Modules |
|----|----|----|
| GWAS (PLINK, REGENIE, …) | summary statistics | `manhattanPlot`, `gwasQQPlot` |
| CRISPR screen (MAGeCK) | gene summary | `crisprScreenRank` |
| Array copy number (SeSAMe) | `CNSegment` object | `cnSegmentPlot` |
| DNA methylation arrays (SeSAMe, minfi, …) | beta values | `methylationTrack` |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/genomics.html)
of this vignette. The GWAS and CRISPR modules run only in a Shiny app.

## GWAS summary statistics

Both modules need a p-value column, and the Manhattan plot also needs
the chromosome and position. They find these under the names the common
tools use:

| Tool         | Chromosome   | Position             | p-value   | Variant      |
|--------------|--------------|----------------------|-----------|--------------|
| PLINK 1.9    | `CHR`        | `BP`                 | `P`       | `SNP`        |
| PLINK 2      | `#CHROM`     | `POS`                | `P`       | `ID`         |
| REGENIE      | `CHROM`      | `GENPOS`             | see below | `ID`         |
| GWAS Catalog | `chromosome` | `base_pair_location` | `p_value` | `variant_id` |

``` r

# PLINK 2. Without check.names = FALSE, R renames "#CHROM".
gwas <- read.delim("results.PHENO1.glm.linear", check.names = FALSE)
gwas <- gwas[gwas$TEST == "ADD", ]

# REGENIE reports -log10(p), so work the p-value out.
gwas <- read.table("results_PHENO1.regenie", header = TRUE)
gwas$P <- 10^-gwas$LOG10P
```

For large files,
[`data.table::fread()`](https://rdrr.io/pkg/data.table/man/fread.html)
is much faster. Pass the modules a plain data frame
(`data.table = FALSE`).

`example_gwas` holds simulated summary statistics:

``` r

library(sciVizModules)
data(example_gwas)
head(example_gwas, 3)
#>        SNP CHR     BP      P
#> 1 rs100001   1  27432 0.1130
#> 2 rs100002   1  88856 0.0603
#> 3 rs100003   1 128682 0.3480

gwas_defaults <- list(highlight.points = "rs102919, rs110059")

if (interactive()) {
    manhattanPlotApp(list(GWAS = example_gwas), defaults = gwas_defaults)
    gwasQQPlotApp(list(GWAS = example_gwas), defaults = gwas_defaults)
}
```

Look at the QQ plot first. Its genomic inflation factor (lambda GC) and
null band show whether the test statistics are inflated overall, for
example by population structure, which would raise the whole Manhattan
plot.

## CRISPR screens

[`read_mageck()`](https://j-andrews7.github.io/sciVizModules/reference/read_mageck.md)
reads the `gene_summary.txt` that either `mageck test` (RRA) or
`mageck mle` writes:

``` r

rra <- read_mageck(system.file("extdata", "example_mageck.gene_summary.txt.gz",
    package = "sciVizModules"))
mle <- read_mageck(system.file("extdata", "example_mageck_mle.gene_summary.txt.gz",
    package = "sciVizModules"))
```

The module ranks genes by a signed statistic, with depleted genes on the
left and enriched genes on the right. `metric` is `"lfc"` (beta for
MLE), `"score"` or `"fdr"`. An MLE summary holds a set of columns per
condition, and the module plots one condition at a time:

``` r

screen_defaults <- list(metric = "fdr", highlight.points = "PLK1, KEAP1")

if (interactive()) {
    crisprScreenRankApp(list(RRA = rra), defaults = screen_defaults)
    crisprScreenRankApp(list(MLE = mle))
}
```

## Copy number from methylation arrays

[`sesame::cnSegmentation()`](https://rdrr.io/pkg/sesame/man/cnSegmentation.html)
returns the `CNSegment` object the module takes:

``` r

library(sesame)
sdf <- sesameDataGet("EPIC.1.SigDF")            # or readIDATpair()
normals <- sesameDataGet("EPIC.5.SigDF.normal") # normal samples, same array
seg <- cnSegmentation(sdf, normals)
```

To label genes, supply a `GRanges` with a column of gene names. The
bundled `example_cn_segment` carries one:

``` r

data(example_cn_segment)
genes <- example_cn_segment$genomeInfo$genes
genes <- genes[genes$gene_name %in% c("EGFR", "CDKN2A", "RB1")]

cnSegmentPlot(example_cn_segment, genes = genes, id.col = "gene_name")
```

Pass a named list to stack several samples over one genomic axis:

``` r

if (interactive()) {
    data(example_cn_segment)
    cnSegmentPlotApp(example_cn_segment)
    # Two samples; here the same one twice.
    cnSegmentPlotApp(list(A = example_cn_segment, B = example_cn_segment))
}
```

## Methylation over a gene or region

[`methylationCohort()`](https://j-andrews7.github.io/sciVizModules/reference/methylationCohort.md)
gathers beta values from one array type or several. Give it matrices
with probes in rows (from
[`sesame::openSesame()`](https://rdrr.io/pkg/sesame/man/openSesame.html),
`minfi::getBeta()` or any other pipeline) or `SummarizedExperiment`s,
and a sample table whose row names are the sample names:

``` r

betas <- sesame::openSesame("idat_directory")
cohort <- methylationCohort(list(EPIC = betas), samples = sample_info)

# Several arrays: one entry each.
cohort <- methylationCohort(
    list(HM450 = betas_450k, EPIC = betas_epic, EPICv2 = betas_epicv2),
    samples = sample_info
)
```

Probe positions, transcripts and cytobands come from the sesameData
package unless you supply them. The bundled cohort holds samples from
three arrays:

``` r

data(example_methylation)
example_methylation
#> methylationCohort: 23 samples on hg38 
#>   HM450         10 samples        432 probes
#>   EPIC           5 samples        533 probes
#>   EPICv2         8 samples        628 probes
#>   405 CpGs shared by HM450 and EPIC
#>   361 CpGs shared by HM450 and EPICv2
#>   451 CpGs shared by EPIC and EPICv2
```

``` r

methylationTrack(example_methylation,
    gene = "DNMT1", group.by = "platform", cluster.samples = TRUE,
    anno.left = "cell.type", txn.view = "collapsed", show.sample.names = FALSE
)
```

Arrays are joined on genomic position. Grey cells are CpGs that a
sample’s array does not measure, which differ from missing values.
Differences between platforms can be technical, so compare samples
within an array before reading them as biology.
[`vignette("quick-start")`](https://j-andrews7.github.io/sciVizModules/articles/quick-start.md)
says more about reading a mixed cohort.

``` r

if (interactive()) {
    methylationTrackApp(example_methylation, defaults = list(gene = "DNMT1"))
}
```

## Both GWAS plots in one app

Here one filtered table feeds both modules.
[`dataFilterUI()`](https://j-andrews7.github.io/VizModules/reference/dataFilterUI.html)
and
[`dataFilterServer()`](https://j-andrews7.github.io/VizModules/reference/dataFilterServer.html)
come from VizModules, which loads with this package:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("GWAS results"),
    tabsetPanel(
        module_tab("Manhattan",
            manhattanPlotInputsUI("manhattan", example_gwas, defaults = gwas_defaults),
            manhattanPlotOutputUI("manhattan")
        ),
        module_tab("QQ",
            gwasQQPlotInputsUI("qq", example_gwas, defaults = gwas_defaults),
            gwasQQPlotOutputUI("qq")
        )
    ),
    dataFilterUI("filter")
)

server <- function(input, output, session) {
    filtered <- dataFilterServer("filter", reactive(example_gwas))
    manhattanPlotServer("manhattan", filtered, defaults = gwas_defaults)
    gwasQQPlotServer("qq", filtered, defaults = gwas_defaults)
}

if (interactive()) shinyApp(ui, server)
```
