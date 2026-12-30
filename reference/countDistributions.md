# Count distributions before and after normalisation

The per-sample checks to make on a bulk count matrix before testing it:
the distribution of log counts as boxes or densities, relative log
expression, and library sizes with the number of genes detected.

## Usage

``` r
countDistributions(
  object,
  view = c("box", "density", "rle", "library"),
  normalize = c("ratio", "tmm", "object", "none"),
  compare = TRUE,
  assay = NULL,
  color.by = NULL,
  order.by.group = TRUE,
  min.count = 10,
  colors = NULL,
  ncol = 2,
  main = NULL
)
```

## Arguments

- object:

  A `SummarizedExperiment` of counts (a `DESeqDataSet` will do), an
  edgeR `DGEList`, or a matrix with genes in rows and samples in
  columns.

- view:

  `"box"`, `"density"`, `"rle"` or `"library"`.

- normalize:

  Where the size factors come from: `"ratio"`, `"tmm"`, `"object"` or
  `"none"`; see Details.

- compare:

  Logical; show the counts before normalisation beside those after. Off,
  only the normalised counts are shown.

- assay:

  The assay to use. Default: `"counts"` when present, otherwise the
  first.

- color.by:

  A sample metadata column colouring the samples, or `NULL`.

- order.by.group:

  Logical; place the samples of a group side by side.

- min.count:

  Leave out genes with fewer counts than this in total.

- colors:

  Named colours for the values of `color.by`, or `NULL`.

- ncol:

  The number of panel columns.

- main:

  Optional plot title.

## Value

A `plotly` object. Attribute `"table"` holds one row per sample: its
library size, genes detected, size factor, and the median and
interquartile range of its RLE after normalisation.

## Details

Counts are shown as `log2(count + 1)` before normalisation, and as
`log2(count / size factor + 1)` after it. The size factors come from:

