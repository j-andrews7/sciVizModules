# Input UI components for the annotationHeatmap module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`annotationHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapServer.md)
and
[`annotationHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapOutputUI.md)
functions.

## Usage

``` r
annotationHeatmapInputsUI(
  id,
  data,
  defaults = NULL,
  title = "Annotation Score Settings",
  columns = 2
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A `SingleR::SingleR()` result, whose further columns are offered as
  cell metadata (`pred$cluster <- sce$cluster`). Or a list with
  `scores`, a matrix of cells by labels, and optionally `labels`,
  `pruned.labels`, `delta.next` and `cells`, a data frame of cell
  metadata, for other tools that score cell types. A result that
  combines several references is not accepted; pass one of its
  `orig.results`.

- defaults:

  A named list of default values for the inputs.

- title:

  An optional title for the UI grid.

- columns:

  Number of columns for the UI grid.

## Value

A Shiny tagList containing the UI elements

## Details

The module draws the scores behind an automated cell type annotation, as
`SingleR::plotScoreHeatmap()` does: a row per label and a column per
cell, with the label each cell was given. A clear call has one bright
row; a cell with several is between related types, or matches none of
the reference well. It wraps the VizModules `ComplexHeatmap_Heatmap`
module, so it is an InteractiveComplexHeatmap widget and not a plotly
figure, and needs ComplexHeatmap, InteractiveComplexHeatmap and
circlize.

Scores are correlations with the reference, so they compare labels
within a cell. Differences between cells mostly reflect their depth,
which scaling each cell's scores takes out. A label that is always the
best of the reference is still given to cells of a type the reference
lacks, so check the labels against marker genes
([`dittoDotPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/dittoDotPlotServer.md))
and the clusters.

## Plot parameters and defaults

The module's own inputs, which can be set in the UI and/or via
`defaults`:

- `sa.order.by` - What orders the cells: `"label"`, or a column of cell
  metadata such as a cluster (default: `"label"`)

- `sa.normalize` - Scale each cell's scores from 0 to 1 and cube them,
  as SingleR's plot does (default: TRUE)

- `sa.drop.pruned` - Leave out the cells whose label SingleR pruned
  (default: FALSE)

- `sa.max.labels` - The most labels shown, those given to most cells
  first (default: 40)

- `sa.max.cells` - The most cells drawn; above it a sample is, with each
  label keeping its share, and at least five cells (default: 1000)

The heatmap module's inputs are documented in
[`VizModules::ComplexHeatmap_HeatmapInputsUI()`](https://j-andrews7.github.io/VizModules/reference/ComplexHeatmap_HeatmapInputsUI.html).
The column annotations are `label`, `delta` (the margin over the next
label), `pruned` and the cell metadata; the row annotation is
`cells.assigned`.

## References

Aran D et al. (2019). Reference-based analysis of lung single-cell
sequencing reveals a transitional profibrotic macrophage. *Nature
Immunology* 20, 163-172.

## See also

[`annotationHeatmapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapOutputUI.md),
[`annotationHeatmapServer()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapServer.md),
[`annotationHeatmapApp()`](https://j-andrews7.github.io/sciVizModules/reference/annotationHeatmapApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("ComplexHeatmap", quietly = TRUE) &&
    requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
    data(example_singler)
    annotationHeatmapInputsUI("scores", example_singler)
}
#> <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>   <div class="vizmodules-input-cell">
#>     <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify1275577">
#>       <label class="control-label" id="scores-sa.order.by-label" for="scores-sa.order.by">Order Cells By</label>
#>       <div id="scores-sa.order.by" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>         <script type="application/json" data-for="scores-sa.order.by">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Assigned label","cluster","sample"],"value":["label","cluster","sample"]}},"config":{"multiple":false,"search":false,"selectedValue":"label","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>       </div>
#>     </div>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1275577', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Put the cells in the order of their label, or of a cluster or other column and then their label.'})}, 500)});</script>
#>   </div>
#>   <div class="vizmodules-input-cell">
#>     <div class="form-group shiny-input-container" id="tipify2611861">
#>       <label class="control-label" id="scores-sa.max.labels-label" for="scores-sa.max.labels">Max. Labels</label>
#>       <input id="scores-sa.max.labels" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="2" step="5"/>
#>     </div>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2611861', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The most labels to show, those given to most cells first.'})}, 500)});</script>
#>   </div>
#>   <div class="vizmodules-input-cell">
#>     <div class="form-group shiny-input-container" id="tipify2884170">
#>       <label class="control-label" id="scores-sa.max.cells-label" for="scores-sa.max.cells">Max. Cells</label>
#>       <input id="scores-sa.max.cells" type="number" class="shiny-input-number form-control" value="1000" data-update-on="change" min="10" step="100"/>
#>     </div>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2884170', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Draw a sample when there are more cells. Each label keeps its share.'})}, 500)});</script>
#>   </div>
#>   <div class="vizmodules-input-cell">
#>     <div class="form-group shiny-input-container sw-material-switch-input" id="tipify147691">
#>       <div class="material-switch">
#>         <label for="scores-sa.normalize" style="padding-right: 10px;">Scale per Cell</label>
#>         <input id="scores-sa.normalize" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="scores-sa.normalize"></label>
#>       </div>
#>     </div>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify147691', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Bring each cell&#39;s scores to the range 0 to 1, which compares the labels within a cell.'})}, 500)});</script>
#>   </div>
#>   <div class="vizmodules-input-cell">
#>     <div class="form-group shiny-input-container sw-material-switch-input" id="tipify8537237">
#>       <div class="material-switch">
#>         <label for="scores-sa.drop.pruned" style="padding-right: 10px;">Hide Pruned Cells</label>
#>         <input id="scores-sa.drop.pruned" type="checkbox"/>
#>         <label class="switch label-success bg-success" for="scores-sa.drop.pruned"></label>
#>       </div>
#>     </div>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8537237', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Leave out the cells whose label was pruned for a small margin over the others.'})}, 500)});</script>
#>   </div>
#> </div>
#> <h3>Annotation Score Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="scores-HeatmapTabsetPanel" data-tabsetid="4041">
#>     <li class="active">
#>       <a href="#tab-4041-1" data-toggle="tab" data-bs-toggle="tab" data-value="Matrix">Matrix</a>
#>     </li>
#>     <li>
#>       <a href="#tab-4041-2" data-toggle="tab" data-bs-toggle="tab" data-value="Filter">Filter</a>
#>     </li>
#>     <li>
#>       <a href="#tab-4041-3" data-toggle="tab" data-bs-toggle="tab" data-value="Colors">Colors</a>
#>     </li>
#>     <li>
#>       <a href="#tab-4041-4" data-toggle="tab" data-bs-toggle="tab" data-value="Clustering">Clustering</a>
#>     </li>
#>     <li>
#>       <a href="#tab-4041-5" data-toggle="tab" data-bs-toggle="tab" data-value="Labels">Labels</a>
#>     </li>
#>     <li>
#>       <a href="#tab-4041-6" data-toggle="tab" data-bs-toggle="tab" data-value="Annotations">Annotations</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="4041">
#>     <div class="tab-pane active" data-value="Matrix" id="tab-4041-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify4140478">
#>             <label class="control-label" id="scores-matrix.cols-label" for="scores-matrix.cols">Matrix Columns</label>
#>             <div id="scores-matrix.cols" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="scores-matrix.cols">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["cells.assigned","Cell060","Cell377","Cell201","Cell160","Cell223","Cell374","Cell294","Cell286","Cell064","Cell188","Cell109","Cell158","Cell407","Cell067","Cell218","Cell237","Cell260","Cell302","Cell084","Cell212","Cell360","Cell194","Cell173","Cell193","Cell205","Cell144","Cell184","Cell031","Cell301","Cell411","Cell254","Cell402","Cell142","Cell272","Cell213","Cell203","Cell073","Cell136","Cell120","Cell108","Cell371","Cell215","Cell005","Cell350","Cell151","Cell051","Cell021","Cell155","Cell019","Cell391","Cell020","Cell141","Cell238","Cell217","Cell121","Cell420","Cell233","Cell243","Cell283","Cell190","Cell252","Cell320","Cell035","Cell375","Cell154","Cell362","Cell361","Cell077","Cell114","Cell126","Cell273","Cell096","Cell314","Cell242","Cell089","Cell256","Cell341","Cell163","Cell106","Cell400","Cell381","Cell088","Cell094","Cell328","Cell025","Cell385","Cell132","Cell026","Cell352","Cell083","Cell228","Cell297","Cell338","Cell041","Cell269","Cell042","Cell044","Cell040","Cell124","Cell187","Cell101","Cell305","Cell348","Cell359","Cell137","Cell342","Cell380","Cell198","Cell382","Cell081","Cell195","Cell365","Cell298","Cell046","Cell372","Cell358","Cell197","Cell235","Cell419","Cell257","Cell219","Cell200","Cell287","Cell196","Cell390","Cell247","Cell412","Cell168","Cell285","Cell100","Cell249","Cell363","Cell222","Cell177","Cell079","Cell389","Cell093","Cell034","Cell162","Cell118","Cell330","Cell117","Cell373","Cell023","Cell308","Cell227","Cell207","Cell226","Cell354","Cell220","Cell178","Cell209","Cell404","Cell115","Cell275","Cell140","Cell179","Cell279","Cell069","Cell028","Cell036","Cell347","Cell221","Cell004","Cell122","Cell386","Cell131","Cell095","Cell175","Cell288","Cell146","Cell107","Cell016","Cell047","Cell204","Cell264","Cell384","Cell172","Cell405","Cell030","Cell147","Cell276","Cell387","Cell370","Cell277","Cell182","Cell393","Cell332","Cell267","Cell225","Cell103","Cell058","Cell367","Cell343","Cell166","Cell416","Cell292","Cell206","Cell364","Cell054","Cell119","Cell319","Cell134","Cell313","Cell309","Cell149","Cell048","Cell007","Cell398","Cell037","Cell189","Cell176","Cell075","Cell123","Cell321","Cell053","Cell174","Cell315","Cell181","Cell234","Cell324","Cell185","Cell378","Cell006","Cell325","Cell417","Cell300","Cell366","Cell143","Cell403","Cell239","Cell129","Cell065","Cell409","Cell357","Cell210","Cell091","Cell251","Cell397","Cell280","Cell045","Cell087","Cell339","Cell059","Cell244","Cell259","Cell337","Cell055","Cell152","Cell211","Cell392","Cell113","Cell318","Cell284","Cell090","Cell001","Cell293","Cell076","Cell401","Cell345","Cell012","Cell291","Cell349","Cell418","Cell098","Cell161","Cell043","Cell022","Cell074","Cell317","Cell241","Cell265","Cell278","Cell017","Cell070","Cell085","Cell092","Cell057","Cell127","Cell331","Cell102","Cell262","Cell307","Cell066","Cell018","Cell167","Cell111","Cell125","Cell165","Cell078","Cell263","Cell112","Cell246","Cell250","Cell333","Cell208","Cell214","Cell270","Cell148","Cell289","Cell170","Cell011","Cell379","Cell369","Cell410","Cell311","Cell003","Cell224","Cell295","Cell156","Cell327","Cell232","Cell231","Cell355","Cell399","Cell199","Cell138","Cell010","Cell329","Cell396","Cell253","Cell310","Cell082","Cell261","Cell099","Cell145","Cell086","Cell323","Cell303","Cell376","Cell266","Cell050","Cell334","Cell312","Cell414","Cell049","Cell071","Cell236","Cell306","Cell180","Cell183","Cell282","Cell230","Cell080","Cell240","Cell009","Cell186","Cell014","Cell056","Cell061","Cell336","Cell130","Cell072","Cell351","Cell105","Cell268","Cell027","Cell340","Cell038","Cell116","Cell024","Cell326","Cell133","Cell413","Cell164","Cell135","Cell316","Cell383","Cell281","Cell274","Cell153","Cell128","Cell191","Cell104","Cell344","Cell415","Cell192","Cell216","Cell157","Cell245","Cell299","Cell171","Cell063","Cell032","Cell110","Cell052","Cell388","Cell097","Cell335","Cell248","Cell406","Cell029","Cell395","Cell322","Cell062","Cell039","Cell159","Cell258","Cell033","Cell255","Cell202","Cell353","Cell150","Cell296","Cell068","Cell304","Cell139","Cell356","Cell002","Cell229","Cell408","Cell394","Cell015","Cell346","Cell271","Cell013","Cell290","Cell008","Cell169","Cell368"],"value":["cells.assigned","Cell060","Cell377","Cell201","Cell160","Cell223","Cell374","Cell294","Cell286","Cell064","Cell188","Cell109","Cell158","Cell407","Cell067","Cell218","Cell237","Cell260","Cell302","Cell084","Cell212","Cell360","Cell194","Cell173","Cell193","Cell205","Cell144","Cell184","Cell031","Cell301","Cell411","Cell254","Cell402","Cell142","Cell272","Cell213","Cell203","Cell073","Cell136","Cell120","Cell108","Cell371","Cell215","Cell005","Cell350","Cell151","Cell051","Cell021","Cell155","Cell019","Cell391","Cell020","Cell141","Cell238","Cell217","Cell121","Cell420","Cell233","Cell243","Cell283","Cell190","Cell252","Cell320","Cell035","Cell375","Cell154","Cell362","Cell361","Cell077","Cell114","Cell126","Cell273","Cell096","Cell314","Cell242","Cell089","Cell256","Cell341","Cell163","Cell106","Cell400","Cell381","Cell088","Cell094","Cell328","Cell025","Cell385","Cell132","Cell026","Cell352","Cell083","Cell228","Cell297","Cell338","Cell041","Cell269","Cell042","Cell044","Cell040","Cell124","Cell187","Cell101","Cell305","Cell348","Cell359","Cell137","Cell342","Cell380","Cell198","Cell382","Cell081","Cell195","Cell365","Cell298","Cell046","Cell372","Cell358","Cell197","Cell235","Cell419","Cell257","Cell219","Cell200","Cell287","Cell196","Cell390","Cell247","Cell412","Cell168","Cell285","Cell100","Cell249","Cell363","Cell222","Cell177","Cell079","Cell389","Cell093","Cell034","Cell162","Cell118","Cell330","Cell117","Cell373","Cell023","Cell308","Cell227","Cell207","Cell226","Cell354","Cell220","Cell178","Cell209","Cell404","Cell115","Cell275","Cell140","Cell179","Cell279","Cell069","Cell028","Cell036","Cell347","Cell221","Cell004","Cell122","Cell386","Cell131","Cell095","Cell175","Cell288","Cell146","Cell107","Cell016","Cell047","Cell204","Cell264","Cell384","Cell172","Cell405","Cell030","Cell147","Cell276","Cell387","Cell370","Cell277","Cell182","Cell393","Cell332","Cell267","Cell225","Cell103","Cell058","Cell367","Cell343","Cell166","Cell416","Cell292","Cell206","Cell364","Cell054","Cell119","Cell319","Cell134","Cell313","Cell309","Cell149","Cell048","Cell007","Cell398","Cell037","Cell189","Cell176","Cell075","Cell123","Cell321","Cell053","Cell174","Cell315","Cell181","Cell234","Cell324","Cell185","Cell378","Cell006","Cell325","Cell417","Cell300","Cell366","Cell143","Cell403","Cell239","Cell129","Cell065","Cell409","Cell357","Cell210","Cell091","Cell251","Cell397","Cell280","Cell045","Cell087","Cell339","Cell059","Cell244","Cell259","Cell337","Cell055","Cell152","Cell211","Cell392","Cell113","Cell318","Cell284","Cell090","Cell001","Cell293","Cell076","Cell401","Cell345","Cell012","Cell291","Cell349","Cell418","Cell098","Cell161","Cell043","Cell022","Cell074","Cell317","Cell241","Cell265","Cell278","Cell017","Cell070","Cell085","Cell092","Cell057","Cell127","Cell331","Cell102","Cell262","Cell307","Cell066","Cell018","Cell167","Cell111","Cell125","Cell165","Cell078","Cell263","Cell112","Cell246","Cell250","Cell333","Cell208","Cell214","Cell270","Cell148","Cell289","Cell170","Cell011","Cell379","Cell369","Cell410","Cell311","Cell003","Cell224","Cell295","Cell156","Cell327","Cell232","Cell231","Cell355","Cell399","Cell199","Cell138","Cell010","Cell329","Cell396","Cell253","Cell310","Cell082","Cell261","Cell099","Cell145","Cell086","Cell323","Cell303","Cell376","Cell266","Cell050","Cell334","Cell312","Cell414","Cell049","Cell071","Cell236","Cell306","Cell180","Cell183","Cell282","Cell230","Cell080","Cell240","Cell009","Cell186","Cell014","Cell056","Cell061","Cell336","Cell130","Cell072","Cell351","Cell105","Cell268","Cell027","Cell340","Cell038","Cell116","Cell024","Cell326","Cell133","Cell413","Cell164","Cell135","Cell316","Cell383","Cell281","Cell274","Cell153","Cell128","Cell191","Cell104","Cell344","Cell415","Cell192","Cell216","Cell157","Cell245","Cell299","Cell171","Cell063","Cell032","Cell110","Cell052","Cell388","Cell097","Cell335","Cell248","Cell406","Cell029","Cell395","Cell322","Cell062","Cell039","Cell159","Cell258","Cell033","Cell255","Cell202","Cell353","Cell150","Cell296","Cell068","Cell304","Cell139","Cell356","Cell002","Cell229","Cell408","Cell394","Cell015","Cell346","Cell271","Cell013","Cell290","Cell008","Cell169","Cell368"]}},"config":{"multiple":true,"search":true,"selectedValue":["Cell060","Cell377","Cell201","Cell160","Cell223","Cell374","Cell294","Cell286","Cell064","Cell188","Cell109","Cell158","Cell407","Cell067","Cell218","Cell237","Cell260","Cell302","Cell084","Cell212","Cell360","Cell194","Cell173","Cell193","Cell205","Cell144","Cell184","Cell031","Cell301","Cell411","Cell254","Cell402","Cell142","Cell272","Cell213","Cell203","Cell073","Cell136","Cell120","Cell108","Cell371","Cell215","Cell005","Cell350","Cell151","Cell051","Cell021","Cell155","Cell019","Cell391","Cell020","Cell141","Cell238","Cell217","Cell121","Cell420","Cell233","Cell243","Cell283","Cell190","Cell252","Cell320","Cell035","Cell375","Cell154","Cell362","Cell361","Cell077","Cell114","Cell126","Cell273","Cell096","Cell314","Cell242","Cell089","Cell256","Cell341","Cell163","Cell106","Cell400","Cell381","Cell088","Cell094","Cell328","Cell025","Cell385","Cell132","Cell026","Cell352","Cell083","Cell228","Cell297","Cell338","Cell041","Cell269","Cell042","Cell044","Cell040","Cell124","Cell187","Cell101","Cell305","Cell348","Cell359","Cell137","Cell342","Cell380","Cell198","Cell382","Cell081","Cell195","Cell365","Cell298","Cell046","Cell372","Cell358","Cell197","Cell235","Cell419","Cell257","Cell219","Cell200","Cell287","Cell196","Cell390","Cell247","Cell412","Cell168","Cell285","Cell100","Cell249","Cell363","Cell222","Cell177","Cell079","Cell389","Cell093","Cell034","Cell162","Cell118","Cell330","Cell117","Cell373","Cell023","Cell308","Cell227","Cell207","Cell226","Cell354","Cell220","Cell178","Cell209","Cell404","Cell115","Cell275","Cell140","Cell179","Cell279","Cell069","Cell028","Cell036","Cell347","Cell221","Cell004","Cell122","Cell386","Cell131","Cell095","Cell175","Cell288","Cell146","Cell107","Cell016","Cell047","Cell204","Cell264","Cell384","Cell172","Cell405","Cell030","Cell147","Cell276","Cell387","Cell370","Cell277","Cell182","Cell393","Cell332","Cell267","Cell225","Cell103","Cell058","Cell367","Cell343","Cell166","Cell416","Cell292","Cell206","Cell364","Cell054","Cell119","Cell319","Cell134","Cell313","Cell309","Cell149","Cell048","Cell007","Cell398","Cell037","Cell189","Cell176","Cell075","Cell123","Cell321","Cell053","Cell174","Cell315","Cell181","Cell234","Cell324","Cell185","Cell378","Cell006","Cell325","Cell417","Cell300","Cell366","Cell143","Cell403","Cell239","Cell129","Cell065","Cell409","Cell357","Cell210","Cell091","Cell251","Cell397","Cell280","Cell045","Cell087","Cell339","Cell059","Cell244","Cell259","Cell337","Cell055","Cell152","Cell211","Cell392","Cell113","Cell318","Cell284","Cell090","Cell001","Cell293","Cell076","Cell401","Cell345","Cell012","Cell291","Cell349","Cell418","Cell098","Cell161","Cell043","Cell022","Cell074","Cell317","Cell241","Cell265","Cell278","Cell017","Cell070","Cell085","Cell092","Cell057","Cell127","Cell331","Cell102","Cell262","Cell307","Cell066","Cell018","Cell167","Cell111","Cell125","Cell165","Cell078","Cell263","Cell112","Cell246","Cell250","Cell333","Cell208","Cell214","Cell270","Cell148","Cell289","Cell170","Cell011","Cell379","Cell369","Cell410","Cell311","Cell003","Cell224","Cell295","Cell156","Cell327","Cell232","Cell231","Cell355","Cell399","Cell199","Cell138","Cell010","Cell329","Cell396","Cell253","Cell310","Cell082","Cell261","Cell099","Cell145","Cell086","Cell323","Cell303","Cell376","Cell266","Cell050","Cell334","Cell312","Cell414","Cell049","Cell071","Cell236","Cell306","Cell180","Cell183","Cell282","Cell230","Cell080","Cell240","Cell009","Cell186","Cell014","Cell056","Cell061","Cell336","Cell130","Cell072","Cell351","Cell105","Cell268","Cell027","Cell340","Cell038","Cell116","Cell024","Cell326","Cell133","Cell413","Cell164","Cell135","Cell316","Cell383","Cell281","Cell274","Cell153","Cell128","Cell191","Cell104","Cell344","Cell415","Cell192","Cell216","Cell157","Cell245","Cell299","Cell171","Cell063","Cell032","Cell110","Cell052","Cell388","Cell097","Cell335","Cell248","Cell406","Cell029","Cell395","Cell322","Cell062","Cell039","Cell159","Cell258","Cell033","Cell255","Cell202","Cell353","Cell150","Cell296","Cell068","Cell304","Cell139","Cell356","Cell002","Cell229","Cell408","Cell394","Cell015","Cell346","Cell271","Cell013","Cell290","Cell008","Cell169","Cell368"],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060,"alwaysShowSelectedOptionsCount":true,"optionsSelectedText":"columns shown","optionSelectedText":"column shown"}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4140478', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Numeric columns that form the heatmap matrix'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7510138">
#>             <label class="control-label" id="scores-rowname.col-label" for="scores-rowname.col">Row Name Column</label>
#>             <div id="scores-rowname.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-rowname.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","cell.type"],"value":["","cell.type"]}},"config":{"multiple":false,"search":false,"selectedValue":"cell.type","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7510138', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Optional column whose values are used as row names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7190139">
#>             <label class="control-label" id="scores-name-label" for="scores-name">Heatmap Name</label>
#>             <input id="scores-name" type="text" class="shiny-input-text form-control" value="Scaled score" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7190139', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Name of the heatmap, used as the legend title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify5153553">
#>             <label class="control-label" for="scores-na_col">NA Color</label>
#>             <input id="scores-na_col" type="text" class="form-control shiny-colour-input" data-init-value="grey" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5153553', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color used for NA cells'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9748362">
#>             <label class="control-label" id="scores-scale-label" for="scores-scale">Scale</label>
#>             <div id="scores-scale" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-scale">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["None","Rows","Columns"],"value":["None","Rows","Columns"]}},"config":{"multiple":false,"search":false,"selectedValue":"None","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9748362', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Z-score the matrix by row or column before plotting (a constant row/column becomes 0)'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Filter" id="tab-4041-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3607776">
#>             <label class="control-label" id="scores-row_filter-label" for="scores-row_filter">Row Filter</label>
#>             <input id="scores-row_filter" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3607776', 'tooltip', {'container': 'body', 'placement': 'bottom', 'trigger': 'hover', 'title': 'Keep only the rows matching this expression, e.g. pathway == &#39;Immune&#39;, or grepl(&#39;^RP&#39;, gene). Leave blank to keep every row. Fields: cell.type, cells.assigned, Cell060, Cell377, Cell201, Cell160, Cell223, Cell374, Cell294, Cell286, Cell064, Cell188, Cell109, Cell158, Cell407, Cell067, Cell218, Cell237, Cell260, Cell302, Cell084, Cell212, Cell360, Cell194, Cell173, Cell193, Cell205, Cell144, Cell184, Cell031, Cell301, Cell411, Cell254, Cell402, Cell142, Cell272, Cell213, Cell203, Cell073, Cell136, Cell120, Cell108, Cell371, Cell215, Cell005, Cell350, Cell151, Cell051, Cell021, Cell155, Cell019, Cell391, Cell020, Cell141, Cell238, Cell217, Cell121, Cell420, Cell233, Cell243, Cell283, Cell190, Cell252, Cell320, Cell035, Cell375, Cell154, Cell362, Cell361, Cell077, Cell114, Cell126, Cell273, Cell096, Cell314, Cell242, Cell089, Cell256, Cell341, Cell163, Cell106, Cell400, Cell381, Cell088, Cell094, Cell328, Cell025, Cell385, Cell132, Cell026, Cell352, Cell083, Cell228, Cell297, Cell338, Cell041, Cell269, Cell042, Cell044, Cell040, Cell124, Cell187, Cell101, Cell305, Cell348, Cell359, Cell137, Cell342, Cell380, Cell198, Cell382, Cell081, Cell195, Cell365, Cell298, Cell046, Cell372, Cell358, Cell197, Cell235, Cell419, Cell257, Cell219, Cell200, Cell287, Cell196, Cell390, Cell247, Cell412, Cell168, Cell285, Cell100, Cell249, Cell363, Cell222, Cell177, Cell079, Cell389, Cell093, Cell034, Cell162, Cell118, Cell330, Cell117, Cell373, Cell023, Cell308, Cell227, Cell207, Cell226, Cell354, Cell220, Cell178, Cell209, Cell404, Cell115, Cell275, Cell140, Cell179, Cell279, Cell069, Cell028, Cell036, Cell347, Cell221, Cell004, Cell122, Cell386, Cell131, Cell095, Cell175, Cell288, Cell146, Cell107, Cell016, Cell047, Cell204, Cell264, Cell384, Cell172, Cell405, Cell030, Cell147, Cell276, Cell387, Cell370, Cell277, Cell182, Cell393, Cell332, Cell267, Cell225, Cell103, Cell058, Cell367, Cell343, Cell166, Cell416, Cell292, Cell206, Cell364, Cell054, Cell119, Cell319, Cell134, Cell313, Cell309, Cell149, Cell048, Cell007, Cell398, Cell037, Cell189, Cell176, Cell075, Cell123, Cell321, Cell053, Cell174, Cell315, Cell181, Cell234, Cell324, Cell185, Cell378, Cell006, Cell325, Cell417, Cell300, Cell366, Cell143, Cell403, Cell239, Cell129, Cell065, Cell409, Cell357, Cell210, Cell091, Cell251, Cell397, Cell280, Cell045, Cell087, Cell339, Cell059, Cell244, Cell259, Cell337, Cell055, Cell152, Cell211, Cell392, Cell113, Cell318, Cell284, Cell090, Cell001, Cell293, Cell076, Cell401, Cell345, Cell012, Cell291, Cell349, Cell418, Cell098, Cell161, Cell043, Cell022, Cell074, Cell317, Cell241, Cell265, Cell278, Cell017, Cell070, Cell085, Cell092, Cell057, Cell127, Cell331, Cell102, Cell262, Cell307, Cell066, Cell018, Cell167, Cell111, Cell125, Cell165, Cell078, Cell263, Cell112, Cell246, Cell250, Cell333, Cell208, Cell214, Cell270, Cell148, Cell289, Cell170, Cell011, Cell379, Cell369, Cell410, Cell311, Cell003, Cell224, Cell295, Cell156, Cell327, Cell232, Cell231, Cell355, Cell399, Cell199, Cell138, Cell010, Cell329, Cell396, Cell253, Cell310, Cell082, Cell261, Cell099, Cell145, Cell086, Cell323, Cell303, Cell376, Cell266, Cell050, Cell334, Cell312, Cell414, Cell049, Cell071, Cell236, Cell306, Cell180, Cell183, Cell282, Cell230, Cell080, Cell240, Cell009, Cell186, Cell014, Cell056, Cell061, Cell336, Cell130, Cell072, Cell351, Cell105, Cell268, Cell027, Cell340, Cell038, Cell116, Cell024, Cell326, Cell133, Cell413, Cell164, Cell135, Cell316, Cell383, Cell281, Cell274, Cell153, Cell128, Cell191, Cell104, Cell344, Cell415, Cell192, Cell216, Cell157, Cell245, Cell299, Cell171, Cell063, Cell032, Cell110, Cell052, Cell388, Cell097, Cell335, Cell248, Cell406, Cell029, Cell395, Cell322, Cell062, Cell039, Cell159, Cell258, Cell033, Cell255, Cell202, Cell353, Cell150, Cell296, Cell068, Cell304, Cell139, Cell356, Cell002, Cell229, Cell408, Cell394, Cell015, Cell346, Cell271, Cell013, Cell290, Cell008, Cell169, Cell368. Available: comparisons, & | !, %in%, is.na(), arithmetic, and grepl/startsWith/endsWith/substr/nchar/toupper/tolower/trimws. Filtering happens before scaling, so a Z-score describes only what is shown.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1703955">
#>             <label class="control-label" id="scores-column_filter-label" for="scores-column_filter">Column Filter</label>
#>             <input id="scores-column_filter" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1703955', 'tooltip', {'container': 'body', 'placement': 'bottom', 'trigger': 'hover', 'title': 'Keep only the matrix columns matching this expression, e.g. condition == &#39;Disease&#39;, or startsWith(column, &#39;Healthy&#39;). Leave blank to keep every column. Fields: column, cell, label, pruned, delta, cluster, sample. Available: comparisons, & | !, %in%, is.na(), arithmetic, and grepl/startsWith/endsWith/substr/nchar/toupper/tolower/trimws. Filtering happens before scaling, so a Z-score describes only what is shown.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Colors" id="tab-4041-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify7831406">
#>             <label class="control-label" for="scores-low_color">Low Color</label>
#>             <input id="scores-low_color" type="text" class="form-control shiny-colour-input" data-init-value="#440154" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7831406', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color for the lowest (or Min Value) end of the scale'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify309239">
#>             <label class="control-label" id="scores-min_value-label" for="scores-min_value">Min Value</label>
#>             <input id="scores-min_value" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify309239', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Value mapped to the Low Color (blank = the matrix minimum)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify7894203">
#>             <label class="control-label" for="scores-mid_color">Mid Color</label>
#>             <input id="scores-mid_color" type="text" class="form-control shiny-colour-input" data-init-value="#21908C" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7894203', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color for the midpoint of the scale'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1666037">
#>             <label class="control-label" id="scores-mid_value-label" for="scores-mid_value">Mid Value</label>
#>             <input id="scores-mid_value" type="number" class="shiny-input-number form-control" value="0.5" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1666037', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Value mapped to the Mid Color (blank = the midpoint between Min and Max Value; set to 0 to center a z-scored matrix)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify287126">
#>             <label class="control-label" for="scores-high_color">High Color</label>
#>             <input id="scores-high_color" type="text" class="form-control shiny-colour-input" data-init-value="#FDE725" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify287126', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color for the highest (or Max Value) end of the scale'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7859511">
#>             <label class="control-label" id="scores-max_value-label" for="scores-max_value">Max Value</label>
#>             <input id="scores-max_value" type="number" class="shiny-input-number form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7859511', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Value mapped to the High Color (blank = the matrix maximum)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8253078">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-reverse.palette" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Reverse Palette</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8253078', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Reverse the direction of the color scheme'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9652404">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_heatmap_legend" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Legend</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9652404', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the heatmap color legend'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3786412">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-border" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Border</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3786412', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Draw a border around the heatmap body'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Clustering" id="tab-4041-4">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1743864">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-cluster_rows" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Cluster Rows</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1743864', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Perform hierarchical clustering on rows'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6037504">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-cluster_columns" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Cluster Columns</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6037504', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Perform hierarchical clustering on columns'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify8054637">
#>             <label class="control-label" id="scores-clustering_distance_rows-label" for="scores-clustering_distance_rows">Row Distance</label>
#>             <div id="scores-clustering_distance_rows" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-clustering_distance_rows">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["euclidean","maximum","manhattan","canberra","binary","minkowski","pearson","spearman","kendall"],"value":["euclidean","maximum","manhattan","canberra","binary","minkowski","pearson","spearman","kendall"]}},"config":{"multiple":false,"search":false,"selectedValue":"euclidean","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8054637', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Distance metric for row clustering'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify366795">
#>             <label class="control-label" id="scores-clustering_distance_columns-label" for="scores-clustering_distance_columns">Column Distance</label>
#>             <div id="scores-clustering_distance_columns" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-clustering_distance_columns">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["euclidean","maximum","manhattan","canberra","binary","minkowski","pearson","spearman","kendall"],"value":["euclidean","maximum","manhattan","canberra","binary","minkowski","pearson","spearman","kendall"]}},"config":{"multiple":false,"search":false,"selectedValue":"euclidean","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify366795', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Distance metric for column clustering'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7329106">
#>             <label class="control-label" id="scores-clustering_method_rows-label" for="scores-clustering_method_rows">Row Method</label>
#>             <div id="scores-clustering_method_rows" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-clustering_method_rows">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["complete","average","single","ward.D","ward.D2","mcquitty","median","centroid"],"value":["complete","average","single","ward.D","ward.D2","mcquitty","median","centroid"]}},"config":{"multiple":false,"search":false,"selectedValue":"complete","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7329106', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Linkage method for row clustering'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify2152727">
#>             <label class="control-label" id="scores-clustering_method_columns-label" for="scores-clustering_method_columns">Column Method</label>
#>             <div id="scores-clustering_method_columns" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-clustering_method_columns">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["complete","average","single","ward.D","ward.D2","mcquitty","median","centroid"],"value":["complete","average","single","ward.D","ward.D2","mcquitty","median","centroid"]}},"config":{"multiple":false,"search":false,"selectedValue":"complete","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2152727', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Linkage method for column clustering'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify160032">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_row_dend" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Row Dendrogram</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify160032', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the row dendrogram'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1286026">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_column_dend" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Show Column Dendrogram</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1286026', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the column dendrogram'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify6860631">
#>             <label class="control-label" id="scores-row_split_by-label" for="scores-row_split_by">Row Split Method</label>
#>             <div id="scores-row_split_by" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-row_split_by">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["None","K-means","Hierarchical","Annotation"],"value":["None","K-means","Hierarchical","Annotation"]}},"config":{"multiple":false,"search":false,"selectedValue":"None","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6860631', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How to split rows into groups: k-means, or hierarchical (cutting the row dendrogram)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6419413">
#>             <label class="control-label" id="scores-row_split_n-label" for="scores-row_split_n">Row Groups</label>
#>             <input id="scores-row_split_n" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="2" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6419413', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Number of row groups (used when Row Split Method is &#39;K-means&#39; or &#39;Hierarchical&#39;)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3273385">
#>             <label class="control-label" id="scores-row_split_cols-label" for="scores-row_split_cols">Row Split Columns</label>
#>             <div id="scores-row_split_cols" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="scores-row_split_cols">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["cells.assigned"],"value":["cells.assigned"]}},"config":{"multiple":true,"search":false,"selectedValue":[],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3273385', 'tooltip', {'container': 'body', 'placement': 'bottom', 'trigger': 'hover', 'title': 'Columns whose values group the rows (used when Row Split Method is &#39;Annotation&#39;). Several columns give nested slices, one per observed combination.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3874820">
#>             <label class="control-label" id="scores-column_split_by-label" for="scores-column_split_by">Column Split Method</label>
#>             <div id="scores-column_split_by" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-column_split_by">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["None","K-means","Hierarchical","Annotation"],"value":["None","K-means","Hierarchical","Annotation"]}},"config":{"multiple":false,"search":false,"selectedValue":"None","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3874820', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How to split columns into groups: k-means, or hierarchical (cutting the column dendrogram)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7075004">
#>             <label class="control-label" id="scores-column_split_n-label" for="scores-column_split_n">Column Groups</label>
#>             <input id="scores-column_split_n" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="2" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7075004', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Number of column groups (used when Column Split Method is &#39;K-means&#39; or &#39;Hierarchical&#39;)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify6976554">
#>             <label class="control-label" id="scores-column_split_cols-label" for="scores-column_split_cols">Column Split Columns</label>
#>             <div id="scores-column_split_cols" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="scores-column_split_cols">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["label","pruned","delta","cluster","sample"],"value":["label","pruned","delta","cluster","sample"]}},"config":{"multiple":true,"search":false,"selectedValue":[],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6976554', 'tooltip', {'container': 'body', 'placement': 'bottom', 'trigger': 'hover', 'title': 'Columns of the sample-metadata table whose values group the heatmap columns (used when Column Split Method is &#39;Annotation&#39;). Several give nested slices.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9256567">
#>             <label class="control-label" id="scores-row_gap-label" for="scores-row_gap">Row Gap (mm)</label>
#>             <input id="scores-row_gap" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9256567', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Gap between row slices in millimeters (used when Row Split Method is not &#39;None&#39;)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4590177">
#>             <label class="control-label" id="scores-column_gap-label" for="scores-column_gap">Column Gap (mm)</label>
#>             <input id="scores-column_gap" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4590177', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Gap between column slices in millimeters (used when Column Split Method is not &#39;None&#39;)'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Labels" id="tab-4041-5">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify5959542">
#>             <label class="control-label" id="scores-row_title-label" for="scores-row_title">Row Title</label>
#>             <input id="scores-row_title" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5959542', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Title placed alongside the rows'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1650110">
#>             <label class="control-label" id="scores-column_title-label" for="scores-column_title">Column Title</label>
#>             <input id="scores-column_title" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1650110', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Title placed alongside the columns'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify5669098">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_row_slice_titles" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Row Slice Titles</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5669098', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Title each row slice with its group name when the rows are split. Ignored if Row Title is set, which replaces the group names (use %s in it for each group&#39;s name).'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8980773">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_column_slice_titles" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Column Slice Titles</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8980773', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Title each column slice with its group name when the columns are split. Ignored if Column Title is set, which replaces the group names (use %s in it for each group&#39;s name).'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify5944723">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_row_names" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Row Names</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5944723', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show row names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8316899">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="scores-show_column_names" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Show Column Names</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8316899', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show column names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify5934084">
#>             <label class="control-label" id="scores-row_names_side-label" for="scores-row_names_side">Row Names Side</label>
#>             <div id="scores-row_names_side" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-row_names_side">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["right","left"],"value":["right","left"]}},"config":{"multiple":false,"search":false,"selectedValue":"right","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5934084', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Which side to place row names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7789706">
#>             <label class="control-label" id="scores-column_names_side-label" for="scores-column_names_side">Column Names Side</label>
#>             <div id="scores-column_names_side" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-column_names_side">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["bottom","top"],"value":["bottom","top"]}},"config":{"multiple":false,"search":false,"selectedValue":"bottom","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7789706', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Which side to place column names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3977717">
#>             <label class="control-label" id="scores-column_names_rot-label" for="scores-column_names_rot">Column Name Rotation</label>
#>             <input id="scores-column_names_rot" type="number" class="shiny-input-number form-control" value="90" data-update-on="change" step="15"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3977717', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Rotation angle for column names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8498827">
#>             <label class="control-label" id="scores-row_names_fontsize-label" for="scores-row_names_fontsize">Row Name Size</label>
#>             <input id="scores-row_names_fontsize" type="number" class="shiny-input-number form-control" value="10" data-update-on="change" min="1" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8498827', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size for row names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7418456">
#>             <label class="control-label" id="scores-column_names_fontsize-label" for="scores-column_names_fontsize">Column Name Size</label>
#>             <input id="scores-column_names_fontsize" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="1" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7418456', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size for column names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3177902">
#>             <label class="control-label" id="scores-title_fontsize-label" for="scores-title_fontsize">Title Size</label>
#>             <input id="scores-title_fontsize" type="number" class="shiny-input-number form-control" value="13.2" data-update-on="change" min="1" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3177902', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size for row and column titles'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Annotations" id="tab-4041-6">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="multi-dynamic-input shiny-input-container form-group " id="scores-row_annotations" data-keys="[&quot;column&quot;,&quot;side&quot;,&quot;label_side&quot;,&quot;label_size&quot;,&quot;show_legend&quot;]" data-initial="[]" data-input-id="scores-row_annotations" data-row-prefix="row annotations">
#>             <div class="mdi-top">
#>               <label class="control-label" for="scores-row_annotations">Row Annotations</label>
#>               <button type="button" class="mdi-add btn btn-default btn-sm">+ Add</button>
#>             </div>
#>             <div class="mdi-rows"></div>
#>             <template class="mdi-row-template">
#>               <div class="mdi-row">
#>                 <div class="mdi-fields">
#>                   <div class="mdi-field" data-key="column" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-row_annotations-__ROWIDX__-column-label" for="scores-row_annotations-__ROWIDX__-column">Column</label>
#>                       <div>
#>                         <select id="scores-row_annotations-__ROWIDX__-column" class="shiny-input-select"><option value="cells.assigned" selected>cells.assigned</option></select>
#>                         <script type="application/json" data-for="scores-row_annotations-__ROWIDX__-column" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="side" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-row_annotations-__ROWIDX__-side-label" for="scores-row_annotations-__ROWIDX__-side">Side</label>
#>                       <div>
#>                         <select id="scores-row_annotations-__ROWIDX__-side" class="shiny-input-select"><option value="Left" selected>Left</option>
#> <option value="Right">Right</option></select>
#>                         <script type="application/json" data-for="scores-row_annotations-__ROWIDX__-side" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="label_side" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-row_annotations-__ROWIDX__-label_side-label" for="scores-row_annotations-__ROWIDX__-label_side">Label Side</label>
#>                       <div>
#>                         <select id="scores-row_annotations-__ROWIDX__-label_side" class="shiny-input-select"><option value="Bottom" selected>Bottom</option>
#> <option value="Top">Top</option></select>
#>                         <script type="application/json" data-for="scores-row_annotations-__ROWIDX__-label_side" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="label_size" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-row_annotations-__ROWIDX__-label_size-label" for="scores-row_annotations-__ROWIDX__-label_size">Label Size</label>
#>                       <input id="scores-row_annotations-__ROWIDX__-label_size" type="number" class="shiny-input-number form-control" value="10" data-update-on="change" min="1" step="0.5"/>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="show_legend" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <div class="checkbox">
#>                         <label>
#>                           <input id="scores-row_annotations-__ROWIDX__-show_legend" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                           <span>Show Legend</span>
#>                         </label>
#>                       </div>
#>                     </div>
#>                   </div>
#>                 </div>
#>                 <button type="button" class="mdi-delete" title="Delete this row" aria-label="Delete this row">&times;</button>
#>               </div>
#>             </template>
#>           </div>
#>           <div id="scores-row_annotation_colors_ui" class="shiny-html-output"></div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify1116803">
#>             <label class="control-label" id="scores-column_key-label" for="scores-column_key">Column Key</label>
#>             <div id="scores-column_key" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="scores-column_key">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["cell","label","pruned","delta","cluster","sample"],"value":["cell","label","pruned","delta","cluster","sample"]}},"config":{"multiple":false,"search":false,"selectedValue":"cell","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1116803', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Column in the column-annotation table that matches the heatmap&#39;s sample column names'})}, 500)});</script>
#>           <div class="multi-dynamic-input shiny-input-container form-group " id="scores-column_annotations" data-keys="[&quot;column&quot;,&quot;side&quot;,&quot;label_side&quot;,&quot;label_size&quot;,&quot;show_legend&quot;]" data-initial="[{&quot;fields&quot;:[{&quot;key&quot;:&quot;column&quot;,&quot;value&quot;:&quot;label&quot;},{&quot;key&quot;:&quot;side&quot;,&quot;value&quot;:&quot;Top&quot;},{&quot;key&quot;:&quot;label_side&quot;,&quot;value&quot;:&quot;Right&quot;},{&quot;key&quot;:&quot;label_size&quot;,&quot;value&quot;:10},{&quot;key&quot;:&quot;show_legend&quot;,&quot;value&quot;:true}]},{&quot;fields&quot;:[{&quot;key&quot;:&quot;column&quot;,&quot;value&quot;:&quot;delta&quot;},{&quot;key&quot;:&quot;side&quot;,&quot;value&quot;:&quot;Top&quot;},{&quot;key&quot;:&quot;label_side&quot;,&quot;value&quot;:&quot;Right&quot;},{&quot;key&quot;:&quot;label_size&quot;,&quot;value&quot;:10},{&quot;key&quot;:&quot;show_legend&quot;,&quot;value&quot;:true}]},{&quot;fields&quot;:[{&quot;key&quot;:&quot;column&quot;,&quot;value&quot;:&quot;pruned&quot;},{&quot;key&quot;:&quot;side&quot;,&quot;value&quot;:&quot;Top&quot;},{&quot;key&quot;:&quot;label_side&quot;,&quot;value&quot;:&quot;Right&quot;},{&quot;key&quot;:&quot;label_size&quot;,&quot;value&quot;:10},{&quot;key&quot;:&quot;show_legend&quot;,&quot;value&quot;:true}]}]" data-input-id="scores-column_annotations" data-row-prefix="column annotations">
#>             <div class="mdi-top">
#>               <label class="control-label" for="scores-column_annotations">Column Annotations</label>
#>               <button type="button" class="mdi-add btn btn-default btn-sm">+ Add</button>
#>             </div>
#>             <div class="mdi-rows"></div>
#>             <template class="mdi-row-template">
#>               <div class="mdi-row">
#>                 <div class="mdi-fields">
#>                   <div class="mdi-field" data-key="column" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-column_annotations-__ROWIDX__-column-label" for="scores-column_annotations-__ROWIDX__-column">Column</label>
#>                       <div>
#>                         <select id="scores-column_annotations-__ROWIDX__-column" class="shiny-input-select"><option value="label" selected>label</option>
#> <option value="pruned">pruned</option>
#> <option value="delta">delta</option>
#> <option value="cluster">cluster</option>
#> <option value="sample">sample</option></select>
#>                         <script type="application/json" data-for="scores-column_annotations-__ROWIDX__-column" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="side" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-column_annotations-__ROWIDX__-side-label" for="scores-column_annotations-__ROWIDX__-side">Side</label>
#>                       <div>
#>                         <select id="scores-column_annotations-__ROWIDX__-side" class="shiny-input-select"><option value="Top" selected>Top</option>
#> <option value="Bottom">Bottom</option></select>
#>                         <script type="application/json" data-for="scores-column_annotations-__ROWIDX__-side" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="label_side" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-column_annotations-__ROWIDX__-label_side-label" for="scores-column_annotations-__ROWIDX__-label_side">Label Side</label>
#>                       <div>
#>                         <select id="scores-column_annotations-__ROWIDX__-label_side" class="shiny-input-select"><option value="Right" selected>Right</option>
#> <option value="Left">Left</option></select>
#>                         <script type="application/json" data-for="scores-column_annotations-__ROWIDX__-label_side" data-nonempty="">{"plugins":["selectize-plugin-a11y"]}</script>
#>                       </div>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="label_size" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <label class="control-label" id="scores-column_annotations-__ROWIDX__-label_size-label" for="scores-column_annotations-__ROWIDX__-label_size">Label Size</label>
#>                       <input id="scores-column_annotations-__ROWIDX__-label_size" type="number" class="shiny-input-number form-control" value="10" data-update-on="change" min="1" step="0.5"/>
#>                     </div>
#>                   </div>
#>                   <div class="mdi-field" data-key="show_legend" style="flex: 1 1 calc(50% - 8px); min-width: 120px;">
#>                     <div class="form-group shiny-input-container">
#>                       <div class="checkbox">
#>                         <label>
#>                           <input id="scores-column_annotations-__ROWIDX__-show_legend" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                           <span>Show Legend</span>
#>                         </label>
#>                       </div>
#>                     </div>
#>                   </div>
#>                 </div>
#>                 <button type="button" class="mdi-delete" title="Delete this row" aria-label="Delete this row">&times;</button>
#>               </div>
#>             </template>
#>           </div>
#>           <div id="scores-column_annotation_colors_ui" class="shiny-html-output"></div>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="scores-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="scores-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="scores-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="scores-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="scores-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="scores-" download href="" id="scores-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('scores-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
