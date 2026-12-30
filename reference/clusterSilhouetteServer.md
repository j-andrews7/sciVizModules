# Server logic for the clusterSilhouette module

Renders
[`clusterSilhouette()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouette.md).
The summary per cluster and the width of each cell are included in the
source-data download as two tables.

## Usage

``` r
clusterSilhouetteServer(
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

  A `reactive` returning what
  [`clusterSilhouetteInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteInputsUI.md)
  takes.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`clusterSilhouetteInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`clusterSilhouette()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouette.md),
[`clusterSilhouetteInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteInputsUI.md),
[`clusterSilhouetteOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteOutputUI.md),
[`clusterSilhouetteApp()`](https://j-andrews7.github.io/sciVizModules/reference/clusterSilhouetteApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) clusterSilhouetteApp()
```
