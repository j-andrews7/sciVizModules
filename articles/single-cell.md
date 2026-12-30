# Single-cell RNA-seq Results

This guide follows a single-cell analysis from the droplet counts to
annotated cells and trajectories, with a section on spatial data. Most
of the modules take the processed object, a `SingleCellExperiment` or
`Seurat` object with normalised expression, reduced dimensions and cell
annotations. The others take what a tool returns along the way.

| Question | Modules |
|----|----|
| Which droplets hold cells? | `barcodeRankPlot` |
| Are the cells good quality? | `scQC`, `dittoScatterPlot` |
| How do the cells group? | `dittoDimPlot`, `dittoDimHex` |
| Are the clusters separate? | `clusterSilhouette` |
| How sure are the cell type labels? | `annotationHeatmap` |
| Which genes mark each group? | `dittoDotPlot`, `dittoHeatmap`, `dittoPlot`, `dittoRidgeJitter` |
| Does composition differ between samples? | `dittoBarPlot`, `dittoFreqPlot` |
| How does expression change along a lineage? | `pseudotimeExpression` |
| Where in the tissue is a gene expressed? | `spatialSpotPlot` |

The ditto modules wrap the
[dittoSeq](https://bioconductor.org/packages/dittoSeq/) functions of the
same names, and run in Shiny apps. For a static figure, call the
dittoSeq function itself. The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/single-cell.html)
of this vignette.

## Preparing the object

From a filtered count matrix, a Bioconductor workflow leaves everything
the modules use:

``` r

library(scran)
library(scater)

sce <- SingleCellExperiment(assays = list(counts = counts), colData = cell_metadata)
sce <- addPerCellQC(sce, subsets = list(Mito = grepl("^MT-", rownames(sce))))
sce <- logNormCounts(sce)
sce <- runPCA(sce)
sce <- runUMAP(sce, dimred = "PCA")
sce$cluster <- clusterCells(sce, use.dimred = "PCA")
```

Bioconductor 3.24 moves some of these functions to the scrapper package,
whose `quickRnaQc.se()`, `normalizeRnaCounts.se()`, `runPca.se()` and
`clusterGraph.se()` leave an object the modules read just as well.

A Seurat object needs no conversion. After `NormalizeData()`,
`RunPCA()`, `RunUMAP()` and `FindClusters()`, pass it as it is.

The examples use `example_sce`, a small simulated
`SingleCellExperiment`:

``` r

library(sciVizModules)
data(example_sce)
example_sce
#> class: SingleCellExperiment 
#> dim: 40 240 
#> metadata(0):
#> assays(2): counts logcounts
#> rownames(40): Gene1 Gene2 ... Gene39 Gene40
#> rowData names(0):
#> colnames(240): Cell1 Cell2 ... Cell239 Cell240
#> colData names(6): clustering celltype ... nCount percent.mito
#> reducedDimNames(3): PCA TSNE UMAP
#> mainExpName: NULL
#> altExpNames(0):
```

Three parts of the object matter. Genes are its row names, embeddings
are its reduced dimensions, and everything else a plot can colour, group
or split by is a column of the cell metadata:

``` r

head(SummarizedExperiment::colData(example_sce), 3)
#> DataFrame with 3 rows and 6 columns
#>       clustering celltype condition     sample    nCount percent.mito
#>         <factor> <factor>  <factor>   <factor> <numeric>    <numeric>
#> Cell1         C1   T cell   Control Control_S2      1265    0.0790590
#> Cell2         C1   T cell   Control Control_S2      1363    0.0462812
#> Cell3         C1   T cell   Control Control_S1      1359    0.0250102
```

Each `*App()` takes a named list of objects and offers them in a
selector.

``` r

objects <- list(Example = example_sce)
```

## Cells and empty droplets

