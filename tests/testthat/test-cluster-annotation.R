# clusterSilhouette and annotationHeatmap.

traces <- function(fig) plotly::plotly_build(fig)$x$data

# ---- clusterSilhouette -------------------------------------------------------

test_that("approximate widths are bluster's, for good clusters and poor ones", {
    skip_if_not_installed("bluster")
    sce <- .sil_example()
    pca <- SingleCellExperiment::reducedDim(sce, "PCA")
    for (k in c("celltype", "overclustered")) {
        own <- .sil_widths(sce, k)
        ref <- bluster::approxSilhouette(pca, sce[[k]])
        expect_equal(own$width, ref$width)
        expect_identical(own$other, as.character(ref$other))
    }
})

test_that("exact widths are cluster's", {
    skip_if_not_installed("cluster")
    sce <- .sil_example()
    own <- .sil_widths(sce, "overclustered", method = "exact")
    ref <- cluster::silhouette(as.integer(factor(sce$overclustered)),
        stats::dist(SingleCellExperiment::reducedDim(sce, "PCA")))
    expect_equal(own$width, unname(ref[, "sil_width"]))
    expect_identical(match(own$other, levels(own$cluster)), as.integer(ref[, "neighbor"]))

    # What either package returns is drawn as it is.
    drawn <- attr(clusterSilhouette(ref), "cells")
    expect_equal(drawn$width, own$width)
    expect_error(.sil_widths(matrix(0, 5001, 1), rep(1:2, length.out = 5001), method = "exact"), "5,000")
})

test_that("a cell alone in its cluster has an exact width of zero", {
    x <- matrix(c(0, 1, 10, 11, 50), 5, dimnames = list(paste0("c", 1:5), NULL))
    own <- .sil_widths(x, c("a", "a", "b", "b", "c"), method = "exact")
    expect_equal(own$width, c(1 - 1 / 10.5, 1 - 1 / 9.5, 1 - 1 / 9.5, 1 - 1 / 10.5, 0))
})

test_that("a cell as close to another cluster as to its own has a width of zero", {
    same <- matrix(1, 6, 2)
    for (method in c("approximate", "exact")) {
        expect_identical(.sil_widths(same, rep(c("a", "b"), 3), method = method)$width, rep(0, 6), info = method)
    }
})

test_that("a neighbour that is not among the clusters is drawn in grey", {
    widths <- data.frame(cluster = rep(c("a", "b"), each = 5), other = "gone", width = c(-0.1, 1:4 / 10, 1:5 / 10))
    fig <- clusterSilhouette(widths, view = "distribution", points = "negative")
    cells <- Filter(function(tr) identical(tr$name, "Cells"), traces(fig))[[1]]
    expect_identical(unname(unlist(cells$marker$color)), "#7F7F7F")
})

test_that("the table and the profile follow the widths", {
    sce <- .sil_example()
    fig <- clusterSilhouette(sce, "overclustered", "PCA")
    table <- attr(fig, "table")
    cells <- attr(fig, "cells")
    expect_equal(table$mean.width, as.vector(tapply(cells$width, cells$cluster, mean)))
    expect_equal(sum(table$cells), ncol(sce))
    expect_equal(table$percent.negative, 100 * as.vector(tapply(cells$width < 0, cells$cluster, mean)))
    # A split cell type's halves are each other's closest cluster.
    pair <- table$closest.cluster[match(table$closest.cluster, table$cluster)]
    expect_gte(sum(pair == table$cluster), 4)

    drawn <- traces(fig)
    expect_length(drawn, nlevels(cells$cluster))
    first <- as.numeric(drawn[[1]]$y)
    expect_false(is.unsorted(rev(first)))
    expect_equal(range(first), range(cells$width[cells$cluster == levels(cells$cluster)[1]]))
    built <- plotly::plotly_build(fig)$x$layout
    expect_equal(built$shapes[[1]]$y0, mean(cells$width))
    expect_length(plotly::plotly_build(clusterSilhouette(sce, "celltype", show.mean = FALSE))$x$layout$shapes, 0)
})

test_that("the distribution marks cells closer to another cluster in its colour", {
    x <- matrix(c(0, 0.1, 0.2, 5, 5.1, 5.2, 4.9), dimnames = list(paste0("c", 1:7), NULL))
    labels <- c("a", "a", "a", "b", "b", "b", "a")
    colors <- c(a = "#112233", b = "#445566")
    cells <- function(points) {
        fig <- clusterSilhouette(x, labels, view = "distribution", points = points, colors = colors)
        Filter(function(tr) identical(tr$name, "Cells"), traces(fig))
    }
    marked <- cells("negative")[[1]]
    expect_equal(as.character(marked$marker$color), "#445566")
    expect_match(as.character(marked$hovertext), "c7<br>in a, closest other: b")
    expect_length(cells("all")[[1]]$x, 7)
    expect_length(cells("none"), 0)
})

