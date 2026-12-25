# Shiny bindings for the ProteinPaint fusion widget

Output and render functions for using
[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)
within Shiny applications and interactive R Markdown documents. The
fusionView module uses these; they are exported for apps that want the
ProteinPaint view on its own.

## Usage

``` r
proteinpaintFusionOutput(outputId, width = "100%", height = "auto")

renderProteinpaintFusion(expr, env = parent.frame(), quoted = FALSE)
```

## Arguments

- outputId:

  Output variable to read from.

- width, height:

  Must be a valid CSS unit (like `"100%"`, `"400px"`, `"auto"`) or a
  number, which will be coerced to a string and have `"px"` appended.
  The default height, `"auto"`, lets the element grow to fit the view.

- expr:

  An expression that returns a
  [`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)
  widget.

- env:

  The environment in which to evaluate `expr`.

- quoted:

  Is `expr` a quoted expression (with
  [`quote()`](https://rdrr.io/r/base/substitute.html))? This is useful
  if you want to save an expression in a variable.

## Value

`proteinpaintFusionOutput()` returns the output element;
`renderProteinpaintFusion()` a render function.

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)

## Author

Jared Andrews

## Examples

``` r
proteinpaintFusionOutput("fusion")
#> <div id="fusion" style="width:100%;height:auto;" class="proteinpaintFusion html-widget html-widget-output shiny-report-size"></div>
if (interactive()) {
    library(shiny)
    shinyApp(
        fluidPage(proteinpaintFusionOutput("fusion")),
        function(input, output, session) {
            output$fusion <- renderProteinpaintFusion(fusionView(
                "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"
            ))
        }
    )
}
```
