# Ordinate the samples of a microbiome experiment

Computes distances between samples and places them on axes, by principal
coordinates analysis (PCoA,
[`stats::cmdscale()`](https://rdrr.io/r/stats/cmdscale.html)) or
non-metric multidimensional scaling (NMDS,
[`vegan::metaMDS()`](https://vegandevs.github.io/vegan/reference/metaMDS.html)).

## Usage

``` r
beta_ordination(
  x,
  distance = "bray",
  method = c("PCoA", "NMDS"),
  relative = TRUE,
  rank = NULL,
  n.axes = 5
)
```

## Arguments

- x:

  As for
  [`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md).

- distance:

  `"bray"` (Bray-Curtis), `"jaccard"`, `"jaccard.binary"` (presence or
  absence), `"aitchison"` (Euclidean distance of centred log-ratios),
  `"hellinger"` or `"euclidean"`, as in
  [`vegan::vegdist()`](https://vegandevs.github.io/vegan/reference/vegdist.html).

- method:

  `"PCoA"` or `"NMDS"` (needs vegan).

- relative:

  Logical; convert each sample to proportions before the Bray-Curtis,
  Jaccard and Euclidean distances, so sequencing depth does not drive
  them.

- rank:

  A taxonomic rank to sum the features over first, or `NULL` for the
  features themselves.

- n.axes:

  The number of axes to keep.

## Value

A list with `points` (a data frame: `sample`, `Axis1`, `Axis2`, ..., and
the sample metadata), `distance` (the `dist` object), `method`,
`variance` (PCoA: each axis's share, in percent, of the sum of the
positive eigenvalues) and `stress` (NMDS).

## See also

[`betaOrdinationServer()`](https://j-andrews7.github.io/sciVizModules/reference/betaOrdinationServer.md),
[`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md)

## Author

Jared Andrews

## Examples

``` r
counts <- matrix(rpois(120, 5), 20, dimnames = list(NULL, letters[1:6]))
ord <- beta_ordination(list(counts = counts, samples = data.frame(group = rep(c("x", "y"), 3))))
ord$points
#>   sample       Axis1        Axis2        Axis3        Axis4       Axis5 group
#> 1      a  0.11310326 -0.111981873  0.042581872 -0.012084861  0.04536777     x
#> 2      b -0.03478837 -0.003780504  0.031744534 -0.112769754 -0.05292700     y
#> 3      c -0.09300892 -0.065844731  0.030976222  0.096087527 -0.03850411     x
#> 4      d  0.04239018 -0.008177603 -0.143450027  0.005549845 -0.01322344     y
#> 5      e -0.12654014  0.053253868 -0.006564301 -0.017084675  0.07033907     x
#> 6      f  0.09884398  0.136530843  0.044711700  0.040301919 -0.01105229     y
round(ord$variance, 1)
#> Axis1 Axis2 Axis3 Axis4 Axis5 
#>  33.3  25.5  17.5  16.0   7.7 
```
