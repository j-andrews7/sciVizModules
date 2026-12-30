# Create a standalone Shiny app for the countDistributions module

Generates a Shiny application with a selector over the supplied
experiments, a read-only preview of the selected experiment's samples,
and the count distributions with their settings.

## Usage

``` r
countDistributionsApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of `SummarizedExperiment`s of counts, edgeR
  `DGEList`s or count matrices.

- defaults:

  A named list of input IDs and their default values to apply on
  startup. With the example data, they are applied over the settings the
  module gallery opens the module on, a key given here replacing its
  showcase value.

- hide.inputs:

  A character vector of input IDs to hide. Their values are still
  initialized and used, but the controls are not shown in the UI.

- hide.tabs:

  A character vector of tab names to hide. Inputs in these tabs are
  still initialized and used. `NULL` (the default) keeps the module's
  own default.

## Value

A Shiny app object.

## Details

When `object_list` is not provided (or `NULL`), the app launches with
the airway experiment from the airway package, on the settings the
module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`countDistributions()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributions.md),
[`countDistributionsInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsInputsUI.md),
[`countDistributionsOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsOutputUI.md),
[`countDistributionsServer()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("airway", quietly = TRUE)) {
    app <- countDistributionsApp()
    if (interactive()) shiny::runApp(app)
}
```
