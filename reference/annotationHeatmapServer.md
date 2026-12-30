# Server logic for the annotationHeatmap module

Prepares the scores of a cell type annotation and draws them with the
VizModules `ComplexHeatmap_Heatmap` module.

## Usage

``` r
annotationHeatmapServer(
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

  A `reactive` returning a cell type annotation with its scores, as
  [`annotationHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapInputsUI.md)
  takes it.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`annotationHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapInputsUI.md).

## Value

The wrapped heatmap module server's return value.

## See also

[`annotationHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapInputsUI.md),
[`annotationHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapOutputUI.md),
[`annotationHeatmapApp()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) annotationHeatmapApp()
```
