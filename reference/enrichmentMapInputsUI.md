# Input UI components for the enrichmentMap module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`enrichmentMapServer()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapServer.md)
and
[`enrichmentMapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapOutputUI.md)
functions.

## Usage

``` r
enrichmentMapInputsUI(
  id,
  data,
  defaults = NULL,
  title = "Enrichment Map Settings",
  columns = 2
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A data frame with one row per term and a column of its genes; see
  [`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md).

- defaults:

  A named list of default values for the inputs.

- title:

  An optional title for the UI grid.

- columns:

  Number of columns for the UI grid.

## Value

A Shiny tagList containing the UI elements

## Details

The module draws
[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md):
enriched terms joined where they share genes, coloured by cluster,
p-value, enrichment score or group.

## Plot parameters and defaults

The following parameters can be accessed via UI inputs and/or the
`defaults` argument:

- `n.terms` - Most significant terms shown (default: 30)

- `similarity` - `"jaccard"` or `"overlap"` (default: `"jaccard"`)

- `min.similarity` - Similarity from which terms are joined (default:
  0.2)

- `color.by` - `"cluster"`, `"p"`, `"score"` (with an `NES` or similar
  column) or `"group"` (with a `Cluster` or similar column) (default:
  `"cluster"`)

- `label` - `"clusters"`, `"all"` or `"none"` (default: `"clusters"`)

- `layout` - `"kk"`, `"fr"` or `"circle"` (default: `"kk"`)

- `node.size` - Diameter of the largest node (default: 40)

- `label.size` - Label font size (default: 11)

- `low.color`, `mid.color`, `high.color` - Colours of the scores and
  p-values (defaults: `"#2166AC"`, `"#F7F7F7"`, `"#B2182B"`)

- `edge.color` - Edge colour (default: `"#B8B8B8"`)

- `palette.colours` - Named cluster or group colours (multiColorPicker)

The Legend and Plotly tabs carry the shared VizModules inputs. A network
has no axes, so there are no Axes or Lines tabs.

## See also

[`enrichmentMap()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMap.md),
[`enrichmentMapOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapOutputUI.md),
[`enrichmentMapServer()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapServer.md),
[`enrichmentMapApp()`](https://j-andrews7.github.io/sciVizModules/reference/enrichmentMapApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_ora)
enrichmentMapInputsUI("map", example_ora)
#> <h3>Enrichment Map Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="map-enrichmentMapTabsetPanel" data-tabsetid="2538">
#>     <li class="active">
#>       <a href="#tab-2538-1" data-toggle="tab" data-bs-toggle="tab" data-value="Data">Data</a>
#>     </li>
#>     <li>
#>       <a href="#tab-2538-2" data-toggle="tab" data-bs-toggle="tab" data-value="Aesthetics">Aesthetics</a>
#>     </li>
#>     <li>
#>       <a href="#tab-2538-3" data-toggle="tab" data-bs-toggle="tab" data-value="Legend">Legend</a>
#>     </li>
#>     <li>
#>       <a href="#tab-2538-4" data-toggle="tab" data-bs-toggle="tab" data-value="Plotly">Plotly</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="2538">
#>     <div class="tab-pane active" data-value="Data" id="tab-2538-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3414740">
#>             <label class="control-label" id="map-n.terms-label" for="map-n.terms">Terms</label>
#>             <input id="map-n.terms" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="2" max="500" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3414740', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The most significant terms are shown.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9852532">
#>             <label class="control-label" id="map-similarity-label" for="map-similarity">Similarity</label>
#>             <div id="map-similarity" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-similarity">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Jaccard index","Overlap coefficient"],"value":["jaccard","overlap"]}},"config":{"multiple":false,"search":false,"selectedValue":"jaccard","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9852532', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Shared genes over the genes in either term, or over the smaller term&#39;s.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3120794">
#>             <label class="control-label" id="map-min.similarity-label" for="map-min.similarity">Minimum Similarity</label>
#>             <input id="map-min.similarity" type="number" class="shiny-input-number form-control" value="0.2" data-update-on="change" min="0.01" max="1" step="0.05"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3120794', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Terms at least this similar are joined.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify244161">
#>             <label class="control-label" id="map-color.by-label" for="map-color.by">Color By</label>
#>             <div id="map-color.by" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-color.by">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Cluster","-log10 p.adjust","Cluster"],"value":["cluster","p","group"]}},"config":{"multiple":false,"search":false,"selectedValue":"cluster","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify244161', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'What the nodes&#39; colours show.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify6250">
#>             <label class="control-label" id="map-label-label" for="map-label">Labels</label>
#>             <div id="map-label" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-label">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Clusters' top terms","All terms","None"],"value":["clusters","all","none"]}},"config":{"multiple":false,"search":false,"selectedValue":"clusters","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6250', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Which terms are named. Hover over a node for the others.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify8350497">
#>             <label class="control-label" id="map-layout-label" for="map-layout">Layout</label>
#>             <div id="map-layout" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-layout">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Kamada-Kawai","Fruchterman-Reingold","Circle"],"value":["kk","fr","circle"]}},"config":{"multiple":false,"search":false,"selectedValue":"kk","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8350497', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How the nodes are placed.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Aesthetics" id="tab-2538-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div id="map-palette.selection" class="shiny-html-output"></div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6417624">
#>             <label class="control-label" id="map-node.size-label" for="map-node.size">Largest Node</label>
#>             <input id="map-node.size" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="6" max="150" step="2"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6417624', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Diameter of the largest term&#39;s node, in pixels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify431810">
#>             <label class="control-label" id="map-label.size-label" for="map-label.size">Label Size</label>
#>             <input id="map-label.size" type="number" class="shiny-input-number form-control" value="11" data-update-on="change" min="1" max="40" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify431810', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify4142621">
#>             <label class="control-label" for="map-low.color">Low Color</label>
#>             <input id="map-low.color" type="text" class="form-control shiny-colour-input" data-init-value="#2166AC" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4142621', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of the most negative score.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify9477230">
#>             <label class="control-label" for="map-mid.color">Middle Color</label>
#>             <input id="map-mid.color" type="text" class="form-control shiny-colour-input" data-init-value="#F7F7F7" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9477230', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of a score of zero, or of the least significant term.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify2518656">
#>             <label class="control-label" for="map-high.color">High Color</label>
#>             <input id="map-high.color" type="text" class="form-control shiny-colour-input" data-init-value="#B2182B" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2518656', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of the most positive score, or of the most significant term.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify5314231">
#>             <label class="control-label" for="map-edge.color">Line Color</label>
#>             <input id="map-edge.color" type="text" class="form-control shiny-colour-input" data-init-value="#B8B8B8" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5314231', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of the lines.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Legend" id="tab-2538-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify5156522">
#>             <div class="material-switch">
#>               <label for="map-legend.show" style="padding-right: 10px;">Show Legend</label>
#>               <input id="map-legend.show" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="map-legend.show"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5156522', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the legend. Turning it off also hides colorbars and any point size legend.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3560073">
#>             <label class="control-label" id="map-legend.font.family-label" for="map-legend.font.family">Legend Font</label>
#>             <div id="map-legend.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-legend.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3560073', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font family of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify6693865">
#>             <label class="control-label" for="map-legend.font.color">Legend Font Color</label>
#>             <input id="map-legend.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6693865', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font color of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1990088">
#>             <label class="control-label" id="map-legend.title.size-label" for="map-legend.title.size">Legend Title Size</label>
#>             <input id="map-legend.title.size" type="number" class="shiny-input-number form-control" value="14" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1990088', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend title.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2295467">
#>             <label class="control-label" id="map-legend.text.size-label" for="map-legend.text.size">Legend Text Size</label>
#>             <input id="map-legend.text.size" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2295467', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend entry labels.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Plotly" id="tab-2538-4">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="map-download.format-label" for="map-download.format">Download Format</label>
#>             <div id="map-download.format" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="map-download.format">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["svg","png","jpeg","webp"],"value":["svg","png","jpeg","webp"]}},"config":{"multiple":false,"search":false,"selectedValue":"svg","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify906674">
#>             <label class="control-label" id="map-margin.t-label" for="map-margin.t">Margin Top</label>
#>             <input id="map-margin.t" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify906674', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum top margin of the plot in pixels; it grows to fit the plot title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3376751">
#>             <label class="control-label" id="map-margin.b-label" for="map-margin.b">Margin Bottom</label>
#>             <input id="map-margin.b" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3376751', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum bottom margin of the plot in pixels; it grows to fit the X axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9649482">
#>             <label class="control-label" id="map-margin.l-label" for="map-margin.l">Margin Left</label>
#>             <input id="map-margin.l" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9649482', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum left margin of the plot in pixels; it grows to fit the Y axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2554976">
#>             <label class="control-label" id="map-margin.r-label" for="map-margin.r">Margin Right</label>
#>             <input id="map-margin.r" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2554976', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum right margin of the plot in pixels; it grows to fit the size legend'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="map-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="map-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="map-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="map-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="map-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="map-" download href="" id="map-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('map-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
