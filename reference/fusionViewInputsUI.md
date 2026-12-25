# Input UI components for the fusionView module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md)
and
[`fusionViewOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewOutputUI.md)
functions.

## Usage

``` r
fusionViewInputsUI(
  id,
  data,
  defaults = NULL,
  hide.inputs = NULL,
  hide.tabs = NULL,
  title = "Fusion View Settings",
  columns = 2,
  ...
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  The data frame of fusion calls.

- defaults:

  A named list of default values for the inputs.

- hide.inputs, hide.tabs:

  Accepted so the module can be built with the same arguments as its
  server; hiding is done by
  [`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md).

- title:

  An optional title for the UI grid.

- columns:

  Number of columns for the UI grid.

- ...:

  Not used.

## Value

A Shiny tagList containing the UI elements

## Details

The module shows one gene fusion at a time from a table of fusion calls
(one row per sample and fusion): the fusion as ProteinPaint's
gene-fusion view
([`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)),
drawn from one sample's call, above the fusion's read support in every
sample that carries it
([`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md)).
The inputs are organised into tabs via
[`VizModules::organize_inputs()`](https://j-andrews7.github.io/VizModules/reference/organize_inputs.html).

The ProteinPaint view is **not a plotly figure**: it is drawn by
ProteinPaint's own client, loaded from the ProteinPaint server (`host`),
so it needs a network connection to that server, and it has no Figure
Builder support. Its image export is the **SVG** button on its own
toolbar (beside "Toggle chimeric view" and "Protein domains"); the
module's Source Download covers the read-support plot. The view is
redrawn only when the fusion text, genome, position type or host
changes, never for a change to the plot's styling.

Each row's ProteinPaint text is taken from `text.col` when one is
chosen, else built from the six part columns with
[`fusion_text()`](https://j-andrews7.github.io/sciVizModules/reference/fusion_text.md),
which strips isoform versions and STAR-Fusion's gene and strand
suffixes. Rows with a part missing cannot be drawn, and only samples
with a drawable row of the fusion are offered in Sample. Breakpoints
must match the Position Type: `chr:position` for genomic positions,
integers for codon and RNA positions.

A parent app can drive `fusion` and `view.sample` from its own state (a
row picked in its table, say) by passing reactives in `defaults` to
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md)
(see
[`VizModules::setup_reactive_defaults()`](https://j-andrews7.github.io/VizModules/reference/setup_reactive_defaults.html));
the controls follow and stay editable.

## Plot parameters not implemented

ProteinPaint draws no read counts, so these are plotted beside it, and
the view's own controls (chimeric view, domain legend, SVG download)
live on its toolbar rather than in these tabs. An interstitial sequence
length can only be given through a prebuilt `text.col`.

## Plot parameters and defaults

The following parameters can be accessed via UI inputs and/or the
`defaults` argument:

Data tab:

- `fusion` - The fusion label to show (default: the fusion called in the
  most samples)

- `view.sample` - The sample whose call the ProteinPaint view draws
  (default: among the fusion's drawable rows, the one with the largest
  value of the first count column)

- `genome` - ProteinPaint genome, `"hg38"` or `"hg19"` (default:
  `"hg38"`)

- `position.type` - What the breakpoints are: `"genomic"`
  (`chr:position`, 1-based), `"codon"` or `"rna"` (default: `"genomic"`)

- `host` - ProteinPaint server (default:
  `"https://proteinpaint.stjude.org"`)

Columns tab (each detected from the usual fusion caller column names;
see Details):

- `fusion.col` - Fusion label column (e.g. `"TPM3::NTRK1"`)

- `sample.col` - Sample column

- `text.col` - Column of prebuilt ProteinPaint text; when set it wins
  over the part columns (default: none)

- `gene5.col`, `isoform5.col`, `breakpoint5.col` - The 5' partner's
  gene, isoform and breakpoint columns

- `gene3.col`, `isoform3.col`, `breakpoint3.col` - The 3' partner's

- `count.cols` - Numeric columns drawn as the read-support bars
  (default: up to two read-count columns, e.g. junction reads and
  spanning fragments)

Aesthetics tab:

- `palette.colours` - Named colours of the count columns
  (multiColorPicker)

- `show.values` - Label each bar with its value (default: TRUE)

The Legend, Axes, Lines and Plotly tabs carry the shared VizModules
inputs and style the read-support plot.

## Plot parameters implementing new functionality

- The ProteinPaint gene-fusion view of the selected call.

- The read-support plot sets the sample the view draws in bold.

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md),
[`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md),
[`fusion_text()`](https://j-andrews7.github.io/sciVizModules/reference/fusion_text.md),
[`fusionViewOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewOutputUI.md),
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md),
[`fusionViewApp()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_fusions)
fusionViewInputsUI("fusion", example_fusions)
#> <h3>Fusion View Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="fusion-fusionViewTabsetPanel" data-tabsetid="6320">
#>     <li class="active">
#>       <a href="#tab-6320-1" data-toggle="tab" data-bs-toggle="tab" data-value="Data">Data</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-2" data-toggle="tab" data-bs-toggle="tab" data-value="Columns">Columns</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-3" data-toggle="tab" data-bs-toggle="tab" data-value="Aesthetics">Aesthetics</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-4" data-toggle="tab" data-bs-toggle="tab" data-value="Legend">Legend</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-5" data-toggle="tab" data-bs-toggle="tab" data-value="Axes">Axes</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-6" data-toggle="tab" data-bs-toggle="tab" data-value="Lines">Lines</a>
#>     </li>
#>     <li>
#>       <a href="#tab-6320-7" data-toggle="tab" data-bs-toggle="tab" data-value="Plotly">Plotly</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="6320">
#>     <div class="tab-pane active" data-value="Data" id="tab-6320-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify8474799">
#>             <label class="control-label" id="fusion-fusion-label" for="fusion-fusion">Fusion</label>
#>             <div id="fusion-fusion" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-fusion">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["BCR::ABL1","EML4::ALK","TPM3::NTRK1"],"value":["BCR::ABL1","EML4::ALK","TPM3::NTRK1"]}},"config":{"multiple":false,"search":false,"selectedValue":"TPM3::NTRK1","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8474799', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The fusion to show.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify6437387">
#>             <label class="control-label" id="fusion-view.sample-label" for="fusion-view.sample">Sample</label>
#>             <div id="fusion-view.sample" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-view.sample">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Sample_01","Sample_04","Sample_07"],"value":["Sample_01","Sample_04","Sample_07"]}},"config":{"multiple":false,"search":false,"selectedValue":"Sample_01","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6437387', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The sample whose call the ProteinPaint view draws. Only samples with a drawable call (isoforms and breakpoints present) are offered.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify2324572">
#>             <label class="control-label" id="fusion-genome-label" for="fusion-genome">Genome</label>
#>             <div id="fusion-genome" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-genome">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["hg38","hg19"],"value":["hg38","hg19"]}},"config":{"multiple":false,"search":false,"selectedValue":"hg38","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2324572', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'ProteinPaint genome build of the breakpoints and isoforms.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9162295">
#>             <label class="control-label" id="fusion-position.type-label" for="fusion-position.type">Position Type</label>
#>             <div id="fusion-position.type" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-position.type">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Genomic (chr:position)","Codon","RNA position"],"value":["genomic","codon","rna"]}},"config":{"multiple":false,"search":false,"selectedValue":"genomic","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9162295', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'What the breakpoints are: genomic positions (chr:position, 1-based), codons, or positions along the transcript.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4245976">
#>             <label class="control-label" id="fusion-host-label" for="fusion-host">ProteinPaint Server</label>
#>             <input id="fusion-host" type="text" class="shiny-input-text form-control" value="https://proteinpaint.stjude.org" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4245976', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The ProteinPaint server the view is drawn from. It needs a network connection.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Columns" id="tab-6320-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify1929435">
#>             <label class="control-label" id="fusion-fusion.col-label" for="fusion-fusion.col">Fusion Column</label>
#>             <div id="fusion-fusion.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-fusion.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"fusion","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1929435', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Column of fusion labels, e.g. TPM3::NTRK1.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7015503">
#>             <label class="control-label" id="fusion-sample.col-label" for="fusion-sample.col">Sample Column</label>
#>             <div id="fusion-sample.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-sample.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"sample","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7015503', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Column of sample names.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9925807">
#>             <label class="control-label" id="fusion-text.col-label" for="fusion-text.col">ProteinPaint Text Column</label>
#>             <div id="fusion-text.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-text.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9925807', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Optional column of prebuilt ProteinPaint text (gene5,isoform5,position5,gene3,isoform3,position3[,interstitial]). When set, it is used instead of the part columns below.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7089125">
#>             <label class="control-label" id="fusion-gene5.col-label" for="fusion-gene5.col">5' Gene Column</label>
#>             <div id="fusion-gene5.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-gene5.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"gene5","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7089125', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 5&#39; (N-terminal) partner&#39;s gene symbol.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify5174852">
#>             <label class="control-label" id="fusion-isoform5.col-label" for="fusion-isoform5.col">5' Isoform Column</label>
#>             <div id="fusion-isoform5.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-isoform5.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"isoform5","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5174852', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 5&#39; partner&#39;s transcript (Ensembl ENST or RefSeq NM_); versions are stripped.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify7087320">
#>             <label class="control-label" id="fusion-breakpoint5.col-label" for="fusion-breakpoint5.col">5' Breakpoint Column</label>
#>             <div id="fusion-breakpoint5.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-breakpoint5.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"breakpoint5","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7087320', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 5&#39; partner&#39;s breakpoint, in the form the Position Type expects.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3751405">
#>             <label class="control-label" id="fusion-gene3.col-label" for="fusion-gene3.col">3' Gene Column</label>
#>             <div id="fusion-gene3.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-gene3.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"gene3","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3751405', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 3&#39; (C-terminal) partner&#39;s gene symbol.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify2547738">
#>             <label class="control-label" id="fusion-isoform3.col-label" for="fusion-isoform3.col">3' Isoform Column</label>
#>             <div id="fusion-isoform3.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-isoform3.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"isoform3","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2547738', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 3&#39; partner&#39;s transcript (Ensembl ENST or RefSeq NM_); versions are stripped.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9964129">
#>             <label class="control-label" id="fusion-breakpoint3.col-label" for="fusion-breakpoint3.col">3' Breakpoint Column</label>
#>             <div id="fusion-breakpoint3.col" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-breakpoint3.col">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["(none)","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"],"value":["","sample","fusion","gene5","isoform5","breakpoint5","gene3","isoform3","breakpoint3","junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":false,"search":true,"selectedValue":"breakpoint3","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9964129', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'The 3&#39; partner&#39;s breakpoint, in the form the Position Type expects.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify5228954">
#>             <label class="control-label" id="fusion-count.cols-label" for="fusion-count.cols">Read Support Columns</label>
#>             <div id="fusion-count.cols" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="fusion-count.cols">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["junction_reads","spanning_frags","FFPM"],"value":["junction_reads","spanning_frags","FFPM"]}},"config":{"multiple":true,"search":false,"selectedValue":["junction_reads","spanning_frags"],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5228954', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Numeric columns drawn as bars for each sample, e.g. junction reads and spanning fragments.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Aesthetics" id="tab-6320-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div id="fusion-palette.selection" class="shiny-html-output"></div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify7158094">
#>             <div class="material-switch">
#>               <label for="fusion-show.values" style="padding-right: 10px;">Bar Values</label>
#>               <input id="fusion-show.values" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="fusion-show.values"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7158094', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Label each bar with its value.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Legend" id="tab-6320-4">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify24925">
#>             <div class="material-switch">
#>               <label for="fusion-legend.show" style="padding-right: 10px;">Show Legend</label>
#>               <input id="fusion-legend.show" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="fusion-legend.show"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify24925', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the legend. Turning it off also hides colorbars and any point size legend.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify2929688">
#>             <label class="control-label" id="fusion-legend.font.family-label" for="fusion-legend.font.family">Legend Font</label>
#>             <div id="fusion-legend.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-legend.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2929688', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font family of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify1808160">
#>             <label class="control-label" for="fusion-legend.font.color">Legend Font Color</label>
#>             <input id="fusion-legend.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1808160', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font color of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4075939">
#>             <label class="control-label" id="fusion-legend.title.size-label" for="fusion-legend.title.size">Legend Title Size</label>
#>             <input id="fusion-legend.title.size" type="number" class="shiny-input-number form-control" value="14" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4075939', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend title.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2169959">
#>             <label class="control-label" id="fusion-legend.text.size-label" for="fusion-legend.text.size">Legend Text Size</label>
#>             <input id="fusion-legend.text.size" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2169959', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend entry labels.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Axes" id="tab-6320-5">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-title.font.family-label" for="fusion-title.font.family">Title Font</label>
#>             <div id="fusion-title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-title.font.color">Title Color</label>
#>             <input id="fusion-title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-title.font.size-label" for="fusion-title.font.size">Title Size</label>
#>             <input id="fusion-title.font.size" type="number" class="shiny-input-number form-control" value="26" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.title.horizontal.position-label" for="fusion-axis.title.horizontal.position">Title position</label>
#>             <input id="fusion-axis.title.horizontal.position" type="number" class="shiny-input-number form-control" value="0.5" data-update-on="change" min="0" max="1" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.title.font.size-label" for="fusion-axis.title.font.size">Axis Title Size</label>
#>             <input id="fusion-axis.title.font.size" type="number" class="shiny-input-number form-control" value="18" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-axis.title.font.color">Axis Title Color</label>
#>             <input id="fusion-axis.title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-axis.title.font.family-label" for="fusion-axis.title.font.family">Axis Title Font</label>
#>             <div id="fusion-axis.title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-axis.title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="fusion-axis.showline" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Axis Borders</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="fusion-axis.mirror" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Mirror Axis Borders</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="fusion-show.grid.x" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show X Gridlines</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="fusion-show.grid.y" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Show Y Gridlines</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-grid.color">Gridline Color</label>
#>             <input id="fusion-grid.color" type="text" class="form-control shiny-colour-input" data-init-value="#CCCCCC" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-axis.linecolor">Axis Line Color</label>
#>             <input id="fusion-axis.linecolor" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.linewidth-label" for="fusion-axis.linewidth">Axis Line Width</label>
#>             <input id="fusion-axis.linewidth" type="number" class="shiny-input-number form-control" value="0.5" data-update-on="change" min="0" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.tickfont.size.x-label" for="fusion-axis.tickfont.size.x">X Tick Label Size</label>
#>             <input id="fusion-axis.tickfont.size.x" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.tickfont.size.y-label" for="fusion-axis.tickfont.size.y">Y Tick Label Size</label>
#>             <input id="fusion-axis.tickfont.size.y" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-axis.tickfont.color.x">X Tick Label Color</label>
#>             <input id="fusion-axis.tickfont.color.x" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-axis.tickfont.color.y">Y Tick Label Color</label>
#>             <input id="fusion-axis.tickfont.color.y" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-axis.tickfont.family-label" for="fusion-axis.tickfont.family">Tick Label Font</label>
#>             <div id="fusion-axis.tickfont.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-axis.tickfont.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.tickangle.x-label" for="fusion-axis.tickangle.x">X Tick Label Angle</label>
#>             <input id="fusion-axis.tickangle.x" type="number" class="shiny-input-number form-control" value="0" data-update-on="change" min="-180" max="180" step="15"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.tickangle.y-label" for="fusion-axis.tickangle.y">Y Tick Label Angle</label>
#>             <input id="fusion-axis.tickangle.y" type="number" class="shiny-input-number form-control" value="0" data-update-on="change" min="-180" max="180" step="15"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-axis.ticks-label" for="fusion-axis.ticks">Tick Position</label>
#>             <div id="fusion-axis.ticks" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-axis.ticks">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Outside","Inside","(none)"],"value":["outside","inside",""]}},"config":{"multiple":false,"search":false,"selectedValue":"outside","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-axis.tickcolor">Tick Mark Color</label>
#>             <input id="fusion-axis.tickcolor" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.ticklen-label" for="fusion-axis.ticklen">Tick Mark Length</label>
#>             <input id="fusion-axis.ticklen" type="number" class="shiny-input-number form-control" value="5" data-update-on="change" min="0" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-axis.tickwidth-label" for="fusion-axis.tickwidth">Tick Mark Width</label>
#>             <input id="fusion-axis.tickwidth" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify713427">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="fusion-axis.scientific" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Scientific Notation Ticks</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify713427', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Write numeric tick labels as powers of ten. Off, they are never in scientific notation.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2533116">
#>             <label class="control-label" id="fusion-axis.padding.x-label" for="fusion-axis.padding.x">X Axis Padding</label>
#>             <input id="fusion-axis.padding.x" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="0" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2533116', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Space between the data and the edges of the plot area along X, as a fraction of the data&#39;s extent at each end. 0 fills the plot area. Leave blank for the default.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6524795">
#>             <label class="control-label" id="fusion-axis.padding.y-label" for="fusion-axis.padding.y">Y Axis Padding</label>
#>             <input id="fusion-axis.padding.y" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="0" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6524795', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Space between the data and the edges of the plot area along Y, as a fraction of the data&#39;s extent at each end. 0 fills the plot area. Leave blank for the default.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="fusion-facet.title.font.size-label" for="fusion-facet.title.font.size">Facet Subplot Title Size</label>
#>             <input id="fusion-facet.title.font.size" type="number" class="shiny-input-number form-control" value="18" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="fusion-facet.title.font.color">Facet Title Color</label>
#>             <input id="fusion-facet.title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-facet.title.font.family-label" for="fusion-facet.title.font.family">Facet Title Font</label>
#>             <div id="fusion-facet.title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-facet.title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Lines" id="tab-6320-6">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7344441">
#>             <label class="control-label" id="fusion-hline.intercepts-label" for="fusion-hline.intercepts">Y-intercepts</label>
#>             <input id="fusion-hline.intercepts" type="text" class="shiny-input-text form-control" value="" placeholder="e.g. 2, -2" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7344441', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'For categorical or factor axes, enter the index (position) of the category rather than its name. For example, if the axis categories are &#39;Audi&#39;, &#39;Mercedes&#39;, &#39;Bugatti&#39;, enter 2 to place a line at &#39;Mercedes&#39;.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8175131">
#>             <label class="control-label" id="fusion-hline.colors-label" for="fusion-hline.colors">Y Colors</label>
#>             <input id="fusion-hline.colors" type="text" class="shiny-input-text form-control" value="#000000" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8175131', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color(s) for horizontal reference lines, as comma-separated hex codes or color names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3059904">
#>             <label class="control-label" id="fusion-hline.widths-label" for="fusion-hline.widths">Y Widths</label>
#>             <input id="fusion-hline.widths" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3059904', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Width(s) for horizontal reference lines in pixels, as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8852475">
#>             <label class="control-label" id="fusion-hline.linetypes-label" for="fusion-hline.linetypes">Y Line Types</label>
#>             <input id="fusion-hline.linetypes" type="text" class="shiny-input-text form-control" value="dashed" placeholder="solid, dashed, dotted, ..." data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8852475', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Line style(s) for horizontal reference lines (solid, dashed, dotted, dotdash, longdash, twodash)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6065588">
#>             <label class="control-label" id="fusion-hline.opacities-label" for="fusion-hline.opacities">Y Opacities (0-1)</label>
#>             <input id="fusion-hline.opacities" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6065588', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Opacity of horizontal reference lines between 0 (transparent) and 1 (opaque), as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8810191">
#>             <label class="control-label" id="fusion-vline.intercepts-label" for="fusion-vline.intercepts">X-intercepts</label>
#>             <input id="fusion-vline.intercepts" type="text" class="shiny-input-text form-control" value="" placeholder="e.g. 2, -2" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8810191', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'For categorical or factor axes, enter the index (position) of the category rather than its name. For example, if the axis categories are &#39;Audi&#39;, &#39;Mercedes&#39;, &#39;Bugatti&#39;, enter 2 to place a line at &#39;Mercedes&#39;.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6799206">
#>             <label class="control-label" id="fusion-vline.colors-label" for="fusion-vline.colors">X Colors</label>
#>             <input id="fusion-vline.colors" type="text" class="shiny-input-text form-control" value="#000000" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6799206', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color(s) for vertical reference lines, as comma-separated hex codes or color names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1429437">
#>             <label class="control-label" id="fusion-vline.widths-label" for="fusion-vline.widths">X Widths</label>
#>             <input id="fusion-vline.widths" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1429437', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Width(s) for vertical reference lines in pixels, as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7654656">
#>             <label class="control-label" id="fusion-vline.linetypes-label" for="fusion-vline.linetypes">X Line Types</label>
#>             <input id="fusion-vline.linetypes" type="text" class="shiny-input-text form-control" value="dashed" placeholder="solid, dashed, dotted, ..." data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7654656', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Line style(s) for vertical reference lines (solid, dashed, dotted, dotdash, longdash, twodash)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify6269666">
#>             <label class="control-label" id="fusion-vline.opacities-label" for="fusion-vline.opacities">X Opacities (0-1)</label>
#>             <input id="fusion-vline.opacities" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6269666', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Opacity of vertical reference lines between 0 (transparent) and 1 (opaque), as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7303384">
#>             <label class="control-label" id="fusion-abline.slopes-label" for="fusion-abline.slopes">Ab Slopes</label>
#>             <input id="fusion-abline.slopes" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7303384', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Slope(s) of diagonal reference lines (rise/run), as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4237044">
#>             <label class="control-label" id="fusion-abline.intercepts-label" for="fusion-abline.intercepts">Ab Y-intercepts</label>
#>             <input id="fusion-abline.intercepts" type="text" class="shiny-input-text form-control" value="" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4237044', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'For categorical or factor axes, enter the index (position) of the category rather than its name. For example, if the axis categories are &#39;Audi&#39;, &#39;Mercedes&#39;, &#39;Bugatti&#39;, enter 2 to place a line at &#39;Mercedes&#39;.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2683308">
#>             <label class="control-label" id="fusion-abline.colors-label" for="fusion-abline.colors">Ab Colors</label>
#>             <input id="fusion-abline.colors" type="text" class="shiny-input-text form-control" value="#000000" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2683308', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Color(s) for diagonal reference lines, as comma-separated hex codes or color names'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7690480">
#>             <label class="control-label" id="fusion-abline.widths-label" for="fusion-abline.widths">Ab Widths</label>
#>             <input id="fusion-abline.widths" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7690480', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Width(s) for diagonal reference lines in pixels, as comma-separated values'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify5873467">
#>             <label class="control-label" id="fusion-abline.linetypes-label" for="fusion-abline.linetypes">Ab Line Types</label>
#>             <input id="fusion-abline.linetypes" type="text" class="shiny-input-text form-control" value="dashed" placeholder="solid, dashed, dotted, ..." data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify5873467', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Line style(s) for diagonal reference lines (solid, dashed, dotted, dotdash, longdash, twodash)'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8985677">
#>             <label class="control-label" id="fusion-abline.opacities-label" for="fusion-abline.opacities">Ab Opacities (0-1)</label>
#>             <input id="fusion-abline.opacities" type="text" class="shiny-input-text form-control" value="1" data-update-on="change"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8985677', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Opacity of diagonal reference lines between 0 (transparent) and 1 (opaque), as comma-separated values'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Plotly" id="tab-6320-7">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="fusion-download.format-label" for="fusion-download.format">Download Format</label>
#>             <div id="fusion-download.format" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-download.format">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["svg","png","jpeg","webp"],"value":["svg","png","jpeg","webp"]}},"config":{"multiple":false,"search":false,"selectedValue":"svg","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8703245">
#>             <label class="control-label" id="fusion-margin.t-label" for="fusion-margin.t">Margin Top</label>
#>             <input id="fusion-margin.t" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8703245', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum top margin of the plot in pixels; it grows to fit the plot title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3993062">
#>             <label class="control-label" id="fusion-margin.b-label" for="fusion-margin.b">Margin Bottom</label>
#>             <input id="fusion-margin.b" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3993062', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum bottom margin of the plot in pixels; it grows to fit the X axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9651191">
#>             <label class="control-label" id="fusion-margin.l-label" for="fusion-margin.l">Margin Left</label>
#>             <input id="fusion-margin.l" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9651191', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum left margin of the plot in pixels; it grows to fit the Y axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4959910">
#>             <label class="control-label" id="fusion-margin.r-label" for="fusion-margin.r">Margin Right</label>
#>             <input id="fusion-margin.r" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4959910', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum right margin of the plot in pixels; it grows to fit the size legend'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify4665975">
#>             <label class="control-label" for="fusion-shape.fill">Shape Fill</label>
#>             <input id="fusion-shape.fill" type="text" class="form-control shiny-colour-input" data-init-value="rgba(0, 0, 0, 0)" data-show-colour="both" data-palette="square" data-allow-alpha="true"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4665975', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Interior fill color for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify1077446">
#>             <label class="control-label" for="fusion-shape.line.color">Shape Line Color</label>
#>             <input id="fusion-shape.line.color" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square" data-allow-alpha="true"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1077446', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Outline color for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9142980">
#>             <label class="control-label" id="fusion-shape.line.width-label" for="fusion-shape.line.width">Shape Line Width</label>
#>             <input id="fusion-shape.line.width" type="number" class="shiny-input-number form-control" value="4" data-update-on="change" min="0" step="0.25"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9142980', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Outline width for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify1438035">
#>             <label class="control-label" id="fusion-shape.linetype-label" for="fusion-shape.linetype">Shape Linetype</label>
#>             <div id="fusion-shape.linetype" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="fusion-shape.linetype">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["solid","dot","dash","longdash","dashdot","longdashdot"],"value":["solid","dot","dash","longdash","dashdot","longdashdot"]}},"config":{"multiple":false,"search":false,"selectedValue":"solid","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1438035', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Line dash style for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify2651872">
#>             <label class="control-label" id="fusion-shape.opacity-label" for="fusion-shape.opacity">Shape Opacity</label>
#>             <input id="fusion-shape.opacity" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" max="1" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2651872', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Opacity of shapes drawn on the plot, where 0 is fully transparent and 1 is fully opaque'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="fusion-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="fusion-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="fusion-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="fusion-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="fusion-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="fusion-" download href="" id="fusion-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('fusion-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
