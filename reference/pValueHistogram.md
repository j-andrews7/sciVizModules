# P-value histogram

The histogram of the raw p-values of a differential test, the check to
make before correcting them: the tests of unaffected genes give uniform
p-values, so a sound analysis is flat with a peak near zero.

## Usage

``` r
pValueHistogram(
  data,
  p.col = NULL,
  split.by = NULL,
  bins = 20,
  show.null = TRUE,
  lambda = 0.5,
  alpha = 0.05,
  fill = "#7BA0C4",
  null.color = "#B2182B",
  ncol = 2,
  main = NULL
)
```

## Arguments

- data:

  A data frame of test results, one row per gene and test.

- p.col:

  The raw p-value column. Default: detected from the usual names
  (`pvalue`, `PValue`, `P.Value`, `p_val`, ...).

- split.by:

  A column with one panel per value (a contrast or cluster), or `NULL`.

- bins:

  The number of bins from 0 to 1. Bars start at zero, so the first holds
  the p-values below `1 / bins`.

- show.null:

  Logical; draw the null level and print `pi0`.

- lambda:

  The p-value above which tests are taken as null when estimating `pi0`.

- alpha:

  The threshold used in the returned table.

- fill, null.color:

  Colours of the bars and of the null line.

- ncol:

  The number of panel columns.

- main:

  Optional plot title.

## Value

A `plotly` object. Attribute `"table"` holds one row per panel: the
number of tests, of missing p-values (genes DESeq2 did not test), of
p-values under `alpha`, how many of them to expect from null tests
alone, and `pi0`.

## Details

