# Server logic for the pValueHistogram module

Renders
[`pValueHistogram()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogram.md).
The number of tests, the p-values under the threshold and the estimated
share of null tests are included in the source-data download as the
statistics table.

## Usage

``` r
pValueHistogramServer(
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

  A `reactive` containing a data frame of test results.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`pValueHistogramInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`pValueHistogram()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogram.md),
[`pValueHistogramInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramInputsUI.md),
[`pValueHistogramOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramOutputUI.md),
[`pValueHistogramApp()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) pValueHistogramApp()
```
