# Per-cell quality metrics of four simulated samples

The metrics
[`scuttle::perCellQCMetrics()`](https://rdrr.io/pkg/scuttle/man/perCellQCMetrics.html)
computes, for
[`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md).
Each sample is a mix of intact cells, damaged cells (few counts, many of
them mitochondrial) and near-empty droplets. `Donor 3` is a poor sample,
and `Donor 4` was sequenced more deeply, so one cut-off does not suit
them all.

## Usage

``` r
data(example_cell_qc)
```

## Format

A data frame with 2,340 cells in rows, named by barcode, and 5 columns:

- sample:

  Sample.

- sum:

  Total count of the cell.

- detected:

  Genes with a count.

- subsets_Mito_sum, subsets_Mito_percent:

  Mitochondrial counts, and their percentage of the total.

## Source

Simulated by `data-raw/generate_example_cell_qc.R`.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_cell_qc)
head(example_cell_qc)
#>               sample   sum detected subsets_Mito_sum subsets_Mito_percent
#> GTCCTTTTGAGC Donor 1  1035     1035              282               27.246
#> TGCGGCCGGCAT Donor 1  8248     3803              462                5.601
#> TTACACCGTCCG Donor 1 18346     5898             1087                5.925
#> CGACTAAAATAT Donor 1  6570     3317              391                5.951
#> ACATCAGGATTT Donor 1  7955     3875              317                3.985
#> TTCGAGACAGTA Donor 1  4865     3468              258                5.303
```
