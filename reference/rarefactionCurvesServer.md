# Server logic for the rarefactionCurves module

Renders
[`rarefactionCurves()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurves.md).
The per-sample table (reads, observed richness, richness at the common
depth, coverage) is included in the source-data download as the
statistics table.

## Usage

``` r
rarefactionCurvesServer(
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

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`rarefactionCurvesInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`rarefactionCurves()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurves.md),
[`rarefactionCurvesInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesInputsUI.md),
[`rarefactionCurvesOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesOutputUI.md),
[`rarefactionCurvesApp()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) rarefactionCurvesApp()
```
