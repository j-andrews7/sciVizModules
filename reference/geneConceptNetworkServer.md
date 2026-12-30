# Server logic for the geneConceptNetwork module

Renders
[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md).
The genes shown, with their fold changes and terms, are included in the
source-data download as the statistics table.

## Usage

``` r
geneConceptNetworkServer(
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
  [`geneConceptNetworkInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkInputsUI.md)
  takes.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`geneConceptNetworkInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md),
[`geneConceptNetworkInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkInputsUI.md),
[`geneConceptNetworkOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkOutputUI.md),
[`geneConceptNetworkApp()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) geneConceptNetworkApp()
```
