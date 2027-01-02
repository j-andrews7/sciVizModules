#' Input UI components for the maPlot module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `maPlotServer()` and `maPlotOutputUI()` functions.
#'
#' @details The user inputs for this module are separated from the outputs to allow for
#' more flexible UI design.
#'
#' The inputs will automatically be organized into a grid layout via the [VizModules::organize_inputs()] function,
#' with `columns` controlling the number of columns in the grid.
#'
#' Defaults can be set for each input by providing a named list of values to the `defaults` argument.
#' This module wraps [VizModules::dittoViz_scatterPlotInputsUI()] and adds MA-specific controls.
#' The base scatter plot UI components and their input IDs (e.g. `x.by`, `y.by`,
#' `color.by`, `hover.data`) are documented in [VizModules::dittoViz_scatterPlotInputsUI()];
#' only the MA-specific additions are described here.
#'
#' Additional inputs specific to MA plots are added to control significance thresholds and colors:
#'
#' - `sig.by`: Significance column used for grouping (auto-detected: padj, FDR, adj.P.Val, ...)
#' - `sig.thresh`: Significance threshold (default 0.05)
#' - `fc.thresh`: Log2 fold change threshold (default 0)
#'
#' Group colors are the wrapped module's own "Color palette" picker on its
#' **Colors** tab, seeded from `color.up` / `color.down` / `color.ns` (defaults:
#' red / blue / lightgray) and therefore fully editable and covered by Reset.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `x.by` - X-axis variable (auto-detected from mean abundance columns: baseMean, logCPM, AveExpr)
#' - `y.by` - Y-axis variable (auto-detected from the fold change columns DESeq2, edgeR, limma and Seurat write)
#' - `color.by` - Coloring variable (default: "group", auto-generated from thresholds)
#' - `x.adj.fxn` - X adjustment function (default: "log10" for DESeq2's `baseMean`, none for the
#'   abundances edgeR and limma write, which are already logged)
#' - `show.others` - Show others (default: FALSE)
#' - `hover.data` - Hover data columns (default: c("symbol", x.by, y.by), those the data have)
#' - `sig.thresh` - Significance threshold (UI: "Significance Threshold", default: 0.05)
#' - `fc.thresh` - Log2 fold change threshold (UI: "LFC Threshold (log2)", default: 0)
#' - All other [dittoViz::scatterPlot()] parameters are also available via the wrapped UI
#'
#' @section Parameters controlling additional functionality:
#' The following parameters implementing MA-specific features are also available:
#'
#' - `sig.by` - Significance column used for grouping (UI: "Significance Column")
#' - `color.up`, `color.down`, `color.ns` - Colors for the three significance
#'   groups, assembled into the wrapped module's `color.panel` mapping. A named
#'   `color.panel` vector may be given instead and takes precedence.
#' - `group` - Auto-generated grouping column based on sig.thresh and fc.thresh. A
#'   `group` column already in the data is kept as `group.1`.
#'
#' @param id The ID for the Shiny module.
#' @param data The data frame used for plot generation.
#' @param defaults A named list of default values for the inputs.
#' @param title An optional title for the UI grid.
#' @param columns Number of columns for the UI grid.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyBS tipify
#' @importFrom VizModules dittoViz_scatterPlotInputsUI
#'
#' @export
#' @author Jared Andrews
#' @seealso [dittoViz::scatterPlot()], [VizModules::dittoViz_scatterPlotInputsUI()],
#' [sciVizModules::maPlotOutputUI()], [sciVizModules::maPlotServer()],
#' [sciVizModules::maPlotApp()]
#' @examples
#' library(sciVizModules)
#' data(airway_deseq2)
#' maPlotInputsUI("maPlot", airway_deseq2)
maPlotInputsUI <- function(id, data, defaults = NULL, title = "MA Settings", columns = 2) {
    # Add a few extra inputs to control the DE thresholds
    ns <- NS(id)

    # Compute MA defaults (shared with maPlotServer so the initial state and
    # the reset state stay in sync).
    defaults <- .ma_defaults(data, defaults)

    sig.choices <- names(data)[vapply(data, is.numeric, logical(1))]

    extras <- tagList(
        tipify(viz_select_input(ns("sig.by"), "Significance Column:",
            choices = sig.choices,
            selected = defaults[["sig.by"]]
        ), "Column used to determine significance for Up/Down/n.s. grouping.",
            placement = "top", options = list(container = "body")),
        tipify(numericInput(ns("sig.thresh"), "Significance Threshold:",
            value = defaults[["sig.thresh"]],
            max = 1,
            min = 0,
            step = 0.01
        ), "Significance threshold for grouping genes as Up/Down/n.s.",
            placement = "top", options = list(container = "body")),
        tipify(numericInput(ns("fc.thresh"), "LFC Threshold (log2):",
            value = defaults[["fc.thresh"]],
            min = 0,
            step = 0.25
        ), "Log2 fold change threshold for grouping genes as Up/Down/n.s.",
            placement = "top", options = list(container = "body"))
    )

    extras <- organize_inputs(extras, columns = columns)

    # The server adds the `group` column the points are coloured by, so list it.
    data <- .de_add_group(data)

    outs <- dittoViz_scatterPlotInputsUI(
        id = id, data = data, defaults = defaults, columns = columns,
        title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title)
    )

    tagList(extras, outs)
}


#' Output UI components for the maPlot module
#'
#' This should be placed in the UI where the plot should be shown.
#'
#' @param id The ID for the Shiny module.
#' @param resizable Logical, whether to wrap the output in a resizable
#'   container. Set `FALSE` when the output already sits in something that
#'   provides its own resize handle, such as a Figure Builder panel.
#'
#' @return A Shiny plotlyOutput for the MA plot
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotOutputUI
#'
#' @examples
#' maPlotOutputUI("plot")
#' @export
#' @author Jared Andrews
maPlotOutputUI <- function(id, resizable = TRUE) {
    dittoViz_scatterPlotOutputUI(id, resizable = resizable)
}
