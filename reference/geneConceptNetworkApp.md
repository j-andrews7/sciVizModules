# Create a standalone Shiny app for the geneConceptNetwork module

Generates a Shiny application with a selector over the supplied
enrichment results, a read-only preview of the selected result's terms,
and the network with its settings.

## Usage

``` r
geneConceptNetworkApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of inputs, as
  [`geneConceptNetworkInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkInputsUI.md)
  takes them.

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
the bundled `example_ora`, its genes coloured by their fold changes in
`airway_deseq2`, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md),
[`geneConceptNetworkInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkInputsUI.md),
[`geneConceptNetworkOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkOutputUI.md),
[`geneConceptNetworkServer()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- geneConceptNetworkApp()
if (interactive()) shiny::runApp(app)
```
