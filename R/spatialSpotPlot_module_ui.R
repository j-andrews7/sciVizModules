#' Input UI components for the spatialSpotPlot module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `spatialSpotPlotServer()` and
#' `spatialSpotPlotOutputUI()` functions.
#'
#' @details The module draws the spots or cells of a spatial experiment where they
#' lie in the tissue, coloured by a gene or a metadata column, over the tissue image
#' when the object holds one. It suits Visium spots and the cell centroids of
#' imaging methods such as Xenium, CosMx and MERFISH; cell outlines are not drawn.
#' It wraps the VizModules `dittoViz_scatterPlot` module, whose controls style and
#' label the points. One sample is drawn at a time.
#'
#' @section Input:
#' The positions are taken from the first of these the object has:
#'
#' - `spatialCoords()` of a `SpatialExperiment`.
#' - A reduced dimension called `spatial`, where `zellkonverter::readH5AD()` puts
#'   the coordinates of scanpy, squidpy and spatialdata objects.
#' - A pair of metadata columns: `pxl_col_in_fullres` and `pxl_row_in_fullres`
#'   (Space Ranger), `x_centroid` and `y_centroid` (Xenium), `CenterX_global_px`
#'   and `CenterY_global_px` (CosMx), `imagecol` and `imagerow` (Seurat),
#'   `spatial_x` and `spatial_y`, `x` and `y`, or `array_col` and `array_row`.
#'
#' Images are read from the `imgData()` of a `SpatialExperiment`, whose scale factor
#' fits them to the positions. Samples are told apart by `sample_id`, `library_id`,
#' `sample` or `orig.ident`.
#'
#' @section Plot parameters and defaults:
#' The module's own inputs, which can be set in the UI and/or via `defaults`:
#'
#' - `sp.color` - A gene or metadata column (default: the first column named like a
#'   clustering, region or cell type)
#' - `sp.assay` - Assay the gene is read from (default: `"logcounts"`, or the first)
#' - `sp.sample` - Sample (default: the first)
#' - `sp.image` - Show the tissue image (default: TRUE)
#' - `sp.image.id` - Which image (default: the first)
#' - `sp.image.opacity` - The image's opacity (default: 1)
#' - `sp.y.down` - y runs downwards, as in images (default: TRUE). Turn it off for
#'   coordinates that run upwards, as in a map.
#'
#' The scatter module's inputs are documented in
#' [VizModules::dittoViz_scatterPlotInputsUI()]. `size` is chosen from the number of
#' spots, `min.color` and `max.color` colour a gene or other number, and
#' `color.panel` the groups. The Color By control is replaced by `sp.color`.
#'
#' @section Data adjustments:
#' The image and the equal axes are left out when the axes show other columns or an
#' adjusted scale.
#'
#' @inheritParams rocCurveInputsUI
#' @param data A `SpatialExperiment`, or a `SingleCellExperiment` or `Seurat` object
#'   with positions; see Input.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom VizModules dittoViz_scatterPlotInputsUI
#' @importFrom shinyWidgets materialSwitch
#'
#' @references Righelli D et al. (2022). SpatialExperiment: infrastructure for
#'   spatially-resolved transcriptomics data in R using Bioconductor.
#'   *Bioinformatics* 38, 3128-3131.
#'
#' @export
#' @author Jared Andrews
#' @seealso [sciVizModules::spatialSpotPlotOutputUI()], [sciVizModules::spatialSpotPlotServer()],
#' [sciVizModules::spatialSpotPlotApp()], [dittoDimPlotServer()]
#' @examples
#' library(sciVizModules)
#' data(example_spatial)
#' spatialSpotPlotInputsUI("spots", example_spatial)
spatialSpotPlotInputsUI <- function(id, data, defaults = NULL, title = "Spatial Plot Settings", columns = 2) {
    ns <- NS(id)
    x <- .sp_input(data)
    d <- .sp_defaults(x, defaults)
    frame <- .sp_frame(x, d)

    extras <- tagList(
        .sci_tip(viz_select_input(ns("sp.color"), "Color By",
            choices = .ditto_var_choices(x$object, include.blank = FALSE), selected = d$sp.color
        ), "A gene or a metadata column."),
        .sci_tip(viz_select_input(ns("sp.sample"), "Sample", choices = levels(x$sample), selected = d$sp.sample),
            "The section to draw."),
        .sci_tip(viz_select_input(ns("sp.assay"), "Assay", choices = .cell_assays(x$object), selected = d$sp.assay),
            "The assay a gene's expression is read from."),
        .sci_tip(viz_select_input(ns("sp.image.id"), "Image", choices = .sp_images(x$object),
            selected = d$sp.image.id
        ), "Which of the sample's images to show."),
        .sci_tip(numericInput(ns("sp.image.opacity"), "Image Opacity", value = d$sp.image.opacity, min = 0, max = 1,
            step = 0.1
        ), "Lower it to make the spots stand out."),
        .sci_tip(materialSwitch(ns("sp.image"), "Tissue Image", value = isTRUE(d$sp.image), status = "success"),
            "Show the image behind the spots."),
        .sci_tip(materialSwitch(ns("sp.y.down"), "Y Runs Down", value = isTRUE(d$sp.y.down), status = "success"),
            "On for image coordinates, whose origin is at the top left.")
    )

    tagList(
        organize_inputs(extras, columns = columns),
        dittoViz_scatterPlotInputsUI(
            id = id, data = frame, defaults = .sp_scatter_defaults(frame, defaults),
            title = if (is.null(title) || inherits(title, c("shiny.tag", "shiny.tag.list"))) title else h3(title),
            columns = columns
        )
    )
}


#' Output UI components for the spatialSpotPlot module
#'
#' @inheritParams rocCurveOutputUI
#' @return A Shiny plotlyOutput for the plot.
#'
#' @examples
#' spatialSpotPlotOutputUI("spots")
#' @export
#' @author Jared Andrews
spatialSpotPlotOutputUI <- function(id, resizable = TRUE) {
    .sci_plot_output_ui(id, "scatterPlot", resizable = resizable, height = "650px")
}
