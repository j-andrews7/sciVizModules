# Simulated Visium spots over a real tissue image, for spatialSpotPlot.
#
# SpatialExperiment ships the low-resolution image of a mouse brain section (10x
# Genomics) with 50 of its spots. This lays the whole Visium grid of 78 x 128
# spots over that image, keeps the spots on tissue, assigns each to a region
# drawn by hand on the image, and simulates the counts of ten genes by region.
# The image itself stays in SpatialExperiment. Needs SpatialExperiment and png.

library(SingleCellExperiment)
set.seed(20261225)

dir <- system.file("extdata", "10xVisium", "section1", "outs", "spatial", package = "SpatialExperiment")
image <- png::readPNG(file.path(dir, "tissue_lowres_image.png"))[, , 1:3]
scale <- jsonlite::fromJSON(file.path(dir, "scalefactors_json.json"))$tissue_lowres_scalef
known <- read.csv(file.path(dir, "tissue_positions_list.csv"),
    header = FALSE, col.names = c("barcode", "in_tissue", "array_row", "array_col", "row", "col"))

# The grid is regular, so the shipped spots give the position of every other.
grid <- expand.grid(array_row = 0:77, array_col = 0:127)
grid <- grid[grid$array_row %% 2 == grid$array_col %% 2, ]
grid$row <- predict(lm(row ~ array_row + array_col, known), grid)
grid$col <- predict(lm(col ~ array_row + array_col, known), grid)

# Tissue is purple and the background grey, so tissue has the wider channel range.
range <- pmax(image[, , 1], image[, , 2], image[, , 3]) - pmin(image[, , 1], image[, , 2], image[, , 3])
px <- cbind(x = grid$col * scale, y = grid$row * scale)
near <- function(x, y, r = 3) {
    mean(range[pmin(pmax(round(y) + -r:r, 1), nrow(range)), pmin(pmax(round(x) + -r:r, 1), ncol(range))])
}
grid$tissue <- mapply(near, px[, "x"], px[, "y"]) > 0.07
inside <- function(poly) {
    n <- nrow(poly)
    j <- c(n, seq_len(n - 1))
    hits <- rep(FALSE, nrow(px))
    for (i in seq_len(n)) {
        a <- poly[i, ]
        b <- poly[j[i], ]
        crosses <- (a[2] > px[, "y"]) != (b[2] > px[, "y"]) &
            px[, "x"] < (b[1] - a[1]) * (px[, "y"] - a[2]) / (b[2] - a[2]) + a[1]
        hits <- xor(hits, crosses)
    }
    hits
}
xy <- function(...) matrix(c(...), ncol = 2, byrow = TRUE)
keep <- grid$tissue & inside(xy(95, 60, 330, 60, 450, 250, 450, 420, 300, 500, 90, 515))
region <- rep("Cortex", nrow(grid))
region[inside(xy(100, 175, 180, 148, 255, 158, 318, 200, 345, 262, 338, 330, 296, 392, 236, 470, 90, 520))] <-
    "White matter"
region[inside(xy(100, 195, 185, 158, 250, 168, 305, 205, 325, 262, 318, 325, 284, 380, 226, 455, 90, 515))] <-
    "Striatum"
region[inside(xy(100, 190, 190, 158, 252, 170, 312, 218, 314, 256, 268, 254, 226, 234, 100, 240))] <- "Hippocampus"
region[inside(xy(100, 240, 226, 236, 268, 256, 296, 262, 288, 330, 236, 384, 100, 376))] <- "Thalamus"
region[inside(xy(90, 376, 236, 384, 226, 458, 150, 500, 90, 515))] <- "Hypothalamus"
# Slivers left between the outlines join the region beside them.
region[region == "Striatum" & px[, "y"] < 250 & px[, "x"] < 300] <- "Hippocampus"
region[region == "White matter" & px[, "y"] > 370] <- "Cortex"

spots <- grid[keep, ]
regions <- c("Cortex", "White matter", "Hippocampus", "Thalamus", "Hypothalamus", "Striatum")
spots$region <- factor(region[keep], regions)
print(table(spots$region))

# One gene per region, two that follow a gradient, one patchy and one constant.
n <- nrow(spots)
x <- spots$col / max(spots$col)
y <- spots$row / max(spots$row)
patch <- exp(-((x - 0.62)^2 + (y - 0.75)^2) / 0.004) + exp(-((x - 0.35)^2 + (y - 0.45)^2) / 0.003)
mu <- rbind(
    t(vapply(regions, function(r) ifelse(spots$region == r, 14, 1.2), numeric(n))),
    1 + 14 * x^2, 1 + 14 * (1 - y)^2, 0.6 + 22 * patch, rep(6, n)
)
rownames(mu) <- c(paste0(gsub(" .*", "", regions), "1"), "GradientX", "GradientY", "Patchy", "Constant")
depth <- exp(rnorm(n, 0, 0.25))
counts <- matrix(rnbinom(length(mu), mu = t(t(mu) * depth), size = 6), nrow(mu),
    dimnames = list(rownames(mu), sprintf("Spot%04d", seq_len(n))))
storage.mode(counts) <- "integer"
size <- colSums(counts) / mean(colSums(counts))

example_spatial <- SingleCellExperiment(
    assays = list(counts = counts, logcounts = round(log2(t(t(counts) / size) + 1), 3)),
    colData = DataFrame(
        sample_id = "section1", array_row = spots$array_row, array_col = spots$array_col,
        region = spots$region, total = colSums(counts), row.names = colnames(counts)
    ),
    reducedDims = list(spatial = cbind(
        pxl_col_in_fullres = round(spots$col), pxl_row_in_fullres = round(spots$row)
    ))
)

save(example_spatial, file = "data/example_spatial.rda", compress = "xz")
