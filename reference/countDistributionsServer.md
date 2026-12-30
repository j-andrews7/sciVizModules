# Server logic for the countDistributions module

Renders
[`countDistributions()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributions.md).
The per-sample table (library size, genes detected, size factor,
relative log expression) is included in the source-data download as the
statistics table.

## Usage

``` r
countDistributionsServer(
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

  A `reactive` returning a `SummarizedExperiment` of counts, an edgeR
  `DGEList` or a count matrix.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`countDistributionsInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`countDistributions()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributions.md),
[`countDistributionsInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsInputsUI.md),
[`countDistributionsOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsOutputUI.md),
[`countDistributionsApp()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) countDistributionsApp()
```
