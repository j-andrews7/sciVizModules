# spatialSpotPlot.

.spots <- function() {
    data("example_spatial", package = "sciVizModules", envir = environment())
    example_spatial
}

# A small object with whatever coordinates a test needs.
.cells <- function(..., reduced = NULL) {
    counts <- matrix(1:12, 2, dimnames = list(c("g1", "g2"), paste0("c", 1:6)))
    x <- SingleCellExperiment::SingleCellExperiment(
        list(counts = counts, logcounts = log2(counts + 1)),
        colData = S4Vectors::DataFrame(..., row.names = colnames(counts))
    )
    if (!is.null(reduced)) SingleCellExperiment::reducedDim(x, "spatial") <- reduced
    x
}

test_that("positions are read from wherever the object keeps them", {
    at <- cbind(x = 1:6, y = 6:1)
    expect_equal(.sp_input(.cells(a = 1:6, reduced = at))$coords, unname(at))
    expect_equal(.sp_input(.cells(x_centroid = 1:6, y_centroid = 6:1))$coords, unname(at) + 0)
    expect_identical(.sp_input(.cells(x_centroid = 1:6, y_centroid = 6:1))$labels, c("x_centroid", "y_centroid"))

    # Rows before columns, as older Space Ranger files have them, are put the other way.
    old <- cbind(pxl_row_in_fullres = 6:1, pxl_col_in_fullres = 1:6)
    x <- .sp_input(.cells(a = 1:6, reduced = old))
    expect_equal(x$coords, unname(at))
    expect_identical(x$labels, c("pxl_col_in_fullres", "pxl_row_in_fullres"))

    expect_error(.sp_input(.cells(a = 1:6)), "no positions")
    expect_error(.sp_input(data.frame(x = 1, y = 1)), "SingleCellExperiment")
})

test_that("samples come from the metadata, and each is drawn on its own", {
    x <- .sp_input(.cells(x = 1:6, y = 1:6, sample_id = rep(c("s2", "s1"), each = 3)))
    expect_identical(levels(x$sample), c("s2", "s1"))
    d <- .sp_defaults(x)
    expect_identical(d$sp.sample, "s2")
    expect_identical(.sp_frame(x, d)$spot, c("c1", "c2", "c3"))
    expect_identical(.sp_frame(x, utils::modifyList(d, list(sp.sample = "s1")))$spot, c("c4", "c5", "c6"))
    # A sample left over from another object falls back to the first.
    expect_identical(attr(.sp_frame(x, utils::modifyList(d, list(sp.sample = "gone"))), "sample"), "s2")
})

test_that("the frame carries the colour under its own name", {
    x <- .sp_input(.spots())
    d <- .sp_defaults(x)
    expect_identical(d$sp.color, "region")
    gene <- .sp_frame(x, utils::modifyList(d, list(sp.color = "Hippocampus1")))
    expect_identical(attr(gene, "color"), "Hippocampus1")
    expect_equal(gene$Hippocampus1, unname(SummarizedExperiment::assay(.spots(), "logcounts")["Hippocampus1", ]))
    raw <- .sp_frame(x, utils::modifyList(d, list(sp.color = "Hippocampus1", sp.assay = "counts")))
    expect_equal(raw$Hippocampus1, unname(SummarizedExperiment::assay(.spots(), "counts")["Hippocampus1", ]))
    expect_equal(tapply(gene$Hippocampus1, gene$region == "Hippocampus", mean)[["TRUE"]] > 2, TRUE)

    gone <- .cells(x = c(1:5, NA), y = 1:6)
    expect_equal(nrow(.sp_frame(.sp_input(gone), .sp_defaults(.sp_input(gone)))), 5)
    none <- .sp_input(.cells(x = NA_real_, y = 1:6))
    expect_error(.sp_frame(none, .sp_defaults(none)), "has a position")
})

# The layers as the scatter module adds them, on a bare figure.
.layers <- function(frame, image = NULL, ...) {
    inputs <- utils::modifyList(
        list(x.by = "spatial_x", y.by = "spatial_y", sp.y.down = TRUE, sp.image.opacity = 0.5), list(...)
    )
    fig <- plotly::plotly_build(plotly::plot_ly(x = frame$spatial_x, y = frame$spatial_y, type = "scatter",
        mode = "markers"))
    .spatial_spot_layers(fig, frame, image, inputs, identity)$x$layout
}

