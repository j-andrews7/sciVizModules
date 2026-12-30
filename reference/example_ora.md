# Example over-representation analysis with gene lists

GO biological processes over-represented among the genes that
dexamethasone raises and lowers in the airway experiment, tested with
clusterProfiler from
[airway_deseq2](https://j-andrews7.github.io/sciVizModules/reference/airway_deseq2.md)
(adjusted p-value below 0.01 and an absolute log2 fold change above 1,
against all tested genes). Each term lists its genes, which
[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md)
and
[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md)
need.

## Usage

``` r
data(example_ora)
```

## Format

A data frame, as
[`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) gives it
for a `clusterProfiler::compareCluster()` result:

- Cluster:

  `"Induced"` or `"Repressed"` by dexamethasone

- ID, Description:

  GO identifier and name

- GeneRatio, BgRatio:

  Genes in the term among those tested, and among the background, as
  "count/total" strings

- RichFactor:

  Share of the term's genes that are among those tested

- FoldEnrichment, oddsRatio:

  GeneRatio over BgRatio, and the odds ratio of the same two-by-two
  table

- zScore:

  Standard deviations of `Count` from its hypergeometric mean

- pvalue, p.adjust, qvalue:

  Raw and adjusted p-values

- geneID:

  The term's genes among those tested, as symbols separated by slashes

- Count:

  Their number

## Source

`data-raw/generate_example_ora.R`, from
[airway_deseq2](https://j-andrews7.github.io/sciVizModules/reference/airway_deseq2.md)
with clusterProfiler and org.Hs.eg.db. It keeps the 40 most significant
terms per direction, of 15 to 300 genes.

## References

Himes BE et al. (2014). RNA-Seq transcriptome profiling identifies
CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine
function in airway smooth muscle cells. *PLOS ONE* 9, e99625.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_ora)
head(example_ora[c("Cluster", "Description", "p.adjust", "geneID")])
#>   Cluster                                   Description    p.adjust
#> 1 Induced             extracellular matrix organization 0.002274268
#> 2 Induced          extracellular structure organization 0.002274268
#> 3 Induced                             endocrine process 0.002274268
#> 4 Induced external encapsulating structure organization 0.002274268
#> 5 Induced                             muscle adaptation 0.006119311
#> 6 Induced                    cardiac muscle hypertrophy 0.008837291
#>                                                                                                                 geneID
#> 1 COL4A4/COL7A1/PPARG/GPM6B/RGCC/NID1/LAMA2/COL11A1/COL4A1/MMP15/ADAMTS1/MMP7/CFLAR/ANGPTL7/AXIN2/COL4A3/ADAMTS5/PAPLN
#> 2 COL4A4/COL7A1/PPARG/GPM6B/RGCC/NID1/LAMA2/COL11A1/COL4A1/MMP15/ADAMTS1/MMP7/CFLAR/ANGPTL7/AXIN2/COL4A3/ADAMTS5/PAPLN
#> 3                                                        CORIN/PPARG/RAB11FIP1/ANPEP/CYP19A1/LEP/INHBB/C1QTNF1/RASL10B
#> 4 COL4A4/COL7A1/PPARG/GPM6B/RGCC/NID1/LAMA2/COL11A1/COL4A1/MMP15/ADAMTS1/MMP7/CFLAR/ANGPTL7/AXIN2/COL4A3/ADAMTS5/PAPLN
#> 5                                                       ADRA1B/NR4A3/FBXO32/PPARG/LMCD1/FOXO3/FOXO1/CFLAR/ERRFI1/KLF15
#> 6                                                               ADRA1B/NR4A3/PPARG/PDLIM5/LMCD1/LEP/FOXO1/ERRFI1/KLF15
```
