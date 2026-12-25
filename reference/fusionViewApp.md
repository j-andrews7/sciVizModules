# Create a standalone Shiny app for the fusionView module

Generates a Shiny application with modular gene fusion view components,
built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable data table of fusion calls, and the
ProteinPaint view with the read-support plot and their settings.

## Usage

``` r
fusionViewApp(
  data = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data:

  An optional data frame of fusion calls, or a named list of them (the
  app offers each). If `NULL` (the default), the bundled
  [example_fusions](https://j-andrews7.github.io/sciVizModules/reference/example_fusions.md)
  is used.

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

When `data` is not provided (or `NULL`), the app launches with the
bundled
[example_fusions](https://j-andrews7.github.io/sciVizModules/reference/example_fusions.md),
on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on: TPM3::NTRK1 selected, with its junction reads and
spanning fragments in every sample carrying it.

The ProteinPaint view needs a network connection to the ProteinPaint
server (see
[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)).

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md),
[`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md),
[`fusionViewInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewInputsUI.md),
[`fusionViewOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewOutputUI.md),
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md),
[example_fusions](https://j-andrews7.github.io/sciVizModules/reference/example_fusions.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- fusionViewApp()
if (interactive()) shiny::runApp(app)
```