- `"ratio"`: the median ratio of each sample to the genes' geometric
  means, as
  [`DESeq2::estimateSizeFactorsForMatrix()`](https://rdrr.io/pkg/DESeq2/man/estimateSizeFactorsForMatrix.html).

- `"tmm"`: library sizes times edgeR's TMM factors, over their geometric
  mean (needs edgeR).

- `"object"`: what the object carries, i.e. the `sizeFactor` of a
  `DESeqDataSet` or `SingleCellExperiment`, or the `lib.size` and
  `norm.factors` of a `DGEList`.

- `"none"`: no normalisation, so nothing is drawn after it.

Relative log expression (RLE) is each gene's log count less its median
across samples. Once normalised, every box should sit on zero with a
similar height. A sample whose box is off zero is not brought in line by
the size factors, and a tall one differs from the others in many genes
(Gandolfo and Speed 2018).

Boxes are drawn from quartiles, with whiskers to the furthest value
within 1.5 interquartile ranges, and without the points beyond, which
number in the thousands. Sample order follows `color.by` when
`order.by.group` is on.

## References

Gandolfo LC, Speed TP (2018). RLE plots: visualizing unwanted variation
in high dimensional data. *PLOS ONE* 13, e0191629.

## See also

[`countDistributionsServer()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributionsServer.md),
[`samplePCAServer()`](https://j-andrews7.github.io/sciVizModules/reference/samplePCAServer.md)

## Author

Jared Andrews

## Examples

``` r
set.seed(1)
depth <- rep(c(20, 60), each = 3)
counts <- vapply(depth, function(d) rnbinom(500, mu = d, size = 2), numeric(500))
dimnames(counts) <- list(paste0("gene", 1:500), paste0("s", 1:6))
fig <- countDistributions(counts)
fig

{"x":{"data":[{"fillcolor":"#5B7FA6","type":"box","orientation":"v","x":["s1","s2","s3","s4","s5","s6"],"name":"Samples","legendgroup":"Samples","q1":[3.1699250014423122,3.3219280948873622,3.3219280948873622,4.9068905956085187,4.9541963103868749,4.9068905956085187],"median":[4.0437314206251695,4.0874628412503391,4.1699250014423122,5.6724253419714952,5.7943573177911318,5.6147098441152083],"q3":[4.7548875021634682,4.9068905956085187,4.8073549220576037,6.3793589292048836,6.4262647547020979,6.3083175848546675],"lowerfence":[1,1,1.5849625007211561,2.8073549220576042,2.8073549220576042,2.8073549220576042],"upperfence":[6.5698556083309478,6.266786540694901,6.4594316186372973,7.9248125036057813,8.1749256825006782,8.0980320829605272],"showlegend":false,"line":{"color":"#333333","width":1},"marker":{"color":"#5B7FA6","line":{"color":"rgba(31,119,180,1)"}},"xaxis":"x","yaxis":"y","frame":null},{"fillcolor":"#5B7FA6","type":"box","orientation":"v","x":["s1","s2","s3","s4","s5","s6"],"name":"Samples","legendgroup":"Samples","q1":[3.8671052414647527,3.970487614770521,3.9389175924339099,4.0549489642910315,3.9429999270546858,4.0931027068198667],"median":[4.7719535344200041,4.7597260921960274,4.8114947449023981,4.8039001950729237,4.7614408130297345,4.7862289667311053],"q3":[5.4974202475825278,5.5936347769549215,5.4597642148457792,5.5015740783794396,5.3834909496275953,5.4709090074688991],"lowerfence":[1.4324246469859114,2.0913065767008381,2.0655504798333033,2.0813272372494529,1.9545815293844069,2.1124070736400435],"upperfence":[7.3282794625011709,6.9649860113045285,7.1250336391556157,7.0373368340356466,7.1194565223603821,7.2502750124720885],"showlegend":false,"line":{"color":"#333333","width":1},"marker":{"color":"#5B7FA6","line":{"color":"rgba(255,127,14,1)"}},"xaxis":"x2","yaxis":"y","frame":null}],"layout":{"xaxis":{"domain":[0,0.47999999999999998],"automargin":true,"title":{"text":""},"type":"category","categoryorder":"array","categoryarray":["s1","s2","s3","s4","s5","s6"],"tickangle":-45,"anchor":"y"},"xaxis2":{"domain":[0.52000000000000002,1],"automargin":true,"title":{"text":""},"type":"category","categoryorder":"array","categoryarray":["s1","s2","s3","s4","s5","s6"],"tickangle":-45,"anchor":"y"},"yaxis":{"domain":[0,1],"automargin":true,"title":{"text":"log<sub>2<\/sub>(count + 1)"},"zeroline":false,"anchor":"x"},"annotations":[{"text":"Before normalisation","x":0,"y":1,"xref":"paper","yref":"paper","xanchor":"left","yanchor":"bottom","showarrow":false,"align":"left","font":{"size":13}},{"text":"After normalisation","x":0.52000000000000002,"y":1,"xref":"paper","yref":"paper","xanchor":"left","yanchor":"bottom","showarrow":false,"align":"left","font":{"size":13}}],"shapes":[],"images":[],"margin":{"b":40,"l":60,"t":25,"r":10},"hovermode":"closest","showlegend":false,"title":{"text":""}},"attrs":{"45603a36e73c":{"type":"box","orientation":"v","x":["s1","s2","s3","s4","s5","s6"],"name":"Samples","legendgroup":"Samples","q1":[3.1699250014423122,3.3219280948873622,3.3219280948873622,4.9068905956085187,4.9541963103868749,4.9068905956085187],"median":[4.0437314206251695,4.0874628412503391,4.1699250014423122,5.6724253419714952,5.7943573177911318,5.6147098441152083],"q3":[4.7548875021634682,4.9068905956085187,4.8073549220576037,6.3793589292048836,6.4262647547020979,6.3083175848546675],"lowerfence":[1,1,1.5849625007211561,2.8073549220576042,2.8073549220576042,2.8073549220576042],"upperfence":[6.5698556083309478,6.266786540694901,6.4594316186372973,7.9248125036057813,8.1749256825006782,8.0980320829605272],"showlegend":false,"line":{"color":"#333333","width":1},"fillcolor":"#5B7FA6","marker":{"color":"#5B7FA6"},"inherit":false},"45605e1a9da3":{"type":"box","orientation":"v","x":["s1","s2","s3","s4","s5","s6"],"name":"Samples","legendgroup":"Samples","q1":[3.8671052414647527,3.970487614770521,3.9389175924339099,4.0549489642910315,3.9429999270546858,4.0931027068198667],"median":[4.7719535344200041,4.7597260921960274,4.8114947449023981,4.8039001950729237,4.7614408130297345,4.7862289667311053],"q3":[5.4974202475825278,5.5936347769549215,5.4597642148457792,5.5015740783794396,5.3834909496275953,5.4709090074688991],"lowerfence":[1.4324246469859114,2.0913065767008381,2.0655504798333033,2.0813272372494529,1.9545815293844069,2.1124070736400435],"upperfence":[7.3282794625011709,6.9649860113045285,7.1250336391556157,7.0373368340356466,7.1194565223603821,7.2502750124720885],"showlegend":false,"line":{"color":"#333333","width":1},"fillcolor":"#5B7FA6","marker":{"color":"#5B7FA6"},"inherit":false}},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"subplot":true,"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}attr(fig, "table")
#>   sample library.size genes.detected size.factor    rle.median   rle.iqr
#> 1     s1         9700            495   0.5885817 -0.0385551693 1.4057734
#> 2     s2        10056            497   0.6132452  0.0179558586 1.2093498
#> 3     s3         9905            496   0.6277589  0.0029707982 1.0719505
#> 4     s4        29895            500   1.8564565  0.0206314257 1.1315856
#> 5     s5        31307            500   2.0862056 -0.0003856726 0.9817679
#> 6     s6        29943            499   1.8049882  0.0044155293 1.1704040
```
