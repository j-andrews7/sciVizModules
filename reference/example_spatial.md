# Simulated Visium spots of a mouse brain section

The Visium spots that lie on the tissue of the brain section whose image
SpatialExperiment ships, for
[`spatialSpotPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotServer.md).
The regions were outlined by hand on the image, and the counts of the
ten genes simulated from them, so neither says anything about a real
brain. The image is not part of the data;
[`spatialSpotPlotApp()`](https://j-andrews7.github.io/sciVizModules/reference/spatialSpotPlotApp.md)
adds it when SpatialExperiment is installed.

## Usage

``` r
data(example_spatial)
```

## Format

A `SingleCellExperiment` with 10 genes and 2,671 spots:

- genes:

  One per region (`Cortex1`, ...), `GradientX`, `GradientY`, `Patchy`
  and `Constant`.

- assays:

  `counts` and `logcounts`.

- cell metadata:

  `sample_id`, the spot's `array_row` and `array_col`, `region`, and
  `total` count.

- reduced dimensions:

  `spatial`, the spots' positions in the pixels of the full-resolution
  image, where converted AnnData objects have them.

## Source

Simulated by `data-raw/generate_example_spatial.R`, on the positions and
image of the 10x Genomics Visium mouse brain section in
SpatialExperiment.

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
data(example_spatial)
example_spatial
#> class: SingleCellExperiment 
#> dim: 10 2671 
#> metadata(0):
#> assays(2): counts logcounts
#> rownames(10): Cortex1 White1 ... Patchy Constant
#> rowData names(0):
#> colnames(2671): Spot0001 Spot0002 ... Spot2670 Spot2671
#> colData names(5): sample_id array_row array_col region total
#> reducedDimNames(1): spatial
#> mainExpName: NULL
#> altExpNames(0):
```
