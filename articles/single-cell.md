# Single-cell RNA-seq Results

This guide starts from a processed single-cell object, a
`SingleCellExperiment` or `Seurat` object with normalised expression,
reduced dimensions and cell annotations, and passes it to the dittoSeq
modules.

| Question | Modules |
|----|----|
| Are the cells good quality? | `dittoScatterPlot` |
| How do the cells group? | `dittoDimPlot`, `dittoDimHex` |
| Which genes mark each group? | `dittoDotPlot`, `dittoHeatmap`, `dittoPlot`, `dittoRidgeJitter` |
| Does composition differ between samples? | `dittoBarPlot`, `dittoFreqPlot` |

They wrap the [dittoSeq](https://bioconductor.org/packages/dittoSeq/)
functions of the same names, and run in Shiny apps. For a static figure,
call the dittoSeq function itself.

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

## Cell quality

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

## One app for the dataset

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list. Here one
[`reactive()`](https://rdrr.io/pkg/shiny/man/reactive.html) feeds all
three modules, so subsetting it changes every plot:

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
    dittoDotPlotServer("dots", cells, defaults = dot_defaults)
    dittoFreqPlotServer("freq", cells, defaults = freq_defaults)
}

if (interactive()) shinyApp(ui, server)
```
