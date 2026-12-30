# Create a standalone Shiny app for the taxonomySunburst module

Generates a Shiny application with modular taxonomy plot components,
built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable data table, and the plot with its settings.

## Usage

``` r
taxonomySunburstApp(
  data_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data_list:

  An optional named list of data frames from
  [`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md).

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

When `data_list` is not provided (or `NULL`), the app launches with two
bundled simulated reports, a stool sample before and after antibiotics,
on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md),
[`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md),
[`taxonomySunburstInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstInputsUI.md),
[`taxonomySunburstOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstOutputUI.md),
[`taxonomySunburstServer()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- taxonomySunburstApp()
if (interactive()) shiny::runApp(app)
```
