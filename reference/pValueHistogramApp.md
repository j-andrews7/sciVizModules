# Create a standalone Shiny app for the pValueHistogram module

Generates a Shiny application with modular p-value histogram components,
built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable data table, and the plot with its settings.

## Usage

``` r
pValueHistogramApp(
  data_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data_list:

  An optional named list of data frames of test results.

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
bundled `airway_deseq2` results, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`pValueHistogram()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogram.md),
[`pValueHistogramInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramInputsUI.md),
[`pValueHistogramOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramOutputUI.md),
[`pValueHistogramServer()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- pValueHistogramApp()
if (interactive()) shiny::runApp(app)
```
