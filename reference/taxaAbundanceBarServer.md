# Server logic for the taxaAbundanceBar module

Sums a microbiome experiment's feature table at a taxonomic rank, keeps
the most abundant taxa, and draws each sample's composition with
[`VizModules::plotthis_BarPlotServer()`](https://j-andrews7.github.io/VizModules/reference/plotthis_BarPlotServer.html).

## Usage

``` r
taxaAbundanceBarServer(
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
  [`taxaAbundanceBarInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarInputsUI.md).

## Value

The value returned by
[`VizModules::plotthis_BarPlotServer()`](https://j-andrews7.github.io/VizModules/reference/plotthis_BarPlotServer.html).

## See also

[`taxaAbundanceBarInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarInputsUI.md),
[`taxaAbundanceBarOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarOutputUI.md),
[`taxaAbundanceBarApp()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) taxaAbundanceBarApp()
```
