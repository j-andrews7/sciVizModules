# Values for the uniform Axes tab, which the shared plotly finishing stack
# (VizModules::create_axis_styles()) needs before it can style a figure.
test_axes_inputs <- function() {
    list(
        axis.showline = TRUE, axis.mirror = TRUE, axis.linecolor = "#000000", axis.linewidth = 1,
        axis.ticks = "outside", axis.ticklen = 5, axis.tickwidth = 1, axis.tickcolor = "#000000",
        axis.tickangle.x = 0, axis.tickangle.y = 0, axis.tickfont.size.x = 12, axis.tickfont.size.y = 12,
        axis.tickfont.color.x = "#000000", axis.tickfont.color.y = "#000000", axis.tickfont.family = "Arial",
        axis.title.font.size = 14, axis.title.font.color = "#000000", axis.title.font.family = "Arial",
        show.grid.x = FALSE, show.grid.y = FALSE, grid.color = "#EEEEEE"
    )
}

# Values for the uniform Legend tab, all set away from their defaults.
test_legend_inputs <- function() {
    list(
        legend.show = FALSE, legend.font.family = "Courier New", legend.font.color = "#123456",
        legend.title.size = 16, legend.text.size = 11
    )
}

# Values for the shape-styling controls on the uniform Plotly tab.
test_shape_inputs <- function() {
    list(
        shape.fill = "#FF0000", shape.line.color = "#00FF00", shape.line.width = 3,
        shape.linetype = "dash", shape.opacity = 0.5
    )
}

# Values for the uniform Annotations tab, with any given here replacing them.
test_annotation_inputs <- function(...) {
    utils::modifyList(list(
        annotate.by = "", highlight.points = "", highlight.color = "#00FFF7", highlight.size = 7,
        highlight.border.color = "#000000", highlight.border.width = 1, highlight.auto.annotate = TRUE,
        annotation.color = "black", annotation.ax = 20, annotation.ay = -20, annotation.size = 10,
        annotation.showarrow = TRUE, annotation.arrowcolor = "black", annotation.arrowhead = 2,
        annotation.arrowwidth = 1.5
    ), list(...))
}

# The values a module's inputs start with, read from the HTML of its inputs UI,
# where every id starts with `prefix`. `controls` names every control the user
# can change, including those whose starting value the server fills in.
ui_initial_values <- function(ui, prefix) {
    html <- as.character(ui)
    find <- function(pattern) regmatches(html, gregexpr(pattern, html, perl = TRUE))[[1]]
    attribute <- function(tag, name) {
        hit <- regmatches(tag, regexec(paste0("[ ]", name, '="([^"]*)"'), tag))[[1]]
        if (length(hit)) hit[2] else NA_character_
    }
    own <- function(id) !is.na(id) && startsWith(id, prefix)
    bare <- function(id) substring(id, nchar(prefix) + 1)

    values <- list()
    for (tag in find("<input[^>]*>")) {
        id <- attribute(tag, "id")
        if (!own(id)) next
        value <- attribute(tag, "value")
        values[[bare(id)]] <- switch(attribute(tag, "type"),
            number = if (is.na(value) || value == "NA") NA else as.numeric(value),
            checkbox = grepl("checked", tag),
            text = if (is.na(attribute(tag, "data-init-value"))) {
                if (is.na(value)) "" else value
            } else {
                attribute(tag, "data-init-value")
            }
        )
    }
    for (script in find('<script[^>]*type="application/json"[^>]*data-for="[^"]+"[^>]*>.*?</script>')) {
        id <- attribute(script, "data-for")
        if (!own(id)) next
        config <- jsonlite::fromJSON(sub("^<script[^>]*>(.*)</script>$", "\\1", script))
        selected <- config$config$selectedValue
        if (is.null(selected)) selected <- config$selectedValue
        if (!is.null(selected)) values[[bare(id)]] <- unlist(selected)
    }
    labelled <- sub('^id="(.*)-label"$', "\\1", find('id="[^"]+-label"'))
    labelled <- labelled[startsWith(labelled, prefix)]
    list(values = values, controls = unique(c(names(values), bare(labelled))))
}
