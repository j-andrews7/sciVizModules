# Functional Enrichment Results

This guide covers the output of the common kinds of enrichment analysis:
over-representation tests on a list of genes, gene set enrichment
analysis (GSEA) on a ranked list, and methods such as GSVA that score
each gene set in each sample.

| Module | Takes | Shows |
|----|----|----|
| `enrichmentDotPlot` | clusterProfiler-style table | Terms by gene cluster, sized and coloured by the test’s results |
| `goFanPlot` | table of GO terms | Enriched terms in their place in the GO hierarchy |
| `enrichmentMap` | table with each term’s genes | Terms joined where they share genes, in clusters |
| `geneConceptNetwork` | the same, with fold changes if you have them | The genes behind a few terms |
| `gseaEnrichmentPlot` | fgsea results or a clusterProfiler `gseaResult` | Running enrichment scores along the ranked list |
| `gsvaHeatmap` | gene set scores per sample | The sets that vary, or differ between groups, most |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/enrichment.html)
of this vignette. The dot plot and the GSVA heatmap run only in a Shiny
app.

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

### Enrichment map

The terms at the top of an enrichment table are often the same genes
under several names.
[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md)
joins terms whose gene lists are similar, so that a long table becomes a
few clusters, each named by its most significant term. It needs the
igraph package and a column with each term’s genes, which
`compareCluster()`, `enrichGO()` and the like write as `geneID`.
`example_ora` is the analysis above, with symbols and stricter cut-offs:

``` r

data(example_ora)
example_ora[1:3, c("Cluster", "Description", "p.adjust", "geneID")]
#>   Cluster                          Description    p.adjust
#> 1 Induced    extracellular matrix organization 0.002274268
#> 2 Induced extracellular structure organization 0.002274268
#> 3 Induced                    endocrine process 0.002274268
#>                                                                                                                 geneID
#> 1 COL4A4/COL7A1/PPARG/GPM6B/RGCC/NID1/LAMA2/COL11A1/COL4A1/MMP15/ADAMTS1/MMP7/CFLAR/ANGPTL7/AXIN2/COL4A3/ADAMTS5/PAPLN
#> 2 COL4A4/COL7A1/PPARG/GPM6B/RGCC/NID1/LAMA2/COL11A1/COL4A1/MMP15/ADAMTS1/MMP7/CFLAR/ANGPTL7/AXIN2/COL4A3/ADAMTS5/PAPLN
#> 3                                                        CORIN/PPARG/RAB11FIP1/ANPEP/CYP19A1/LEP/INHBB/C1QTNF1/RASL10B
```

``` r

enrichmentMap(example_ora, n.terms = 40, min.similarity = 0.25)
```

The clusters depend on `min.similarity`, so try a few values before
reading much into them. `color.by = "p"` colours the terms by
significance, and `"group"` by gene list. The terms with their clusters,
and the links with the number of shared genes, are attached to the
figure:

``` r

fig <- enrichmentMap(example_ora, n.terms = 40, min.similarity = 0.25)
head(attr(fig, "links"), 3)
#>                       term.1                     term.2 shared.genes similarity
#> 1              axon guidance neuron projection guidance           17       1.00
#> 2              axon guidance               axonogenesis           17       0.85
#> 3 neuron projection guidance               axonogenesis           17       0.85
```

The module reads the gene lists of other tools too, whether they are
separated by slashes, commas, semicolons or spaces: `leadingEdge` from
fgsea, `intersection` from g:Profiler, `Genes` from Enrichr and DAVID,
and `Lead_genes` from GSEApy.

### Gene-concept network

[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md)
shows which genes stand behind a few terms, and which they share. Give
it fold changes named the way the terms list their genes, and it colours
the genes by them:

``` r

data(airway_deseq2)
fold_changes <- setNames(airway_deseq2$log2FoldChange, airway_deseq2$symbol)
```

``` r

geneConceptNetwork(example_ora, fold_changes,
    terms = c("extracellular matrix organization", "muscle adaptation", "sprouting angiogenesis"),
    fold.limit = 3
)
```

In an app, the two go in one list. A clusterProfiler `gseaResult`
carries its own ranked list and needs no fold changes:

``` r

airway_ora <- list(enrichment = example_ora, fold.changes = fold_changes)

if (interactive()) {
    enrichmentMapApp(list(GO = example_ora))
    geneConceptNetworkApp(list(GO = airway_ora), defaults = list(n.terms = 5))
}
```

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

## Gene set scores per sample

GSVA and similar methods (ssGSEA, singscore, decoupleR) give every gene
set a score in every sample. Here GSVA scores GO terms from log2 counts
per million:

``` r

library(GSVA)
data("airway", package = "airway")
logcpm <- edgeR::cpm(edgeR::normLibSizes(edgeR::DGEList(SummarizedExperiment::assay(airway))), log = TRUE)
scores <- gsva(gsvaParam(logcpm, gene_sets)) # gene_sets: a named list of gene vectors
```

The result is a matrix, or a `SummarizedExperiment` when that is what
went in. Pass a matrix with its sample table as
`list(scores = scores, samples = sample_table)`. `example_gsva` holds
the scores of 60 GO terms:

``` r

data(example_gsva)
example_gsva
#> class: SummarizedExperiment 
#> dim: 60 8 
#> metadata(0):
#> assays(1): es
#> rownames(60): protein localization to ciliary transition zone
#>   endoplasmic reticulum calcium ion homeostasis ... positive regulation
#>   of non-canonical NF-kappaB signal transduction unsaturated fatty acid
#>   metabolic process
#> rowData names(2): GO genes
#> colnames(8): SRR1039508 SRR1039509 ... SRR1039520 SRR1039521
#> colData names(2): cell dex
```

`gsvaHeatmap` shows the sets that vary most, or, with `gs.group`, those
that differ most between groups of samples. `gs.block` takes out
differences between donors or batches, here the cell line each pair of
samples came from:

``` r

gsva_defaults <- list(gs.group = "dex", gs.block = "cell", gs.top.n = 30)

if (interactive()) gsvaHeatmapApp(list(GO = example_gsva), defaults = gsva_defaults)
```

The test is an ordinary F test per set, there to pick what to draw. For
p-values to report, fit the scores with limma, whose shared variance
estimate matters with few samples.

## One app for all three

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list:

``` r

map_defaults <- list(n.terms = 40, min.similarity = 0.25)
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
        module_tab("Enrichment map",
            enrichmentMapInputsUI("map", example_ora, defaults = map_defaults),
            enrichmentMapOutputUI("map")
        ),
        module_tab("GSEA",
            gseaEnrichmentPlotInputsUI("gsea", example_gsea),
            gseaEnrichmentPlotOutputUI("gsea")
        ),
        module_tab("GSVA",
            gsvaHeatmapInputsUI("gsva", example_gsva, defaults = gsva_defaults),
            gsvaHeatmapOutputUI("gsva")
        )
    )
)

server <- function(input, output, session) {
    enrichmentDotPlotServer("dots", reactive(example_enrichment), defaults = dot_defaults)
    enrichmentMapServer("map", reactive(example_ora), defaults = map_defaults)
    gseaEnrichmentPlotServer("gsea", reactive(example_gsea))
    gsvaHeatmapServer("gsva", reactive(example_gsva), defaults = gsva_defaults)
}

if (interactive()) shinyApp(ui, server)
```
