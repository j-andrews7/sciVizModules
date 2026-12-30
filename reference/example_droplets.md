# Barcodes of two simulated droplet runs

The total count of every barcode with the calls of
[`DropletUtils::emptyDrops()`](https://rdrr.io/pkg/DropletUtils/man/emptyDrops.html),
for
[`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md).
The second run has fewer cells and more ambient RNA.

## Usage

``` r
data(example_droplets)
```

## Format

A data frame with 17,950 barcodes in rows and 4 columns:

- sample:

  Run.

- Total:

  Total count of the barcode.

- PValue:

  p-value against the ambient profile. Missing for barcodes with 100
  counts or fewer, which are not tested.

- FDR:

  False discovery rate.

## Source

Counts simulated and called with DropletUtils by
`data-raw/generate_example_droplets.R`.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_droplets)
table(example_droplets$sample, example_droplets$FDR <= 0.001, useNA = "ifany")
#>        
#>         FALSE TRUE <NA>
#>   Run 1   150 1350 8850
#>   Run 2   957  600 6043
```
