# Shared by the volcano and MA modules, which group genes the same way and hand
# them to the same VizModules scatter plot.

# Columns the common tools write their results in, first match wins. Adjusted
# p-values come first, so a raw one is used only when there is nothing else.
.de_lfc_names <- c("log2FoldChange", "logFC", "LFC", "log2FC", "avg_log2FC", "avg_logFC")
.de_p_names <- c(
    "padj", "FDR", "adj.P.Val", "adj.p", "p.adjust", "p_val_adj", "qvalue", "svalue",
    "pvalue", "PValue", "P.Value", "pval", "p_val", "p"
)

# Inputs and colour keys the wrapped scatter module does not take.
.de_scatter_keys <- c("sig.by", "sig.thresh", "fc.thresh", "color.up", "color.down", "color.ns")


#' The caller's column for a volcano or MA default, or the first known one
#'
#' @param data A results data frame.
#' @param defaults The caller's defaults.
#' @param key The default to fill.
#' @param candidates Column names to look for.
#' @param what What the column holds, for the error message.
#' @return A column name; an error when there is none.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_de_column
#' @keywords internal
.de_column <- function(data, defaults, key, candidates, what) {
    column <- defaults[[key]] %||% .detect_column(data, candidates, numeric = TRUE)
    if (is.null(column)) {
        stop("Could not find ", what, ". Please specify one in defaults$", key, ".", call. = FALSE)
    }
    column
}


#' Defaults the volcano and MA modules share
#'
#' @param data A results data frame, or `NULL`.
#' @param defaults The module's defaults so far, with `x.by` and `y.by`.
#' @return `defaults` with the grouping, threshold, hover and colour entries added.
#'
#' @author Jacob Martin, Jared Andrews
#' @rdname INTERNAL_de_scatter_defaults
#' @keywords internal
.de_scatter_defaults <- function(data, defaults) {
    base <- list(
        color.by = "group", show.others = FALSE, sig.thresh = 0.05, fc.thresh = 0,
        color.up = "red", color.down = "blue", color.ns = "lightgray",
        hover.data = intersect(c("symbol", defaults$x.by, defaults$y.by), names(data))
    )
    out <- c(defaults, base[setdiff(names(base), names(defaults))])
    # The group colours reach the wrapped scatter module through its own
    # `color.panel` key, which seeds its colour picker and its reset. A caller
    # that sets `color.panel` directly wins over the three scalar keys above.
    if (!"color.panel" %in% names(out)) out$color.panel <- .de_group_colors(out)
    out
}


#' Named Up/Down/n.s. colour vector from a volcano/MA defaults list
#'
#' @param defaults A defaults list as returned by `.volcano_defaults()` or
#'   `.ma_defaults()`.
#' @return A named character vector with `Up`, `Down`, and `n.s.` entries.
#'
#' @author Jacob Martin
#' @rdname INTERNAL_de_group_colors
#' @keywords internal
.de_group_colors <- function(defaults) {
    c(
        "Up" = defaults[["color.up"]] %||% "red",
        "Down" = defaults[["color.down"]] %||% "blue",
        "n.s." = defaults[["color.ns"]] %||% "lightgray"
    )
}


#' Add the Up/Down/n.s. column to a results table
#'
#' The new column is always `group`. A column of that name already in the table
#' is kept as `group.1`.
#'
#' @param data A results data frame.
#' @param lfc,p Column names, or `NULL` to call every gene `"n.s."`.
#' @param sig.thresh,fc.thresh The thresholds. A gene is called when its p-value
#'   is below the first and its absolute fold change at least the second, as in
#'   the deHeatmap module.
#' @return `data` with the factor `group` added.
#'
#' @author Jacob Martin, Jared Andrews
#' @rdname INTERNAL_de_add_group
#' @keywords internal
.de_add_group <- function(data, lfc = NULL, p = NULL, sig.thresh = 0.05, fc.thresh = 0) {
    data <- as.data.frame(data)
    if ("group" %in% names(data)) {
        names(data)[names(data) == "group"] <- utils::tail(make.unique(c(names(data), "group")), 1)
    }
    # A filter can leave no rows, which a single value could not fill.
    group <- rep("n.s.", nrow(data))
    if (!is.null(lfc) && !is.null(p)) {
        called <- !is.na(data[[p]]) & data[[p]] < sig.thresh & !is.na(data[[lfc]])
        change <- data[[lfc]]
        group[called & change > 0 & change >= fc.thresh] <- "Up"
        group[called & change < 0 & change <= -fc.thresh] <- "Down"
    }
    data$group <- factor(group, levels = c("n.s.", "Up", "Down"))
    data
}


