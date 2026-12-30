# Simulated cells along two lineages

500 cells that share a path and then part into lineages A and B, ordered
by
[`slingshot::slingshot()`](https://rdrr.io/pkg/slingshot/man/slingshot.html),
for
[`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md).

## Usage

``` r
data(example_trajectory)
```

## Format

A `SingleCellExperiment` with 12 genes and 500 cells:

- genes:

  Named after their pattern: `Early`, `Transient`, `Late`, `LineageA`,
  `LineageB` and `Constant`, two of each.

- assays:

  `counts` and `logcounts`.

- cell metadata:

  `cluster`, `sample`, and `slingPseudotime_1` and `slingPseudotime_2`,
  which are missing for cells outside the lineage.

- reduced dimensions:

  `PCA`, two components of all 200 simulated genes.

## Source

Simulated and ordered by `data-raw/generate_example_trajectory.R`.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_trajectory)
example_trajectory
#> class: SingleCellExperiment 
#> dim: 12 500 
#> metadata(0):
#> assays(2): counts logcounts
#> rownames(12): Early1 Early2 ... Constant1 Constant2
#> rowData names(0):
#> colnames(500): Cell139 Cell411 ... Cell059 Cell288
#> colData names(5): sizeFactor cluster sample slingPseudotime_1
#>   slingPseudotime_2
#> reducedDimNames(1): PCA
#> mainExpName: NULL
#> altExpNames(0):
```