Start from the unfiltered counts, `raw_feature_bc_matrix` in Cell
Ranger’s output, as the filtered ones have already lost the empty
droplets.
[`DropletUtils::emptyDrops()`](https://rdrr.io/pkg/DropletUtils/man/emptyDrops.html)
returns a row per barcode:

``` r

library(DropletUtils)

raw <- read10xCounts("sample1/outs/raw_feature_bc_matrix")
droplets <- as.data.frame(emptyDrops(counts(raw)))
```

`example_droplets` holds the results of two simulated runs, bound
together with a `sample` column:

``` r

data(example_droplets)
head(example_droplets, 3)
#>   sample Total PValue FDR
#> 1  Run 1     5     NA  NA
#> 2  Run 1    10     NA  NA
#> 3  Run 1     7     NA  NA

droplet_defaults <- list(sample.by = "sample", call.by = "FDR", fdr = 0.001)
if (interactive()) barcodeRankPlotApp(list(Droplets = example_droplets), defaults = droplet_defaults)
```

``` r

barcodeRankPlot(example_droplets, sample.by = "sample", call.by = "FDR", fdr = 0.001)
```

A good run drops steeply between the cells and the droplets of ambient
RNA. In both runs
[`emptyDrops()`](https://rdrr.io/pkg/DropletUtils/man/emptyDrops.html)
also kept barcodes below the knee, whose profile differs from the
ambient one. They can be small cells or damaged ones, which the next
step helps to tell apart.

## Cell quality

`scQC` marks the cells whose library size, detected genes or
mitochondrial share lies more than a number of median absolute
deviations (MADs) from the median of their sample, the rule of
[`scuttle::isOutlier()`](https://rdrr.io/pkg/scuttle/man/isOutlier.html)
and `scrapper::quickRnaQc.se()`. It takes the object, or the table of
metrics alone:

``` r

data(example_cell_qc)
head(example_cell_qc, 3)
#>               sample   sum detected subsets_Mito_sum subsets_Mito_percent
#> GTCCTTTTGAGC Donor 1  1035     1035              282               27.246
#> TGCGGCCGGCAT Donor 1  8248     3803              462                5.601
#> TTACACCGTCCG Donor 1 18346     5898             1087                5.925
```

``` r

qc_defaults <- list(sample.by = "sample", nmads = 3)
if (interactive()) scQCApp(list(Metrics = example_cell_qc), defaults = qc_defaults)
```

``` r

scQC(example_cell_qc, sample.by = "sample")
```

Columns are found by the names scuttle, scrapper, Seurat and scanpy give
them. The function returns the cut-offs and a row per cell with its
reason, to filter with:

``` r

qc <- scQC(example_cell_qc, sample.by = "sample")
attr(qc, "table")[, c("sample", "cells", "sum.low.cutoff", "discarded", "percent.discarded")]
#>    sample cells sum.low.cutoff discarded percent.discarded
#> 1 Donor 1   620       2422.535        46          7.419355
#> 2 Donor 2   540       2178.383        43          7.962963
#> 3 Donor 3   480        760.491       130         27.083333
#> 4 Donor 4   700       4515.058        55          7.857143
kept <- example_cell_qc[!attr(qc, "cells")$discard, ]
nrow(kept)
#> [1] 2066
```

Donor 3 has many damaged cells. They lower its median and widen its
spread, so its library size cut-off is far below those of the other
samples, and some of the damaged cells pass it. When a sample stands out
like this, set a fixed cut-off (**Min. Library Size**, **Min. Genes** or
**Max. Percent**). Look at which cell types go as well, since intact
platelets have few counts and intact cardiomyocytes many mitochondrial
ones.

To plot any two metrics against each other, coloured by a gene or
annotation:

``` r

if (interactive()) {
    dittoScatterPlotApp(objects, defaults = list(
        x.var = "nCount", y.var = "percent.mito", color.var = "celltype"
    ))
}
```

Set **Annotate By** to `cell.id` on the Annotations tab to label cells
by name, either typed in or picked with the lasso.

## Embeddings

`var` is a gene or a metadata column. With many overlapping cells, the
hexbin plot shows density where points would hide one another:

``` r

umap_defaults <- list(reduction.use = "UMAP", var = "celltype", split.by = "condition")

if (interactive()) {
    dittoDimPlotApp(objects, defaults = umap_defaults)
    dittoDimPlotApp(objects, defaults = list(reduction.use = "UMAP", var = "Gene34"))
    dittoDimHexApp(objects, defaults = list(reduction.use = "UMAP", split.by = "condition"))
}
```

`dittoDimHex` needs the hexbin package.

## Cluster separation

A silhouette width compares a cell’s distance to its own cluster with
that to the closest other one. Pass the object, with the clusters’
column and the embedding they were made in:

``` r

sil_defaults <- list(clusters = "celltype", reduction = "PCA")
if (interactive()) clusterSilhouetteApp(objects, defaults = sil_defaults)
```

To show what over-clustering looks like, the plot below splits the four
cell types into six clusters:

``` r

set.seed(1)
pca <- SingleCellExperiment::reducedDim(example_sce, "PCA")
example_sce$split <- paste0("K", kmeans(pca, 6, nstart = 25)$cluster)
clusterSilhouette(example_sce, "split", "PCA")
```

Clusters with low widths, whose cells lie closest to one other cluster,
are candidates for merging. Use the PCA, since distances in a UMAP do
not reflect those between cells. Widths computed before, by
[`bluster::approxSilhouette()`](https://rdrr.io/pkg/bluster/man/approxSilhouette.html)
or
[`cluster::silhouette()`](https://rdrr.io/pkg/cluster/man/silhouette.html),
are drawn as they are.

## Cell type labels

SingleR scores each cell against every label of a reference. Its result
goes in as it is, and any columns added to it are offered for ordering
and annotating the cells:

``` r

library(SingleR)

reference <- celldex::MonacoImmuneData()
pred <- SingleR(sce, ref = reference, labels = reference$label.main)
pred$cluster <- sce$cluster
annotationHeatmapApp(list(Mine = pred))
```

``` r

data(example_singler)
if (interactive()) {
    annotationHeatmapApp(list(Example = example_singler), defaults = list(sa.order.by = "cluster"))
}
```

A clear call has one bright row. Cells with several are between related
types, or match nothing in the reference well. SingleR marks the least
certain ones as pruned. Every cell gets its best label even if the
reference lacks its type, so check the labels against marker genes too.
For another tool that scores cell types, pass a list with a matrix
`scores` of cells by labels. The module is a heatmap widget, with the
requirements given below.

## Marker genes

The dot plot and heatmap show many genes at once. Take them from your
marker test, such as `scran::findMarkers()` or
`Seurat::FindAllMarkers()`:

``` r

markers <- c("Gene34", "Gene39", "Gene22", "Gene19", "Gene14", "Gene15", "Gene35", "Gene31")
dot_defaults <- list(vars = markers, group.by = "celltype")

if (interactive()) {
    dittoDotPlotApp(objects, defaults = dot_defaults)
    dittoHeatmapApp(objects, defaults = list(
        dh.genes = markers, dh.order.by = "celltype", annot.by = c("celltype", "condition"),
        scale = "Rows", cluster_columns = FALSE
    ))
}
```

The heatmap is an InteractiveComplexHeatmap widget and needs
ComplexHeatmap, InteractiveComplexHeatmap and circlize.

For the distribution of one gene, `plots` sets the layers to draw:

``` r

if (interactive()) {
    dittoPlotApp(objects, defaults = list(
        var = "Gene34", group.by = "celltype", plots = c("vlnplot", "boxplot", "jitter")
    ))
    dittoRidgeJitterApp(objects, defaults = list(var = "Gene22", group.by = "celltype"))
}
```

## Composition

The bar plot shows the cell types in each sample. To compare conditions,
use the frequency plot, which draws a point per sample. The sample is
the replicate, and testing cells as if they were independent overstates
the evidence for a difference.

``` r

freq_defaults <- list(
    var = "celltype", sample.by = "sample", group.by = "condition", color.by = "condition"
)

if (interactive()) {
    dittoBarPlotApp(objects, defaults = list(var = "celltype", group.by = "sample"))
    dittoFreqPlotApp(objects, defaults = freq_defaults)
}
```

## Trajectories

[`slingshot::slingshot()`](https://rdrr.io/pkg/slingshot/man/slingshot.html)
leaves a pseudotime column per lineage in the object, where the module
finds them:

``` r

library(slingshot)
sce <- slingshot(sce, clusterLabels = "cluster", reducedDim = "PCA", start.clus = "Stem")
```

For monocle3, store its pseudotime in the metadata
(`cds$pseudotime <- pseudotime(cds)`) and choose that column.

``` r

data(example_trajectory)
genes <- c("Early1", "Transient1", "LineageA1", "LineageB1")
if (interactive()) {
    pseudotimeExpressionApp(list(Example = example_trajectory), defaults = list(genes = genes))
}
```

``` r

pseudotimeExpression(example_trajectory, genes, ncol = 2)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

The curves are splines fitted to the cells of each lineage. After
[`tradeSeq::fitGAM()`](https://rdrr.io/pkg/tradeSeq/man/fitGAM.html),
which stores its model in the object, those of that model are drawn. For
many genes, such as the top ones of
[`tradeSeq::associationTest()`](https://rdrr.io/pkg/tradeSeq/man/associationTest.html),
use `view = "heatmap"`. The pseudotime was computed from the same cells’
expression, so the bands are narrower than they should be.

## Spatial data

`spatialSpotPlot` draws spots or cells where they lie, over the tissue
image when the object has one. Visium output is read with VisiumIO:

``` r

library(VisiumIO)
spe <- import(TENxVisium(spacerangerOut = "sample1/outs", images = "lowres"))
spe <- scater::logNormCounts(spe)
spatialSpotPlotApp(list(Mine = spe))
```

Objects without images work too: a `SingleCellExperiment` with the
positions in a reduced dimension called `spatial`, as
`zellkonverter::readH5AD()` makes from a scanpy file, or in metadata
columns, as for the cell centroids of Xenium and CosMx.

``` r

data(example_spatial)
if (interactive()) {
    spatialSpotPlotApp(list(Example = example_spatial), defaults = list(sp.color = "region"))
}
```

For image coordinates y runs downwards, which **Y Runs Down** controls.

## One app for the dataset

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list. Here one
[`reactive()`](https://rdrr.io/pkg/shiny/man/reactive.html) feeds all
four modules, so subsetting it changes every plot:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Single-cell results"),
    selectInput("condition", "Condition", c("All", levels(example_sce$condition))),
    tabsetPanel(
        module_tab("Embedding",
            dittoDimPlotInputsUI("umap", example_sce, defaults = umap_defaults),
            dittoDimPlotOutputUI("umap")
        ),
        module_tab("Clusters",
            clusterSilhouetteInputsUI("sil", example_sce, defaults = sil_defaults),
            clusterSilhouetteOutputUI("sil")
        ),
        module_tab("Markers",
            dittoDotPlotInputsUI("dots", example_sce, defaults = dot_defaults),
            dittoDotPlotOutputUI("dots")
        ),
        module_tab("Composition",
            dittoFreqPlotInputsUI("freq", example_sce, defaults = freq_defaults),
            dittoFreqPlotOutputUI("freq")
        )
    )
)

server <- function(input, output, session) {
    cells <- reactive({
        if (input$condition == "All") return(example_sce)
        example_sce[, example_sce$condition == input$condition]
    })
    dittoDimPlotServer("umap", cells, defaults = umap_defaults)
    clusterSilhouetteServer("sil", cells, defaults = sil_defaults)
    dittoDotPlotServer("dots", cells, defaults = dot_defaults)
    dittoFreqPlotServer("freq", cells, defaults = freq_defaults)
}

if (interactive()) shinyApp(ui, server)
```
