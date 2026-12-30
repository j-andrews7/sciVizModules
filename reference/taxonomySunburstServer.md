# Server logic for the taxonomySunburst module

Renders
[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md).
The taxa drawn are included in the source-data download as the
statistics table.

## Usage

``` r
taxonomySunburstServer(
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

  A `reactive` containing a data frame from
  [`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md).

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`taxonomySunburstInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md),
[`taxonomySunburstInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstInputsUI.md),
[`taxonomySunburstOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstOutputUI.md),
[`taxonomySunburstApp()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) taxonomySunburstApp()
```