#' Shared server of the volcano and MA modules
#'
#' Groups the genes by the thresholds and hands them to the VizModules scatter
#' module, with defaults that follow the data.
#'
#' @param id,data,hide.inputs,hide.tabs,defaults As for the module servers.
#' @param make_defaults `function(data, defaults)` returning the module's defaults.
#' @param lfc.key,p.key The inputs holding the fold change and the significance
#'   column.
#' @param plot_p Logical; whether the significance column is an axis, on which a
#'   p-value of zero has no place.
#' @return The wrapped module's source-data reactive.
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotServer
#' @author Jacob Martin, Jared Andrews
#' @rdname INTERNAL_de_scatter_server
#' @keywords internal
.de_scatter_server <- function(id, data, hide.inputs, hide.tabs, defaults, make_defaults, lfc.key, p.key,
                               plot_p = FALSE) {
    stopifnot(is.reactive(data))
    initial <- .sci_initial_data(data, function(x) make_defaults(x, defaults)) %||% make_defaults(NULL, defaults)
    scatter_defaults <- initial[setdiff(names(initial), .de_scatter_keys)]
    # Without data yet, `initial` has no columns, so these are named here.
    follow <- c("x.by", "y.by", "hover.data", intersect("x.adj.fxn", names(initial)))
    scatter_defaults[follow] <- .sci_follow_defaults(data, function(x) make_defaults(x, defaults), follow, defaults)

    grouped <- moduleServer(id, function(input, output, session) {
        observeEvent(input$reset, {
            d <- .sci_soft_errors(make_defaults(data(), defaults))
            if (!is.null(input$sig.by)) update_viz_select(session, "sig.by", selected = get_default(d, "sig.by", ""))
            for (k in c("sig.thresh", "fc.thresh")) updateNumericInput(session, k, value = get_default(d, k, 0))
        })

        reactive({
            df <- data()
            req(df)
            isolate_fn <- setup_auto_update_logic(input)
            vals <- list(
                x.by = isolate_fn(input$x.by), y.by = isolate_fn(input$y.by), sig.by = isolate_fn(input$sig.by),
                y.adj.fxn = isolate_fn(input$y.adj.fxn),
                sig.thresh = isolate_fn(input$sig.thresh), fc.thresh = isolate_fn(input$fc.thresh)
            )
            .sci_soft_errors({
                df <- as.data.frame(df)
                d <- make_defaults(df, defaults)
                vals <- .sci_fill_inputs(vals, lapply(stats::setNames(names(vals), names(vals)), function(k) {
                    get_default(d, k, NULL)
                }))
                # A column left over from another dataset gives way to this one's.
                column <- function(key) if (isTRUE(vals[[key]] %in% names(df))) vals[[key]] else get_default(d, key, "")
                p <- column(p.key)
                df <- .de_add_group(df, column(lfc.key), p, vals$sig.thresh, vals$fc.thresh)
                if (plot_p && identical(vals$y.adj.fxn, "neg_log10")) {
                    df[[p]] <- pmax(ifelse(is.na(df[[p]]), 1, df[[p]]), .Machine$double.xmin)
                }
                df
            })
        })
    })

    dittoViz_scatterPlotServer(
        id = id,
        data = grouped,
        # The group colours are the wrapped module's own "Color palette" picker, so
        # they stay editable and reset with everything else. The rest of its Colors
        # tab describes a continuous scale and contour lines, which neither plot uses.
        hide.inputs = c(
            hide.inputs, "custom.models", "custom.model.enable",
            "min.color", "max.color", "contour.color", "contour.linetype"
        ),
        hide.tabs = hide.tabs,
        defaults = scatter_defaults
    )
}
