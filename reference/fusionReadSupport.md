# Read support for a gene fusion across samples

Horizontal grouped bars of a fusion's read support in every sample
carrying it: one row per sample, one bar per count column (junction
reads, spanning fragments, ...), each bar labelled with its value. It is
the read-count companion to the ProteinPaint view
([`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)),
which draws none, and the plotly half of the fusionView module.

## Usage

``` r
fusionReadSupport(
  data,
  sample.col,
  count.cols,
  colors = NULL,
  show.values = TRUE,
  highlight = NULL,
  xlab = "Read support",
  main = NULL
)
```

## Arguments

- data:

  A data frame of fusion calls, typically the rows of one fusion.

- sample.col:

  The column naming each row's sample.

- count.cols:

  Numeric columns to draw, one bar each.

- colors:

  Optional named vector of colours for the count columns.

- show.values:

  Logical; label each bar with its value.

- highlight:

  Optional label of a row to set in bold (the fusionView module bolds
  the row its ProteinPaint view draws).

- xlab:

  The value axis title.

- main:

  Optional plot title.

## Value

A `plotly` object, with the plotted table (the row `label`, the sample
and the counts) attached as attribute `"table"`.

## Details

Rows are drawn top to bottom in the order of `data`. A sample with more
than one row (two breakpoints of the same fusion, say) gets one bar
group per row, its later rows labelled `"<sample> (2)"`,
`"<sample> (3)"` and so on. Missing counts draw no bar.

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md),
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md)

## Author

Jared Andrews

## Examples

``` r
data(example_fusions)
bcr_abl <- example_fusions[example_fusions$fusion == "BCR::ABL1", ]
fusionReadSupport(bcr_abl, "sample", c("junction_reads", "spanning_frags"))

{"x":{"visdat":{"32a35b4929fa":["function () ","plotlyVisDat"]},"cur_data":"32a35b4929fa","attrs":{"32a35b4929fa":{"alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"bar","orientation":"h","x":[66,9,20,7],"y":["Sample_03","Sample_03 (2)","Sample_06","Sample_08"],"name":"junction_reads","marker":{"color":"#E69F00"},"cliponaxis":false,"hovertext":["Sample_03<br>junction_reads: 66","Sample_03 (2)<br>junction_reads: 9","Sample_06<br>junction_reads: 20","Sample_08<br>junction_reads: 7"],"hoverinfo":"text","text":["66","9","20","7"],"textposition":"outside","inherit":true},"32a35b4929fa.1":{"alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"bar","orientation":"h","x":[41,3,13,2],"y":["Sample_03","Sample_03 (2)","Sample_06","Sample_08"],"name":"spanning_frags","marker":{"color":"#56B4E9"},"cliponaxis":false,"hovertext":["Sample_03<br>spanning_frags: 41","Sample_03 (2)<br>spanning_frags: 3","Sample_06<br>spanning_frags: 13","Sample_08<br>spanning_frags: 2"],"hoverinfo":"text","text":["41","3","13","2"],"textposition":"outside","inherit":true}},"layout":{"margin":{"b":40,"l":60,"t":25,"r":10},"barmode":"group","title":{"text":""},"xaxis":{"domain":[0,1],"automargin":true,"title":{"text":"Read support"},"rangemode":"tozero","zeroline":false},"yaxis":{"domain":[0,1],"automargin":true,"title":{"text":""},"type":"category","categoryorder":"array","categoryarray":["Sample_08","Sample_06","Sample_03 (2)","Sample_03"]},"hovermode":"closest","showlegend":true},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"type":"bar","orientation":"h","x":[66,9,20,7],"y":["Sample_03","Sample_03 (2)","Sample_06","Sample_08"],"name":"junction_reads","marker":{"color":"#E69F00","line":{"color":"rgba(31,119,180,1)"}},"cliponaxis":false,"hovertext":["Sample_03<br>junction_reads: 66","Sample_03 (2)<br>junction_reads: 9","Sample_06<br>junction_reads: 20","Sample_08<br>junction_reads: 7"],"hoverinfo":["text","text","text","text"],"text":["66","9","20","7"],"textposition":["outside","outside","outside","outside"],"error_y":{"color":"rgba(31,119,180,1)"},"error_x":{"color":"rgba(31,119,180,1)"},"xaxis":"x","yaxis":"y","frame":null},{"type":"bar","orientation":"h","x":[41,3,13,2],"y":["Sample_03","Sample_03 (2)","Sample_06","Sample_08"],"name":"spanning_frags","marker":{"color":"#56B4E9","line":{"color":"rgba(255,127,14,1)"}},"cliponaxis":false,"hovertext":["Sample_03<br>spanning_frags: 41","Sample_03 (2)<br>spanning_frags: 3","Sample_06<br>spanning_frags: 13","Sample_08<br>spanning_frags: 2"],"hoverinfo":["text","text","text","text"],"text":["41","3","13","2"],"textposition":["outside","outside","outside","outside"],"error_y":{"color":"rgba(255,127,14,1)"},"error_x":{"color":"rgba(255,127,14,1)"},"xaxis":"x","yaxis":"y","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
