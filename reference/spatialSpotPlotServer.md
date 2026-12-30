# Server logic for the spatialSpotPlot module

Collects one sample's spots and draws them with the VizModules
`dittoViz_scatterPlot` module, adding the tissue image and equal axes.

## Usage

``` r
spatialSpotPlotServer(
  id,
  data,
  hide.inputs = NULL,
  hide.tabs = c("Trajectory", "Facet", "Marginals"),
  defaults = NULL
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A `reactive` returning an object with positions, as
  [`spatialSpotPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotInputsUI.md)
  takes it.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`spatialSpotPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotInputsUI.md).

## Value

The `dittoViz_scatterPlot` module server's return value.

## See also

[`spatialSpotPlotInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotInputsUI.md),
[`spatialSpotPlotOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotOutputUI.md),
[`spatialSpotPlotApp()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) spatialSpotPlotApp()
```
