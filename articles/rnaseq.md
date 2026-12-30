# Bulk RNA-seq Results

This guide starts from the two objects a bulk RNA-seq analysis leaves
you with, a table of differential expression results and a
`SummarizedExperiment` of counts, and passes them to the expression and
PCA modules. The fitted model, a third, shows whether the results can be
trusted.

| Module | Takes | Shows |
|----|----|----|
| `countDistributions` | counts | Log counts, relative log expression and library sizes, before and after normalisation |
| `meanVariance` | fitted DESeq2, edgeR or limma object, or counts | Dispersions or variances against mean expression, with the fitted trend |
| `pValueHistogram` | results table | Raw p-values, with the level expected of unaffected genes |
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

Its output ships with the package as `airway_deseq2`, cut down to the
genes DESeq2 gave an adjusted p-value and rounded to four significant
digits:

``` r

library(sciVizModules)
data(airway_deseq2)

head(airway_deseq2, 3)
#>                 baseMean log2FoldChange  lfcSE    stat  pvalue   padj
#> ENSG00000000003    708.6       -0.37880 0.1731 -2.1880 0.02866 0.1393
#> ENSG00000000419    520.3        0.20380 0.1006  2.0250 0.04282 0.1834
#> ENSG00000000457    237.2        0.03404 0.1263  0.2696 0.78750 0.9306
#>                         ensembl symbol
#> ENSG00000000003 ENSG00000000003 TSPAN6
#> ENSG00000000419 ENSG00000000419   DPM1
#> ENSG00000000457 ENSG00000000457  SCYL3
```

edgeR and limma-voom test the same contrast in a few seconds:

``` r

library(edgeR)
data("airway", package = "airway")
airway$dex <- relevel(airway$dex, ref = "untrt")
symbols <- setNames(SummarizedExperiment::rowData(airway)$symbol, rownames(airway))

y <- DGEList(SummarizedExperiment::assay(airway), group = airway$dex)
y <- normLibSizes(y[filterByExpr(y), , keep.lib.sizes = FALSE])
design <- model.matrix(~ airway$dex)

fit <- glmQLFit(estimateDisp(y, design), design)
airway_edger <- topTags(glmQLFTest(fit), n = Inf)$table
airway_edger$symbol <- symbols[rownames(airway_edger)]

voom_fit <- eBayes(lmFit(voom(y, design), design))
airway_voom <- topTable(voom_fit, coef = 2, number = Inf)
airway_voom$symbol <- symbols[rownames(airway_voom)]

head(airway_edger, 3)
#>                    logFC   logCPM        F       PValue          FDR
#> ENSG00000152583 4.592225 5.542697 485.5167 4.650242e-09 7.405976e-05
#> ENSG00000250978 6.170713 1.408178 167.1807 5.173554e-08 2.045145e-04
#> ENSG00000134686 1.378839 7.000894 278.3245 5.209517e-08 2.045145e-04
#>                        symbol
#> ENSG00000152583       SPARCL1
#> ENSG00000250978 RP11-357D18.1
#> ENSG00000134686          PHC2
head(airway_voom, 3)
#>                    logFC  AveExpr        t      P.Value    adj.P.Val        B
#> ENSG00000152583 4.574855 4.167526 18.52760 2.194744e-08 0.0002044028 9.297282
#> ENSG00000134686 1.381139 6.839533 16.89976 4.853259e-08 0.0002044028 9.209304
#> ENSG00000125148 2.198075 7.024695 16.37615 6.362189e-08 0.0002044028 8.942174
#>                  symbol
#> ENSG00000152583 SPARCL1
#> ENSG00000134686    PHC2
#> ENSG00000125148    MT2A
```

