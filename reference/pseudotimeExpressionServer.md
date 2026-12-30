# Server logic for the pseudotimeExpression module

Renders
[`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md).
The summary of the curves is included in the source-data download as the
statistics table.

## Usage

``` r
pseudotimeExpressionServer(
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

  A `reactive` returning an object with a pseudotime, as
  [`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md)
  takes it.

- hide.inputs:

  A character vector of input IDs to hide.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values used when resetting the inputs.
  Typically the same list passed to
  [`pseudotimeExpressionInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionInputsUI.md).

## Value

A `reactive` returning the source-data list.

## See also

[`pseudotimeExpression()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpression.md),
[`pseudotimeExpressionInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionInputsUI.md),
[`pseudotimeExpressionOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionOutputUI.md),
[`pseudotimeExpressionApp()`](https://j-andrews7.github.io/sciVizModules/reference/pseudotimeExpressionApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) pseudotimeExpressionApp()
```
