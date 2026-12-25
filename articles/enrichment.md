# Functional Enrichment Results

This guide covers the output of the two common kinds of enrichment
analysis: over-representation tests on a list of genes, and gene set
enrichment analysis (GSEA) on a ranked list.

| Module | Takes | Shows |
|----|----|----|
| `enrichmentDotPlot` | clusterProfiler-style table | Terms by gene cluster, sized and coloured by the test’s results |
| `goFanPlot` | table of GO terms | Enriched terms in their place in the GO hierarchy |
| `gseaEnrichmentPlot` | fgsea results or a clusterProfiler `gseaResult` | Running enrichment scores along the ranked list |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/enrichment.html)
of this vignette. The dot plot runs only in a Shiny app.

## Over-representation results

A clusterProfiler analysis of the genes up- and down-regulated in a
differential expression table:

``` r

library(clusterProfiler)
data(airway_deseq2, package = "sciVizModules")

sig <- subset(airway_deseq2, padj < 0.05 & abs(log2FoldChange) > 1)
direction <- ifelse(sig$log2FoldChange > 0, "Upregulated", "Downregulated")
genes <- split(sig$ensembl, direction)

ck <- compareCluster(genes,
    fun = "enrichGO", OrgDb = "org.Hs.eg.db", keyType = "ENSEMBL", ont = "BP",
    universe = airway_deseq2$ensembl[!is.na(airway_deseq2$padj)], readable = TRUE
)
enrichment <- as.data.frame(ck)
```

The modules take the plain data frame, so call
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) on the
result. A small simulated table in the same format ships with the
package:

``` r

library(sciVizModules)
data(example_enrichment)
head(example_enrichment, 3)
#>       Cluster ONTOLOGY         ID              Description GeneRatio   BgRatio
#> 1 Upregulated       BP GO:0006955          immune response    22/210  99/18000
#> 2 Upregulated       BP GO:0002250 adaptive immune response    20/210 376/18000
#> 3 Upregulated       BP GO:0006954    inflammatory response    29/210 168/18000
#>         pvalue     p.adjust       qvalue Count
#> 1 4.505989e-09 3.604791e-08 3.244312e-08    22
#> 2 1.477704e-08 5.910816e-08 5.319734e-08    20
#> 3 5.218546e-07 1.391612e-06 1.252451e-06    29
```

### Dot plot

The module reads the `"count/total"` strings in `GeneRatio` as numbers,
and adds a `neg_log10_pvalue` column from the first significance column
it finds. By default the dots are sized by the ratio and coloured by
that column, with terms on the y-axis and `Cluster` on the x-axis. A
result with a single gene list has no `Cluster` column, and its terms
are drawn in one column.

``` r

dot_defaults <- list(size.by = "Count", fill.by = "p.adjust")

if (interactive()) {
    enrichmentDotPlotApp(list(GO = example_enrichment))
    enrichmentDotPlotApp(list(GO = example_enrichment), defaults = dot_defaults)
}
```

A full enrichment table can hold hundreds of terms. Cut it to the ones
you want to show first, or use the filterable table under the plot.

### GO sunburst

Many enriched GO terms are parents and children of one another.
[`goFanPlot()`](https://j-andrews7.github.io/sciVizModules/reference/goFanPlot.md)
draws them as a sunburst, a ring for each level of the hierarchy, so
related terms sit together. It needs the GOfan package and the
organism’s annotation package, and draws one ontology at a time:

``` r

goFanPlot(example_enrichment,
    org = "org.Hs.eg.db", fill = "p.adjust", onto = "BP"
)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

``` r

if (interactive()) {
    goFanPlotApp(
        list(GO = example_enrichment),
        defaults = list(fill = "p.adjust")
    )
}
```

For another organism, install its annotation package and pass its name
as `org`, for example `"org.Mm.eg.db"` for mouse.

## GSEA results

The running-score plot needs the ranked statistics and the gene sets as
well as the results, so an fgsea analysis goes in as a list of all
three:

``` r

library(fgsea)
data(exampleRanks)
data(examplePathways)

results <- fgsea(examplePathways, exampleRanks, minSize = 15, maxSize = 500)
gsea <- list(stats = exampleRanks, pathways = examplePathways, results = results)
```

`stats` is a numeric vector named by gene, with the same identifiers as
`pathways`. From a differential expression table, the test statistic is
a common choice:

``` r

stats <- setNames(airway_deseq2$stat, airway_deseq2$ensembl)
stats <- sort(stats[!is.na(stats)], decreasing = TRUE)
```

The `gseaResult` object from clusterProfiler’s `GSEA()`, `gseGO()` or
`gseKEGG()` already holds everything and can be passed directly.

`example_gsea` is the fgsea analysis above with its 40 most significant
pathways kept:

``` r

data(example_gsea)
head(example_gsea$results[, c("pathway", "padj", "NES", "size")], 3)
#>                        pathway         padj      NES size
#> 1           5990980_Cell_Cycle 4.663205e-24 2.705894  369
#> 2  5990979_Cell_Cycle,_Mitotic 6.441972e-23 2.769070  317
#> 3 5991851_Mitotic_Prometaphase 3.587552e-16 2.972690   82
```

``` r

gseaEnrichmentPlot(example_gsea) |>
    plotly::layout(legend = list(orientation = "h", y = -0.15))
```

By default it draws the three most significant sets. Name others with
`pathways`. Pathway names are long, so the legend is moved below the
plot here with `plotly::layout()`, which works on any of the package’s
plotly figures. In the module, the legend can be dragged. The scores of
the sets drawn, with their leading edge genes, are attached to the
figure and go in the module’s source data download:

``` r

fig <- gseaEnrichmentPlot(example_gsea,
    pathways = names(example_gsea$pathways)[1:2]
)
names(attr(fig, "table"))
#> [1] "pathway"           "label"             "ES"               
#> [4] "NES"               "padj"              "size"             
#> [7] "leading.edge.size" "leading.edge"
```

``` r

if (interactive()) gseaEnrichmentPlotApp(list(fgsea = example_gsea))
```

## One app for both

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Enrichment results"),
    tabsetPanel(
        module_tab("GO terms",
            enrichmentDotPlotInputsUI("dots", example_enrichment, defaults = dot_defaults),
            enrichmentDotPlotOutputUI("dots")
        ),
        module_tab("GSEA",
            gseaEnrichmentPlotInputsUI("gsea", example_gsea),
            gseaEnrichmentPlotOutputUI("gsea")
        )
    )
)

server <- function(input, output, session) {
    enrichmentDotPlotServer("dots", reactive(example_enrichment), defaults = dot_defaults)
    gseaEnrichmentPlotServer("gsea", reactive(example_gsea))
}

if (interactive()) shinyApp(ui, server)
```
