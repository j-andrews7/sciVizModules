# Input UI components for the taxonomySunburst module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`taxonomySunburstServer()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstServer.md)
and
[`taxonomySunburstOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstOutputUI.md)
functions.

## Usage

``` r
taxonomySunburstInputsUI(
  id,
  data,
  defaults = NULL,
  title = "Taxonomy Settings",
  columns = 2
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A data frame from
  [`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md).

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
[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md):
one sample's reads placed in the taxonomy by Kraken 2, as a sunburst,
icicle or treemap that zooms on a click. It has no x or y axis, so there
are no Axes or Lines tabs, and its labels are its legend. To compare
many samples, pass the same table to
[`taxaAbundanceBarInputsUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarInputsUI.md).

## Plot parameters and defaults

The following parameters can be accessed via UI inputs and/or the
`defaults` argument:

- `sample` - Sample drawn (default: the first)

- `type` - `"sunburst"`, `"icicle"` or `"treemap"` (default:
  `"sunburst"`)

- `min.percent` - Smallest share of the reads drawn, in percent
  (default: 0.1)

- `max.depth` - Levels shown at once (default: blank, all of them)

- `color.rank` - Rank that sets the colours, as Kraken's code (default:
  `"P"`, phylum)

- `main.ranks` - Draw the main ranks only (default: TRUE)

- `unclassified` - Include unclassified reads (default: TRUE)

- `palette.colours` - Named taxon colours (multiColorPicker)

The Plotly tab carries the shared VizModules inputs.

## See also

[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md),
[`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md),
[`taxonomySunburstOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstOutputUI.md),
[`taxonomySunburstServer()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstServer.md),
[`taxonomySunburstApp()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburstApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
reads <- read_kraken_report(system.file("extdata", "example_kraken_before.txt.gz",
    package = "sciVizModules"))
taxonomySunburstInputsUI("taxonomy", reads)
#> <h3>Taxonomy Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="taxonomy-taxonomySunburstTabsetPanel" data-tabsetid="2540">
#>     <li class="active">
#>       <a href="#tab-2540-1" data-toggle="tab" data-bs-toggle="tab" data-value="Data">Data</a>
#>     </li>
#>     <li>
#>       <a href="#tab-2540-2" data-toggle="tab" data-bs-toggle="tab" data-value="Aesthetics">Aesthetics</a>
#>     </li>
#>     <li>
#>       <a href="#tab-2540-3" data-toggle="tab" data-bs-toggle="tab" data-value="Plotly">Plotly</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="2540">
#>     <div class="tab-pane active" data-value="Data" id="tab-2540-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify700828">
#>             <label class="control-label" id="taxonomy-sample-label" for="taxonomy-sample">Sample</label>
#>             <div id="taxonomy-sample" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="taxonomy-sample">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["example_kraken_before"],"value":["example_kraken_before"]}},"config":{"multiple":false,"search":false,"selectedValue":"example_kraken_before","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify700828', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The sample drawn.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify8294299">
#>             <label class="control-label" id="taxonomy-type-label" for="taxonomy-type">Layout</label>
#>             <div id="taxonomy-type" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="taxonomy-type">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Sunburst","Icicle","Treemap"],"value":["sunburst","icicle","treemap"]}},"config":{"multiple":false,"search":false,"selectedValue":"sunburst","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8294299', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How the taxonomy is laid out. Each zooms in on a click.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify658845">
#>             <label class="control-label" id="taxonomy-min.percent-label" for="taxonomy-min.percent">Minimum Percent</label>
#>             <input id="taxonomy-min.percent" type="number" class="shiny-input-number form-control" value="0.1" data-update-on="change" min="0" max="100" step="0.1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify658845', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Taxa with a smaller share of the sample&#39;s reads are left out.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3358841">
#>             <label class="control-label" id="taxonomy-max.depth-label" for="taxonomy-max.depth">Levels Shown</label>
#>             <input id="taxonomy-max.depth" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="2" max="30" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3358841', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Levels shown at once. Blank shows them all; with fewer, zoom in to see the rest.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify7203460">
#>             <div class="material-switch">
#>               <label for="taxonomy-main.ranks" style="padding-right: 10px;">Main Ranks Only</label>
#>               <input id="taxonomy-main.ranks" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="taxonomy-main.ranks"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7203460', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Leave out the levels between the main taxonomic ranks.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify37245">
#>             <div class="material-switch">
#>               <label for="taxonomy-unclassified" style="padding-right: 10px;">Unclassified Reads</label>
#>               <input id="taxonomy-unclassified" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="taxonomy-unclassified"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify37245', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Include the reads Kraken could not classify, in the plot and the percentages.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Aesthetics" id="tab-2540-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify290804">
#>             <label class="control-label" id="taxonomy-color.rank-label" for="taxonomy-color.rank">Color By Rank</label>
#>             <div id="taxonomy-color.rank" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="taxonomy-color.rank">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Domain","Kingdom","Phylum","Class","Order","Family","Genus","Species"],"value":["D","K","P","C","O","F","G","S"]}},"config":{"multiple":false,"search":false,"selectedValue":"P","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify290804', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The rank whose taxa set the colours. Lower taxa take a lighter shade.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div id="taxonomy-palette.selection" class="shiny-html-output"></div>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Plotly" id="tab-2540-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="taxonomy-download.format-label" for="taxonomy-download.format">Download Format</label>
#>             <div id="taxonomy-download.format" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="taxonomy-download.format">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["svg","png","jpeg","webp"],"value":["svg","png","jpeg","webp"]}},"config":{"multiple":false,"search":false,"selectedValue":"svg","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7919969">
#>             <label class="control-label" id="taxonomy-margin.t-label" for="taxonomy-margin.t">Margin Top</label>
#>             <input id="taxonomy-margin.t" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7919969', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum top margin of the plot in pixels; it grows to fit the plot title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8671043">
#>             <label class="control-label" id="taxonomy-margin.b-label" for="taxonomy-margin.b">Margin Bottom</label>
#>             <input id="taxonomy-margin.b" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8671043', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum bottom margin of the plot in pixels; it grows to fit the X axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3119569">
#>             <label class="control-label" id="taxonomy-margin.l-label" for="taxonomy-margin.l">Margin Left</label>
#>             <input id="taxonomy-margin.l" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3119569', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum left margin of the plot in pixels; it grows to fit the Y axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3216311">
#>             <label class="control-label" id="taxonomy-margin.r-label" for="taxonomy-margin.r">Margin Right</label>
#>             <input id="taxonomy-margin.r" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3216311', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum right margin of the plot in pixels; it grows to fit the size legend'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="taxonomy-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="taxonomy-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="taxonomy-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="taxonomy-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="taxonomy-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="taxonomy-" download href="" id="taxonomy-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('taxonomy-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