Convert the results to a plain data frame first
([`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html)), and
add a column of gene symbols if you want to label genes by name. The
modules recognise the columns each tool writes:

| Tool | Fold change | Mean expression | Adjusted p-value |
|----|----|----|----|
| DESeq2, [`results()`](https://rdrr.io/pkg/DESeq2/man/results.html) | `log2FoldChange` | `baseMean` | `padj` |
| edgeR, `topTags()$table` | `logFC` | `logCPM` | `FDR` |
| limma, [`topTable()`](https://rdrr.io/pkg/limma/man/toptable.html) | `logFC` | `AveExpr` | `adj.P.Val` |

For any other column names, set `x.by` and `y.by` in `defaults` (and
`sig.by`, the p-value column that groups the points, for the MA plot).

### Are the p-values sound?

Genes that treatment does not affect give p-values spread evenly from 0
to 1, so the raw p-values should be level with a peak near zero. The
dashed line is the level the unaffected genes alone would give, from the
share of p-values above 0.5:

``` r

pValueHistogram(airway_deseq2, bins = 40)
```

A hump in the middle or a slope towards one means the test’s variance is
off, often from a batch or pairing the design leaves out, and the
adjusted p-values are then wrong too. Use the raw p-values (`pvalue`,
`PValue`, `P.Value`), since adjusted ones are not uniform.

DESeq2 keeps genes with very few counts in its table, and their p-values
pile up in spikes in the upper half. `airway_deseq2` leaves most of them
out. In a table of your own, drop them before judging the shape, for
example with `subset(res, baseMean > 10)`. Each table passed to the app
can be picked from a menu:

``` r

if (interactive()) {
    pValueHistogramApp(list(
        DESeq2 = airway_deseq2,
        edgeR = airway_edger,
        limma = airway_voom
    ))
}
```

The number of tests, the p-values below 0.05 and how many of those to
expect by chance go in the source data download, and are attached to the
figure:

``` r

attr(pValueHistogram(airway_deseq2), "table")
#>   group tests missing below.alpha expected.below.alpha       pi0 alpha
#> 1   all 18585       0        4545                666.6 0.7173527  0.05
```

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

### Does normalisation bring the samples in line?

[`countDistributions()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributions.md)
shows each sample before and after dividing by its size factor. In the
relative log expression view, each gene’s log count is compared with its
median across samples, so every box should sit on zero after
normalisation. A box that stays off zero, or is much taller than the
rest, marks a sample to look into:

``` r

countDistributions(airway, view = "rle", color.by = "dex")
```

The size factors are DESeq2’s median of ratios by default. `normalize`
also offers edgeR’s TMM factors and those the object carries, such as
the `sizeFactor` of a `DESeqDataSet` or the `norm.factors` of a
`DGEList`. A `DGEList` or a count matrix can be passed as it is.

``` r

if (interactive()) {
    countDistributionsApp(
        list(airway = airway),
        defaults = list(view = "library", color.by = "dex")
    )
}
```

### Does the model describe the variance?

DESeq2, edgeR and limma each estimate a variance per gene and pull it
towards a trend over mean expression. `meanVariance` draws those
estimates from the fitted object, and
[`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md)
returns them as a data frame:

| Object | View |
|----|----|
| `DESeqDataSet` after [`DESeq()`](https://rdrr.io/pkg/DESeq2/man/DESeq.html) | gene-wise and final dispersions, and the fitted trend |
| `DGEList` after [`estimateDisp()`](https://rdrr.io/pkg/edgeR/man/estimateDisp.html) | biological coefficient of variation |
| `DGEGLM` from [`glmQLFit()`](https://rdrr.io/pkg/edgeR/man/glmQLFit.html) | quasi-likelihood dispersions before and after squeezing |
| `EList` from `voom(..., save.plot = TRUE)` | voom’s mean-variance trend |
| `MArrayLM` after [`eBayes()`](https://rdrr.io/pkg/limma/man/ebayes.html) | residual standard deviations and the prior |
| any `SummarizedExperiment` or matrix | mean and standard deviation, to check a transformation |

``` r

meanVarianceApp(list(DESeq2 = dds))

library(edgeR)
y <- normLibSizes(DGEList(SummarizedExperiment::assay(airway)))
y <- y[filterByExpr(y, group = airway$dex), , keep.lib.sizes = FALSE]
design <- model.matrix(~ cell + dex, as.data.frame(SummarizedExperiment::colData(airway)))

meanVarianceApp(list(
    "edgeR fit" = glmQLFit(y, design),
    voom = limma::voom(y, design, save.plot = TRUE)
))
```

The final estimates should gather around the trend, and the trend should
follow the middle of the points. DESeq2’s gene-wise dispersions bottom
out at 1e-8 for genes with no more variance than Poisson counts.
`mv.min.disp` raises that floor so they do not stretch the axis.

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
count_defaults <- list(view = "rle", color.by = "dex")

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Airway: dexamethasone response"),
    tabsetPanel(
        module_tab("Counts",
            countDistributionsInputsUI("counts", airway, defaults = count_defaults),
            countDistributionsOutputUI("counts")
        ),
        module_tab("Samples",
            samplePCAInputsUI("pca", airway, defaults = pca_defaults),
            samplePCAOutputUI("pca")
        ),
        module_tab("P-values",
            pValueHistogramInputsUI("pvalues", airway_deseq2),
            pValueHistogramOutputUI("pvalues")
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
    countDistributionsServer("counts", reactive(airway), defaults = count_defaults)
    samplePCAServer("pca", reactive(airway), defaults = pca_defaults)
    pValueHistogramServer("pvalues", reactive(airway_deseq2))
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