test_that("the axes have equal units and y runs downwards", {
    x <- .sp_input(.spots())
    frame <- .sp_frame(x, .sp_defaults(x))
    layout <- .layers(frame)
    expect_identical(layout$yaxis$scaleanchor, "x")
    expect_equal(layout$yaxis$scaleratio, 1)
    expect_gt(layout$yaxis$range[1], layout$yaxis$range[2])
    expect_true(all(frame$spatial_y > layout$yaxis$range[2] & frame$spatial_y < layout$yaxis$range[1]))
    expect_equal(layout$xaxis$title$text, "pxl_col_in_fullres")

    up <- .layers(frame, sp.y.down = FALSE)
    expect_equal(up$yaxis$range, rev(layout$yaxis$range))
    # On any other axes the plot is an ordinary scatter.
    expect_null(.layers(frame, x.by = "Hippocampus1")$yaxis$scaleanchor)
    expect_null(.layers(frame, y.adjustment = "log2")$yaxis$scaleanchor)
})

test_that("the image lies behind the spots at its size in their units", {
    skip_if_not_installed("SpatialExperiment")
    skip_if(!any(capabilities(c("jpeg", "png"))))
    spe <- .sp_example()
    x <- .sp_input(spe)
    expect_equal(x$coords, .sp_input(.spots())$coords)
    expect_identical(.sp_images(spe), "lowres")

    image <- .sp_image(spe, "section1", "lowres")
    info <- SpatialExperiment::imgData(spe)
    raster <- SpatialExperiment::imgRaster(info$data[[1]])
    expect_equal(image$width, ncol(raster) / info$scaleFactor)
    expect_equal(image$height, nrow(raster) / info$scaleFactor)
    expect_match(image$uri, "^data:image/(jpeg|png);base64,[A-Za-z0-9+/=]+$")
    expect_true(all(x$coords[, 1] < image$width & x$coords[, 2] < image$height))
    expect_null(.sp_image(spe, "another"))
    expect_identical(.sp_image(spe, "section1", "gone")$uri, image$uri)
    expect_false(identical(.sp_image(spe, "section1", y.down = FALSE)$uri, image$uri))

    layer <- .layers(.sp_frame(x, .sp_defaults(x)), image)$images[[1]]
    expect_identical(layer$layer, "below")
    expect_equal(layer$opacity, 0.5)
    expect_equal(layer$sizex, image$width)
    expect_identical(layer$yanchor, "top")
    expect_identical(.layers(.sp_frame(x, .sp_defaults(x)), image, sp.y.down = FALSE)$images[[1]]$yanchor, "bottom")
})

test_that("a large image is thinned before it is sent", {
    skip_if(!any(capabilities(c("jpeg", "png"))))
    set.seed(1)
    raster <- grDevices::as.raster(matrix(stats::runif(90000), 300))
    small <- .raster_uri(raster, most = 50)
    expect_lt(nchar(small), nchar(.raster_uri(raster)) / 10)
})

test_that("the server draws the colour chosen, and changing it changes the palette's groups at once", {
    shiny::testServer(spatialSpotPlotServer, args = list(data = shiny::reactive(.spots()),
        defaults = list(sp.color = "Hippocampus1")), {
        suppressWarnings(session$setInputs(
            auto.update = TRUE, sp.color = "Hippocampus1", sp.assay = "logcounts", sp.sample = "section1",
            sp.image = FALSE, sp.y.down = TRUE
        ))
        expect_identical(color(), "Hippocampus1")
        expect_true("Hippocampus1" %in% names(frame()))
        suppressWarnings(session$setInputs(sp.color = "region"))
        expect_identical(color(), "region")
        expect_false("Hippocampus1" %in% names(frame()))
    })
})

test_that("an object without spot names can be drawn", {
    x <- .cells(x = 1:6, y = 1:6)
    colnames(x) <- NULL
    x <- .sp_input(x)
    expect_identical(.sp_frame(x, .sp_defaults(x))$spot, paste0("spot", 1:6))
})
