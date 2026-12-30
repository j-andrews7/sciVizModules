# Create a standalone Shiny app for the rarefactionCurves module

Generates a Shiny application with a selector over the supplied
microbiome experiments, a read-only preview of the selected experiment's
samples, and the rarefaction curves with their settings.

## Usage

``` r
rarefactionCurvesApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of microbiome experiments; see
  [`taxaAbundanceBarInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarInputsUI.md)
  for the forms they can take.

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
the GlobalPatterns data from the phyloseq package (needs phyloseq), on
the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`rarefactionCurves()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurves.md),
[`rarefactionCurvesInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesInputsUI.md),
[`rarefactionCurvesOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesOutputUI.md),
[`rarefactionCurvesServer()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("phyloseq", quietly = TRUE)) {
    app <- rarefactionCurvesApp()
    if (interactive()) shiny::runApp(app)
}
```
