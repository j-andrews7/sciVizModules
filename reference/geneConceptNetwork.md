# Gene-concept network

The genes behind enriched terms, as a network: each term is joined to
its genes, so genes that several terms share stand between them. This is
the plot of
[`enrichplot::cnetplot()`](https://rdrr.io/pkg/ggtangle/man/cnetplot.html).

## Usage

``` r
geneConceptNetwork(
  enrichment,
  fold.changes = NULL,
  terms = NULL,
  n.terms = 5,
  label.genes = c("auto", "all", "shared", "none"),
  label.terms = TRUE,
  layout = c("kk", "fr", "circle"),
  colors = NULL,
  low.color = "#2166AC",
  mid.color = "#F7F7F7",
  high.color = "#B2182B",
  fold.limit = NULL,
  gene.color = "#B0B0B0",
  gene.size = 11,
  label.size = 10,
  fold.name = "log<sub>2</sub> fold change",
  main = NULL
)
```

## Arguments

- enrichment:

  A clusterProfiler `enrichResult`, `gseaResult` or
  `compareClusterResult`, or a data frame with one row per term and a
  column of its genes. A list of `enrichment` and `fold.changes` is
  accepted too.

- fold.changes:

  A numeric vector of fold changes, or another statistic, named by gene
  as the terms list them. Default: a `gseaResult`'s ranked list, or
  none.

- terms:

  The terms to show, by name. Default: the `n.terms` most significant.

- n.terms:

  How many terms to show when `terms` is not given.

- label.genes:

  `"auto"`, `"all"`, `"shared"` or `"none"`; see Details.

- label.terms:

  Logical; write the terms' names in the network.

- layout:

  `"kk"` (Kamada-Kawai), `"fr"` (Fruchterman-Reingold) or `"circle"`.

- colors:

  Named colours for the terms, or `NULL`.

- low.color, mid.color, high.color:

  Colours of negative, zero and positive fold changes.

- fold.limit:

  The fold change drawn in the full colour; larger ones look the same.
  `NULL` takes the largest, which a single gene can set.

- gene.color:

  Colour of genes without a fold change.

- gene.size:

  Diameter of the genes' nodes.

- label.size:

  Font size of the gene names; terms are a little larger.

- fold.name:

  Title of the fold change colourbar.

- main:

  Optional plot title.

## Value

A `plotly` object. Attribute `"table"` holds one row per gene: the
number of terms it is in, its fold change and the terms.

## Details

Terms that overlap heavily rest on the same genes, and should not be
read as separate findings.

The genes come from clusterProfiler's results directly, or from a data
frame column with a usual name: `geneID`, `core_enrichment`,
`leadingEdge` (fgsea, as a list), `intersection` (g:Profiler), `Genes`
(Enrichr, DAVID), `Lead_genes` (GSEApy) and others, separated by
slashes, commas, semicolons, bars or spaces. A GSEA result lists the
leading-edge genes only.

With `label.genes = "auto"`, every gene is named when there are 60 or
fewer, and only those in several terms when there are more.

The size of a term's node is its number of genes shown, by area.

## See also

[`geneConceptNetworkServer()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkServer.md),
[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md)

## Author

Jared Andrews

## Examples

``` r
data(example_ora)
data(airway_deseq2)
lfc <- setNames(airway_deseq2$log2FoldChange, airway_deseq2$symbol)
if (requireNamespace("igraph", quietly = TRUE)) {
    geneConceptNetwork(example_ora, lfc, n.terms = 4)
}

{"x":{"visdat":{"456056f3725c":["function () ","plotlyVisDat"]},"cur_data":"456056f3725c","attrs":{"456056f3725c":{"mode":"markers","alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"type":"scatter"}},"layout":{"margin":{"b":30,"l":10,"t":40,"r":10},"xaxis":{"domain":[0,1],"automargin":true,"visible":false,"range":[-1.1799999999999999,1.1799999999999999],"showgrid":false,"zeroline":false,"title":{"text":""}},"yaxis":{"domain":[0,1],"automargin":true,"visible":false,"range":[-1.1799999999999999,1.1799999999999999],"showgrid":false,"zeroline":false,"title":{"text":""}},"hovermode":"closest","showlegend":true,"title":{"text":""},"legend":{"itemsizing":"constant"}},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"type":"scatter","mode":"lines","hoverinfo":"skip","opacity":0.59999999999999998,"x":[-0.18532790752228967,0.33530650894522207,null,-0.18532790752228967,-0.057896007279611639,null,-0.18532790752228967,0.10083904253699782,null,-0.18532790752228967,-0.39272476965758663,null,-0.18532790752228967,-0.22711173480867608,null,-0.18532790752228967,0.23784382859433095,null,-0.18532790752228967,-0.061836073562668292,null,-0.18532790752228967,-0.71437654132798245,null,-0.18532790752228967,0.34482149336949819,null,-0.18532790752228967,0.38942142956124659,null,-0.18532790752228967,-0.65847124165242887,null,-0.18532790752228967,-0.53180707347562928,null,-0.18532790752228967,-0.65202285149088679,null,-0.18532790752228967,-0.088997461648411047,null,-0.18532790752228967,0.064268303794547732,null,-0.18532790752228967,-0.70077900804043214,null,-0.18532790752228967,-0.53986916123999651,null],"y":[0.6249648155595029,0.76493878701346341,null,0.6249648155595029,0.99780746750629246,null,0.6249648155595029,0.95130718661036862,null,0.6249648155595029,0.97139985944986273,null,0.6249648155595029,1,null,0.6249648155595029,0.87385867599954592,null,0.6249648155595029,0.2723112615725618,null,0.6249648155595029,0.67088152087239306,null,0.6249648155595029,0.50162698625194557,null,0.6249648155595029,0.63603166529122457,null,0.6249648155595029,0.80534148526968852,null,0.6249648155595029,0.89491909117697843,null,0.6249648155595029,0.32931990228761809,null,0.6249648155595029,-0.015357866743421988,null,0.6249648155595029,0.045178896582198425,null,0.6249648155595029,0.50664951896856958,null,0.6249648155595029,0.19594454784579174,null],"line":{"color":"#E69F00","width":1},"name":"axon guidance","legendgroup":"axon guidance","showlegend":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"lines","hoverinfo":"skip","opacity":0.59999999999999998,"x":[-0.038259555223477348,0.33530650894522207,null,-0.038259555223477348,-0.057896007279611639,null,-0.038259555223477348,0.10083904253699782,null,-0.038259555223477348,-0.39272476965758663,null,-0.038259555223477348,-0.22711173480867608,null,-0.038259555223477348,0.23784382859433095,null,-0.038259555223477348,-0.061836073562668292,null,-0.038259555223477348,-0.71437654132798245,null,-0.038259555223477348,0.34482149336949819,null,-0.038259555223477348,0.38942142956124659,null,-0.038259555223477348,-0.65847124165242887,null,-0.038259555223477348,-0.53180707347562928,null,-0.038259555223477348,-0.65202285149088679,null,-0.038259555223477348,-0.088997461648411047,null,-0.038259555223477348,0.064268303794547732,null,-0.038259555223477348,-0.70077900804043214,null,-0.038259555223477348,-0.53986916123999651,null],"y":[0.52879111538046519,0.76493878701346341,null,0.52879111538046519,0.99780746750629246,null,0.52879111538046519,0.95130718661036862,null,0.52879111538046519,0.97139985944986273,null,0.52879111538046519,1,null,0.52879111538046519,0.87385867599954592,null,0.52879111538046519,0.2723112615725618,null,0.52879111538046519,0.67088152087239306,null,0.52879111538046519,0.50162698625194557,null,0.52879111538046519,0.63603166529122457,null,0.52879111538046519,0.80534148526968852,null,0.52879111538046519,0.89491909117697843,null,0.52879111538046519,0.32931990228761809,null,0.52879111538046519,-0.015357866743421988,null,0.52879111538046519,0.045178896582198425,null,0.52879111538046519,0.50664951896856958,null,0.52879111538046519,0.19594454784579174,null],"line":{"color":"#56B4E9","width":1},"name":"neuron projection guidance","legendgroup":"neuron projection guidance","showlegend":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"lines","hoverinfo":"skip","opacity":0.59999999999999998,"x":[-0.288188210235792,0.33530650894522207,null,-0.288188210235792,-0.057896007279611639,null,-0.288188210235792,0.10083904253699782,null,-0.288188210235792,-0.39272476965758663,null,-0.288188210235792,-1,null,-0.288188210235792,-0.22711173480867608,null,-0.288188210235792,0.23784382859433095,null,-0.288188210235792,-0.061836073562668292,null,-0.288188210235792,-0.71437654132798245,null,-0.288188210235792,0.34482149336949819,null,-0.288188210235792,0.38942142956124659,null,-0.288188210235792,-0.65847124165242887,null,-0.288188210235792,-0.89882033628199387,null,-0.288188210235792,-0.53180707347562928,null,-0.288188210235792,-0.65202285149088679,null,-0.288188210235792,-0.088997461648411047,null,-0.288188210235792,0.064268303794547732,null,-0.288188210235792,-0.70077900804043214,null,-0.288188210235792,0.20137687921441683,null,-0.288188210235792,-0.53986916123999651,null],"y":[0.44645561827852887,0.76493878701346341,null,0.44645561827852887,0.99780746750629246,null,0.44645561827852887,0.95130718661036862,null,0.44645561827852887,0.97139985944986273,null,0.44645561827852887,0.49096403401290045,null,0.44645561827852887,1,null,0.44645561827852887,0.87385867599954592,null,0.44645561827852887,0.2723112615725618,null,0.44645561827852887,0.67088152087239306,null,0.44645561827852887,0.50162698625194557,null,0.44645561827852887,0.63603166529122457,null,0.44645561827852887,0.80534148526968852,null,0.44645561827852887,0.18465727990919789,null,0.44645561827852887,0.89491909117697843,null,0.44645561827852887,0.32931990228761809,null,0.44645561827852887,-0.015357866743421988,null,0.44645561827852887,0.045178896582198425,null,0.44645561827852887,0.50664951896856958,null,0.44645561827852887,-0.0071750399308576629,null,0.44645561827852887,0.19594454784579174,null],"line":{"color":"#009E73","width":1},"name":"axonogenesis","legendgroup":"axonogenesis","showlegend":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"lines","hoverinfo":"skip","opacity":0.59999999999999998,"x":[0.29222023206714809,-0.30893933118419725,null,0.29222023206714809,0.38689255344767948,null,0.29222023206714809,1,null,0.29222023206714809,0.72965901663961241,null,0.29222023206714809,0.14096283408973109,null,0.29222023206714809,-0.30286048925278097,null,0.29222023206714809,0.83125279040777023,null,0.29222023206714809,-0.018400427191672453,null,0.29222023206714809,0.45347409988852072,null,0.29222023206714809,-0.10220010687753267,null,0.29222023206714809,0.97106443176948054,null,0.29222023206714809,-0.088997461648411047,null,0.29222023206714809,0.67920458568700082,null,0.29222023206714809,0.064268303794547732,null,0.29222023206714809,0.20137687921441683,null,0.29222023206714809,0.85580296914713294,null],"y":[-0.4656255477138217,-0.80486839892503081,null,-0.4656255477138217,-1,null,-0.4656255477138217,-0.33768835743920467,null,-0.4656255477138217,-0.44600197699898347,null,-0.4656255477138217,-0.98073273745300127,null,-0.4656255477138217,-0.62632602884441135,null,-0.4656255477138217,-0.73040607460737261,null,-0.4656255477138217,-0.72216283879325527,null,-0.4656255477138217,-0.78356517410692594,null,-0.4656255477138217,-0.94498997730506307,null,-0.4656255477138217,-0.56103089213878565,null,-0.4656255477138217,-0.015357866743421988,null,-0.4656255477138217,-0.89603689826316435,null,-0.4656255477138217,0.045178896582198425,null,-0.4656255477138217,-0.0071750399308576629,null,-0.4656255477138217,-0.20715458901594985,null],"line":{"color":"#F0E442","width":1},"name":"regulation of metal ion transport","legendgroup":"regulation of metal ion transport","showlegend":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"markers+text","x":[0.33530650894522207,-0.057896007279611639,0.10083904253699782,-0.39272476965758663,-0.22711173480867608,0.23784382859433095,-0.061836073562668292,-0.71437654132798245,0.34482149336949819,0.38942142956124659,-0.65847124165242887,-0.53180707347562928,-0.65202285149088679,-0.088997461648411047,0.064268303794547732,-0.70077900804043214,-0.53986916123999651,-1,-0.89882033628199387,0.20137687921441683,-0.30893933118419725,0.38689255344767948,1,0.72965901663961241,0.14096283408973109,-0.30286048925278097,0.83125279040777023,-0.018400427191672453,0.45347409988852072,-0.10220010687753267,0.97106443176948054,0.67920458568700082,0.85580296914713294],"y":[0.76493878701346341,0.99780746750629246,0.95130718661036862,0.97139985944986273,1,0.87385867599954592,0.2723112615725618,0.67088152087239306,0.50162698625194557,0.63603166529122457,0.80534148526968852,0.89491909117697843,0.32931990228761809,-0.015357866743421988,0.045178896582198425,0.50664951896856958,0.19594454784579174,0.49096403401290045,0.18465727990919789,-0.0071750399308576629,-0.80486839892503081,-1,-0.33768835743920467,-0.44600197699898347,-0.98073273745300127,-0.62632602884441135,-0.73040607460737261,-0.72216283879325527,-0.78356517410692594,-0.94498997730506307,-0.56103089213878565,-0.89603689826316435,-0.20715458901594985],"text":["SEMA3A","TENM4","VEGFA","EPHB3","EPHA5","SEMA6D","UNC5B","RPS6KA5","FLRT3","PLEKHG4","KIAA1755","KALRN","ROBO1","SCN1B","CXCL12","CYFIP2","EPHB2","SLITRK6","FGFR2","SPTBN4","ADRA2A","ADORA1","KCNE3","NEDD4L","BDKRB1","MCHR1","EPB41","STIM2","P2RX7","CLIC2","KCNS1","PRKCE","CAMK2A"],"textposition":"top center","textfont":{"size":10,"color":"#333333"},"hovertext":["<b>SEMA3A<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.22","<b>TENM4<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.44","<b>VEGFA<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.18","<b>EPHB3<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.45","<b>EPHA5<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.49","<b>SEMA6D<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.33","<b>UNC5B<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.03","<b>RPS6KA5<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -2.45","<b>FLRT3<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -2.37","<b>PLEKHG4<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.37","<b>KIAA1755<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.49","<b>KALRN<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.64","<b>ROBO1<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.13","<b>SCN1B<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.29","<b>CXCL12<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.95","<b>CYFIP2<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.01","<b>EPHB2<\/b><br>axon guidance<br>neuron projection guidance<br>axonogenesis<br>log<sub>2<\/sub> fold change: -1.74","<b>SLITRK6<\/b><br>axonogenesis<br>log<sub>2<\/sub> fold change: -2.97","<b>FGFR2<\/b><br>axonogenesis<br>log<sub>2<\/sub> fold change: -2.36","<b>SPTBN4<\/b><br>axonogenesis<br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.09","<b>ADRA2A<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -2.33","<b>ADORA1<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.65","<b>KCNE3<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.19","<b>NEDD4L<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.08","<b>BDKRB1<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.75","<b>MCHR1<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -5.34","<b>EPB41<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.04","<b>STIM2<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.02","<b>P2RX7<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.92","<b>CLIC2<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.24","<b>KCNS1<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -2.74","<b>PRKCE<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -1.18","<b>CAMK2A<\/b><br>regulation of metal ion transport<br>log<sub>2<\/sub> fold change: -2.27"],"hoverinfo":"text","showlegend":false,"name":"Genes","marker":{"size":11,"opacity":1,"line":{"color":"#555555","width":0.75},"color":[-1.222,-1.4379999999999999,-1.1839999999999999,-1.4530000000000001,-1.494,-1.3260000000000001,-1.026,-2.4540000000000002,-2.367,-1.3680000000000001,-1.488,-1.635,-1.131,-1.286,-1.9490000000000001,-1.012,-1.74,-2.9740000000000002,-2.3599999999999999,-1.0860000000000001,-2.3340000000000001,-1.653,-1.1870000000000001,-1.081,-1.752,-5.3390000000000004,-1.0409999999999999,-1.0209999999999999,-1.919,-1.2350000000000001,-2.7389999999999999,-1.1839999999999999,-2.2650000000000001],"showscale":true,"colorbar":{"title":{"text":"log<sub>2<\/sub> fold change"},"len":0.40000000000000002,"thickness":15,"x":1.02,"xanchor":"left","y":0.050000000000000003,"yanchor":"bottom"},"colorscale":[[0,"#2166AC"],[0.5,"#F7F7F7"],[1,"#B2182B"]],"cmin":-5.3390000000000004,"cmax":5.3390000000000004},"cliponaxis":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"markers+text","x":[-0.18532790752228967],"y":[0.6249648155595029],"text":["<b>axon guidance<\/b>"],"textposition":"middle center","textfont":{"size":12,"color":"#000000"},"hovertext":["<b>axon guidance<\/b><br>17 genes<br>p.adjust: 1.71e-06<br>Repressed"],"hoverinfo":"text","name":"axon guidance","legendgroup":"axon guidance","showlegend":true,"marker":{"size":40.565995612088706,"color":"#E69F00","opacity":0.84999999999999998,"line":{"color":"#FFFFFF","width":1}},"cliponaxis":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"markers+text","x":[-0.038259555223477348],"y":[0.52879111538046519],"text":["<b>neuron projection<br>guidance<\/b>"],"textposition":"middle center","textfont":{"size":12,"color":"#000000"},"hovertext":["<b>neuron projection guidance<\/b><br>17 genes<br>p.adjust: 1.71e-06<br>Repressed"],"hoverinfo":"text","name":"neuron projection guidance","legendgroup":"neuron projection guidance","showlegend":true,"marker":{"size":40.565995612088706,"color":"#56B4E9","opacity":0.84999999999999998,"line":{"color":"#FFFFFF","width":1}},"cliponaxis":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"markers+text","x":[-0.288188210235792],"y":[0.44645561827852887],"text":["<b>axonogenesis<\/b>"],"textposition":"middle center","textfont":{"size":12,"color":"#000000"},"hovertext":["<b>axonogenesis<\/b><br>20 genes<br>p.adjust: 0.000273<br>Repressed"],"hoverinfo":"text","name":"axonogenesis","legendgroup":"axonogenesis","showlegend":true,"marker":{"size":44,"color":"#009E73","opacity":0.84999999999999998,"line":{"color":"#FFFFFF","width":1}},"cliponaxis":false,"xaxis":"x","yaxis":"y","frame":null},{"type":"scatter","mode":"markers+text","x":[0.29222023206714809],"y":[-0.4656255477138217],"text":["<b>regulation of metal ion<br>transport<\/b>"],"textposition":"middle center","textfont":{"size":12,"color":"#000000"},"hovertext":["<b>regulation of metal ion transport<\/b><br>16 genes<br>p.adjust: 0.000971<br>Repressed"],"hoverinfo":"text","name":"regulation of metal ion transport","legendgroup":"regulation of metal ion transport","showlegend":true,"marker":{"size":39.354796403996296,"color":"#F0E442","opacity":0.84999999999999998,"line":{"color":"#FFFFFF","width":1}},"cliponaxis":false,"xaxis":"x","yaxis":"y","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
