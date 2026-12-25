# Output UI components for the dittoHeatmap module

This should be placed in the UI where the plot should be shown. The
heatmap is an InteractiveComplexHeatmap widget, not a plotly figure.

## Usage

``` r
dittoHeatmapOutputUI(id, resizable = TRUE, ...)
```

## Arguments

- id:

  The ID for the Shiny module.

- resizable:

  Accepted for consistency with the other modules; the widget sizes
  itself to its container.

- ...:

  Passed to
  [`VizModules::ComplexHeatmap_HeatmapOutputUI()`](https://j-andrews7.github.io/VizModules/reference/ComplexHeatmap_HeatmapOutputUI.html),
  e.g. `layout` or `compact`.

## Value

A Shiny tagList with the heatmap widget.

## Author

Jared Andrews

## Examples

``` r
if (requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
    dittoHeatmapOutputUI("heatmap")
}
#> <div class="text-danger" role="status">
#>   <div id="heatmap-HeatmapMessage" class="shiny-text-output"></div>
#> </div>
#> <div class="container-fluid heatmap_Heatmap_widget">
#>   <div id="heatmap_Heatmap_heatmap_group">
#>     <script>
#> 
#> $(function() {
#> 
#>  $("#heatmap_Heatmap_heatmap_control").width($("#heatmap_Heatmap_heatmap").width());
#> 
#>  $("#heatmap_Heatmap_heatmap_resize").resizable({
#>      stop: function( event, ui ) {
#>          document.getElementById("heatmap_Heatmap_mask").remove();
#>          $("#heatmap_Heatmap_heatmap_brush").remove();
#>          $("#heatmap_Heatmap_heatmap").height(ui.size.height - 4);
#>          $("#heatmap_Heatmap_heatmap").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_heatmap img").width(ui.size.width - 4);  // img has 4px margin
#>          $("#heatmap_Heatmap_heatmap img").height(ui.size.height - 4);
#>          
#>          Shiny.setInputValue("heatmap_Heatmap_heatmap_resize_width", ui.size.width - 4);
#>          Shiny.setInputValue("heatmap_Heatmap_heatmap_resize_height", ui.size.height - 4);
#>          Shiny.setInputValue("heatmap_Heatmap_heatmap_do_resize", Math.random());
#>          
#>      },
#>      start: function(event, ui) {
#>          var mask = document.createElement("div");
#>          mask.setAttribute("style", "position:absolute;top:0;background-color:rgba(255, 255, 0, 0.5)");
#>          mask.setAttribute("id", "heatmap_Heatmap_mask");
#>          $("#heatmap_Heatmap_heatmap_resize").append(mask);
#>      },
#>      resize: function(event, ui) {
#>          $("#heatmap_Heatmap_mask").width(ui.size.width);
#>          $("#heatmap_Heatmap_mask").height(ui.size.height);
#>          $("#heatmap_Heatmap_heatmap").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_heatmap").height(ui.size.height - 4);
#>          $("#heatmap_Heatmap_heatmap img").width(ui.size.width - 4);  // img has 4px margin
#>          $("#heatmap_Heatmap_heatmap img").height(ui.size.height - 4);
#> 
#>          $("#heatmap_Heatmap_heatmap_control").width(ui.size.width);
#> 
#>          $('#heatmap_Heatmap_heatmap_input_width').val(ui.size.width - 4);
#>          $('#heatmap_Heatmap_heatmap_input_height').val(ui.size.height - 4);
#> 
#>          if(parseInt($('#heatmap_Heatmap_heatmap_download_format').find('input').filter(':checked').val()) == 2) {
#>              width_in_inch = Math.round((ui.size.width - 4)*10/100*4/3)/10;
#>              height_in_inch = Math.round((ui.size.height - 4)*10/100*4/3)/10;
#>              $('#heatmap_Heatmap_heatmap_download_image_width').val(width_in_inch);
#>              $('#heatmap_Heatmap_heatmap_download_image_height').val(height_in_inch);
#>          } else {
#>              $('#heatmap_Heatmap_heatmap_download_image_width').val(ui.size.width - 4);
#>              $('#heatmap_Heatmap_heatmap_download_image_height').val(ui.size.height - 4);
#>          }
#>      },
#>      zIndex: 0,
#>      containment: false
#>  });
#> 
#>  if(true) {
#>      $('#heatmap_Heatmap_search_regexpr').change(function() {
#>          if(this.checked) {
#>              $('#heatmap_Heatmap_keyword').attr('placeholder', 'A single regular expression');
#>          } else {
#>              $('#heatmap_Heatmap_keyword').attr('placeholder', "Multiple keywords separated by ','");
#>          }
#>      });
#>  }
#> 
#>  $('#heatmap_Heatmap_heatmap_input_size_button').click( function() {
#>      var width = $('#heatmap_Heatmap_heatmap_input_width').val();
#>      width = parseInt(width);
#>      var height = $('#heatmap_Heatmap_heatmap_input_height').val();
#>      height = parseInt(height);
#>      $('#heatmap_Heatmap_heatmap_resize').width(width + 4);
#>      $('#heatmap_Heatmap_heatmap').width(width);
#>      $('#heatmap_Heatmap_heatmap img').width(width);
#>      $('#heatmap_Heatmap_heatmap_resize').height(height + 4);
#>      $('#heatmap_Heatmap_heatmap').height(height);
#>      $('#heatmap_Heatmap_heatmap img').height(height);
#>      $('#heatmap_Heatmap_heatmap_download_image_width').val(width);
#>      $('#heatmap_Heatmap_heatmap_download_image_height').val(height);
#> 
#>      $("#heatmap_Heatmap_heatmap_control").width(width);
#> 
#>      Shiny.resetBrush("heatmap_Heatmap_heatmap_brush");
#> 
#>      Shiny.setInputValue("heatmap_Heatmap_heatmap_resize_button", Math.random());
#>  });
#> 
#>  $('#heatmap_Heatmap_heatmap_download_format').change( function() {
#>      var width = $('#heatmap_Heatmap_heatmap_input_width').val();
#>      width = parseInt(width);
#>      var height = $('#heatmap_Heatmap_heatmap_input_height').val();
#>      height = parseInt(height);
#>      if(parseInt($(this).find('input').filter(':checked').val()) == 2) {
#>          width_in_inch = Math.round(width*10/100*4/3)/10;
#>          height_in_inch = Math.round(height*10/100*4/3)/10;
#>          $('#heatmap_Heatmap_heatmap_download_image_width').val(width_in_inch);
#>          $('#heatmap_Heatmap_heatmap_download_image_height').val(height_in_inch);
#>          $('#heatmap_Heatmap_heatmap_download_image_width').prev().text('Image width (in inch)');
#>          $('#heatmap_Heatmap_heatmap_download_image_height').prev().text('Image height (in inch)');
#>      } else {
#>          $('#heatmap_Heatmap_heatmap_download_image_width').val(width);
#>          $('#heatmap_Heatmap_heatmap_download_image_height').val(height);
#>          $('#heatmap_Heatmap_heatmap_download_image_width').prev().text('Image width (in px)');
#>          $('#heatmap_Heatmap_heatmap_download_image_height').prev().text('Image height (in px)');
#>      }
#>  });
#> 
#>  if(true || false) {
#>      $('#heatmap_Heatmap_color_pickers_border_width').change(function() {
#>          var val = $(this).val();
#>          $('#heatmap_Heatmap_heatmap_brush').css('border-width', val);
#>          $('#heatmap_Heatmap_heatmap').mousedown(function() {
#>              if($('#heatmap_Heatmap_heatmap_brush').length > 0) {
#>                  $('#heatmap_Heatmap_heatmap_brush').css('border-width', val);
#>              }
#>          });
#>      });
#> 
#>      $('#heatmap_Heatmap_color_pickers_opacity').change(function() {
#>          var val = $(this).val();
#>          $('#heatmap_Heatmap_heatmap_brush').css('opacity', val);
#>          $('#heatmap_Heatmap_heatmap').mousedown(function() {
#>              if($('#heatmap_Heatmap_heatmap_brush').length > 0) {
#>                  $('#heatmap_Heatmap_heatmap_brush').css('opacity', val);
#>              }
#>          });
#>      });
#> 
#>      c729af95f_create_color_picker();
#>  }
#>  
#>  Shiny.addCustomMessageHandler('heatmap_Heatmap_initialized', function(message) {
#>      $('#heatmap_Heatmap_heatmap_control').css("display", "block");
#>  });
#> 
#>  Shiny.addCustomMessageHandler('heatmap_Heatmap_empty_search', function(message) {
#>      $('#heatmap_Heatmap_tabs-search').html("<p>Search is turned off because of no row/column labels.</p>");
#>  });
#> 
#>  Shiny.addCustomMessageHandler('heatmap_Heatmap_remove_brush', function(message) {
#>      $("#heatmap_Heatmap_heatmap_brush").remove();
#>      Shiny.setInputValue("heatmap_Heatmap_heatmap_brush", null);
#>  })
#> 
#>  Shiny.addCustomMessageHandler('heatmap_Heatmap_reset_ui', function(message) {
#>      if($('#heatmap_Heatmap_sub_heatmap_control').length) {
#>          var objs2 = $('#heatmap_Heatmap_sub_heatmap_control li a');
#>          
#>          $('#heatmap_Heatmap_sub_heatmap_control').hide();
#>          $('#heatmap_Heatmap_sub_heatmap_control .tab-content').hide();
#> 
#>          $(objs2[0]).css("background-color", "white");
#>          $(objs2[1]).css("background-color", "white");
#>          $(objs2[2]).css("background-color", "white");
#>          $(objs2[3]).css("background-color", "white");
#> 
#>          $($(objs2[0]).attr("href")).attr("visible", 0);
#>          $($(objs2[1]).attr("href")).attr("visible", 0);
#>          $($(objs2[2]).attr("href")).attr("visible", 0);
#>          $($(objs2[3]).attr("href")).attr("visible", 0);
#>      }
#>      Shiny.setInputValue("heatmap_Heatmap_reset_ui_done", Math.random());
#>  })
#> 
#>  // similar function as "jquery ui tabs"
#>  var objs = $('#heatmap_Heatmap_heatmap_control li a');
#>  if(!true && !false) {
#>      $(objs[0]).attr("title", "Save image");
#>      $(objs[1]).attr("title", "Resize heatmap");
#>  } else if(!true && false) {
#>      $(objs[0]).attr("title", "Configure brush");
#>      $(objs[1]).attr("title", "Save image");
#>      $(objs[2]).attr("title", "Resize heatmap");
#>  } else {
#>      $(objs[0]).attr("title", "Search heatmap");
#>      $(objs[1]).attr("title", "Configure brush");
#>      $(objs[2]).attr("title", "Save image");
#>      $(objs[3]).attr("title", "Resize heatmap");
#>  }
#> 
#>  var href = $(objs[0]).attr("href");
#>  $(href).attr("visible", "0")
#>  $(objs[0]).css("background-color", "white");
#>  $(href).parent().css("display", "none");
#> 
#>  for(var i = 0; i < objs.length; i ++) {
#>      $(objs[i]).hover(function() {
#>          var tooltip = $("<span class='ui-widget-shadow'>" + $(this).attr("title") + "</span>");
#>          tooltip.css("position", "absolute").
#>                  css("z-index", "100").
#>                  css("bottom", "120%").
#>                  css("background-color", "white").
#>                  css("border", "1px solid #dddddd").
#>                  css("border-radius", "4px").
#>                  css("padding", "4px 12px").
#>                  css("color", "black").
#>                  css("white-space", "nowrap");
#>          tooltip.css("left", "-50%");
#>          $(this).append(tooltip);
#>      }, function() {
#>          $(this).find("span").last().remove();
#>      });
#> 
#>      $(objs[i]).click(function() {
#>          var href = $(this).attr("href");
#>          if($(href).attr("visible") == undefined) {
#>              if($(href).hasClass("active")) {
#>                  $(href).attr("visible", "1")
#>              }
#>          }
#>          if($(href).attr("visible") == "1") {
#>              $(href).attr("visible", "0");
#>              $(href).parent().css("display", "none");
#>              $(this).css("background-color", "white");
#>              
#>          } else {
#>              for(var i = 0; i < objs.length; i ++) {
#>                  $(objs[i]).css("background-color", "white");
#>                  $($(objs[i]).attr("href")).attr("visible", 0);
#>              }
#> 
#>              $(href).attr("visible", "1");
#>              $(href).parent().css("display", "block");
#>              $(this).css("background-color", "#ddd");
#>          }
#>          false;
#>      })
#>  }
#> 
#> 
#>  if('click' == 'click') {
#>      var c729af95f_brush_x1;
#>      var c729af95f_brush_x2;
#>      var c729af95f_brush_y1;
#>      var c729af95f_brush_y2;
#>      $('#heatmap_Heatmap_heatmap').mousedown(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_brush_x1 = e.pageX - parentOffset.left;
#>          c729af95f_brush_y1 = e.pageY - parentOffset.top;
#>      }).mouseup(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_brush_x2 = e.pageX - parentOffset.left;
#>          c729af95f_brush_y2 = e.pageY - parentOffset.top;
#>          if(c729af95f_brush_x1 == c729af95f_brush_x2 && c729af95f_brush_y1 == c729af95f_brush_y2) {
#>              Shiny.setInputValue('heatmap_Heatmap_heatmap_mouse_action', Math.random());
#>          }
#>      });
#>  }
#> 
#>  if('click' == 'hover') {
#>      var c729af95f_x;
#>         var c729af95f_y;
#>         $('#heatmap_Heatmap_heatmap').mousemove(function(e) {
#>             var parentOffset = $(this).offset();
#>             c729af95f_x = e.pageX - parentOffset.left;
#>             c729af95f_y = e.pageY - parentOffset.top;
#>         }).mousestop(function() {
#>          var h = $(this).height();
#>             if($('#heatmap_Heatmap_heatmap_brush').length == 0) {
#>                 Shiny.setInputValue('heatmap_Heatmap_heatmap_hover', {x: c729af95f_x, y: h - c729af95f_y});
#>                 Shiny.setInputValue('heatmap_Heatmap_heatmap_mouse_action', Math.random());
#>             } 
#>         })
#>  }
#> 
#>  if(true) {
#>      $('#heatmap_Heatmap_heatmap').mouseover(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_x = e.pageX - parentOffset.left;
#>          c729af95f_y = e.pageY - parentOffset.top;
#> 
#>          var right_curser = document.createElement("div");
#>          right_curser.setAttribute("id", "heatmap_Heatmap_right_curser");
#>          $("#heatmap_Heatmap_heatmap").append(right_curser);
#>          $('#heatmap_Heatmap_right_curser').css({'position': 'absolute', 'right': '0px', 'top': c729af95f_y, 'width': Math.max(0, Math.min(10, $(this).width() - c729af95f_x - 10)), 'height': '1px', 'background-color': 'black'});
#> 
#>          var left_curser = document.createElement("div");
#>          left_curser.setAttribute("id", "heatmap_Heatmap_left_curser");
#>          $("#heatmap_Heatmap_heatmap").append(left_curser);
#>          $('#heatmap_Heatmap_left_curser').css({'position': 'absolute', 'left': '0px', 'top': c729af95f_y, 'width': Math.max(0, Math.min(10, c729af95f_x - 10)), 'height': '1px', 'background-color': 'black'});
#> 
#>          var top_curser = document.createElement("div");
#>          top_curser.setAttribute("id", "heatmap_Heatmap_top_curser");
#>          $("#heatmap_Heatmap_heatmap").append(top_curser);
#>          $('#heatmap_Heatmap_top_curser').css({'position': 'absolute', 'left': c729af95f_x, 'top': '0px', 'width':'1px', 'height': Math.max(0, Math.min(10, c729af95f_y - 10)), 'background-color': 'black'});
#> 
#>          var bottom_curser = document.createElement("div");
#>          bottom_curser.setAttribute("id", "heatmap_Heatmap_bottom_curser");
#>          $("#heatmap_Heatmap_heatmap").append(bottom_curser);
#>          $('#heatmap_Heatmap_bottom_curser').css({'position': 'absolute', 'left': c729af95f_x, 'bottom': '0px', 'width':'1px', 'height': Math.max(0, Math.min(10, $(this).height() - c729af95f_y - 10)), 'background-color': 'black'});
#> 
#>      }).mousemove(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_x = e.pageX - parentOffset.left;
#>          c729af95f_y = e.pageY - parentOffset.top;
#> 
#>          $('#heatmap_Heatmap_right_curser').css({'right': '0px', 'top': c729af95f_y, 'width': Math.max(0, Math.min(10, $(this).width() - c729af95f_x - 10)), 'height': '1px'});
#>          $('#heatmap_Heatmap_left_curser').css({'left': '0px', 'top': c729af95f_y, 'width': Math.max(0, Math.min(10, c729af95f_x - 10)), 'height': '1px'});
#>          $('#heatmap_Heatmap_top_curser').css({'left': c729af95f_x, 'top': '0px', 'width':'1px', 'height': Math.max(0, Math.min(10, c729af95f_y - 10))});
#>          $('#heatmap_Heatmap_bottom_curser').css({'left': c729af95f_x, 'bottom': '0px', 'width':'1px', 'height': Math.max(0, Math.min(10, $(this).height() - c729af95f_y - 10))});
#> 
#>      }).mouseout(function(e) {
#>          $('#heatmap_Heatmap_right_curser').remove();
#>          $('#heatmap_Heatmap_left_curser').remove();
#>          $('#heatmap_Heatmap_top_curser').remove();
#>          $('#heatmap_Heatmap_bottom_curser').remove();
#>      });
#>  }
#> });
#> 
#> function c729af95f_create_color_picker() {
#>  
#>  var c729af95f_pickr1 = Pickr.create({
#>      el: '#heatmap_Heatmap_color_pickers_border',
#>      default: '#003366',
#>      theme: 'nano',
#>      comparison: false,
#>      position: 'bottom-start',
#>      container: "#heatmap_Heatmap_tabs-brush",
#>      components: {
#>          preview: true, 
#>          opacity: true,
#>          hue: true
#>      }
#>  }); 
#> 
#>  c729af95f_pickr1.on('change', (color, source, instance) => {
#>      $('#heatmap_Heatmap_heatmap_brush').css('border-color', color.toRGBA().toString());
#>      $('#heatmap_Heatmap_heatmap').mousedown(function() {
#>          if($('#heatmap_Heatmap_heatmap_brush').length > 0) {
#>              $('#heatmap_Heatmap_heatmap_brush').css('border-color', color.toRGBA().toString());
#>          }
#>      });
#>  });
#> 
#>  var c729af95f_pickr2 = Pickr.create({
#>      el: '#heatmap_Heatmap_color_pickers_fill',
#>      default: '#f00',
#>      theme: 'nano',
#>      comparison: false,
#>      position: 'bottom-start',
#>      container: "#heatmap_Heatmap_tabs-brush",
#>      components: {
#>          preview: true, 
#>          opacity: true,
#>          hue: true
#>      }
#>  }); 
#> 
#>  c729af95f_pickr2.on('change', (color, source, instance) => {
#>      $('#heatmap_Heatmap_heatmap_brush').css('background-color', color.toRGBA().toString());
#>      $('#heatmap_Heatmap_heatmap').mousedown(function() {
#>          if($('#heatmap_Heatmap_heatmap_brush').length > 0) {
#>              $('#heatmap_Heatmap_heatmap_brush').css('background-color', color.toRGBA().toString());
#>          }
#>      });
#>  });
#> }
#> 
#> function create_clipboard(target_element) {
#>  var btn = document.createElement("button");
#>  btn.setAttribute("data-clipboard-target", "#"+target_element);
#>  btn.innerHTML = "<i class='far fa-copy'></i>";
#>  
#>  var btn_id = target_element + "_clipboard_btn";
#>  btn.setAttribute("id", btn_id);
#>  btn.setAttribute("class", "btn btn-default");
#>  $("#"+target_element).append(btn);
#>  $("#"+target_element).css("position", "relative");
#>  $("#"+btn_id).css({'position':'absolute','right':0,'top':'0px'});
#> 
#>  var clipboard = new ClipboardJS(btn);
#>  clipboard.on('success', function(e) {
#>      e.clearSelection();
#> 
#>      $("#"+btn_id).html("<i class='fa fa-copy'></i>"); 
#>      $("#"+btn_id).after("<div style='position:absolute;top:40px;right:0;padding:8px;border:1px solid #CCC;background-color:white;border-radius:4px;font-family:\"Helvetica Neue\",Helvetica,Arial,sans-serif;'>Copied</div>");
#> 
#>      $("#"+btn_id).mouseleave(function() {
#>          $(this).next().remove();
#>          $("#"+btn_id).html("<i class='far fa-copy'></i>");
#>          $(this).unbind("mouseleave");
#>      })
#>  });
#>  
#>  $("#"+target_element).mouseover(function() {
#>      $("#"+btn_id).show();
#>  }).mouseleave(function() {
#>      $("#"+btn_id).hide();
#>  });
#> }
#> 
#> 
#> </script>
#> 
#> <style>
#> #heatmap_Heatmap_heatmap_group {
#>  padding-bottom: 10px;
#> }
#> 
#> #heatmap_Heatmap_heatmap_group {
#>  padding-right: 10px;
#> }
#> #heatmap_Heatmap_heatmap_resize {
#>  position:relative;
#>  border:1px solid grey;
#>  text-align:center;
#> }
#> 
#> #heatmap_Heatmap_heatmap {
#>  display: block;
#>  margin: auto;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control .ui-icon, 
#> #heatmap_Heatmap_heatmap_control .ui-widget-content .ui-icon {
#>     background-image: url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAQAAAADwCAQAAABFnnJAAAAABGdBTUEAALGPC/xhBQAAAAJiS0dEAETbPKa7AAAAB3RJTUUH3woTETUd+3ODogAAGm1JREFUeNrtnXtsZUd9xz9ns0vWyYZeQ0tkiyr7EE0fqvYmNiKpUuW6hbIJErG3olSVKtlJZBehBohUqYJKeVSof5GkoKjdCNZbJJACUbwbUdjQhx0laiHYWa/SplCUB1KxVdH2uukfBiVw+sd5zZwzr3POvb7X98x35b33nt+8f7/5zZz5zfwmeC8eTcaBQRfAY7DwAtBweAGQMUHIxKALsZfwAiBigi1gq0ki0GsBGHz/mSCsHHMLmEQnAknKg69jDyELgFkBhuk/E2z9Rx8/jHOf0Iax5Z0wsVoNIvZvxyJgSnmEdIQoAL1QgJM1UkjiJv2wPOrEhYCAbWCbgMCQcp06Dh2CdB0gqWLSD3QIodA8IqJ0gkrxk16my9+Wd1iz7K4p2+q4j5BpALMCdIWpD9qHjyh3EwvNqdTrm6YhSEy5np4ZMgSlVwLNvcjUB7NGrdp37CmY+6a57GYdmKVs0zP7CuXfAgIL+/RNE6T/qsKewraxZ5rzzrSfqg5iyiPD/ioaYLQxwdYosdeOg4MuwJBhezSmdu7wK4ENhxeAhsMLQMPhBaDh8ALQcHgBaDi8ADQcfj9APu6gy7/HKLMfwG1HgM0YM2HcD2DOwc6eOvsB7ObwqOwjJSTl9gO4WcDMTahn0KTmu2vaNvbbUt/KfepTH5ndAMX9ABH0q+FJKJO9TU+3xXbZD2AqnTl3e3wzwjjt5HMkIO8HUH2Xse2kBdRh7P3TZT+Aqf+5lU0vPqF1t0GZnPYFMgEIpH962EVA18Qu6nk73pZlxpY2dtWyRTT5U5/6CNkLe20ODgfeOBNsVVbPjTMG994cPPiRsY5Bt3HGYL8Q1Hh4AWg4vAA0HF4AGg4vAA2HF4CGwwtAw+G3hecRDnAtoP7ZqdLlP1gvel8aYZAlCK0lqG4KssccQM3lISAEo63fxT9AWIFSFlXzsJU/Yn1gTMUuHFVju9XAJVSJuAekALbqu5zr08cPHBrIpQqhwdzrUr7AQJM/y+WRUOwtYK6hWYBCS2ywdWKp/OIQ4Fp93W4deyMFPVDwodHabxtF65QgTGMHSqqYuyqXpHvpyxAa6Oa0s9qZu4FYygDKTgJDh95jC+UindX6uBtzA4fUTQxySbdqC5i6oEva9jYo0Mu8BmYqziWUmmZWgXYJNqdhU7FuKtrWg2y5u0wiq8Iu4na6VIIyGsBNddab5QaOWqZfZQyMCtYt3cAhTFWYh2nzAKiMe1ATaHAYdAn2c/4V4vqVwIbDC0DD4QWg4fAC0HB4AWg4vAA0HF4AGg75cGjiLHVwsPsD7ydcWsDFIlotnu1stGsupZAJQHJyz8Xde7UG6B2qpWUruVsLmFzNZta4idKx5cN5+jpMVG6BMFdKQH041HyGz8WiPaF41jsR0KXl5hpCX363FtDlMZE7XjtRKnZWA5sGqnc0vXBAVz4b6OJO3XYEW+dM2W0njb0EunTsLtztJXdzSK+2GBRZG+TotoPlGXNU5xNDKWWzwVhnsA6KYcpOAvVVkMevYh8K0vhVNUEWV5X/lqIU+jLUzb38qnsWS9cGrjpYh0nFNyvKCUCdBrA3f8I206UyWTrV8q8rAvrcJ2NqMoKrmWDKP0itiYGGako5O75uPwIvzDPK7QcwNYA8gTFV31w4UxVNaYhVs2/7UrHALoCmGmznHEhsl07BDSb2bqfX3riVknIC4N7z7VdGmApnuzHEsWql6+EigKYaZIfLA8u1NdWRpGwehE0DYO4IvL8vQMSE9cakkYM/GCLCO4jwaBq8ADQcXgAaDi8ADYcXgIbDC0CvMUhzdgXk9wPYYLJXuVR9oqa9u9+oX7rAstg9ZHUv7gcwwWQxdzmXl1jsJh0OmOpR93CV+Xh4YD3+amewLr4p9QEhWwkUi+WylFs0h2bHF6vd/u12btdkkbCnEMa3/waW2Dpzr+nwaOhEda/pnkA9B9BtOjDbq7Khocqmhajn2LdN6X0YhLja+oIST1X5qvK3n2weSmQCIBsKy1uko4uX9fsBbAjIbHnVDlBnYeq6oKiWr1uIOj4++oBMAERrWhUZtlnj7MbWuqNjIGgQtYaQP1UhetOLVTnI2mNo9IQ4BGSmEJUCjxR8tN1LjW3jfgAXY6vdPYQZ2V4A9ZYKc9Nng5Deu0gSMihJFUNU3VDTF6itgVuGCroYS1Vhtpl0NLbavGu4TfR08et4GDHv6rNfJuM+kOwZ1AJQfpLkEq4XxlaXFKq7qHARgbqlGzL4lUAZ+5CF9eAFoOHwAtBweAFoOLwANBxeABqO4ROA1rAskjYDeQFws2WbTDahE1UXokV3T17FBu0HYWhQzl28mylmvEZ5uiRC0jKGq+qyPsMI3QBeB7IAmFepzavdSa9u0VWKQJgulKrP7kWqfzwN0dXET75Vc6puPsHcQGQCILt7LyKzh+tcpgcEMft3lHmZVXuk+ncYN5ydTXJX5y/vKMin4uY+onFIbAFZk5k9XtssWQn7q4/jO07mGhX7xbLly59sZsvoI3QFfB0kApA0rWnLFIiXJqhR/0oUnf6Qc8+XQb4IoVjCrTRUUspGHQHVI7MGik2mdzBiv/XC9VoJHT0SgbAwj0gMwWqv/HJ5euVWvgEo8xaQNbFuT57tSiYTfTyldoGgoAcCIXfVQGTeTyS7j/BIUeYtwLypyubkzOa7YyelurxGBo7PEri7j2gY3C+MsA0RvYF5DlAHDTz774JhcxDhmbTHGD5bgMeewgtAw+EFoOHwAtBwjJIATKUrDVN9Sf8gh+N/wzZ1roFIAGbjhltltnJKD1os/TaEnJF2C5Rl4hTr6fd1ZeypWuJxkDe5nl12uZ43lSIwZS398Zh6XJOHnm6LCR/K/TPnkHIpOh4eci+XgBYrQuDslWw2fT7HeU3S2bm6Jc5oFpNF5EPM86LAQljgnNS467nw02yUoMslVJXuOC9Lv0/wivT7MNezyRiwS5vv8WNtC6jzsHkTl8MEzhQxRNbytjqmS+eJJF8CYE2zCreiEJA1ZtBhSVOAsfTbboG2zGPosU7kWCLCFiHrUg7rTEsiMJ2j2/GyULqohPn4m4xxBJiKBUFXTphWUNzPVfXr8Kwo4mlKiQBsxp/iNgyxyJeA77FrXKY9HH+e0YY4ZIi9wIssGuhzkguKOUlXAWwIIqDq/fnzuUWGHOL19PtblWU4wjUEXGUo5e0GmlkDms3xgSKVcgKesP+3+QfxcTaWdS0JfI/dQhi5CJEAjBtS0/UbsGkAeD4VgZA5nleESESgyP4IrdxnsXTXGkva5kfcBnyDtjL+BqQipC7BdKyppgsDVr+RsP/3GJNFwHU+q2J/sQHBrKiivvOqkmbTAIkIoGE/ce5oJ3kncp95HOYH8bfrFNSruUybTaDNZd5emAPkLalVPQDYFb0txB/w5cKziP1LXA18DSAZwN1fA4vsz1fwKq7iKsa4Sqskr+RKrgRUPWzZwn6Y4HnmmON5zXbOKbaZZZbtivP8MX45/jdWKN8E7yTkddq0OUDIO41bSqc1zD8q/OlwGBtsIb6keBYJ/RnewlcAmGEtIlR/oy1Wccwa57uGkDYNMME2xH1/W9H8UxJdJQK/mPvMN1HUS9pEMyJZT7yDTRDeCzZpG3YU1VHwuzVDqPd0vBLXL5qfpew3CYA4ky0qnSL7/5wXpV9FmFWieQ4wrXjNK0MHeEfuM99E0fziIOuFV8Bskiw+yU/TbJM8eEL4K2KBZeF7tRB6vJKKuMD+YbowYgr4deH3i5qJVH8RgoL9vUw9wmDM3sd5WWb/MAmAx0AwSrYAjwrwAtBweAFoOLwANBxeAEYLn+bT5SLIAtByOJith8vNm26YUlrUpwVbdvEtf5ZQ+jeboy/m6KpFJ9FafrwPdIC/sLRPh07ldruGT/JJrrGEmmee+eSH+BrYoss0sK7Ym7/KbfEK1AOscIwVhcX6MTY4AywxxaJEL3fnb2Lbl8NP8534aZTau3NLP5E9PMGZQnxXe3wbiBZ+ek9PwgTAvLTfAaDDKuN0gXG6+fd1WnSBJR5jkTOgPD/xLLcAz/GbhtadjxeTFljjNVEAIvZH1rSiCISxo1d989nWCqPzhB/lUT7Ko9zLQ5oGmmKDWVYKNj3x6KcqB5fr27/FTVziBv6J39D4OGhzmZCAk4WVvowOGOiv8AaHOK6kJ82/ACyXbMGEupSa20X6YsEIv6RcWZ1lhQXO00023Ijm4GQ5dZ3pSo5axL0CasvhzWzxff6NH/CixiY4xTpznNeadOvg73kPF2lzkZv5R22oaC29baTLa5Yy3lDsFUqQ9L5lJXVcajXdzgv1bovrHJ4AfAwYj4fHFjvZHOCMtJq+zrRhW4cOO+zQpcuO9nDXP/O7fJN5vsZSYUMHJOxfYaovy8Dv5QlO8XVO8WXlxo3rAdP5yIQeEHCFln6Iw5qNL/MS4/Nr+Z2Y/cnpyW6pucCn+Iz0+zN8qhDmKEfpAA+xzALnIi6Jc4AQ4jmASoHbh4CAbIQLlfSb2OIWvs17+DbvKVitE/are7+4jq6aU0QOZrrChpQ8/at8iMf5MI/zYZ7ktMaFRBtQjeEZ/Qp+aqSr42djb4Rnc3sQO6ymtYrqJ88CWjmtWpwDmC70EcVPouWtgfqe12WO8xyNVbd+P6AO04UxThYAM/vlitq2ROwon/4JV3MP13IPV/FnnJZok/ww/rYZf57oKT1j/zlNmdfiISCpWZ7BO9IQUWR/C4DngFuI1Xsu/2jsX5Oj5TWA2IvzjW5GFKIVN3/5/TBRxfXsT94CEqjeAsZTFzXFOpgnicnI/i/G0tWhB4QG9qtKqHKkFYmA6g3gfVzkIzwGLPJXnOLvJOo8y9xLl+V83EwDiFsSqzBwSarAkjKM7UoWU+9f592CCLy7YP8/wct0yaafJxR0+XceNqcxdegLVvbDTO41sIgdQcTzeIPf56sAPEaXNxQhHgIW8nFdzcEn49cfj36jA3k13RPMAxRF0O8HaDi8LaDh8ALQcHgBaDi8ADQczROAyGzcUVA6qSn3eod0dLa+feaRWBSAk2kDnKycXnX/AHXRIuRs/P2sdlfD/bENYrUgAr/FKqc5zbt4F9/lVwoxo9b5RPxLvOk4wg18gJCbuZmQD3BDIb7ZfUV+N0N+P0ORbgsxW8hDpicVSV8DT7LJGn8JLNNKzZ7FRFxcSfZn1/s8y7S5zEk2FYsqUc7L3MnZeL1dvx5+jFcprhRenX5/k58o1kKXeYoV2lyO05HX6u3m8MS+11Uaks1rr6HCOtjNhQjSjTLrCle+IeNCjNScnWmATdaY4TwfpMWO4iTM4LEMbDLPJiqDarLWnrBfZXI9Gn+qTdE/5ifssstPeFNJf4rzwHhq018rXYMTdNMrMYp6INkHpdOhOyzEtla1vTWMU5kCrRZ+J5NMMsmPkgeZBgiZ4zxnWYgl3byfRZe9iDJ6QHdDgYiTgliqNNRZwcS6zJ0Fet6elu8hWWc4xsuF3B/m4wCs0QGlBhJPPO4qNYA+/5CxeMfVmDKFSAN0ITbJvVa4XCfRAFPAGaUz75A2B4CfAenRNtkaGLH/TqWnoDD3rZqxR9f8Lricno1bUA5Qd0La+9XsF/c85NfaH+dnqX3gZR4pxP8EF0jmDupV/UPKFXhXXJ1+/hfw84oQHwdghTlWOKbQASHZsdRih5oC/hv4GQf4BV7ggeixqAF2aMVNt0qnwpYvjCHcNjyZcrBpgC/yh+n3/L44mf0qBp7kY8KvB3nNkLtKwKI++lMA3tBqAJ0XoZBj0vOQ1woaQNQfkW2v3BzgRuA/Afhh1rqZ2mvTYoenmGWVjmJLVDbjVfv8Fp+qQgS5f2aqKofNmHnZdxEJ+yMdcQvPStSE/TOMEyj772U+x0L8r8h+2GSZe4EHiGYaReyww//xFq5QnuCftjjYOMIRXuUI18T/m6E6G2ybA1zHAa7lWq4FbkxCZENA5P8ieklqD6XtbyF+C7jEpqIBIvY/x528i1uItkWIiNi/Zkj/Est8C/glBfsBvsgaD7HGI3RZAIUWgEjNqrAhbGM5Xjh/PBcfrs/+n8uFaKU6Ivmdh7hNRr1lRuEZoaw1cJCvgWa06KaK/1luyVnNo+1u9r1GaMsfTTF3OMZOPJ08kHMJA3fxEj9gW9tKIUF6XiA/zTzMr7Eeb8mb5l9zW0tnFXsoZZd9+RBFh35K/wXeHCzi7TwA3KfpxfOMsxyLVYv/5ecKIiZCJQCiN8N+7HuuAC8ADUfzbAEeErwANBxeABqOvADMav2F38651JJ0zugS1WMfQZ4ErjALnC+8g8If89nck3v43KAL71EfogY4Fff+WU7lQt2esj9bofusUgusExrcJL4aa5COtVz2EHuPdcGavte+fvsGUQCWgHHGKR7rOK2Mq3o6BQZHrUfjz1VLqTqKDRswHzf+vDaeLYSNHgpXTRRZPK35vq+RDQGn+AbZ0bDbuCg1jCZ24Yl9JbClOLgpIzkmKS/czkteMs8p4tlCzLPMKZ7hVi5qUnBz6G6r4b5CpgGiXt+K15iXNOFtN+8uGeJG6XdRn3zppJ8q9ssbPNTn66NtGuOx+wUV/RRP82Oe5pQmBWA41uf2DokAdOLxvxvbrGYrjsL/Hv/p0AU2FZPMROnr2O+K8+xoL7WBZ3KfGVz2Mk4BG2ywAX26lmoASIYA0QxSNInIqq+OIozO8O7knmZs17Pf7oo5BBY4zyzLqBX4KZ4G4P1c1KawkTI3H0K8impjVGYBkQbopL9bgpkxe/qoMq7qaccyxw8IFHtZkvuHTL1/QfNdfrpMN/XCU6Rf5P0c5v1cNPjannKijJgGsE3y3sc3FdTfyZ1Bz1LSawa9Odmu/O1OFmwhbPSQDZbiWcC6po9XvQlkSBEJgPqePVHN3cXnc9S7+YIiTodV4/ht2k9gizscGEkBcMGtzMbbEuERzismUs1AYwXAYyThrYENhxeAhsMLQMPhBaDh8ALQcHgByKNj8ea/zxxA2CAKQKi0wiOF6NWVEIPCGYsT7I5xr0LHupNh30HWAB1WrUKgRiY8LW0KHVZjS0OH1YIIyeK3qKAvSimpRLDg/6JQgkUWDfVzZ7/LrqZ9gbyv4AhrPKBcktV7Ew6leCH5Nf2o8QKgw31x45lSWORMgR5dgaCLL9fA7MMgMNBsKSfUEVkRVM8BOqxa7/LWxUsYLfbRUHhq1jBJCjpU1VBRKYrf6qa076EWgDVmjFc567DGDDMkGiDrIYHw1GzuSVLQwRZ/bzASfT9CUQDWKjZyEq/FKjMEuRTWCJhhlZYhfbecq5ZP9kGgps4Y44rUsMKNCUMJeQ6gG/uzEPobBYYf5lE+QjZXKU/dl/DWwDw6rBpYbKbuQ3gBaDj8SmDD4QWg4fAC0HB4AWg4vAA0HHkBMJ299RhBZALQil2lXsd1Gl/7kZ3tfg3VY18iEYAW3dQ5zDG6Sia3meER7qPrcKFE3lyymLuuYHGP6R4aJAtBZ1ngs3yMkPt5gFDpDjlCixU6VmeyRVfF+d+yo8R+0z00iASgRZdNbgDu4xnWuERbczv1Mg/yGqt0NBeYRuFUvqrHYnfqh3iDQwV/2iFv5XXeKjhcV9Nf1/rTj2i78Z/KY7+HApGz6BPABYDYi/wF2pwo9KA2N7DMAseYo8sCD5fK6W3pN/Xt30fiP/Xl83BN/Pc21Pb4I8B4TB/3zHdFXgNEUGuAJOQaM5xlQesOWa0BflX6/VJBhfeX7qFBpAF2WKPDfHxoep42a5obKQLmWOEoTxlO2KuwxEu53xt7SvfQIJkERvdhbHKBO2ijvjEg2w0wAwqzqNj7R2TH3OhDvDbu/vhF8Dz3D+WFER59gN8P0HB4W0DD4QWg4fAC0HB4AWg4MgGw3QdQl34rD6f0h7l1z+n9rt+g6RWRvAXY7gOoS7e5mes3vd/1GzS9MiIBuJ2/VdA+wNfjb3XpNkeT/ab3u36DptdANARknv/FY1OnFd9E5Ol3p1fL3p2j3yGkj+LpHarkNfSgQvzTyviq+tnqL5a/fPwN6WCaLr6JLpZCzZWSyLuKVTuDtrmSzRzE3gV8QXrSu/Rd4tvTV7nDdo0foD5gFpb4HQqpFOl/BMBfa9sveXoDL9CTQ2qiAMj29WIBbPRk3M3GY3UD6xrInn6gTM2VAfb0zQJQv32C9Hk1+o28ILC/JwJwsH4SAn4q/F8eoVUjmCEeR6+SQiB8VokfOsS1mck+YqDdyCWJ/T1Br4eAeeAc1YeA+ipeX75iCtVUuCl9Nw1i01C6/G/kksT+HmiAaBJouw/AjX4XsMxy/E2kiy9koeLpFwSqjY6RjpIulz8sPH1UotjoVdsnqV9Ymf6CxH51riURCcAFqQAJLii+icjTP5824Odz9CeF9FE8fVKVvIYeVoh/QRlfVT9b/cXyl42fd15Vlg5Iyl/NlZK44jjAK/wHH8xR7uaJ9Htd+vf5H27L0e/hS3tG73f9Bk2vgUgA4BJr7HBT/PQR/pQVKVxd+vN8hzdpx7/+hk8J7NkLer/rN2h6ZfgNIQ2HtwY2HF4AGg4vAA2HF4CGwwtAw+EFoOEQjUHul6cPJ92jAmRr4Fj6bVcZui7dY+hQHALqsW7XmkK9nhvUTsFDQl4AbAzcZddIT9wz6GBjoM6Xd4Kwoq3fQ4O8AIyBkYFjjBnpkYcOPULMGyZMF76AfUOFR0kUh4CxCqnIsc0p1Ou/NgHyKAl5Emgb/+vSPYYOogDYVOuw0z0qwC8ENRxeABoOLwANhxeAhsMLQMPhBaDh2L8CMOEXhHoBWQDqr7OFTBEy1fdyT7DFZN9zaQBkAZiM/wYNW++O2L896GKOAmQB2Ir/Bgtb7/bs7yFcNUDIROGvHMLCPzUi9urFMGG/nwP0BLIxaIuALc3d2sW/cph2CpWwf9JI3/ZzgF5BFgCTBphMWZP8lVPC64UnRSGaENJXiZjMfj8I9ADDpAE8+wcAVw1QH/YLHMqxf0ITzqMUXDXAXsCkXVTs93OAHqDXGqBfu3YTpZ//9KgJWQC247/hQ6D59KiJ/WsL8OgJ/h+/el55DnleagAAACV0RVh0ZGF0ZTpjcmVhdGUAMjAxNi0wOS0xNFQxMjozMDo0MC0wNDowMDycV9oAAAAldEVYdGRhdGU6bW9kaWZ5ADIwMTUtMTAtMTlUMTc6NTM6MjktMDQ6MDCLjSjjAAAAGXRFWHRTb2Z0d2FyZQBBZG9iZSBJbWFnZVJlYWR5ccllPAAAAABJRU5ErkJggg==');
#> }
#> 
#> #heatmap_Heatmap_heatmap_control .tab-content {
#>  padding: 1em 1.4em;
#>  border: 1px solid #ddd;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control .tabbable {
#>  margin-top: 4px;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control ul {
#>  border-bottom: 0px;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control ul li {
#>  margin-bottom: 0px;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control ul li a {
#>  color: #999;
#>  margin-right: 0px;
#>  border: 0px;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control ul li.active a {
#>  color: #555;
#>  border: 0px;
#>  background-color: #ddd;
#> }
#> 
#> #heatmap_Heatmap_heatmap_control ul li.active a:hover {
#>  cursor: pointer;
#> }
#> </style>
#>     <h5>Original heatmap</h5>
#>     <div id="heatmap_Heatmap_heatmap_resize">
#>       <div class="shiny-plot-output html-fill-item" data-brush-clip="TRUE" data-brush-delay="300" data-brush-delay-type="debounce" data-brush-direction="xy" data-brush-fill="#9cf" data-brush-id="heatmap_Heatmap_heatmap_brush" data-brush-opacity="0.6" data-brush-reset-on-new="FALSE" data-brush-stroke="#f00" data-click-clip="TRUE" data-click-id="heatmap_Heatmap_heatmap_click" id="heatmap_Heatmap_heatmap" style="width:450px;height:350px;"></div>
#>       <script>
#>              $('#heatmap_Heatmap_heatmap').html('<p style="position:relative;top:50%;">Making heatmap, please wait...</p>');
#>          </script>
#>     </div>
#>     <script>
#>          $("#heatmap_Heatmap_heatmap_resize").css("width", $("#heatmap_Heatmap_heatmap").width() + 4);
#>          $("#heatmap_Heatmap_heatmap_resize").css("height", $("#heatmap_Heatmap_heatmap").height() + 4);
#>      </script>
#>     <div id="heatmap_Heatmap_heatmap_control" style="display:none;">
#>       <div class="tabbable">
#>         <ul class="nav nav-tabs" data-tabsetid="3913">
#>           <li class="active">
#>             <a href="#tab-3913-1" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-search&#39;&gt;&lt;/i&gt;"><i class='fa fa-search'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-3913-2" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-brush&#39;&gt;&lt;/i&gt;"><i class='fa fa-brush'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-3913-3" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-images&#39;&gt;&lt;/i&gt;"><i class='fa fa-images'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-3913-4" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-expand-arrows-alt&#39;&gt;&lt;/i&gt;"><i class='fa fa-expand-arrows-alt'></i></a>
#>           </li>
#>         </ul>
#>         <div class="tab-content" data-tabsetid="3913">
#>           <div class="tab-pane active" data-value="&lt;i class=&#39;fa fa-search&#39;&gt;&lt;/i&gt;" id="tab-3913-1">
#>             <div id="heatmap_Heatmap_tabs-search">
#>               <div style="width:250px;float:left;">
#>                 <div class="form-group shiny-input-container">
#>                   <label class="control-label" id="heatmap_Heatmap_keyword-label" for="heatmap_Heatmap_keyword">Keywords</label>
#>                   <input id="heatmap_Heatmap_keyword" type="text" class="shiny-input-text form-control" value="" placeholder="Multiple keywords separated by &#39;,&#39;" data-update-on="change"/>
#>                 </div>
#>               </div>
#>               <div style="width:150px;float:left;padding-top:20px;padding-left:4px;">
#>                 <div class="form-group shiny-input-container">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input id="heatmap_Heatmap_search_regexpr" type="checkbox" class="shiny-input-checkbox"/>
#>                       <span>Regular expression</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>               </div>
#>               <div style="clear: both;"></div>
#>               <div id="heatmap_Heatmap_search_where" class="form-group shiny-input-radiogroup shiny-input-container shiny-input-container-inline" role="radiogroup" aria-labelledby="heatmap_Heatmap_search_where-label">
#>                 <label class="control-label" id="heatmap_Heatmap_search_where-label" for="heatmap_Heatmap_search_where">Which dimension to search?</label>
#>                 <div class="shiny-options-group">
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_search_where" value="1" checked="checked"/>
#>                     <span>on rows</span>
#>                   </label>
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_search_where" value="2"/>
#>                     <span>on columns</span>
#>                   </label>
#>                 </div>
#>               </div>
#>               <div id="heatmap_Heatmap_search_heatmaps" class="form-group shiny-input-checkboxgroup shiny-input-container" role="group" aria-labelledby="heatmap_Heatmap_search_heatmaps-label">
#>                 <label class="control-label" id="heatmap_Heatmap_search_heatmaps-label" for="heatmap_Heatmap_search_heatmaps">Which heatmaps to search?</label>
#>                 <div class="shiny-options-group">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input type="checkbox" name="heatmap_Heatmap_search_heatmaps" value="" checked="checked"/>
#>                       <span>loading</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>               </div>
#>               <div id="heatmap_Heatmap_search_extend" class="form-group shiny-input-checkboxgroup shiny-input-container" role="group" aria-labelledby="heatmap_Heatmap_search_extend-label">
#>                 <label class="control-label" id="heatmap_Heatmap_search_extend-label" for="heatmap_Heatmap_search_extend">Extend sub-heatmap to all heatmaps and annotations?</label>
#>                 <div class="shiny-options-group">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input type="checkbox" name="heatmap_Heatmap_search_extend" value="1"/>
#>                       <span>yes</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>               </div>
#>               <button id="heatmap_Heatmap_search_action" type="button" class="btn btn-default action-button"><span class="action-label">Search</span></button>
#>             </div>
#>             <p style="display:none;">Search Heatmap</p>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-brush&#39;&gt;&lt;/i&gt;" id="tab-3913-2">
#>             <div id="heatmap_Heatmap_tabs-brush">
#>               
#>                              <div class="form-group shiny-input-container" style="float:left; width:120px;">
#>                              <label>Brush border</label>
#>                              <div id="heatmap_Heatmap_color_pickers_border"></div>
#>                              </div>
#>                              <div class="form-group shiny-input-container" style="float:left; width:120px;">
#>                              <label>Brush fill</label>
#>                              <div id="heatmap_Heatmap_color_pickers_fill"></div>
#>                              </div>
#>                              <div style="clear:both;"></div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_color_pickers_border_width-label" for="heatmap_Heatmap_color_pickers_border_width">Border width</label>
#>                 <div>
#>                   <select class="shiny-input-select form-control" id="heatmap_Heatmap_color_pickers_border_width"><option value="1" selected>1px</option>
#> <option value="2">2px</option>
#> <option value="3">3px</option></select>
#>                   <script type="application/json" data-for="heatmap_Heatmap_color_pickers_border_width" data-eval="[&quot;render&quot;]">{"render":"{\n\t\t\t\t\t\t\t\t\t\toption: function(item, escape) {\n\t\t\t\t\t\t\t\t\t\t\treturn '<div><hr style=\"border-top:' + item.value + 'px solid black;\"><\/div>'\n\t\t\t\t\t\t\t\t\t\t}\n\t\t\t\t\t\t\t\t\t}","plugins":["selectize-plugin-a11y"]}</script>
#>                 </div>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_color_pickers_opacity-label" for="heatmap_Heatmap_color_pickers_opacity">Opacity</label>
#>                 <input class="js-range-slider" id="heatmap_Heatmap_color_pickers_opacity" data-skin="shiny" data-min="0" data-max="1" data-from="0.6" data-step="0.01" data-grid="true" data-grid-num="10" data-grid-snap="false" data-prettify-separator="," data-prettify-enabled="true" data-keyboard="true" data-data-type="number"/>
#>               </div>
#>             </div>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-images&#39;&gt;&lt;/i&gt;" id="tab-3913-3">
#>             <div id="heatmap_Heatmap_tabs-save-image">
#>               <div id="heatmap_Heatmap_heatmap_download_format" class="form-group shiny-input-radiogroup shiny-input-container shiny-input-container-inline" role="radiogroup" aria-labelledby="heatmap_Heatmap_heatmap_download_format-label">
#>                 <label class="control-label" id="heatmap_Heatmap_heatmap_download_format-label" for="heatmap_Heatmap_heatmap_download_format">Which format?</label>
#>                 <div class="shiny-options-group">
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_heatmap_download_format" value="1" checked="checked"/>
#>                     <span>png</span>
#>                   </label>
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_heatmap_download_format" value="2"/>
#>                     <span>pdf</span>
#>                   </label>
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_heatmap_download_format" value="3"/>
#>                     <span>svg</span>
#>                   </label>
#>                 </div>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_heatmap_download_image_width-label" for="heatmap_Heatmap_heatmap_download_image_width">Image width (in px)</label>
#>                 <input id="heatmap_Heatmap_heatmap_download_image_width" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_heatmap_download_image_height-label" for="heatmap_Heatmap_heatmap_download_image_height">Image height (in px)</label>
#>                 <input id="heatmap_Heatmap_heatmap_download_image_height" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <a aria-disabled="true" class="btn btn-default shiny-download-link disabled" download href="" id="heatmap_Heatmap_heatmap_download_button" tabindex="-1" target="_blank">
#>                 <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>                 Save image
#>               </a>
#>             </div>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-expand-arrows-alt&#39;&gt;&lt;/i&gt;" id="tab-3913-4">
#>             <div id="heatmap_Heatmap_tabs-resize">
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_heatmap_input_width-label" for="heatmap_Heatmap_heatmap_input_width">Box width</label>
#>                 <input id="heatmap_Heatmap_heatmap_input_width" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_heatmap_input_height-label" for="heatmap_Heatmap_heatmap_input_height">Box height</label>
#>                 <input id="heatmap_Heatmap_heatmap_input_height" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <button id="heatmap_Heatmap_heatmap_input_size_button" type="button" class="btn btn-default action-button"><span class="action-label">Change image size</span></button>
#>             </div>
#>           </div>
#>         </div>
#>       </div>
#>       <script>
#>              $('#heatmap_Heatmap_heatmap_download_image_width').val($('#heatmap_Heatmap_heatmap').width());
#>              $('#heatmap_Heatmap_heatmap_download_image_height').val($('#heatmap_Heatmap_heatmap').height());
#>              $('#heatmap_Heatmap_heatmap_input_width').val($('#heatmap_Heatmap_heatmap').width());
#>              $('#heatmap_Heatmap_heatmap_input_height').val($('#heatmap_Heatmap_heatmap').height());
#>          </script>
#>     </div>
#>   </div>
#>   <div id="heatmap_Heatmap_sub_heatmap_group" style="width:400; height:350;">
#>     <script>
#> 
#> $(function() {
#> 
#>  $("#heatmap_Heatmap_sub_heatmap_control").width($("#heatmap_Heatmap_sub_heatmap").width());
#> 
#>  $("#heatmap_Heatmap_sub_heatmap_resize").resizable({
#>      stop: function( event, ui ) {
#>          document.getElementById("heatmap_Heatmap_mask2").remove();
#>          $("#heatmap_Heatmap_sub_heatmap").height(ui.size.height - 4);
#>          $("#heatmap_Heatmap_sub_heatmap").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_sub_heatmap img").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_sub_heatmap img").height(ui.size.height - 4);
#>      },
#>      start: function(event, ui) {
#>          var mask = document.createElement("div");
#>          mask.setAttribute("style", "position:absolute;top:0;background-color:rgba(255, 255, 0, 0.5)");
#>          mask.setAttribute("id", "heatmap_Heatmap_mask2");
#>          $("#heatmap_Heatmap_sub_heatmap_resize").append(mask);
#>      },
#>      resize: function(event, ui) {
#>          $("#heatmap_Heatmap_mask2").width(ui.size.width);
#>          $("#heatmap_Heatmap_mask2").height(ui.size.height);
#>          $("#heatmap_Heatmap_sub_heatmap").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_sub_heatmap").height(ui.size.height - 4);
#>          $("#heatmap_Heatmap_sub_heatmap img").width(ui.size.width - 4);
#>          $("#heatmap_Heatmap_sub_heatmap img").height(ui.size.height - 4);
#> 
#>          $("#heatmap_Heatmap_sub_heatmap_control").width(ui.size.width);
#> 
#>          $('#heatmap_Heatmap_sub_heatmap_input_width').val(ui.size.width - 4);
#>          $('#heatmap_Heatmap_sub_heatmap_input_height').val(ui.size.height - 4);
#> 
#>          if(parseInt($('#heatmap_Heatmap_sub_heatmap_download_format').find('input').filter(':checked').val()) == 2) {
#>              width_in_inch = Math.round((ui.size.width - 4)*10/100*4/3)/10;
#>              height_in_inch = Math.round((ui.size.height - 4)*10/100*4/3)/10;
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_width').val(width_in_inch);
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_height').val(height_in_inch);
#>          } else {
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_width').val(ui.size.width - 4);
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_height').val(ui.size.height - 4);
#>          }
#>      },
#>      zIndex: 0,
#>      containment: false
#>  });
#>  
#>  
#>  $('#heatmap_Heatmap_sub_heatmap_input_size_button').click(function(){
#>      var width = $('#heatmap_Heatmap_sub_heatmap_input_width').val();
#>      width = parseInt(width);
#>      var height = $('#heatmap_Heatmap_sub_heatmap_input_height').val();
#>      height = parseInt(height);
#>      $('#heatmap_Heatmap_sub_heatmap_resize').width(width + 4);
#>      $('#heatmap_Heatmap_sub_heatmap').width(width);
#>      $('#heatmap_Heatmap_sub_heatmap img').width(width);
#>      $('#heatmap_Heatmap_sub_heatmap_resize').height(height + 4);
#>      $('#heatmap_Heatmap_sub_heatmap').height(height);
#>      $('#heatmap_Heatmap_sub_heatmap img').height(height);
#>      $('#heatmap_Heatmap_sub_heatmap_download_image_width').val(width);
#>      $('#heatmap_Heatmap_sub_heatmap_download_image_height').val(height);
#>      $("#heatmap_Heatmap_sub_heatmap_control").width(width);
#>  });
#> 
#>  $('#heatmap_Heatmap_sub_heatmap_download_format').change(function() {
#>      var width = $('#heatmap_Heatmap_sub_heatmap_input_width').val();
#>      width = parseInt(width);
#>      var height = $('#heatmap_Heatmap_sub_heatmap_input_height').val();
#>      height = parseInt(height);
#>      if(parseInt($(this).find('input').filter(':checked').val()) == 2) {
#>          width_in_inch = Math.round(width*10/100*4/3)/10;
#>          height_in_inch = Math.round(height*10/100*4/3)/10;
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_width').val(width_in_inch);
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_height').val(height_in_inch);
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_width').prev().text('Image width (in inch)');
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_height').prev().text('Image height (in inch)');
#>      } else {
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_width').val(width);
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_height').val(height);
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_width').prev().text('Image width (in px)');
#>          $('#heatmap_Heatmap_sub_heatmap_download_image_height').prev().text('Image height (in px)');
#>      }
#>  });
#>  
#> 
#>  Shiny.addCustomMessageHandler('heatmap_Heatmap_sub_initialized', function(message) {
#>      if(message == "on") {
#>          $('#heatmap_Heatmap_sub_heatmap_control').css("display", "block");
#>      } else {
#>          $('#heatmap_Heatmap_sub_heatmap_control').css("display", "none");
#>      }
#>  });
#> 
#>  
#>  var objs2 = $('#heatmap_Heatmap_sub_heatmap_control li a');
#>  $(objs2[0]).attr("title", "Configure sub-heatmap");
#>  $(objs2[1]).attr("title", "Export to table");
#>  $(objs2[2]).attr("title", "Save sub-heatmap as an image");
#>  $(objs2[3]).attr("title", "Resize sub-heatmap");
#> 
#>  var href = $(objs2[0]).attr("href");
#>  $(href).attr("visible", "0")
#>  $(objs2[0]).css("background-color", "white");
#>  $(href).parent().css("display", "none");
#> 
#>  for(var i = 0; i < objs2.length; i ++) {
#>      $(objs2[i]).hover(function() {
#>          var tooltip = $("<span class='ui-widget-shadow'>" + $(this).attr("title") + "</span>");
#>          tooltip.css("position", "absolute").
#>                  css("z-index", "100").
#>                  css("bottom", "120%").
#>                  css("background-color", "white").
#>                  css("border", "1px solid #dddddd").
#>                  css("border-radius", "4px").
#>                  css("padding", "4px 12px").
#>                  css("color", "black").
#>                  css("white-space", "nowrap");
#>          tooltip.css("left", "-50%");
#>          $(this).append(tooltip);
#>      }, function() {
#>          $(this).find("span").last().remove();
#>      });
#> 
#>      $(objs2[i]).click(function() {
#>          var href = $(this).attr("href");
#>          if($(href).attr("visible") == undefined) {
#>              if($(href).hasClass("active")) {
#>                  $(href).attr("visible", "1")
#>              }
#>          }
#>          if($(href).attr("visible") == "1") {
#>              $(href).attr("visible", "0");
#>              $(href).parent().css("display", "none");
#>              $(this).css("background-color", "white");
#>              
#>          } else {
#>              $(objs2[0]).css("background-color", "white");
#>              $(objs2[1]).css("background-color", "white");
#>              $(objs2[2]).css("background-color", "white");
#>              $(objs2[3]).css("background-color", "white");
#> 
#>              $($(objs2[0]).attr("href")).attr("visible", 0);
#>              $($(objs2[1]).attr("href")).attr("visible", 0);
#>              $($(objs2[2]).attr("href")).attr("visible", 0);
#>              $($(objs2[3]).attr("href")).attr("visible", 0);
#> 
#>              $(href).attr("visible", "1");
#>              $(href).parent().css("display", "block");
#>              $(this).css("background-color", "#ddd");
#>          }
#>          false;
#>      })
#>  }
#> 
#>  $('#heatmap_Heatmap_show_cell_fun_checkbox').next().hover(function() {
#>      var tooltip = $("<span class='ui-widget-shadow'>" + "Graphics defined by <code>cell_fun</code> or <code>layer_fun</code>." + "</span>");
#>      tooltip.css("position", "absolute").
#>              css("z-index", "100").
#>              css("bottom", "110%").
#>              css("background-color", "white").
#>              css("border", "1px solid #dddddd").
#>              css("border-radius", "4px").
#>              css("padding", "4px 12px").
#>              css("color", "black").
#>              css("max-width", "600px");
#>      tooltip.css("left", "0");
#>      $(this).append(tooltip);
#>  }, function() {
#>      $(this).find("span").last().remove();
#>  });
#> 
#>  $('#heatmap_Heatmap_fill_figure_checkbox').next().hover(function() {
#>      var tooltip = $("<span class='ui-widget-shadow'>" + "When the sub-heatmap has width or height in absolute units, it controls whether to ignore them and fill the sub-heatmap 100% to the figure region." + "</span>");
#>      tooltip.css("position", "absolute").
#>              css("z-index", "100").
#>              css("bottom", "110%").
#>              css("background-color", "white").
#>              css("border", "1px solid #dddddd").
#>              css("border-radius", "4px").
#>              css("padding", "4px 12px").
#>              css("color", "black").
#>              css("max-width", "600px");
#>      tooltip.css("left", "0");
#>      $(this).append(tooltip);
#>  }, function() {
#>      $(this).find("span").last().remove();
#>  });
#>  
#> });
#> </script>
#> 
#> <style>
#> #heatmap_Heatmap_sub_heatmap_group {
#>  padding-bottom: 10px;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_group {
#>  padding-right: 10px;
#> }
#> #heatmap_Heatmap_sub_heatmap_resize {
#>  position: relative;
#>  border: 1px solid grey;
#> }
#> #heatmap_Heatmap_sub_heatmap {
#>  display: block;
#>  margin: auto;
#> }
#> #heatmap_Heatmap_sub_heatmap_group .checkbox {
#>  padding:2px 0px;
#>  margin:0px
#> }
#> #heatmap_Heatmap_sub_heatmap_group .form-group {
#>  padding: 0px;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control .ui-icon, 
#> #heatmap_Heatmap_sub_heatmap_control .ui-widget-content .ui-icon {
#>     background-image: url('data:image/png;base64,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');
#> }
#> 
#> #heatmap_Heatmap_sub_tabs-setting .form-group {
#>  margin-bottom: 0px;
#> }
#> 
#> 
#> #heatmap_Heatmap_sub_heatmap_control .tab-content {
#>  padding: 1em 1.4em;
#>  border: 1px solid #ddd;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control .tabbable {
#>  margin-top: 4px;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control ul {
#>  border-bottom: 0px;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control ul li {
#>  margin-bottom: 0px;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control ul li a {
#>  color: #999;
#>  margin-right: 0px;
#>  border: 0px;
#> 
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control ul li.active a {
#>  color: #555;
#>  border: 0px;
#>  background-color: #ddd;
#> }
#> 
#> #heatmap_Heatmap_sub_heatmap_control ul li.active a:hover {
#>  cursor: pointer;
#> }
#> </style>
#>     <h5>Selected sub-heatmap</h5>
#>     <div id="heatmap_Heatmap_sub_heatmap_resize">
#>       <div class="shiny-plot-output html-fill-item" id="heatmap_Heatmap_sub_heatmap" style="width:400px;height:350px;"></div>
#>     </div>
#>     <script>
#>          $("#heatmap_Heatmap_sub_heatmap_resize").css("width", $("#heatmap_Heatmap_sub_heatmap").width() + 4);
#>          $("#heatmap_Heatmap_sub_heatmap_resize").css("height", $("#heatmap_Heatmap_sub_heatmap").height() + 4);
#>      </script>
#>     <div id="heatmap_Heatmap_sub_heatmap_control" style="display:none;">
#>       <div class="tabbable">
#>         <ul class="nav nav-tabs" data-tabsetid="9919">
#>           <li class="active">
#>             <a href="#tab-9919-1" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-tasks&#39;&gt;&lt;/i&gt;"><i class='fa fa-tasks'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-9919-2" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-table&#39;&gt;&lt;/i&gt;"><i class='fa fa-table'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-9919-3" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-images&#39;&gt;&lt;/i&gt;"><i class='fa fa-images'></i></a>
#>           </li>
#>           <li>
#>             <a href="#tab-9919-4" data-toggle="tab" data-bs-toggle="tab" data-value="&lt;i class=&#39;fa fa-expand-arrows-alt&#39;&gt;&lt;/i&gt;"><i class='fa fa-expand-arrows-alt'></i></a>
#>           </li>
#>         </ul>
#>         <div class="tab-content" data-tabsetid="9919">
#>           <div class="tab-pane active" data-value="&lt;i class=&#39;fa fa-tasks&#39;&gt;&lt;/i&gt;" id="tab-9919-1">
#>             <div id="heatmap_Heatmap_sub_tabs-setting">
#>               <div>
#>                 <div style="float:left;width:150px">
#>                   <div class="form-group shiny-input-container">
#>                     <div class="checkbox">
#>                       <label>
#>                         <input id="heatmap_Heatmap_show_row_names_checkbox" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                         <span>Show row names</span>
#>                       </label>
#>                     </div>
#>                   </div>
#>                 </div>
#>                 <div style="float:left;width:160px">
#>                   <div class="form-group shiny-input-container">
#>                     <div class="checkbox">
#>                       <label>
#>                         <input id="heatmap_Heatmap_show_column_names_checkbox" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                         <span>Show column names</span>
#>                       </label>
#>                     </div>
#>                   </div>
#>                 </div>
#>                 <div style="clear: both;"></div>
#>               </div>
#>               <div>
#>                 <div class="form-group shiny-input-container">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input id="heatmap_Heatmap_show_annotation_checkbox" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                       <span>Show heatmap annotations</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>                 <div class="form-group shiny-input-container">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input id="heatmap_Heatmap_show_cell_fun_checkbox" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                       <span>Show cell decorations</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>                 <div class="form-group shiny-input-container">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input id="heatmap_Heatmap_fill_figure_checkbox" type="checkbox" class="shiny-input-checkbox"/>
#>                       <span>Fill figure region</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>               </div>
#>               <hr/>
#>               <div>
#>                 <div class="form-group shiny-input-container">
#>                   <div class="checkbox">
#>                     <label>
#>                       <input id="heatmap_Heatmap_remove_empty_checkbox" type="checkbox" class="shiny-input-checkbox"/>
#>                       <span>Remove empty rows and columns</span>
#>                     </label>
#>                   </div>
#>                 </div>
#>                 
#>                      <p style="padding-top:4px;">
#>                      Remove <input id="heatmap_Heatmap_post_remove" type="number" class="form-control" min="1" value="1" style="width:60px;display:inline;"/>
#>                      <span id="heatmap_Heatmap_post_remove_which">rows</span> from 
#>                      <select id="heatmap_Heatmap_post_remove_dimension" class="form-control" style="width:auto;display:inline;">
#>                      <option value="top" selected>top</option>
#>                      <option value="bottom">bottom</option>
#>                      <option value="left">left</option>
#>                      <option value="right">right</option></select>
#>                      </p>
#>                          
#>                 <button id="heatmap_Heatmap_post_remove_submit" type="button" class="btn btn-default action-button"><span class="action-label">Remove</span></button>
#>                 <button id="heatmap_Heatmap_post_remove_reset" type="button" class="btn btn-default action-button"><span class="action-label">Reset</span></button>
#>                 <script>
#>                              $('#heatmap_Heatmap_post_remove_dimension').change(function() {
#>                                  if($(this).val() == 1 || $(this).val() == 2) {
#>                                      $('#heatmap_Heatmap_post_remove_which').text('rows');
#>                                  } else {
#>                                      $('#heatmap_Heatmap_post_remove_which').text('columns');
#>                                  }
#>                              });
#>                          </script>
#>               </div>
#>               <hr/>
#>               <p style="max-width:300px;">Click the button below to turn the sub-heatmap into an interactive app.</p>
#>               <button id="heatmap_Heatmap_open_modal" type="button" class="btn btn-default action-button"><span class="action-label">Interactivate sub-heatmap</span></button>
#>             </div>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-table&#39;&gt;&lt;/i&gt;" id="tab-9919-2">
#>             <div id="heatmap_Heatmap_sub_tabs-table">
#>               <p>Export values in sub-heatmaps as a text table.</p>
#>               <button id="heatmap_Heatmap_open_table" type="button" class="btn btn-default action-button"><span class="action-label">Open table</span></button>
#>             </div>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-images&#39;&gt;&lt;/i&gt;" id="tab-9919-3">
#>             <div id="heatmap_Heatmap_sub_tabs-save-image">
#>               <div id="heatmap_Heatmap_sub_heatmap_download_format" class="form-group shiny-input-radiogroup shiny-input-container shiny-input-container-inline" role="radiogroup" aria-labelledby="heatmap_Heatmap_sub_heatmap_download_format-label">
#>                 <label class="control-label" id="heatmap_Heatmap_sub_heatmap_download_format-label" for="heatmap_Heatmap_sub_heatmap_download_format">Which format?</label>
#>                 <div class="shiny-options-group">
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_sub_heatmap_download_format" value="1" checked="checked"/>
#>                     <span>png</span>
#>                   </label>
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_sub_heatmap_download_format" value="2"/>
#>                     <span>pdf</span>
#>                   </label>
#>                   <label class="radio-inline">
#>                     <input type="radio" name="heatmap_Heatmap_sub_heatmap_download_format" value="3"/>
#>                     <span>svg</span>
#>                   </label>
#>                 </div>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_sub_heatmap_download_image_width-label" for="heatmap_Heatmap_sub_heatmap_download_image_width">Image width (in px)</label>
#>                 <input id="heatmap_Heatmap_sub_heatmap_download_image_width" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_sub_heatmap_download_image_height-label" for="heatmap_Heatmap_sub_heatmap_download_image_height">Image height (in px)</label>
#>                 <input id="heatmap_Heatmap_sub_heatmap_download_image_height" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <a aria-disabled="true" class="btn btn-default shiny-download-link disabled" download href="" id="heatmap_Heatmap_sub_heatmap_download_button" tabindex="-1" target="_blank">
#>                 <i class="fas fa-download" role="presentation" aria-label="download icon"></i>
#>                 Save image
#>               </a>
#>             </div>
#>           </div>
#>           <div class="tab-pane" data-value="&lt;i class=&#39;fa fa-expand-arrows-alt&#39;&gt;&lt;/i&gt;" id="tab-9919-4">
#>             <div id="heatmap_Heatmap_sub_tabs-resize">
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_sub_heatmap_input_width-label" for="heatmap_Heatmap_sub_heatmap_input_width">Box width</label>
#>                 <input id="heatmap_Heatmap_sub_heatmap_input_width" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <div class="form-group shiny-input-container">
#>                 <label class="control-label" id="heatmap_Heatmap_sub_heatmap_input_height-label" for="heatmap_Heatmap_sub_heatmap_input_height">Box height</label>
#>                 <input id="heatmap_Heatmap_sub_heatmap_input_height" type="number" class="shiny-input-number form-control" value="0" data-update-on="change"/>
#>               </div>
#>               <button id="heatmap_Heatmap_sub_heatmap_input_size_button" type="button" class="btn btn-default action-button"><span class="action-label">Change image size</span></button>
#>             </div>
#>           </div>
#>         </div>
#>       </div>
#>       <script>
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_width').val($('#heatmap_Heatmap_sub_heatmap').width());
#>              $('#heatmap_Heatmap_sub_heatmap_download_image_height').val($('#heatmap_Heatmap_sub_heatmap').height());
#>              $('#heatmap_Heatmap_sub_heatmap_input_width').val($('#heatmap_Heatmap_sub_heatmap').width());
#>              $('#heatmap_Heatmap_sub_heatmap_input_height').val($('#heatmap_Heatmap_sub_heatmap').height());
#>          </script>
#>     </div>
#>   </div>
#>   <div id="heatmap_Heatmap_output_wrapper" style="width: 850px">
#>     <script>
#> 
#> $(function() {
#> 
#>  if('FALSE' == 'TRUE') {
#>      var default_message = "Retrieving from server... Don't move mouse.";
#>      $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute','right':-10000,'left':'auto'});
#>      if('click' == "hover") {
#>          var c729af95f_absX;
#>          var c729af95f_absY;
#>          $('#heatmap_Heatmap_heatmap').mousemove(function(e) {
#>              c729af95f_absX = e.pageX;
#>              c729af95f_absY = e.pageY;
#>          })
#>          $('#heatmap_Heatmap_heatmap').mousestop(function() {
#>              if($('#heatmap_Heatmap_heatmap_brush').length == 0) {
#>                  $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute', 'left':c729af95f_absX, 'right':'auto', 'top':c729af95f_absY});
#>              }
#>          });
#>      }
#>      if('click' == "click") {
#>          $('#heatmap_Heatmap_heatmap').click(function(e) {
#>              $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute', 'left':e.pageX, 'right':'auto', 'top':e.pageY});
#>              
#>          });
#>      }
#>      if('click' == "dblclick") {
#>          $('#heatmap_Heatmap_heatmap').dblclick(function(e) {
#>              $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute', 'left':e.pageX, 'right':'auto', 'top':e.pageY});
#>          });
#>      }
#> 
#>      // brush also turns output visible
#>      var c729af95f_brush_x1;
#>      var c729af95f_brush_x2;
#>      var c729af95f_brush_y1;
#>      var c729af95f_brush_y2;
#>      $('#heatmap_Heatmap_heatmap').mousedown(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_brush_x1 = e.pageX - parentOffset.left;
#>          c729af95f_brush_y1 = e.pageY - parentOffset.top;
#>      }).mouseup(function(e) {
#>          var parentOffset = $(this).offset();
#>          c729af95f_brush_x2 = e.pageX - parentOffset.left;
#>          c729af95f_brush_y2 = e.pageY - parentOffset.top;
#>          if(c729af95f_brush_x1 != c729af95f_brush_x2 || c729af95f_brush_y1 != c729af95f_brush_y2) {
#>              $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute', 'left':e.pageX, 'right':'auto', 'top':e.pageY});
#>          }
#>      }); 
#> 
#>      $('#heatmap_Heatmap_output_wrapper').mouseleave(function() {
#>          $('#heatmap_Heatmap_output_wrapper div').html(default_message);
#>          $('#heatmap_Heatmap_output_wrapper').css({'position':'absolute','right':-10000,'left':'auto'});
#>      })
#>  }
#>  
#> });
#> 
#> 
#> </script>
#> 
#> <style>
#> 
#> #heatmap_Heatmap_info {
#>  max-width: 850pxpx;
#> }
#> 
#> #heatmap_Heatmap_output_wrapper {
#>  background-color: white
#> }
#> 
#> #heatmap_Heatmap_output_wrapperkjsfis {
#>  border: 1px solid #CCC;
#>  padding: 4px 10px;
#>  border-radius: 4px;
#> }
#> </style>
#>     <h5>Output</h5>
#>     <div id="heatmap_Heatmap_info" class="shiny-html-output"></div>
#>   </div>
#>   <style>
#>          .heatmap_Heatmap_widget #heatmap_Heatmap_heatmap_group {
#>              display:table-cell;
#>          }
#>          .heatmap_Heatmap_widget #heatmap_Heatmap_sub_heatmap_group {
#>              display:table-cell;
#>          }
#>      </style>
#> </div>
#> <script>VizModules.heatmapFitWidth({"id":"heatmap_Heatmap","root":".heatmap_Heatmap_widget","panels":["heatmap","sub_heatmap"],"output":true});</script>
```
