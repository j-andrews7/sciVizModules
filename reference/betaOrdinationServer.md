# Server logic for the betaOrdination module

Ordinates the samples of a microbiome experiment with
[`beta_ordination()`](https://j-andrews7.github.io/sciVizModules/reference/beta_ordination.md)
and draws them with
[`VizModules::dittoViz_scatterPlotServer()`](https://j-andrews7.github.io/VizModules/reference/dittoViz_scatterPlotServer.html),
titling the axes and printing the PERMANOVA result through its `fig.fn`
hook. The test runs apart from the ordination, so changing its grouping
does not repeat it.

## Usage

``` r
betaOrdinationServer(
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
  [`betaOrdinationInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/betaOrdinationInputsUI.md).

## Value

The value returned by
[`VizModules::dittoViz_scatterPlotServer()`](https://j-andrews7.github.io/VizModules/reference/dittoViz_scatterPlotServer.html).

## See also

[`beta_ordination()`](https://j-andrews7.github.io/sciVizModules/reference/beta_ordination.md),
[`betaOrdinationInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/betaOrdinationInputsUI.md),
[`betaOrdinationOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/betaOrdinationOutputUI.md),
[`betaOrdinationApp()`](https://j-andrews7.github.io/sciVizModules/reference/betaOrdinationApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) betaOrdinationApp()
```
