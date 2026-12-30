# Enrichment map

Enriched terms as a network, joined where they share genes, so the many
redundant terms of an enrichment analysis gather into a few groups. This
is the plot of
[`enrichplot::emapplot()`](https://rdrr.io/pkg/enrichplot/man/emapplot.html).

## Usage

``` r
enrichmentMap(
  data,
  n.terms = 30,
  similarity = c("jaccard", "overlap"),
  min.similarity = 0.2,
  color.by = c("cluster", "p", "score", "group"),
  label = c("clusters", "all", "none"),
  layout = c("kk", "fr", "circle"),
  colors = NULL,
  low.color = "#2166AC",
  mid.color = "#F7F7F7",
  high.color = "#B2182B",
  edge.color = "#B8B8B8",
  node.size = 40,
  label.size = 11,
  main = NULL
)
```

## Arguments

- data:

  A data frame with one row per term and a column of its genes, or a
  clusterProfiler `enrichResult`, `gseaResult` or
  `compareClusterResult`.

- n.terms:

  The number of most significant terms to show.

- similarity:

  `"jaccard"` or `"overlap"`.

- min.similarity:

  The similarity from which two terms are joined.

- color.by:

  `"cluster"`, `"p"` (the `-log10` p-value), `"score"` (the normalised
  enrichment score) or `"group"`.

- label:

  `"clusters"` to name each cluster's most significant term and the
  terms in none, `"all"` or `"none"`.

- layout:

  `"kk"`, `"fr"` or `"circle"`, as in
  [`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md).

- colors:

  Named colours for the clusters or groups, or `NULL`.

- low.color, mid.color, high.color:

  Colours of the node values. Scores run from `low.color` through
  `mid.color` at zero to `high.color`, and p-values from `mid.color` to
  `high.color`.

- edge.color:

  Colour of the edges.

- node.size:

  Diameter of the largest term's node, in pixels. Node areas are in
  proportion to the number of genes.

- label.size:

  Font size of the labels.

- main:

  Optional plot title.

## Value

A `plotly` object. Attribute `"table"` holds one row per term (its
cluster, genes, p-value and number of links), and `"links"` one row per
edge (the two terms, their shared genes and similarity).

## Details

Two terms are joined when the similarity of their gene lists reaches
`min.similarity`, and wider lines are more similar. The Jaccard index is
the genes in both over the genes in either, as
[`enrichplot::pairwise_termsim()`](https://rdrr.io/pkg/enrichplot/man/pairwise_termsim.html)
has it. The overlap coefficient divides by the smaller list instead, so
a term whose genes are all within a broader one's scores 1.

The gene lists are the genes behind each term's enrichment that the
table lists (see
[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md)
for the columns read), not the terms' full gene sets.

Clusters are the communities of this network, found by greedy modularity
([`igraph::cluster_fast_greedy()`](https://r.igraph.org/reference/cluster_fast_greedy.html))
and named by their most significant term. They depend on
`min.similarity`, so use them to read the map; they are not a test.

A term found in several groups (`compareCluster()`) is one node, with
the genes of all of them and its smallest p-value. Coloured by group, it
is `"Several"`.

## References

Merico D, Isserlin R, Stueker O, Emili A, Bader GD (2010). Enrichment
Map: a network-based method for gene-set enrichment visualization and
interpretation. *PLOS ONE* 5, e13984.

## See also

[`enrichmentMapServer()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapServer.md),
[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md),
[`enrichmentDotPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentDotPlotServer.md)

## Author

Jared Andrews

## Examples

``` r
data(example_ora)
if (requireNamespace("igraph", quietly = TRUE)) {
    fig <- enrichmentMap(example_ora, n.terms = 30)
    fig
    head(attr(fig, "links"))
}
#>                              term.1
#> 1                     axon guidance
#> 2                     axon guidance
#> 3        neuron projection guidance
#> 4 regulation of metal ion transport
#> 5 extracellular matrix organization
#> 6 extracellular matrix organization
#>                                          term.2 shared.genes similarity
#> 1                    neuron projection guidance           17  1.0000000
#> 2                                  axonogenesis           17  0.8500000
#> 3                                  axonogenesis           17  0.8500000
#> 4        regulation of monoatomic ion transport           16  0.9411765
#> 5          extracellular structure organization           18  1.0000000
#> 6 external encapsulating structure organization           18  1.0000000
```
