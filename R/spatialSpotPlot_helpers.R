# Metadata column pairs that hold x and y coordinates, first match wins: Space
# Ranger, Xenium, CosMx, Seurat's Visium, and plain names.
.sp_coord_pairs <- list(
    c("pxl_col_in_fullres", "pxl_row_in_fullres"), c("x_centroid", "y_centroid"),
    c("CenterX_global_px", "CenterY_global_px"), c("imagecol", "imagerow"),
    c("spatial_x", "spatial_y"), c("x", "y"), c("array_col", "array_row")
)


#' Read cells or spots with their positions
#'
#' @param x A `SpatialExperiment`; a `SingleCellExperiment` with the coordinates in
#'   a reduced dimension called `spatial`, as converted AnnData has them; or a
#'   `SingleCellExperiment` or `Seurat` object with them in its metadata.
#' @param arg Argument name for error messages.
#' @return A list with `object`, `coords` (a matrix of two columns), `labels` (their
#'   names) and `sample` (a factor).
#'
#' @importFrom methods is
#' @author Jared Andrews
#' @rdname INTERNAL_sp_input
#' @keywords internal
.sp_input <- function(x, arg = "data") {
    .assert_ditto_object(x, arg)
    if (is.null(colnames(x))) colnames(x) <- paste0("spot", seq_len(ncol(x)))
    metas <- .ditto_metas(x)
    coords <- if (methods::is(x, "SpatialExperiment")) {
        SpatialExperiment::spatialCoords(x)
    } else {
        named <- grep("^(x_)?spatial$", .ditto_reductions(x), value = TRUE, ignore.case = TRUE)
        if (length(named)) .cell_embedding(x, named[1])
    }
    if (is.null(coords) || ncol(coords) < 2) {
        pair <- Filter(function(p) all(p %in% metas), .sp_coord_pairs)
        if (!length(pair)) {
            stop("'", arg, "' has no positions. It needs spatialCoords(), a reduced dimension called 'spatial', or ",
                "metadata columns such as x and y.", call. = FALSE)
        }
        coords <- vapply(pair[[1]], function(p) as.numeric(.ditto_meta_values(x, p)), numeric(ncol(x)))
        coords <- matrix(coords, ncol = 2, dimnames = list(NULL, pair[[1]]))
    }
    coords <- as.matrix(coords)[, 1:2, drop = FALSE]
    # Space Ranger's older files, and what reads them, give the row first.
    if (identical(colnames(coords), c("pxl_row_in_fullres", "pxl_col_in_fullres"))) coords <- coords[, 2:1]

    by <- intersect(c("sample_id", "library_id", "sample", "orig.ident"), metas)[1]
    sample <- if (is.na(by)) rep("sample", ncol(x)) else as.character(.ditto_meta_values(x, by))
    list(
        object = x, coords = unname(coords), labels = colnames(coords) %||% c("x", "y"),
        sample = factor(sample, levels = unique(sample))
    )
}


#' Tissue images of a spatial object
#'
#' @param object As for [.sp_input()].
#' @param sample A sample.
#' @param image An image's name; one the sample lacks falls back to its first.
#' @return `.sp_images()` returns the names of all the images, and `.sp_image()` a
#'   list with the image's `uri` and its `width` and `height` in the units of the
#'   coordinates, or `NULL` without one.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sp_images
#' @keywords internal
.sp_images <- function(object) {
    if (!methods::is(object, "SpatialExperiment")) {
        return(character(0))
    }
    unique(as.character(SpatialExperiment::imgData(object)$image_id))
}


#' @rdname INTERNAL_sp_images
#' @param y.down Logical; whether y runs downwards, as in the image.
.sp_image <- function(object, sample, image = NULL, y.down = TRUE) {
    if (!length(.sp_images(object))) {
        return(NULL)
    }
    info <- SpatialExperiment::imgData(object)
    i <- which(info$sample_id == sample)
    if (!length(i)) {
        return(NULL)
    }
    i <- c(i[info$image_id[i] %in% image], i)[1]
    raster <- SpatialExperiment::imgRaster(info$data[[i]])
    scale <- info$scaleFactor[i]
    if (!y.down) raster <- raster[rev(seq_len(nrow(raster))), ]
    uri <- .raster_uri(raster)
    if (is.null(uri)) {
        return(NULL)
    }
    list(uri = uri, width = ncol(raster) / scale, height = nrow(raster) / scale)
}


