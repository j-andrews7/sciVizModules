# Server logic for the alphaDiversity module

Computes each sample's diversity indices with
[`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md)
and draws them with
[`VizModules::dittoViz_yPlotServer()`](https://j-andrews7.github.io/VizModules/reference/dittoViz_yPlotServer.html),
whose Stats tab tests for differences between groups.

## Usage

``` r
alphaDiversityServer(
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

  A `reactive` returning a microbiome experiment; see
  [`taxaAbundanceBarInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarInputsUI.md)
  for the forms it can take.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values, typically the same list passed to
  [`alphaDiversityInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/alphaDiversityInputsUI.md).

## Value

The value returned by
[`VizModules::dittoViz_yPlotServer()`](https://j-andrews7.github.io/VizModules/reference/dittoViz_yPlotServer.html).

## See also

[`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md),
[`alphaDiversityInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/alphaDiversityInputsUI.md),
[`alphaDiversityOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/alphaDiversityOutputUI.md),
[`alphaDiversityApp()`](https://j-andrews7.github.io/sciVizModules/reference/alphaDiversityApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) alphaDiversityApp()
```
