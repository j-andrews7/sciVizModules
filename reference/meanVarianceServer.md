# Server logic for the meanVariance module

Collects
[`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md)
from the object, and draws it with the VizModules `dittoViz_scatterPlot`
module, adding the trend and the axis titles.

## Usage

``` r
meanVarianceServer(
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

  A `reactive` returning a fitted object or expression data, as
  [`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md)
  takes it.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`meanVarianceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceInputsUI.md).

## Value

The `dittoViz_scatterPlot` module server's return value.

## See also

[`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md),
[`meanVarianceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceInputsUI.md),
[`meanVarianceOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceOutputUI.md),
[`meanVarianceApp()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) meanVarianceApp()
```