#' Encode an image for the browser
#'
#' As a JPEG, which holds a stained section in a tenth of a PNG's size.
#'
#' @param raster A `raster` object.
#' @param most The longest side to send, in pixels.
#' @return A data URI, or `NULL` when R has no device to draw it.
#'
#' @importFrom grDevices dev.off jpeg png
#' @importFrom graphics par plot.new plot.window rasterImage
#' @importFrom jsonlite base64_enc
#' @author Jared Andrews
#' @rdname INTERNAL_raster_uri
#' @keywords internal
.raster_uri <- function(raster, most = 1200) {
    type <- c("jpeg", "png")[capabilities(c("jpeg", "png"))][1]
    if (is.na(type)) {
        return(NULL)
    }
    thin <- function(n) unique(round(seq(1, n, length.out = min(n, round(n * most / max(dim(raster)))))))
    raster <- raster[thin(nrow(raster)), thin(ncol(raster))]
    file <- tempfile(fileext = paste0(".", type))
    on.exit(unlink(file))
    if (type == "jpeg") {
        jpeg(file, width = ncol(raster), height = nrow(raster), quality = 88)
    } else {
        png(file, width = ncol(raster), height = nrow(raster))
    }
    par(mar = rep(0, 4), xaxs = "i", yaxs = "i")
    plot.new()
    plot.window(c(0, 1), c(0, 1))
    rasterImage(raster, 0, 0, 1, 1, interpolate = FALSE)
    dev.off()
    paste0("data:image/", type, ";base64,", gsub("\n", "", base64_enc(readBin(file, "raw", file.size(file)))))
}


.sp_keys <- c("sp.color", "sp.assay", "sp.sample", "sp.image", "sp.image.id", "sp.image.opacity", "sp.y.down")


#' Default inputs for the spatialSpotPlot module
#'
#' @param x A [.sp_input()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return The wrapper's own defaults.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sp_defaults
#' @keywords internal
.sp_defaults <- function(x, defaults = NULL) {
    object <- x$object
    any_of <- function(choices) function(v) is.null(x) || v %in% choices
    colors <- if (is.null(x)) "" else unlist(.ditto_var_choices(object, include.blank = FALSE), use.names = FALSE)
    groups <- if (is.null(x)) character(0) else setdiff(.ditto_discrete_metas(object), c("sample_id", "in_tissue"))
    likely <- grep("clust|region|domain|type|label|layer", groups, value = TRUE, ignore.case = TRUE)
    assays <- if (is.null(x)) "" else .cell_assays(object)
    images <- if (is.null(x)) character(0) else .sp_images(object)
    list(
        sp.color = get_default(defaults, "sp.color", c(likely, colors)[1], any_of(colors)),
        sp.assay = get_default(defaults, "sp.assay", if (is.null(x)) "" else .pt_assay(object), any_of(assays)),
        sp.sample = get_default(defaults, "sp.sample", if (is.null(x)) "" else levels(x$sample)[1],
            any_of(levels(x$sample))),
        sp.image = get_default(defaults, "sp.image", TRUE, is.logical),
        sp.image.id = get_default(defaults, "sp.image.id", c(images, "")[1], any_of(images)),
        sp.image.opacity = get_default(defaults, "sp.image.opacity", 1, is.numeric),
        sp.y.down = get_default(defaults, "sp.y.down", TRUE, is.logical)
    )
}


#' The data the spatialSpotPlot module draws
#'
#' @param x A [.sp_input()] result.
#' @param d The wrapper's input values. A sample, colour or assay left over from
#'   another object falls back to this one's default.
#' @return A data frame with one row per spot of the sample: `spatial_x`,
#'   `spatial_y`, the colour's values under its own name, `spot` and the discrete
#'   metadata. Attribute `"color"` names the colour's column, `"labels"` the
#'   coordinates and `"sample"` the sample.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sp_frame
#' @keywords internal
.sp_frame <- function(x, d) {
    fallback <- .sp_defaults(x)
    sample <- if (isTRUE(d$sp.sample %in% levels(x$sample))) d$sp.sample else fallback$sp.sample
    metas <- .ditto_metas(x$object)
    genes <- .ditto_genes(x$object)
    color <- if (isTRUE(d$sp.color %in% c(metas, genes))) d$sp.color else fallback$sp.color
    i <- which(x$sample == sample & rowSums(!is.finite(x$coords)) == 0)
    if (!length(i)) stop("No spot of this sample has a position.", call. = FALSE)

    out <- data.frame(spatial_x = x$coords[i, 1], spatial_y = x$coords[i, 2], spot = colnames(x$object)[i],
        stringsAsFactors = FALSE)
    if (color %in% metas) {
        out[[color]] <- .ditto_meta_values(x$object, color)[i]
    } else {
        assay <- if (isTRUE(d$sp.assay %in% .cell_assays(x$object))) d$sp.assay else fallback$sp.assay
        out[[color]] <- .cell_expression(x$object, color, assay)[1, i]
    }
    for (m in setdiff(.ditto_discrete_metas(x$object), names(out))) out[[m]] <- .ditto_meta_values(x$object, m)[i]
    rownames(out) <- NULL
    attr(out, "color") <- color
    attr(out, "labels") <- x$labels
    attr(out, "sample") <- sample
    out
}


