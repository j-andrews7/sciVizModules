# Output UI components for the fusionView module

The ProteinPaint gene-fusion view above the read-support plot.

## Usage

``` r
fusionViewOutputUI(id, resizable = TRUE)
```

## Arguments

- id:

  The ID for the Shiny module.

- resizable:

  Logical; when `TRUE` (the default) the read-support plot can be
  resized by dragging.

## Value

A tagList of the ProteinPaint widget output and the plotly output.

## Author

Jared Andrews

## Examples

``` r
fusionViewOutputUI("fusion")
#> <div id="fusion-proteinpaint" style="width:100%;height:auto;" class="proteinpaintFusion html-widget html-widget-output shiny-report-size"></div>
#> <div class="plotly html-widget html-widget-output shiny-report-size shiny-report-theme html-fill-item" id="fusion-fusionView" style="width:100%;height:350px;"></div>
#> <iframe srcdoc="&lt;p&gt;cant catch me&lt;/p&gt;" class="jqui_self_cleaning_script" style="width:0;height:0;border:none;display:none !important" onload="$(function(){$(document).one(&#10;            events   = &quot;shiny:value&quot;,&#10;            selector = &quot;[id=&#39;fusion-fusionView&#39;]&quot;,&#10;            handler  = function(e) { setTimeout(function(){shinyjqui.msgCallback({&quot;ui&quot;:&quot;[id=&#39;fusion-fusionView&#39;]&quot;,&quot;type&quot;:&quot;interaction&quot;,&quot;func&quot;:&quot;resizable&quot;,&quot;operation&quot;:&quot;enable&quot;,&quot;options&quot;:{},&quot;debug&quot;:false,&quot;_js_idx&quot;:{&quot;ui&quot;:false,&quot;type&quot;:false,&quot;func&quot;:false,&quot;operation&quot;:false,&quot;options&quot;:[],&quot;debug&quot;:false}});&#10;      $(&quot;.jqui_self_cleaning_script&quot;).remove();}, 10); }&#10;        );});"></iframe>
```
