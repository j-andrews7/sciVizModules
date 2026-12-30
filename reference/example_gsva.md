# Example gene set scores (GSVA)

GSVA scores of 60 GO biological processes in the eight samples of the
airway experiment, for
[`gsvaHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapServer.md).
Thirty are those limma finds most changed by dexamethasone and thirty
are spread evenly over the rest, so the sets are not a random sample of
GO, and the share that differs says nothing about the experiment.

## Usage

``` r
data(example_gsva)
```

## Format

A `SummarizedExperiment` with 60 gene sets and 8 samples: assay `es`
holds the scores, `colData` the cell line (`cell`) and treatment
(`dex`), and `rowData` the GO identifier (`GO`) and number of measured
genes (`genes`).

## Source

`data-raw/generate_example_gsva.R`, from the airway package's counts
with GSVA, edgeR, limma and org.Hs.eg.db.

## References

Himes BE et al. (2014). RNA-Seq transcriptome profiling identifies
CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine
function in airway smooth muscle cells. *PLOS ONE* 9, e99625.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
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
