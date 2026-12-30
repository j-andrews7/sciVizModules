# Server logic for the scQC module

Renders
[`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md).
The cut-offs per sample and the cells with their verdicts are included
in the source-data download as two tables.

## Usage

``` r
scQCServer(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A `reactive` returning a data frame of per-cell metrics or an object
  that holds them, as
  [`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md)
  takes it.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`scQCInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/scQCInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`scQC()`](https://j-andrews7.github.io/sciVizModules/reference/scQC.md),
[`scQCInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/scQCInputsUI.md),
[`scQCOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/scQCOutputUI.md),
[`scQCApp()`](https://j-andrews7.github.io/sciVizModules/reference/scQCApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) scQCApp()
```
