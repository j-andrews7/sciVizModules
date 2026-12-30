# Server logic for the gsvaHeatmap module

Chooses the gene sets to show, testing them between groups when asked,
and draws their scores with the VizModules `ComplexHeatmap_Heatmap`
module.

## Usage

``` r
gsvaHeatmapServer(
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

  A `reactive` returning gene set scores, as
  [`gsvaHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapInputsUI.md)
  takes them.

- hide.inputs:

  A character vector of input IDs to hide. The wrapped module's
  `matrix.cols` and `rowname.col` are always hidden, since the module
  sets them.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`gsvaHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapInputsUI.md).

## Value

The wrapped heatmap module server's return value.

## See also

[`gsvaHeatmapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapInputsUI.md),
[`gsvaHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapOutputUI.md),
[`gsvaHeatmapApp()`](https://j-andrews7.github.io/sciVizModules/reference/gsvaHeatmapApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) gsvaHeatmapApp()
```
