# Server logic for the fusionView module

Renders the selected fusion as ProteinPaint's gene-fusion view
([`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)),
drawn from one sample's call, and the fusion's read support in every
sample carrying it as a plotly figure
([`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md)).
The plotted counts are included in the source-data download as the
statistics table.

## Usage

``` r
fusionViewServer(
  id,
  data,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A `reactive` returning the data frame of fusion calls, one row per
  sample and fusion.

- defaults:

  A named list of default values for the inputs, typically the same list
  passed to
  [`fusionViewInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewInputsUI.md).
  An entry may also be a
  [`shiny::reactive()`](https://rdrr.io/pkg/shiny/man/reactive.html), in
  which case the input tracks it.

- hide.inputs:

  A character vector of input IDs to hide (e.g. `"host"`).

- hide.tabs:

  A character vector of tab names to hide (e.g. `"Columns"`).

## Value

A list of reactives:

- `selected`:

  The call the ProteinPaint view draws, as a one-row data frame of
  `data`, or `NULL` when the fusion has no drawable call.

- `text`:

  Its ProteinPaint text, or `NULL`.

- `source`:

  The source-data list of the read-support plot (plot, plotted data,
  counts table, inputs).

## Details

The ProteinPaint view is re-rendered only when what it draws changes -
the fusion text, genome, position type or ProteinPaint server - so
restyling the read-support plot, or switching to a sample whose call has
the same text, leaves it alone. It is not a plotly figure and needs a
network connection to the ProteinPaint server; see
[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md).

**Driving the view from a parent app.** `fusion` and `view.sample` can
be given in `defaults` as reactives, so a parent app can select a fusion
(and, optionally, the sample to draw) from its own table; the module
renders once per change and its controls follow and stay editable (see
[`VizModules::setup_reactive_defaults()`](https://j-andrews7.github.io/VizModules/reference/setup_reactive_defaults.html)).
When the fusion changes, the view draws the driven `view.sample` if that
sample has a drawable call of the new fusion, else the fusion's default
sample (its drawable call with the largest value of the first count
column). A driven `view.sample` that does not carry the current fusion
is ignored.

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md),
[`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md),
[`fusionViewInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewInputsUI.md),
[`fusionViewOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewOutputUI.md),
[`fusionViewApp()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) fusionViewApp()

# A parent app picking the fusion and sample from its own table.
if (interactive()) {
    library(shiny)
    data(example_fusions)
    ui <- fluidPage(
        DT::DTOutput("calls"),
        fusionViewOutputUI("fusion"),
        fusionViewInputsUI("fusion", example_fusions)
    )
    server <- function(input, output, session) {
        output$calls <- DT::renderDT(
            example_fusions, selection = list(mode = "single", selected = 1)
        )
        # Defaults are read once when the server starts, so never req() in them.
        picked <- reactive(example_fusions[input$calls_rows_selected[1] %||% 1, ])
        fusionViewServer("fusion", reactive(example_fusions), defaults = list(
            fusion = reactive(picked()$fusion),
            view.sample = reactive(picked()$sample)
        ))
    }
    shinyApp(ui, server)
}
```
