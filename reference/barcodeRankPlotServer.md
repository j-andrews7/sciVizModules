# Server logic for the barcodeRankPlot module

Renders
[`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md).
Each sample's knee and inflection points and its number of cells are
included in the source-data download as the statistics table.

## Usage

``` r
barcodeRankPlotServer(
  id,
  data,
  hide.inputs = NULL,
  hide.tabs = NULL,
  defaults = NULL
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A `reactive` returning barcodes with their total counts, as
  [`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md)
  takes them.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`barcodeRankPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md),
[`barcodeRankPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotInputsUI.md),
[`barcodeRankPlotOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotOutputUI.md),
[`barcodeRankPlotApp()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) barcodeRankPlotApp()
```