test_that("dimensions can be limited, and cells without a cluster are left out", {
    sce <- .sil_example()
    pca <- SingleCellExperiment::reducedDim(sce, "PCA")
    expect_equal(.sil_widths(sce, "celltype", n.dims = 2)$width, .sil_widths(pca[, 1:2], sce$celltype)$width)
    labels <- as.character(sce$celltype)
    labels[1:3] <- NA
    expect_identical(.sil_widths(pca, labels)$cell, rownames(pca)[-(1:3)])
})

test_that("input clusterSilhouette cannot use is reported", {
    sce <- .sil_example()
    expect_error(clusterSilhouette(1:3), "matrix of cells by dimensions")
    expect_error(clusterSilhouette(sce), "metadata column of clusters")
    expect_error(clusterSilhouette(sce, "celltype", "nope"), "no embedding")
    expect_error(clusterSilhouette(matrix(1:4, 2), c("a", "a")), "at least two")
    expect_error(clusterSilhouette(matrix(1:4, 2), "a"), "label for each cell")
    SingleCellExperiment::reducedDims(sce) <- list()
    expect_error(.sil_input(sce), "no embedding")
})

# ---- annotationHeatmap -------------------------------------------------------

# Six cells scored against three labels; the fourth is pruned.
.scores <- function() {
    scores <- matrix(c(9, 8, 2, 5, 1, 1, 1, 2, 9, 4, 2, 3, 3, 3, 1, 4.5, 8, 7) / 10, 6,
        dimnames = list(paste0("c", 1:6), c("T", "B", "NK")))
    list(
        scores = scores, labels = c("T", "T", "B", "T", "NK", "NK"),
        pruned.labels = c("T", "T", "B", NA, "NK", "NK"), delta.next = c(0.6, 0.5, 0.7, 0.05, 0.6, 0.4),
        cells = data.frame(cluster = c("2", "1", "1", "2", "1", "2"))
    )
}

.sa_frame <- function(x = .scores(), ...) {
    .sa_heatmap_data(.sa_input(x), utils::modifyList(.sa_defaults(NULL), list(...)))
}

.sa_cells <- function(frame) setdiff(names(frame$matrix), c("cell.type", "cells.assigned"))

test_that("scores are scaled per cell as SingleR's heatmap does", {
    scaled <- .sa_normalize(.scores()$scores)
    expect_equal(unname(apply(scaled, 1, max)), rep(1, 6))
    expect_equal(unname(apply(scaled, 1, min)), rep(0, 6))
    expect_equal(scaled[["c1", "NK"]], ((0.3 - 0.1) / (0.9 - 0.1))^3)

    data("example_singler", package = "sciVizModules", envir = environment())
    all <- .sa_normalize(example_singler$scores)
    expect_equal(range(all), c(0, 1))
    expect_equal(dim(all), dim(example_singler$scores))
})

test_that("cells are ordered by label, the clearest calls first", {
    frame <- .sa_frame()
    expect_identical(.sa_cells(frame), c("c1", "c2", "c4", "c5", "c6", "c3"))
    expect_identical(as.character(frame$column_annotations$pruned), c("Kept", "Kept", "Pruned", rep("Kept", 3)))
    by <- .sa_frame(sa.order.by = "cluster")
    expect_identical(as.character(by$column_annotations$cluster), rep(c("1", "2"), each = 3))
    expect_identical(.sa_cells(by), c("c2", "c5", "c3", "c1", "c4", "c6"))
})

test_that("pruned cells can be left out, and labels and cells limited", {
    expect_false("c4" %in% .sa_cells(.sa_frame(sa.drop.pruned = TRUE)))
    expect_setequal(.sa_frame(sa.max.labels = 2)$matrix$cell.type, c("T", "NK"))
    # Scaling comes before the labels are cut, so the top score of a cell stays at 1.
    two <- as.matrix(.sa_frame(sa.max.labels = 2)$matrix[, c("c1", "c5")])
    expect_equal(unname(apply(two, 2, max)), c(1, 1))

    data("example_singler", package = "sciVizModules", envir = environment())
    few <- .sa_frame(example_singler, sa.max.cells = 100)
    drawn <- table(few$column_annotations$label)
    all <- table(example_singler$labels)[names(drawn)]
    # A share of each label, and no fewer than five cells of a rare one.
    expect_equal(as.vector(drawn), pmax(5, floor(100 * as.vector(all) / sum(all))))
})

