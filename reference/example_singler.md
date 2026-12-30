# A SingleR annotation of simulated blood cells

`SingleR::SingleR()`'s result for 420 cells of ten types in four
lineages, for
[`annotationHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapServer.md).
A few cells mix two types, as doublets do.

## Usage

``` r
data(example_singler)
```

## Format

A `DataFrame` with 420 cells in rows and 6 columns:

- scores:

  A matrix of the cells' scores for each of the ten labels.

- labels:

  The label given.

- delta.next:

  Its margin over the next label.

- pruned.labels:

  The label, or missing where SingleR pruned it.

- cluster, sample:

  Cell metadata, added to SingleR's result.

## Source

Cells and reference simulated, and annotated with SingleR, by
`data-raw/generate_example_singler.R`.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_singler)
table(example_singler$labels, example_singler$cluster)
#>                
#>                   1   2   3   4   5
#>   CD14 monocyte   0   0  72   0   0
#>   CD16 monocyte   0   0  25   0   0
#>   CD4 T           1 105   0   0   0
#>   CD8 T           1  72   0   0   0
#>   Dendritic       0   0  16   0   0
#>   Memory B       24   0   0   0   0
#>   NK              0   0   1   0  46
#>   Naive B        45   0   1   0   0
#>   Plasma          5   0   0   0   0
#>   Platelet        0   0   0   6   0
```
