# Create a standalone Shiny app for the scQC module

Generates a Shiny application with modular cell quality components,
built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable table of the cells, and the plot with its
settings.

## Usage

``` r
scQCApp(
  data_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data_list:

  An optional named list of data frames of per-cell metrics, or of
  objects that hold them, as
  [`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md)
  takes them. Their cell metadata is what the table shows.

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
bundled `example_cell_qc` metrics of four simulated samples, on the
settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md),
[`scQCInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/scQCInputsUI.md),
[`scQCOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/scQCOutputUI.md),
[`scQCServer()`](https://j-andrews7.github.io/sciVizModules/reference/scQCServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- scQCApp()
if (interactive()) shiny::runApp(app)
```
