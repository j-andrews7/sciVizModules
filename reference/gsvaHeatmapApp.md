# Create a standalone Shiny app for the gsvaHeatmap module

Generates a Shiny application with a selector over the supplied score
tables, a read-only preview of the selected one's samples, and the
heatmap with its settings.

## Usage

``` r
gsvaHeatmapApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of gene set scores, as
  [`gsvaHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapInputsUI.md)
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

When `object_list` is not provided (or `NULL`), the app launches with
the bundled `example_gsva`, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`gsvaHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapInputsUI.md),
[`gsvaHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapOutputUI.md),
[`gsvaHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapServer.md),
[example_gsva](https://j-andrews7.github.io/sciVizModules/reference/example_gsva.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
    requireNamespace("InteractiveComplexHeatmap", quietly = TRUE) &&
    requireNamespace("circlize", quietly = TRUE)) {
    app <- gsvaHeatmapApp()
    if (interactive()) shiny::runApp(app)
}
```
