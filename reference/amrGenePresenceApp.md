# Create a standalone Shiny app for the amrGenePresence module

Generates a Shiny application with modular resistance-gene heatmap
components, built with
[`VizModules::createModuleApp()`](https://j-andrews7.github.io/VizModules/reference/createModuleApp.html):
data import, a filterable data table, and the heatmap with its settings.
Needs ComplexHeatmap, InteractiveComplexHeatmap and circlize.

## Usage

``` r
amrGenePresenceApp(
  data_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- data_list:

  An optional named list of data frames from
  [`read_amr()`](https://j-andrews7.github.io/sciVizModules/reference/read_amr.md).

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

When `data_list` is not provided (or `NULL`), the app launches with
bundled simulated AMRFinderPlus results for 18 isolates, on the settings
the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`read_amr()`](https://j-andrews7.github.io/sciVizModules/reference/read_amr.md),
[`amrGenePresenceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceInputsUI.md),
[`amrGenePresenceOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceOutputUI.md),
[`amrGenePresenceServer()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
    requireNamespace("InteractiveComplexHeatmap", quietly = TRUE) &&
    requireNamespace("circlize", quietly = TRUE)) {
    app <- amrGenePresenceApp()
    if (interactive()) shiny::runApp(app)
}
```
