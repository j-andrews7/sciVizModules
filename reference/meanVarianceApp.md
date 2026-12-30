# Create a standalone Shiny app for the meanVariance module

Generates a Shiny application with a selector over the supplied objects,
a read-only preview of the selected object's estimates, and the
mean-variance plot with its settings.

## Usage

``` r
meanVarianceApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of fitted objects or expression data, as
  [`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md)
  takes them. They can come from different packages.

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
DESeq2 dispersions estimated on 2,000 genes of the airway experiment
(needs DESeq2 and airway), on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`mean_variance()`](https://j-andrews7.github.io/sciVizModules/reference/mean_variance.md),
[`meanVarianceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceInputsUI.md),
[`meanVarianceOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceOutputUI.md),
[`meanVarianceServer()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
counts <- matrix(rpois(600, 20), 100, dimnames = list(paste0("gene", 1:100), NULL))
app <- meanVarianceApp(list(simulated = counts), defaults = list(mv.transform = "log2"))
if (interactive()) shiny::runApp(app)
```
