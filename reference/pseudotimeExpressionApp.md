# Create a standalone Shiny app for the pseudotimeExpression module

Generates a Shiny application with a selector over the supplied objects,
a read-only preview of the selected object's cell metadata, and the
pseudotime plot with its settings.

## Usage

``` r
pseudotimeExpressionApp(
  object_list = NULL,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- object_list:

  An optional named list of objects with a pseudotime, as
  [`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md)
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
the bundled `example_trajectory`, simulated cells that slingshot ordered
along two lineages, on the settings the module gallery
([`sciModuleGalleryApp()`](https://j-andrews7.github.io/sciVizModules/reference/sciModuleGalleryApp.md))
opens this module on.

## See also

[`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md),
[`pseudotimeExpressionInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionInputsUI.md),
[`pseudotimeExpressionOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionOutputUI.md),
[`pseudotimeExpressionServer()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionServer.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
app <- pseudotimeExpressionApp()
if (interactive()) shiny::runApp(app)
```
