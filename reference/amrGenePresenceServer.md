# Server logic for the amrGenePresence module

Turns a table of resistance-gene hits into a gene by isolate matrix and
draws it with
[`VizModules::ComplexHeatmap_HeatmapServer()`](https://j-andrews7.github.io/VizModules/reference/ComplexHeatmap_HeatmapServer.html).

## Usage

``` r
amrGenePresenceServer(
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

  A `reactive` returning a data frame from
  [`read_amr()`](https://j-andrews7.github.io/sciVizModules/reference/read_amr.md),
  or one of the tools' own tables.

- hide.inputs:

  A character vector of input IDs to hide. The wrapped module's
  `matrix.cols` and `rowname.col` are always hidden, since the module
  sets them.

- hide.tabs:

  A character vector of tab names to hide.

- defaults:

  A named list of default values, typically the same list passed to
  [`amrGenePresenceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceInputsUI.md).

## Value

The source-data reactive of
[`VizModules::ComplexHeatmap_HeatmapServer()`](https://j-andrews7.github.io/VizModules/reference/ComplexHeatmap_HeatmapServer.html):
the matrix drawn, the inputs, and SVG/PNG renderers.

## See also

[`read_amr()`](https://j-andrews7.github.io/sciVizModules/reference/read_amr.md),
[`amrGenePresenceInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceInputsUI.md),
[`amrGenePresenceOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceOutputUI.md),
[`amrGenePresenceApp()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (interactive()) amrGenePresenceApp()
```
