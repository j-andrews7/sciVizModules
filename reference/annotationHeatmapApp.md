# Create a standalone Shiny app for the annotationHeatmap module

Generates a Shiny application with a selector over the supplied
annotations, a read-only preview of the selected one's calls, and the
score heatmap with its settings.

## Usage

``` r
annotationHeatmapApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of cell type annotations with their scores, as
  [`annotationHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapInputsUI.md)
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
the bundled `example_singler`, a SingleR annotation of simulated blood
cells, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`annotationHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapInputsUI.md),
[`annotationHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapOutputUI.md),
[`annotationHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
    app <- annotationHeatmapApp()
    if (interactive()) shiny::runApp(app)
}
```
