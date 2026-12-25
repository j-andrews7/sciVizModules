# Bulk RNA-seq Results

This guide starts from the two objects a bulk RNA-seq analysis leaves
you with, a table of differential expression results and a
`SummarizedExperiment` of counts, and passes them to the expression and
PCA modules.

| Module | Takes | Shows |
|----|----|----|
| `volcanoPlot` | results table | Fold change against significance |
| `maPlot` | results table | Fold change against mean expression |
| `deHeatmap` | counts and results table | Top differentially expressed genes per sample |
| `samplePCA` | counts | Samples on their principal components |
| `sampleDistanceHeatmap` | counts | Distances or correlations between samples |
| `pcaBiplot`, `pcaScreePlot`, `pcaLoadingsPlot`, `pcaPairsPlot`, `pcaEigencorPlot` | PCAtools `pca` object | The PCA in more detail |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/rnaseq.html)
of this vignette. The modules without a figure run only in a Shiny app.

## Differential expression results

The examples use the airway experiment: four airway smooth muscle cell
lines, each with and without dexamethasone. This is the DESeq2 analysis:

``` r

library(DESeq2)
data("airway", package = "airway")
airway$dex <- relevel(airway$dex, ref = "untrt")

dds <- DESeq(DESeqDataSet(airway, design = ~ dex))
res <- as.data.frame(results(dds, contrast = c("dex", "trt", "untrt")))
res$ensembl <- rownames(res)
res$symbol <- rowData(dds)$symbol
```

Its output ships with the package as `airway_deseq2`, with edgeR and
limma-voom results for the same contrast beside it:

``` r

library(sciVizModules)
data(airway_deseq2)
data(airway_edger)
data(airway_voom)

head(airway_deseq2, 3)
#>                 baseMean log2FoldChange     lfcSE      stat     pvalue
#> ENSG00000000003 708.6022     -0.3788467 0.1731411 -2.188080 0.02866375
#> ENSG00000000005   0.0000             NA        NA        NA         NA
#> ENSG00000000419 520.2979      0.2037605 0.1005987  2.025479 0.04281822
#>                      padj         ensembl symbol
#> ENSG00000000003 0.1393085 ENSG00000000003 TSPAN6
#> ENSG00000000005        NA ENSG00000000005   TNMD
#> ENSG00000000419 0.1833587 ENSG00000000419   DPM1
```