test_that("a SingleR result, a data frame of scores and a bare matrix are read", {
    data("example_singler", package = "sciVizModules", envir = environment())
    x <- .sa_input(example_singler)
    expect_equal(x$scores, example_singler$scores, ignore_attr = TRUE)
    expect_equal(sum(x$pruned), sum(is.na(example_singler$pruned.labels)))
    expect_named(x$cells, c("cluster", "sample"), ignore.order = TRUE)

    bare <- .sa_input(list(scores = as.data.frame(.scores()$scores)))
    expect_identical(bare$labels, c("T", "T", "B", "T", "NK", "NK"))
    expect_null(bare$pruned)
    expect_null(.sa_frame(list(scores = .scores()$scores))$column_annotations$pruned)

    expect_error(.sa_input(list(a = 1)), "SingleR result")
    expect_error(.sa_input(list(scores = matrix(1:4, 2))), "SingleR result")
    expect_error(.sa_input(c(.scores()["scores"], list(labels = "T"))), "one entry for each row")
    several <- list(scores = S4Vectors::DataFrame(a = 1:2), orig.results = list())
    expect_error(.sa_input(several), "several references")
})

test_that("the colour scale follows the scores drawn", {
    d <- .sa_defaults(NULL)
    scaled <- .sa_heat_defaults(.sa_frame(), d)
    expect_identical(unlist(scaled[c("min_value", "mid_value", "max_value")], use.names = FALSE), c(0, 0.5, 1))
    raw <- .sa_heat_defaults(.sa_frame(sa.normalize = FALSE), utils::modifyList(d, list(sa.normalize = FALSE)))
    expect_true(is.na(raw$min_value))
    expect_identical(raw$name, "Score")
    expect_identical(.sa_heat_defaults(.sa_frame(), d, list(name = "Mine"))$name, "Mine")
})

test_that("the module opens on the example and prepares the matrix from its inputs", {
    skip_if_not_installed("ComplexHeatmap")
    skip_if_not_installed("InteractiveComplexHeatmap")
    data("example_singler", package = "sciVizModules", envir = environment())
    html <- as.character(annotationHeatmapInputsUI("a", example_singler))
    for (k in .sa_keys) expect_match(html, sprintf('id="a-%s"', k), fixed = TRUE)

    seen <- NULL
    local_mocked_bindings(ComplexHeatmap_HeatmapServer = function(id, data, ...) seen <<- list(data = data, ...))
    shiny::testServer(function(input, output, session) annotationHeatmapServer("a", reactive(example_singler)), {
        session$setInputs(`a-auto.update` = TRUE, `a-sa.order.by` = "labels", `a-sa.normalize` = TRUE,
            `a-sa.drop.pruned` = FALSE, `a-sa.max.labels` = 5, `a-sa.max.cells` = 100)
        frame <- seen$data()
        # The labels, how many cells each was given, then the cells.
        cells <- setdiff(names(frame$matrix)[-1], "cells.assigned")
        expect_equal(nrow(frame$matrix), 5)
        # A rare label keeps five cells, which can take the total over the limit.
        expect_lt(length(cells), 100 + 5 * length(unique(example_singler$labels)))
        expect_lt(length(cells), nrow(example_singler))
        expect_equal(range(as.matrix(frame$matrix[cells])), c(0, 1))
        expect_identical(frame$column_annotations[[1]], cells)
        session$setInputs(`a-sa.max.labels` = 3)
        expect_equal(nrow(seen$data()$matrix), 3)
    })
    expect_s3_class(annotationHeatmapApp(), "shiny.appobj")
})

test_that("cells of different samples may share a barcode", {
    scores <- matrix(c(0.9, 0.1, 0.2, 0.1, 0.8, 0.7), 3, dimnames = list(c("AAA", "CCC", "AAA"), c("B", "T")))
    x <- .sa_input(list(scores = scores, cells = data.frame(sample = c("s1", "s1", "s2"))))
    expect_identical(rownames(x$scores), c("AAA", "CCC", "AAA.1"))
    expect_identical(x$labels, c("B", "T", "T"))
    expect_identical(x$cells["AAA.1", "sample"], "s2")
})