#' Scatter defaults for the spatialSpotPlot module
#'
#' User values win.
#'
#' @param frame A [.sp_frame()] result, or `NULL`.
#' @param defaults A named list of user defaults, or `NULL`.
#' @return Defaults for [VizModules::dittoViz_scatterPlotServer()].
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sp_scatter_defaults
#' @keywords internal
.sp_scatter_defaults <- function(frame, defaults = NULL) {
    # Spots that nearly touch in a plot about 500 pixels wide.
    size <- if (is.null(frame)) 2 else round(min(4, max(0.4, 100 / sqrt(nrow(frame)))), 1)
    out <- list(
        x.by = "spatial_x", y.by = "spatial_y", color.by = attr(frame, "color"), size = size,
        plot.order = "increasing", min.color = "#FDF3C4", max.color = "#8C0D25", show.grid.x = FALSE,
        show.grid.y = FALSE, hover.data = "spot", annotate.by = "spot"
    )
    user <- defaults %||% list()
    user <- user[setdiff(names(user), c(.sp_keys, "color.by"))]
    out[names(user)] <- user
    out
}


#' Put the spots on the tissue
#'
#' @param fig The scatter module's figure.
#' @param frame The [.sp_frame()] result it was drawn from.
#' @param image A [.sp_image()] result, or `NULL`.
#' @param input,isolate_fn As the scatter module's `fig.fn` gets them.
#' @return The figure, with equal units on both axes, y running downwards and the
#'   image behind the spots. With other columns on the axes, or an adjusted scale,
#'   it is returned as it is.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_spatial_spot_layers
#' @keywords internal
.spatial_spot_layers <- function(fig, frame, image, input, isolate_fn) {
    adjusted <- any(vapply(
        list(isolate_fn(input$x.adjustment), isolate_fn(input$x.adj.fxn),
            isolate_fn(input$y.adjustment), isolate_fn(input$y.adj.fxn)),
        nz_value, logical(1)
    ))
    if (adjusted || !identical(isolate_fn(input$x.by), "spatial_x") ||
        !identical(isolate_fn(input$y.by), "spatial_y")) {
        return(fig)
    }
    down <- !isFALSE(isolate_fn(input$sp.y.down))
    around <- function(v) {
        reach <- range(v)
        reach + c(-0.03, 0.03) * max(diff(reach), 1)
    }
    x <- around(frame$spatial_x)
    y <- around(frame$spatial_y)
    labels <- attr(frame, "labels")
    fig$x$layout$xaxis$title$text <- labels[[1]]
    fig$x$layout$yaxis$title$text <- labels[[2]]
    fig$x$layout$xaxis[c("range", "autorange")] <- list(x, FALSE)
    fig$x$layout$yaxis[c("range", "autorange")] <- list(if (down) rev(y) else y, FALSE)
    fig$x$layout$yaxis$scaleanchor <- "x"
    fig$x$layout$yaxis$scaleratio <- 1

    if (!is.null(image)) {
        opacity <- na_to_null(isolate_fn(input$sp.image.opacity)) %||% 1
        fig$x$layout$images <- c(fig$x$layout$images, list(list(
            source = image$uri, xref = "x", yref = "y", x = 0, y = 0, sizex = image$width, sizey = image$height,
            xanchor = "left", yanchor = if (down) "top" else "bottom", sizing = "stretch",
            opacity = min(1, max(0, opacity)), layer = "below"
        )))
    }
    fig
}


#' The example tissue section
#'
#' `example_spatial`, over the image of a mouse brain section that SpatialExperiment
#' ships when that is installed.
#'
#' @return A `SpatialExperiment`, or a `SingleCellExperiment` without its image.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_sp_example
#' @keywords internal
.sp_example <- function() {
    sce <- .sci_example_data("example_spatial")
    dir <- system.file("extdata", "10xVisium", "section1", "outs", "spatial", package = "SpatialExperiment")
    if (!nzchar(dir) || !requireNamespace("SpatialExperiment", quietly = TRUE)) {
        return(sce)
    }
    spe <- SpatialExperiment::SpatialExperiment(
        assays = SummarizedExperiment::assays(sce), colData = SummarizedExperiment::colData(sce),
        spatialCoords = SingleCellExperiment::reducedDim(sce, "spatial")
    )
    SpatialExperiment::addImg(spe,
        sample_id = "section1", image_id = "lowres", imageSource = file.path(dir, "tissue_lowres_image.png"),
        scaleFactor = jsonlite::fromJSON(file.path(dir, "scalefactors_json.json"))$tissue_lowres_scalef, load = TRUE
    )
}
