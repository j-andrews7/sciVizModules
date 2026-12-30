# Rarefaction curves

Expected richness against sequencing depth for each sample of a
microbiome experiment, the check that sampling was deep enough: a curve
that has levelled off would gain few new taxa from more reads. The
curves are the exact expectation of subsampling without replacement, so
they are smooth and the same each time, and match
[`vegan::rarefy()`](https://vegandevs.github.io/vegan/reference/rarefy.html).

## Usage

``` r
rarefactionCurves(
  x,
  color.by = NULL,
  rank = NULL,
  max.depth = NULL,
  n.points = 40,
  show.depth = TRUE,
  line.width = 2,
  colors = NULL,
  main = NULL
)
```

## Arguments

- x:

  A `phyloseq` object, a `TreeSummarizedExperiment` (or other
  `SummarizedExperiment` of features by samples), a
  [`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md)
  table, or a list with a `counts` matrix (features by samples) and an
  optional `samples` data frame.

- color.by:

  A sample-metadata column to colour the curves by, or `NULL` for one
  colour per sample.

- rank:

  A taxonomic rank to count, or `NULL` for the features themselves.

- max.depth:

  The deepest point drawn. Default: each sample's total.

- n.points:

  The number of points per curve.

- show.depth:

  Logical; mark the smallest sample's total, the greatest depth every
  sample can be compared at.

- line.width:

  Width of the curves.

- colors:

  Named vector of colours for the groups (or samples).

- main:

  Optional plot title.

## Value

A `plotly` object. The per-sample table (reads, observed richness,
richness at the common depth, and Good's coverage) is attached as
attribute `"table"`.

## Details

Denoisers such as DADA2 discard singletons, which flattens every curve
whatever the depth, so a plateau on their output is not evidence that a
sample was sequenced deeply enough. The same applies to the coverage in
the table, which is worked out from the singletons.

## See also

[`rarefactionCurvesServer()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurvesServer.md),
[`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md)

## Author

Jared Andrews

## Examples

``` r
counts <- matrix(rpois(300, rexp(100, 0.2)), 100, dimnames = list(NULL, c("a", "b", "c")))
rarefactionCurves(list(counts = counts))

{"x":{"visdat":{"456055cc232f":["function () ","plotlyVisDat"]},"cur_data":"456055cc232f","attrs":{"456055cc232f":{"alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"x":[1,12,23,35,46,57,68,80,91,102,113,125,136,147,158,169,181,192,203,214,226,237,248,259,271,282,293,304,315,327,338,349,360,372,383,394,405,417,428,439],"y":[1.0000000000000135,11.073386115482945,19.656455218094973,27.61974442100982,33.859266789045947,39.258455583932275,43.954708163680884,48.408080946209822,51.97529939491637,55.127520293092971,57.926723372108938,60.637880794121784,62.854718937442463,64.85102620213631,66.656045315516707,68.29430720028067,69.915489045772901,71.268040554510208,72.507928993657742,73.647547444738336,74.788808837403906,75.751218298120278,76.641498384964976,77.466321734839454,78.298265587725439,79.00408495745944,79.660098499071765,80.270152935311771,80.837643847124198,81.411706400226791,81.899527493478914,82.353050385939071,82.774381102113111,83.199510105172692,83.559395875150088,83.892316684691167,84.199626544321902,84.507094244502895,84.764654161421348,85],"type":"scatter","mode":"lines","name":"a","legendgroup":"a","showlegend":true,"line":{"color":"#E69F00","width":2},"text":["a<br>1 reads<br>1.0 expected","a<br>12 reads<br>11.1 expected","a<br>23 reads<br>19.7 expected","a<br>35 reads<br>27.6 expected","a<br>46 reads<br>33.9 expected","a<br>57 reads<br>39.3 expected","a<br>68 reads<br>44.0 expected","a<br>80 reads<br>48.4 expected","a<br>91 reads<br>52.0 expected","a<br>102 reads<br>55.1 expected","a<br>113 reads<br>57.9 expected","a<br>125 reads<br>60.6 expected","a<br>136 reads<br>62.9 expected","a<br>147 reads<br>64.9 expected","a<br>158 reads<br>66.7 expected","a<br>169 reads<br>68.3 expected","a<br>181 reads<br>69.9 expected","a<br>192 reads<br>71.3 expected","a<br>203 reads<br>72.5 expected","a<br>214 reads<br>73.6 expected","a<br>226 reads<br>74.8 expected","a<br>237 reads<br>75.8 expected","a<br>248 reads<br>76.6 expected","a<br>259 reads<br>77.5 expected","a<br>271 reads<br>78.3 expected","a<br>282 reads<br>79.0 expected","a<br>293 reads<br>79.7 expected","a<br>304 reads<br>80.3 expected","a<br>315 reads<br>80.8 expected","a<br>327 reads<br>81.4 expected","a<br>338 reads<br>81.9 expected","a<br>349 reads<br>82.4 expected","a<br>360 reads<br>82.8 expected","a<br>372 reads<br>83.2 expected","a<br>383 reads<br>83.6 expected","a<br>394 reads<br>83.9 expected","a<br>405 reads<br>84.2 expected","a<br>417 reads<br>84.5 expected","a<br>428 reads<br>84.8 expected","a<br>439 reads<br>85.0 expected"],"hoverinfo":"text","inherit":true},"456055cc232f.1":{"alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"x":[1,14,27,39,52,65,78,91,104,116,129,142,155,168,180,193,206,219,232,245,257,270,283,296,309,322,334,347,360,373,386,398,411,424,437,450,463,475,488,501],"y":[0.99999999999998279,12.446842601307836,21.615656229356443,28.595585096607596,34.932061248705345,40.268265762802748,44.807028176420495,48.699486669296512,52.061805605455532,54.774268578134212,57.357914219311681,59.630746281884107,61.641722256005906,63.431046818503276,64.914809673977757,66.366289925299839,67.67819911738269,68.870003990244669,69.958047539482678,70.956100779750244,71.807609199238641,72.663805380487304,73.459352715039373,74.201527039119043,74.896563182804883,75.549821139953053,76.119755742164159,76.705123332395772,77.260556938673773,77.789113097494251,78.293463617269808,78.739566434789253,79.203717998732685,79.649775259172671,80.079385409417625,80.494025382434288,80.895029059008749,81.25413501187542,81.632242289077979,82],"type":"scatter","mode":"lines","name":"b","legendgroup":"b","showlegend":true,"line":{"color":"#56B4E9","width":2},"text":["b<br>1 reads<br>1.0 expected","b<br>14 reads<br>12.4 expected","b<br>27 reads<br>21.6 expected","b<br>39 reads<br>28.6 expected","b<br>52 reads<br>34.9 expected","b<br>65 reads<br>40.3 expected","b<br>78 reads<br>44.8 expected","b<br>91 reads<br>48.7 expected","b<br>104 reads<br>52.1 expected","b<br>116 reads<br>54.8 expected","b<br>129 reads<br>57.4 expected","b<br>142 reads<br>59.6 expected","b<br>155 reads<br>61.6 expected","b<br>168 reads<br>63.4 expected","b<br>180 reads<br>64.9 expected","b<br>193 reads<br>66.4 expected","b<br>206 reads<br>67.7 expected","b<br>219 reads<br>68.9 expected","b<br>232 reads<br>70.0 expected","b<br>245 reads<br>71.0 expected","b<br>257 reads<br>71.8 expected","b<br>270 reads<br>72.7 expected","b<br>283 reads<br>73.5 expected","b<br>296 reads<br>74.2 expected","b<br>309 reads<br>74.9 expected","b<br>322 reads<br>75.5 expected","b<br>334 reads<br>76.1 expected","b<br>347 reads<br>76.7 expected","b<br>360 reads<br>77.3 expected","b<br>373 reads<br>77.8 expected","b<br>386 reads<br>78.3 expected","b<br>398 reads<br>78.7 expected","b<br>411 reads<br>79.2 expected","b<br>424 reads<br>79.6 expected","b<br>437 reads<br>80.1 expected","b<br>450 reads<br>80.5 expected","b<br>463 reads<br>80.9 expected","b<br>475 reads<br>81.3 expected","b<br>488 reads<br>81.6 expected","b<br>501 reads<br>82.0 expected"],"hoverinfo":"text","inherit":true},"456055cc232f.2":{"alpha_stroke":1,"sizes":[10,100],"spans":[1,20],"x":[1,13,25,37,49,60,72,84,96,108,120,132,144,156,168,179,191,203,215,227,239,251,263,275,287,298,310,322,334,346,358,370,382,394,406,417,429,441,453,465],"y":[0.99999999999995803,11.738277579275056,20.547067884465296,27.8722075198671,34.036261568508841,38.871243463436969,43.425206331694625,47.363131355471808,50.794366842870872,53.805141311071246,56.464235867813706,58.827048268594069,60.938568684668567,62.835602307038258,64.548458032138569,65.978307232316808,67.404765614001178,68.709290381779567,69.906883519048122,71.010256547739303,72.030238975325815,72.97610618584342,73.855843842009634,74.676362083288879,75.443669907474984,76.10478769436267,76.784235683135648,77.42407899902652,78.02795623835901,78.599105515760016,79.140422227795469,79.654507887549968,80.143711608681514,80.610165501269577,81.055814996183031,81.447577854328756,81.858222808724676,82.252899852743766,82.633043415401218,83],"type":"scatter","mode":"lines","name":"c","legendgroup":"c","showlegend":true,"line":{"color":"#009E73","width":2},"text":["c<br>1 reads<br>1.0 expected","c<br>13 reads<br>11.7 expected","c<br>25 reads<br>20.5 expected","c<br>37 reads<br>27.9 expected","c<br>49 reads<br>34.0 expected","c<br>60 reads<br>38.9 expected","c<br>72 reads<br>43.4 expected","c<br>84 reads<br>47.4 expected","c<br>96 reads<br>50.8 expected","c<br>108 reads<br>53.8 expected","c<br>120 reads<br>56.5 expected","c<br>132 reads<br>58.8 expected","c<br>144 reads<br>60.9 expected","c<br>156 reads<br>62.8 expected","c<br>168 reads<br>64.5 expected","c<br>179 reads<br>66.0 expected","c<br>191 reads<br>67.4 expected","c<br>203 reads<br>68.7 expected","c<br>215 reads<br>69.9 expected","c<br>227 reads<br>71.0 expected","c<br>239 reads<br>72.0 expected","c<br>251 reads<br>73.0 expected","c<br>263 reads<br>73.9 expected","c<br>275 reads<br>74.7 expected","c<br>287 reads<br>75.4 expected","c<br>298 reads<br>76.1 expected","c<br>310 reads<br>76.8 expected","c<br>322 reads<br>77.4 expected","c<br>334 reads<br>78.0 expected","c<br>346 reads<br>78.6 expected","c<br>358 reads<br>79.1 expected","c<br>370 reads<br>79.7 expected","c<br>382 reads<br>80.1 expected","c<br>394 reads<br>80.6 expected","c<br>406 reads<br>81.1 expected","c<br>417 reads<br>81.4 expected","c<br>429 reads<br>81.9 expected","c<br>441 reads<br>82.3 expected","c<br>453 reads<br>82.6 expected","c<br>465 reads<br>83.0 expected"],"hoverinfo":"text","inherit":true}},"layout":{"margin":{"b":40,"l":60,"t":25,"r":10},"title":{"text":""},"legend":{"title":{"text":"sample"}},"xaxis":{"domain":[0,1],"automargin":true,"title":{"text":"Reads"},"rangemode":"tozero","zeroline":false},"yaxis":{"domain":[0,1],"automargin":true,"title":{"text":"Expected features"},"rangemode":"tozero","zeroline":false},"shapes":[{"type":"line","x0":439,"x1":439,"y0":0,"y1":1,"xref":"x","yref":"paper","line":{"color":"#7F7F7F","dash":"dash","width":1}}],"hovermode":"closest","showlegend":true},"source":"A","config":{"modeBarButtonsToAdd":["hoverclosest","hovercompare"],"showSendToCloud":false},"data":[{"x":[1,12,23,35,46,57,68,80,91,102,113,125,136,147,158,169,181,192,203,214,226,237,248,259,271,282,293,304,315,327,338,349,360,372,383,394,405,417,428,439],"y":[1.0000000000000135,11.073386115482945,19.656455218094973,27.61974442100982,33.859266789045947,39.258455583932275,43.954708163680884,48.408080946209822,51.97529939491637,55.127520293092971,57.926723372108938,60.637880794121784,62.854718937442463,64.85102620213631,66.656045315516707,68.29430720028067,69.915489045772901,71.268040554510208,72.507928993657742,73.647547444738336,74.788808837403906,75.751218298120278,76.641498384964976,77.466321734839454,78.298265587725439,79.00408495745944,79.660098499071765,80.270152935311771,80.837643847124198,81.411706400226791,81.899527493478914,82.353050385939071,82.774381102113111,83.199510105172692,83.559395875150088,83.892316684691167,84.199626544321902,84.507094244502895,84.764654161421348,85],"type":"scatter","mode":"lines","name":"a","legendgroup":"a","showlegend":true,"line":{"color":"#E69F00","width":2},"text":["a<br>1 reads<br>1.0 expected","a<br>12 reads<br>11.1 expected","a<br>23 reads<br>19.7 expected","a<br>35 reads<br>27.6 expected","a<br>46 reads<br>33.9 expected","a<br>57 reads<br>39.3 expected","a<br>68 reads<br>44.0 expected","a<br>80 reads<br>48.4 expected","a<br>91 reads<br>52.0 expected","a<br>102 reads<br>55.1 expected","a<br>113 reads<br>57.9 expected","a<br>125 reads<br>60.6 expected","a<br>136 reads<br>62.9 expected","a<br>147 reads<br>64.9 expected","a<br>158 reads<br>66.7 expected","a<br>169 reads<br>68.3 expected","a<br>181 reads<br>69.9 expected","a<br>192 reads<br>71.3 expected","a<br>203 reads<br>72.5 expected","a<br>214 reads<br>73.6 expected","a<br>226 reads<br>74.8 expected","a<br>237 reads<br>75.8 expected","a<br>248 reads<br>76.6 expected","a<br>259 reads<br>77.5 expected","a<br>271 reads<br>78.3 expected","a<br>282 reads<br>79.0 expected","a<br>293 reads<br>79.7 expected","a<br>304 reads<br>80.3 expected","a<br>315 reads<br>80.8 expected","a<br>327 reads<br>81.4 expected","a<br>338 reads<br>81.9 expected","a<br>349 reads<br>82.4 expected","a<br>360 reads<br>82.8 expected","a<br>372 reads<br>83.2 expected","a<br>383 reads<br>83.6 expected","a<br>394 reads<br>83.9 expected","a<br>405 reads<br>84.2 expected","a<br>417 reads<br>84.5 expected","a<br>428 reads<br>84.8 expected","a<br>439 reads<br>85.0 expected"],"hoverinfo":["text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text"],"marker":{"color":"rgba(31,119,180,1)","line":{"color":"rgba(31,119,180,1)"}},"error_y":{"color":"rgba(31,119,180,1)"},"error_x":{"color":"rgba(31,119,180,1)"},"xaxis":"x","yaxis":"y","frame":null},{"x":[1,14,27,39,52,65,78,91,104,116,129,142,155,168,180,193,206,219,232,245,257,270,283,296,309,322,334,347,360,373,386,398,411,424,437,450,463,475,488,501],"y":[0.99999999999998279,12.446842601307836,21.615656229356443,28.595585096607596,34.932061248705345,40.268265762802748,44.807028176420495,48.699486669296512,52.061805605455532,54.774268578134212,57.357914219311681,59.630746281884107,61.641722256005906,63.431046818503276,64.914809673977757,66.366289925299839,67.67819911738269,68.870003990244669,69.958047539482678,70.956100779750244,71.807609199238641,72.663805380487304,73.459352715039373,74.201527039119043,74.896563182804883,75.549821139953053,76.119755742164159,76.705123332395772,77.260556938673773,77.789113097494251,78.293463617269808,78.739566434789253,79.203717998732685,79.649775259172671,80.079385409417625,80.494025382434288,80.895029059008749,81.25413501187542,81.632242289077979,82],"type":"scatter","mode":"lines","name":"b","legendgroup":"b","showlegend":true,"line":{"color":"#56B4E9","width":2},"text":["b<br>1 reads<br>1.0 expected","b<br>14 reads<br>12.4 expected","b<br>27 reads<br>21.6 expected","b<br>39 reads<br>28.6 expected","b<br>52 reads<br>34.9 expected","b<br>65 reads<br>40.3 expected","b<br>78 reads<br>44.8 expected","b<br>91 reads<br>48.7 expected","b<br>104 reads<br>52.1 expected","b<br>116 reads<br>54.8 expected","b<br>129 reads<br>57.4 expected","b<br>142 reads<br>59.6 expected","b<br>155 reads<br>61.6 expected","b<br>168 reads<br>63.4 expected","b<br>180 reads<br>64.9 expected","b<br>193 reads<br>66.4 expected","b<br>206 reads<br>67.7 expected","b<br>219 reads<br>68.9 expected","b<br>232 reads<br>70.0 expected","b<br>245 reads<br>71.0 expected","b<br>257 reads<br>71.8 expected","b<br>270 reads<br>72.7 expected","b<br>283 reads<br>73.5 expected","b<br>296 reads<br>74.2 expected","b<br>309 reads<br>74.9 expected","b<br>322 reads<br>75.5 expected","b<br>334 reads<br>76.1 expected","b<br>347 reads<br>76.7 expected","b<br>360 reads<br>77.3 expected","b<br>373 reads<br>77.8 expected","b<br>386 reads<br>78.3 expected","b<br>398 reads<br>78.7 expected","b<br>411 reads<br>79.2 expected","b<br>424 reads<br>79.6 expected","b<br>437 reads<br>80.1 expected","b<br>450 reads<br>80.5 expected","b<br>463 reads<br>80.9 expected","b<br>475 reads<br>81.3 expected","b<br>488 reads<br>81.6 expected","b<br>501 reads<br>82.0 expected"],"hoverinfo":["text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text"],"marker":{"color":"rgba(255,127,14,1)","line":{"color":"rgba(255,127,14,1)"}},"error_y":{"color":"rgba(255,127,14,1)"},"error_x":{"color":"rgba(255,127,14,1)"},"xaxis":"x","yaxis":"y","frame":null},{"x":[1,13,25,37,49,60,72,84,96,108,120,132,144,156,168,179,191,203,215,227,239,251,263,275,287,298,310,322,334,346,358,370,382,394,406,417,429,441,453,465],"y":[0.99999999999995803,11.738277579275056,20.547067884465296,27.8722075198671,34.036261568508841,38.871243463436969,43.425206331694625,47.363131355471808,50.794366842870872,53.805141311071246,56.464235867813706,58.827048268594069,60.938568684668567,62.835602307038258,64.548458032138569,65.978307232316808,67.404765614001178,68.709290381779567,69.906883519048122,71.010256547739303,72.030238975325815,72.97610618584342,73.855843842009634,74.676362083288879,75.443669907474984,76.10478769436267,76.784235683135648,77.42407899902652,78.02795623835901,78.599105515760016,79.140422227795469,79.654507887549968,80.143711608681514,80.610165501269577,81.055814996183031,81.447577854328756,81.858222808724676,82.252899852743766,82.633043415401218,83],"type":"scatter","mode":"lines","name":"c","legendgroup":"c","showlegend":true,"line":{"color":"#009E73","width":2},"text":["c<br>1 reads<br>1.0 expected","c<br>13 reads<br>11.7 expected","c<br>25 reads<br>20.5 expected","c<br>37 reads<br>27.9 expected","c<br>49 reads<br>34.0 expected","c<br>60 reads<br>38.9 expected","c<br>72 reads<br>43.4 expected","c<br>84 reads<br>47.4 expected","c<br>96 reads<br>50.8 expected","c<br>108 reads<br>53.8 expected","c<br>120 reads<br>56.5 expected","c<br>132 reads<br>58.8 expected","c<br>144 reads<br>60.9 expected","c<br>156 reads<br>62.8 expected","c<br>168 reads<br>64.5 expected","c<br>179 reads<br>66.0 expected","c<br>191 reads<br>67.4 expected","c<br>203 reads<br>68.7 expected","c<br>215 reads<br>69.9 expected","c<br>227 reads<br>71.0 expected","c<br>239 reads<br>72.0 expected","c<br>251 reads<br>73.0 expected","c<br>263 reads<br>73.9 expected","c<br>275 reads<br>74.7 expected","c<br>287 reads<br>75.4 expected","c<br>298 reads<br>76.1 expected","c<br>310 reads<br>76.8 expected","c<br>322 reads<br>77.4 expected","c<br>334 reads<br>78.0 expected","c<br>346 reads<br>78.6 expected","c<br>358 reads<br>79.1 expected","c<br>370 reads<br>79.7 expected","c<br>382 reads<br>80.1 expected","c<br>394 reads<br>80.6 expected","c<br>406 reads<br>81.1 expected","c<br>417 reads<br>81.4 expected","c<br>429 reads<br>81.9 expected","c<br>441 reads<br>82.3 expected","c<br>453 reads<br>82.6 expected","c<br>465 reads<br>83.0 expected"],"hoverinfo":["text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text","text"],"marker":{"color":"rgba(44,160,44,1)","line":{"color":"rgba(44,160,44,1)"}},"error_y":{"color":"rgba(44,160,44,1)"},"error_x":{"color":"rgba(44,160,44,1)"},"xaxis":"x","yaxis":"y","frame":null}],"highlight":{"on":"plotly_click","persistent":false,"dynamic":false,"selectize":false,"opacityDim":0.20000000000000001,"selected":{"opacity":1},"debounce":0},"shinyEvents":["plotly_hover","plotly_click","plotly_selected","plotly_relayout","plotly_brushed","plotly_brushing","plotly_clickannotation","plotly_doubleclick","plotly_deselect","plotly_afterplot","plotly_sunburstclick"],"base_url":"https://plot.ly"},"evals":[],"jsHooks":[]}
```
