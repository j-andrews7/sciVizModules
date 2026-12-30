# Create a standalone Shiny app for the barcodeRankPlot module

Generates a Shiny application with modular barcode rank components,
built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable table of the barcodes, and the plot with its
settings.

## Usage

``` r
barcodeRankPlotApp(
  data_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data_list:

  An optional named list of barcode tables, or of count matrices or
  `SingleCellExperiment` objects, as
  [`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md)
  takes them.

- defaults:

  A named list of input IDs and their default values to apply on
  startup. With the example data, they are applied over the settings the
  module gallery opens the module on, a key given here replacing its
  showcase value.

- hide.inputs:

  A character vector of input IDs to hide. Their values are still
  initialized and used, but the controls are not shown in the UI.

- hide.tabs:

  A character vector of tab names to hide. Inputs in these tabs are
  still initialized and used. `NULL` (the default) keeps the module's
  own default.

## Value

A Shiny app object.

## Details

When `data_list` is not provided (or `NULL`), the app launches with the
bundled `example_droplets`, two simulated runs with their `emptyDrops()`
calls, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`barcodeRankPlot()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlot.md),
[`barcodeRankPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotInputsUI.md),
[`barcodeRankPlotOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotOutputUI.md),
[`barcodeRankPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/barcodeRankPlotServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- barcodeRankPlotApp()
if (interactive()) shiny::runApp(app)
```
