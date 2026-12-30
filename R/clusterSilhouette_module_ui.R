#' Input UI components for the clusterSilhouette module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `clusterSilhouetteServer()` and
#' `clusterSilhouetteOutputUI()` functions.
#'
#' @details The module draws [clusterSilhouette()]: how well each cell sits in its
#' cluster, computed from an embedding of the object. For widths computed before,
#' the controls that compute them are hidden.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `clusters` - Metadata column of clusters (default: the first that is named
#'   like one)
#' - `reduction` - Embedding (default: `"PCA"`, or the first there is)
#' - `n.dims` - How many of its dimensions to use (default: blank, for all)
#' - `method` - `"approximate"` or `"exact"` (default: `"approximate"`)
#' - `view` - `"profile"` or `"distribution"` (default: `"profile"`)
#' - `points` - `"negative"`, `"all"` or `"none"` (default: `"negative"`)
#' - `show.mean` - Mark the mean width of all cells (default: TRUE)
#' - `palette.colours` - Named colours of the clusters
#'
#' The Axes, Legend, Lines and Plotly tabs carry the shared VizModules inputs.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A `SingleCellExperiment` or `Seurat` object, or widths computed
#'   before, as [clusterSilhouette()] takes them.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [clusterSilhouette()], [sciVizModules::clusterSilhouetteOutputUI()],
#' [sciVizModules::clusterSilhouetteServer()], [sciVizModules::clusterSilhouetteApp()]
#' @examples
#' library(sciVizModules)
#' data(example_sce)
#' clusterSilhouetteInputsUI("sil", example_sce)
clusterSilhouetteInputsUI <- function(id, data, defaults = NULL, title = "Silhouette Settings", columns = 2) {
    ns <- NS(id)
    x <- .sil_input(data, "data")
    d <- .sil_defaults(x, defaults)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("clusters"), "Clusters", choices = unique(c(.sil_cluster_cols(x), d$clusters)),
            selected = d$clusters
        ), "The clustering to check."),
        .sci_tip(viz_select_input(ns("reduction"), "Embedding", choices = .ditto_reductions(x),
            selected = d$reduction
        ), "Where the distances are taken. Use the one the clustering used, not a UMAP or t-SNE."),
        .sci_tip(numericInput(ns("n.dims"), "Dimensions", value = d$n.dims, min = 1, step = 1),
            "Use only the first of the embedding's dimensions. Blank uses them all."),
        .sci_tip(viz_select_input(ns("method"), "Distances", choices = .sil_methods, selected = d$method),
            "To the clusters' centres and spread, or to every cell."),
        .sci_tip(viz_select_input(ns("view"), "View", choices = .sil_view_choices, selected = d$view),
            "Each cluster's widths in order, or a violin of them."),
        .sci_tip(viz_select_input(ns("points"), "Points", choices = .sil_points, selected = d$points),
            "The cells drawn over the violins. Negative ones take the colour of the cluster they are closest to."),
        .sci_tip(materialSwitch(ns("show.mean"), "Overall Mean", value = isTRUE(d$show.mean), status = "success"),
            "Mark the mean width of all cells.")
    )
    aes_tab <- tagList(uiOutput(ns("palette.selection")))

    .sci_plot_inputs_ui(ns, "clusterSilhouette", data_tab, aes_tab, defaults, title, columns)
}


#' Output UI components for the clusterSilhouette module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput.
#'
#' @examples
#' clusterSilhouetteOutputUI("sil")
#' @export
#' @author Jared Andrews
clusterSilhouetteOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "clusterSilhouette", resizable = resizable, height = "500px")
}
