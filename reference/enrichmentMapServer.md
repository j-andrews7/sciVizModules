# Server logic for the enrichmentMap module

Renders
[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md).
The source-data download holds its two tables, the terms with their
clusters and the links between them.

## Usage

``` r
enrichmentMapServer(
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

  A `reactive` containing a data frame of enriched terms.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`enrichmentMapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md),
[`enrichmentMapInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapInputsUI.md),
[`enrichmentMapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapOutputUI.md),
[`enrichmentMapApp()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) enrichmentMapApp()
```