Convert the results to a plain data frame first
([`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)), and
add a column of gene symbols if you want to label genes by name. The
modules recognise the columns each tool writes:

| Tool | Fold change | Mean expression | Adjusted p-value |
|----|----|----|----|
| DESeq2, [`results()`](https://rdrr.io/pkg/DESeq2/man/results.html) | `log2FoldChange` | `baseMean` | `padj` |
| edgeR, `topTags()$table` | `logFC` | `logCPM` | `FDR` |
| limma, `topTable()` | `logFC` | `AveExpr` | `adj.P.Val` |

For any other column names, set `x.by` and `y.by` in `defaults` (and
`sig.by`, the p-value column that groups the points, for the MA plot).

### Volcano and MA plots

`sig.thresh` and `fc.thresh` set the cut-offs that sort genes into up,
down and not significant. `highlight.points` labels genes by their value
in the `annotate.by` column:

``` r

de_defaults <- list(
    sig.thresh = 0.05, fc.thresh = 1,
    annotate.by = "symbol", highlight.points = "SPARCL1, PER1, DUSP1, FKBP5"
)

if (interactive()) {
    volcanoPlotApp(list(DESeq2 = airway_deseq2), defaults = de_defaults)
    volcanoPlotApp(list(edgeR = airway_edger), defaults = de_defaults)
    volcanoPlotApp(list(limma = airway_voom), defaults = de_defaults)

    maPlotApp(list(DESeq2 = airway_deseq2), defaults = de_defaults)
}
```

The MA plot puts `baseMean` on a log10 axis and leaves edgeR’s and
limma’s abundances as they are, since those are already logged.

## Counts and sample metadata

The sample-level modules take a `SummarizedExperiment`. A `DESeqDataSet`
is one, so `dds` can be passed as it is. Counts from another source need
only a matrix and a sample table:

``` r

se <- SummarizedExperiment::SummarizedExperiment(
    assays = list(counts = count_matrix), # genes in rows, samples in columns
    colData = sample_table                # one row per sample, in the same order
)
```

``` r

data("airway", package = "airway")
airway$dex <- relevel(airway$dex, ref = "untrt")
airway
#> class: RangedSummarizedExperiment 
#> dim: 63677 8 
#> metadata(1): ''
#> assays(1): counts
#> rownames(63677): ENSG00000000003 ENSG00000000005 ... ENSG00000273492
#>   ENSG00000273493
#> rowData names(10): gene_id gene_name ... seq_coord_system symbol
#> colnames(8): SRR1039508 SRR1039509 ... SRR1039520 SRR1039521
#> colData names(9): SampleName cell ... Sample BioSample
```

The modules transform the counts themselves, with DESeq2’s
variance-stabilising transformation when DESeq2 is installed and log2
counts per million otherwise. If an assay is already transformed, choose
it and set the transformation to `"none"`.

### Do the samples group as expected?

``` r

if (interactive()) {
    samplePCAApp(
        list(airway = airway),
        defaults = list(color.by = "dex", shape.by = "cell")
    )
    sampleDistanceHeatmapApp(
        list(airway = airway),
        defaults = list(sd.method = "pearson")
    )
}
```

### Expression of the top genes

`deHeatmap` needs both objects, in a list with elements `object` and
`results`. It matches them on the experiment’s row names, using the
results’ row names or whichever identifier column fits best:

``` r

airway_bundle <- list(object = airway, results = airway_deseq2)

if (interactive()) {
    deHeatmapApp(
        list(airway = airway_bundle),
        defaults = list(de.top.n = 40, de.lfc.cutoff = 1)
    )
}
```

The two heatmaps are InteractiveComplexHeatmap widgets and need
ComplexHeatmap, InteractiveComplexHeatmap and circlize.

## Looking further into the PCA

The PCA modules take the object
[`PCAtools::pca()`](https://rdrr.io/pkg/PCAtools/man/pca.html) returns.
[`sample_pca()`](https://j-andrews7.github.io/sciVizModules/reference/sample_pca.md)
builds the same object from a `SummarizedExperiment`, without needing
PCAtools:

``` r

pca <- sample_pca(airway, transform = "log2cpm", feature.labels = "symbol")
round(pca$variance[1:4], 1)
#>  PC1  PC2  PC3  PC4 
#> 31.4 30.0 20.2 14.3
```

If you already have a transformed matrix, PCAtools does the same job:

``` r

vsd <- SummarizedExperiment::assay(DESeq2::vst(dds))
sample_info <- as.data.frame(SummarizedExperiment::colData(dds))
pca <- PCAtools::pca(vsd, metadata = sample_info, removeVar = 0.1)
```

The variance each component explains, with the cumulative total:

``` r

pcaScreePlot(pca)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

How strongly each component follows the sample variables. Here the
second component follows treatment. Factors are correlated through their
level numbers, so for one with more than two unordered levels, such as
`cell`, the value depends on the order of the levels:

``` r

pcaEigencorPlot(pca,
    components = paste0("PC", 1:5),
    metavars = c("dex", "cell", "avgLength")
)
```

The genes that contribute most to the first two:

``` r

pcaLoadingsPlot(pca, components = c("PC1", "PC2"))
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

And every pair of components at once:

``` r

pcaPairsPlot(pca,
    components = paste0("PC", 1:4), color.by = "dex", shape.by = "cell"
)
```

Each of these is a module as well, and the biplot, which can draw the
top loadings as arrows, is only a module:

``` r

if (interactive()) {
    pcaBiplotApp(
        list(airway = pca),
        defaults = list(color.by = "dex", show.loadings = TRUE)
    )
    pcaScreePlotApp(list(airway = pca))
    pcaEigencorPlotApp(list(airway = pca))
    pcaLoadingsPlotApp(list(airway = pca))
    pcaPairsPlotApp(list(airway = pca))
}
```

## One app for the experiment

The `*App()` functions show one module each. To put several in your own
app, give each its own `id` and pass the same `defaults` to its
`*InputsUI()` and `*Server()`:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}
pca_defaults <- list(color.by = "dex", shape.by = "cell")
heatmap_defaults <- list(de.top.n = 40)

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Airway: dexamethasone response"),
    tabsetPanel(
        module_tab("Samples",
            samplePCAInputsUI("pca", airway, defaults = pca_defaults),
            samplePCAOutputUI("pca")
        ),
        module_tab("Volcano",
            volcanoPlotInputsUI("volcano", airway_deseq2, defaults = de_defaults),
            volcanoPlotOutputUI("volcano")
        ),
        module_tab("Top genes",
            deHeatmapInputsUI("heatmap", airway_bundle, defaults = heatmap_defaults),
            deHeatmapOutputUI("heatmap")
        )
    )
)

server <- function(input, output, session) {
    samplePCAServer("pca", reactive(airway), defaults = pca_defaults)
    volcanoPlotServer("volcano", reactive(airway_deseq2), defaults = de_defaults)
    deHeatmapServer("heatmap", reactive(airway_bundle), defaults = heatmap_defaults)
}

if (interactive()) shinyApp(ui, server)
```

[`vignette("enrichment")`](https://j-andrews7.github.io/sciVizModules/articles/enrichment.md)
continues from the same results table to functional enrichment, and
[`vignette("quick-start")`](https://j-andrews7.github.io/sciVizModules/articles/quick-start.md)
covers hiding controls, exporting the data behind a plot and building
multi-panel figures.
