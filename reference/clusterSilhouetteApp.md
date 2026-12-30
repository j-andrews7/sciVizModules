# Create a standalone Shiny app for the clusterSilhouette module

Generates a Shiny application with a selector over the supplied objects,
a read-only preview of the selected object's cell metadata, and the
silhouette plot with its settings.

## Usage

``` r
clusterSilhouetteApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of `SingleCellExperiment` or `Seurat` objects,
  or of widths computed before, as
  [`clusterSilhouette()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouette.md)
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
`example_sce` split into more clusters than it has cell types, on the
settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`clusterSilhouette()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouette.md),
[`clusterSilhouetteInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteInputsUI.md),
[`clusterSilhouetteOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteOutputUI.md),
[`clusterSilhouetteServer()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- clusterSilhouetteApp()
if (interactive()) shiny::runApp(app)
```
