# Alpha diversity of each sample

Richness, diversity and evenness indices for every sample of a
microbiome experiment, beside its sample metadata. The indices are
computed in the package and match vegan's `specnumber()`, `estimateR()`,
`diversity()` and `rarefy()`.

## Usage

``` r
alpha_diversity(x, depth = NULL)
```

## Arguments

- x:

  A `phyloseq` object, a `TreeSummarizedExperiment` (or other
  `SummarizedExperiment` of features by samples), a
  [`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md)
  table, or a list with a `counts` matrix (features by samples) and an
  optional `samples` data frame.

- depth:

  The depth for `Rarefied`. Default: the smallest sample's total.
  Samples with fewer reads get `NA`.

## Value

A data frame with one row per sample: `sample`, `Reads`, `Observed`,
`Rarefied`, `Chao1`, `Shannon` (natural log), `Simpson` (1 - D),
`InvSimpson`, `Evenness` (Pielou's J), and the sample metadata. For a
table that is not whole-number counts, `Rarefied` and `Chao1` are `NA`.

## Details

Observed richness and Chao1 rise with sequencing depth, so samples
sequenced to different depths are not comparable on them. `Rarefied` is
the expected richness at one common depth, computed exactly rather than
from a random subsample. Chao1 uses the bias-corrected form and needs
singleton counts, which denoisers such as DADA2 remove, so it should not
be read on their output.

## See also

[`alphaDiversityServer()`](https://j-andrews7.github.io/sciVizModules/reference/alphaDiversityServer.md),
[`beta_ordination()`](https://j-andrews7.github.io/sciVizModules/reference/beta_ordination.md),
[`rarefactionCurves()`](https://j-andrews7.github.io/sciVizModules/reference/rarefactionCurves.md)

## Author

Jared Andrews

## Examples

``` r
counts <- matrix(rpois(60, 5), 20, dimnames = list(NULL, c("a", "b", "c")))
alpha_diversity(list(counts = counts, samples = data.frame(group = c("x", "x", "y"))))
#>   sample Reads Observed Rarefied Chao1  Shannon   Simpson InvSimpson  Evenness
#> 1      a   107       19 18.99069  19.0 2.867528 0.9389466   16.37911 0.9738791
#> 2      b   111       20 19.94967  20.0 2.856766 0.9353137   15.45922 0.9536118
#> 3      c    97       20 20.00000  20.5 2.850787 0.9361250   15.65557 0.9516160
#>   group
#> 1     x
#> 2     x
#> 3     y
```
