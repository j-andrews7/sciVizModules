# Input UI components for the geneConceptNetwork module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`geneConceptNetworkServer()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkServer.md)
and
[`geneConceptNetworkOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkOutputUI.md)
functions.

## Usage

``` r
geneConceptNetworkInputsUI(
  id,
  data,
  defaults = NULL,
  title = "Gene-Concept Network Settings",
  columns = 2
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A clusterProfiler result or a data frame of enriched terms, as
  [`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md)
  takes it, or a list of that as `enrichment` and a named numeric vector
  as `fold.changes`.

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
[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md):
enriched terms joined to their genes, which are coloured by fold change.

## Plot parameters and defaults

The following parameters can be accessed via UI inputs and/or the
`defaults` argument:

- `terms` - Terms shown, by name (default: none, the most significant)

- `n.terms` - How many when `terms` is empty (default: 5)

- `label.genes` - `"auto"`, `"all"`, `"shared"` or `"none"` (default:
  `"auto"`)

- `label.terms` - Write the terms' names in the network (default: TRUE)

- `layout` - `"kk"`, `"fr"` or `"circle"` (default: `"kk"`)

- `gene.size` - Diameter of the genes' nodes (default: 11)

- `label.size` - Label font size (default: 10)

- `low.color`, `mid.color`, `high.color` - Colours of negative, zero and
  positive fold changes (defaults: `"#2166AC"`, `"#F7F7F7"`,
  `"#B2182B"`)

- `fold.limit` - Fold change drawn in the full colour (default: blank,
  the largest)

- `gene.color` - Colour of genes without a fold change (default:
  `"#B0B0B0"`)

- `palette.colours` - Named term colours (multiColorPicker)

The Legend and Plotly tabs carry the shared VizModules inputs. A network
has no axes, so there are no Axes or Lines tabs.

## See also

[`geneConceptNetwork()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetwork.md),
[`geneConceptNetworkOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkOutputUI.md),
[`geneConceptNetworkServer()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkServer.md),
[`geneConceptNetworkApp()`](https://j-andrews7.github.io/sciVizModules/reference/geneConceptNetworkApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_ora)
geneConceptNetworkInputsUI("cnet", example_ora)
#> <h3>Gene-Concept Network Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="cnet-geneConceptNetworkTabsetPanel" data-tabsetid="3710">
#>     <li class="active">
#>       <a href="#tab-3710-1" data-toggle="tab" data-bs-toggle="tab" data-value="Data">Data</a>
#>     </li>
#>     <li>
#>       <a href="#tab-3710-2" data-toggle="tab" data-bs-toggle="tab" data-value="Aesthetics">Aesthetics</a>
#>     </li>
#>     <li>
#>       <a href="#tab-3710-3" data-toggle="tab" data-bs-toggle="tab" data-value="Legend">Legend</a>
#>     </li>
#>     <li>
#>       <a href="#tab-3710-4" data-toggle="tab" data-bs-toggle="tab" data-value="Plotly">Plotly</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="3710">
#>     <div class="tab-pane active" data-value="Data" id="tab-3710-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3420247">
#>             <label class="control-label" id="cnet-terms-label" for="cnet-terms">Terms</label>
#>             <div id="cnet-terms" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="cnet-terms">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["axon guidance","neuron projection guidance","axonogenesis","regulation of metal ion transport","regulation of monoatomic ion transport","extracellular matrix organization","extracellular structure organization","external encapsulating structure organization","endocrine process","muscle adaptation","chemotaxis","taxis","cardiac muscle hypertrophy","regulation of epithelial cell proliferation","positive regulation of cell development","epithelial cell proliferation","striated muscle hypertrophy","sprouting angiogenesis","muscle hypertrophy","positive regulation of nervous system development","negative regulation of epithelial cell proliferation","blood circulation","developmental growth","leukocyte migration","cell migration involved in sprouting angiogenesis","endocrine hormone secretion","negative regulation of cell migration","positive regulation of monoatomic ion transport","regulation of muscle adaptation","cellular response to glucocorticoid stimulus","developmental growth involved in morphogenesis","negative regulation of cell motility","regulation of nervous system development","gland development","regulation of gliogenesis","regulation of positive chemotaxis","positive regulation of positive chemotaxis","positive regulation of neurogenesis","bone remodeling","artery development","positive regulation of gliogenesis","urogenital system development","chordate embryonic development","negative regulation of locomotion","blood vessel endothelial cell proliferation involved in sprouting angiogenesis","regulation of transmembrane transport","regulation of leukocyte migration","heart contraction","biomineral tissue development","regulation of glial cell differentiation","autonomic nervous system development","regulation of oligodendrocyte differentiation","regulation of neurogenesis","mammary gland development","regulation of organic acid transport","striated muscle adaptation","peroxisome proliferator activated receptor signaling pathway","cellular response to corticosteroid stimulus","regulation of blood pressure","regulation of actin filament-based process","regulation of endothelial cell proliferation","amino acid catabolic process","regulation of extracellular matrix organization","D-glucose transmembrane transport","regulation of D-glucose transmembrane transport","muscle hypertrophy in response to stress","cardiac muscle adaptation","cardiac muscle hypertrophy in response to stress","negative regulation of organic acid transport","positive regulation of hormone secretion","glomerulus development","modified amino acid transport","regulation of peroxisome proliferator activated receptor signaling pathway"],"value":["axon guidance","neuron projection guidance","axonogenesis","regulation of metal ion transport","regulation of monoatomic ion transport","extracellular matrix organization","extracellular structure organization","external encapsulating structure organization","endocrine process","muscle adaptation","chemotaxis","taxis","cardiac muscle hypertrophy","regulation of epithelial cell proliferation","positive regulation of cell development","epithelial cell proliferation","striated muscle hypertrophy","sprouting angiogenesis","muscle hypertrophy","positive regulation of nervous system development","negative regulation of epithelial cell proliferation","blood circulation","developmental growth","leukocyte migration","cell migration involved in sprouting angiogenesis","endocrine hormone secretion","negative regulation of cell migration","positive regulation of monoatomic ion transport","regulation of muscle adaptation","cellular response to glucocorticoid stimulus","developmental growth involved in morphogenesis","negative regulation of cell motility","regulation of nervous system development","gland development","regulation of gliogenesis","regulation of positive chemotaxis","positive regulation of positive chemotaxis","positive regulation of neurogenesis","bone remodeling","artery development","positive regulation of gliogenesis","urogenital system development","chordate embryonic development","negative regulation of locomotion","blood vessel endothelial cell proliferation involved in sprouting angiogenesis","regulation of transmembrane transport","regulation of leukocyte migration","heart contraction","biomineral tissue development","regulation of glial cell differentiation","autonomic nervous system development","regulation of oligodendrocyte differentiation","regulation of neurogenesis","mammary gland development","regulation of organic acid transport","striated muscle adaptation","peroxisome proliferator activated receptor signaling pathway","cellular response to corticosteroid stimulus","regulation of blood pressure","regulation of actin filament-based process","regulation of endothelial cell proliferation","amino acid catabolic process","regulation of extracellular matrix organization","D-glucose transmembrane transport","regulation of D-glucose transmembrane transport","muscle hypertrophy in response to stress","cardiac muscle adaptation","cardiac muscle hypertrophy in response to stress","negative regulation of organic acid transport","positive regulation of hormone secretion","glomerulus development","modified amino acid transport","regulation of peroxisome proliferator activated receptor signaling pathway"]}},"config":{"multiple":true,"search":true,"selectedValue":[],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3420247', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The terms shown. With none chosen, the most significant are.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify59394">
#>             <label class="control-label" id="cnet-n.terms-label" for="cnet-n.terms">Top Terms</label>
#>             <input id="cnet-n.terms" type="number" class="shiny-input-number form-control" value="5" data-update-on="change" min="1" max="50" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify59394', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How many of the most significant terms are shown when none are chosen.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify8098470">
#>             <label class="control-label" id="cnet-label.genes-label" for="cnet-label.genes">Gene Labels</label>
#>             <div id="cnet-label.genes" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="cnet-label.genes">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Automatic","All","In several terms","None"],"value":["auto","all","shared","none"]}},"config":{"multiple":false,"search":false,"selectedValue":"auto","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8098470', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Which genes are named. Automatic names all of 60 or fewer, and otherwise those in several terms.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3496048">
#>             <label class="control-label" id="cnet-layout-label" for="cnet-layout">Layout</label>
#>             <div id="cnet-layout" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="cnet-layout">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Kamada-Kawai","Fruchterman-Reingold","Circle"],"value":["kk","fr","circle"]}},"config":{"multiple":false,"search":false,"selectedValue":"kk","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3496048', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'How the nodes are placed.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify3113227">
#>             <div class="material-switch">
#>               <label for="cnet-label.terms" style="padding-right: 10px;">Term Labels</label>
#>               <input id="cnet-label.terms" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="cnet-label.terms"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3113227', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Write the terms&#39; names in the network.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Aesthetics" id="tab-3710-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div id="cnet-palette.selection" class="shiny-html-output"></div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6204887">
#>             <label class="control-label" id="cnet-gene.size-label" for="cnet-gene.size">Gene Size</label>
#>             <input id="cnet-gene.size" type="number" class="shiny-input-number form-control" value="11" data-update-on="change" min="2" max="60" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6204887', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Diameter of the genes&#39; nodes, in pixels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4761344">
#>             <label class="control-label" id="cnet-label.size-label" for="cnet-label.size">Label Size</label>
#>             <input id="cnet-label.size" type="number" class="shiny-input-number form-control" value="10" data-update-on="change" min="1" max="40" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4761344', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the gene names. The terms are a little larger.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify5875498">
#>             <label class="control-label" for="cnet-low.color">Low Color</label>
#>             <input id="cnet-low.color" type="text" class="form-control shiny-colour-input" data-init-value="#2166AC" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5875498', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of negative fold changes.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify9316918">
#>             <label class="control-label" for="cnet-mid.color">Middle Color</label>
#>             <input id="cnet-mid.color" type="text" class="form-control shiny-colour-input" data-init-value="#F7F7F7" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9316918', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of no change.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify3915492">
#>             <label class="control-label" for="cnet-high.color">High Color</label>
#>             <input id="cnet-high.color" type="text" class="form-control shiny-colour-input" data-init-value="#B2182B" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3915492', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of positive fold changes.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2147838">
#>             <label class="control-label" id="cnet-fold.limit-label" for="cnet-fold.limit">Color Limit</label>
#>             <input id="cnet-fold.limit" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="0" step="0.5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2147838', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The fold change drawn in the full colour; larger ones look the same. Blank takes the largest.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify8188810">
#>             <label class="control-label" for="cnet-gene.color">Gene Color</label>
#>             <input id="cnet-gene.color" type="text" class="form-control shiny-colour-input" data-init-value="#B0B0B0" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8188810', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of genes without a fold change.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Legend" id="tab-3710-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify1037557">
#>             <div class="material-switch">
#>               <label for="cnet-legend.show" style="padding-right: 10px;">Show Legend</label>
#>               <input id="cnet-legend.show" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="cnet-legend.show"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1037557', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the legend. Turning it off also hides colorbars and any point size legend.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify911856">
#>             <label class="control-label" id="cnet-legend.font.family-label" for="cnet-legend.font.family">Legend Font</label>
#>             <div id="cnet-legend.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="cnet-legend.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify911856', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font family of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify6795279">
#>             <label class="control-label" for="cnet-legend.font.color">Legend Font Color</label>
#>             <input id="cnet-legend.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6795279', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font color of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7847098">
#>             <label class="control-label" id="cnet-legend.title.size-label" for="cnet-legend.title.size">Legend Title Size</label>
#>             <input id="cnet-legend.title.size" type="number" class="shiny-input-number form-control" value="14" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7847098', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend title.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7968724">
#>             <label class="control-label" id="cnet-legend.text.size-label" for="cnet-legend.text.size">Legend Text Size</label>
#>             <input id="cnet-legend.text.size" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7968724', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend entry labels.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Plotly" id="tab-3710-4">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="cnet-download.format-label" for="cnet-download.format">Download Format</label>
#>             <div id="cnet-download.format" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="cnet-download.format">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["svg","png","jpeg","webp"],"value":["svg","png","jpeg","webp"]}},"config":{"multiple":false,"search":false,"selectedValue":"svg","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8189938">
#>             <label class="control-label" id="cnet-margin.t-label" for="cnet-margin.t">Margin Top</label>
#>             <input id="cnet-margin.t" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8189938', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum top margin of the plot in pixels; it grows to fit the plot title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9135760">
#>             <label class="control-label" id="cnet-margin.b-label" for="cnet-margin.b">Margin Bottom</label>
#>             <input id="cnet-margin.b" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9135760', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum bottom margin of the plot in pixels; it grows to fit the X axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6330932">
#>             <label class="control-label" id="cnet-margin.l-label" for="cnet-margin.l">Margin Left</label>
#>             <input id="cnet-margin.l" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6330932', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum left margin of the plot in pixels; it grows to fit the Y axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1524669">
#>             <label class="control-label" id="cnet-margin.r-label" for="cnet-margin.r">Margin Right</label>
#>             <input id="cnet-margin.r" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1524669', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum right margin of the plot in pixels; it grows to fit the size legend'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="cnet-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="cnet-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="cnet-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="cnet-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="cnet-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="cnet-" download href="" id="cnet-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('cnet-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