The dashed line is the height each bar would have if it held only the
estimated null tests: `pi0`, the share of true null hypotheses, is
estimated as the share of p-values above `lambda` over `1 - lambda`
(Storey 2002, as
[`qvalue::pi0est()`](https://rdrr.io/pkg/qvalue/man/pi0est.html) with
one `lambda`). What stands above the line near zero is the signal.

Reading the shape:

- **Flat with a peak at zero**: as expected.

- **Flat throughout**: little or no difference between the groups.

- **A hump in the middle, or a slope towards one**: the test's variance
  is wrong, often from an unmodelled batch or paired design, and the
  adjusted p-values are not to be trusted.

- **Spikes in the upper half**: usually genes with very low counts,
  whose p-values take few values. They also inflate `pi0`. Filter them
  out: a DESeq2 table keeps them, and `baseMean > 10` is a usable
  cut-off.

Use the raw p-values. Adjusted ones are not uniform under the null, so
their histogram says nothing.

## References

Storey JD (2002). A direct approach to false discovery rates. *Journal
of the Royal Statistical Society B* 64, 479-498.

## See also

[`pValueHistogramServer()`](https://j-andrews7.github.io/sciVizModules/reference/pValueHistogramServer.md),
[`volcanoPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/volcanoPlotServer.md)

## Author

Jared Andrews

## Examples

``` r
data(airway_deseq2)
fig <- pValueHistogram(airway_deseq2)
fig

{"x":{"visdat":{"45604bd73cd4":["function () ","plotlyVisDat"]},"cur_data":"45604bd73cd4","attrs":{"45604bd73cd4":{"x":[0.025000000000000001,0.075000000000000011,0.125,0.17500000000000002,0.22500000000000001,0.27500000000000002,0.32500000000000007,0.375,0.42500000000000004,0.47499999999999998,0.52500000000000002,0.57500000000000007,0.625,0.67500000000000004,0.72500000000000009,0.77500000000000002,0.82500000000000007,0.875,0.92500000000000004,0.97500000000000009],"y":[4545,1190,1005,874,781,749,699,738,685,653,699,655,639,595,682,681,690,666,672,687],"showlegend":false,"marker":{"color":"#7BA0C4","line":{"color":"#FFFFFF","width":0.5}},"hovertext":["p 0 to 0.05<br>4,545 tests","p 0.05 to 0.1<br>1,190 tests","p 0.1 to 0.15<br>1,005 tests","p 0.15 to 0.2<br>874 tests","p 0.2 to 0.25<br>781 tests","p 0.25 to 0.3<br>749 tests","p 0.3 to 0.35<br>699 tests","p 0.35 to 0.4<br>738 tests","p 0.4 to 0.45<br>685 tests","p 0.45 to 0.5<br>653 tests","p 0.5 to 0.55<br>699 tests","p 0.55 to 0.6<br>655 tests","p 0.6 to 0.65<br>639 tests","p 0.65 to 0.7<br>595 tests","p 0.7 to 0.75<br>682 tests","p 0.75 to 0.8<br>681 tests","p 0.8 to 0.85<br>690 tests","p 0.85 to 0.9<br>666 tests","p 0.9 to 0.95<br>672 tests","p 0.95 to 1<br>687 tests"],"hoverinfo":"text","alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"bar"},"45604bd73cd4.1":{"x":[0,1],"y":[666.60000000000002,666.60000000000002],"type":"scatter","mode":"lines","line":{"color":"#B2182B","dash":"dash","width":2},"showlegend":false,"hovertext":"667 null tests expected per bar (pi0 = 0.72)","hoverinfo":"text","inherit":false}},"layout":{"width":0.050000000000000003,"margin":{"b":40,"l":60,"t":25,"r":10},"bargap":0,"xaxis":{"domain":[0,1],"automargin":true,"title":{"text":"pvalue"},"range":[-0.01,1.01],"zeroline":false},"yaxis":{"domain":[0,1],"automargin":true,"title":{"text":"Tests"},"rangemode":"tozero","zeroline":false},"hovermode":"closest","showlegend":false,"annotations":[{"text":"π<sub>0<\/sub> = 0.72","x":0,"y":1,"xref":"paper","yref":"paper","xanchor":"left","yanchor":"bottom","showarrow":false,"align":"left","font":{"size":13}}],"title":{"text":""}},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"x":[0.025000000000000001,0.075000000000000011,0.125,0.17500000000000002,0.22500000000000001,0.27500000000000002,0.32500000000000007,0.375,0.42500000000000004,0.47499999999999998,0.52500000000000002,0.57500000000000007,0.625,0.67500000000000004,0.72500000000000009,0.77500000000000002,0.82500000000000007,0.875,0.92500000000000004,0.97500000000000009],"y":[4545,1190,1005,874,781,749,699,738,685,653,699,655,639,595,682,681,690,666,672,687],"showlegend":false,"marker":{"color":"#7BA0C4","line":{"color":"#FFFFFF","width":0.5}},"hovertext":["p 0 to 0.05<br>4,545 tests","p 0.05 to 0.1<br>1,190 tests","p 0.1 to 0.15<br>1,005 tests","p 0.15 to 0.2<br>874 tests","p 0.2 to 0.25<br>781 tests","p 0.25 to 0.3<br>749 tests","p 0.3 to 0.35<br>699 tests","p 0.35 to 0.4<br>738 tests","p 0.4 to 0.45<br>685 tests","p 0.45 to 0.5<br>653 tests","p 0.5 to 0.55<br>699 tests","p 0.55 to 0.6<br>655 tests","p 0.6 to 0.65<br>639 tests","p 0.65 to 0.7<br>595 tests","p 0.7 to 0.75<br>682 tests","p 0.75 to 0.8<br>681 tests","p 0.8 to 0.85<br>690 tests","p 0.85 to 0.9<br>666 tests","p 0.9 to 0.95<br>672 tests","p 0.95 to 1<br>687 tests"],"hoverinfo":["text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text"],"type":"bar","error_y":{"color":"rgba(31,119,180,1)"},"error_x":{"color":"rgba(31,119,180,1)"},"xaxis":"x","yaxis":"y","frame":null},{"x":[0,1],"y":[666.60000000000002,666.60000000000002],"type":"scatter","mode":"lines","line":{"color":"#B2182B","dash":"dash","width":2},"showlegend":false,"hovertext":["667 null tests expected per bar (pi0 = 0.72)","667 null tests expected per bar (pi0 = 0.72)"],"hoverinfo":["text","text"],"marker":{"color":"rgba(255,127,14,1)","line":{"color":"rgba(255,127,14,1)"}},"error_y":{"color":"rgba(255,127,14,1)"},"error_x":{"color":"rgba(255,127,14,1)"},"xaxis":"x","yaxis":"y","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}attr(fig, "table")
#>   group tests missing below.alpha expected.below.alpha       pi0 alpha
#> 1   all 18585       0        4545                666.6 0.7173527  0.05
```
