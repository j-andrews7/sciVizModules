# Mean-variance estimates of a fitted RNA-seq model

Collects, as a data frame, what the diagnostic plots of the RNA-seq
testing packages draw:
[`DESeq2::plotDispEsts()`](https://rdrr.io/pkg/BiocGenerics/man/dge.html),
[`edgeR::plotBCV()`](https://rdrr.io/pkg/edgeR/man/plotBCV.html),
[`edgeR::plotQLDisp()`](https://rdrr.io/pkg/edgeR/man/plotQLDisp.html),
the trend plot of
[`limma::voom()`](https://rdrr.io/pkg/limma/man/voom.html),
[`limma::plotSA()`](https://rdrr.io/pkg/limma/man/plotSA.html) and
[`vsn::meanSdPlot()`](https://huber-group-embl.github.io/vsn/reference/meanSdPlot.html).
It reads the object's slots, so the package that made it is not needed.

## Usage

``` r
mean_variance(
  object,
  view = NULL,
  assay = NULL,
  transform = NULL,
  ranks = TRUE,
  min.disp = NULL
)
```

## Arguments

- object:

  A fitted object or expression data; see Details.

- view:

  One of the views the object offers. Default: the first.

- assay, transform:

  For `"meansd"` on a `SummarizedExperiment`, the assay and its
  transformation: `"vst"`, `"log2cpm"`, `"log2"` or `"none"`, as in
  [`sample_pca()`](https://j-andrews7.github.io/sciVizModules/reference/sample_pca.md).
  By default, whole-number counts are transformed and other values are
  not.

- ranks:

  Logical; for `"meansd"`, put the rank of the mean on the x axis, which
  spreads the genes evenly.

- min.disp:

  For `"dispersion"`, draw smaller dispersions at this value, as `ymin`
  in
  [`DESeq2::plotDispEsts()`](https://rdrr.io/pkg/BiocGenerics/man/dge.html).
  DESeq2 gives a gene with no more variance than Poisson counts a
  gene-wise dispersion of 1e-8, which stretches the axis. `NULL` draws
  them where they are.

## Value

A data frame with columns `gene`, `mean`, `value` and `series`, and the
object's gene annotation. Attribute `"trend"` holds the trend's `x`, `y`
and `name`, `"labels"` the axis titles, and `"view"` the view.

## Details

The views, and what each needs:

- `"dispersion"`: a `DESeqDataSet` after `estimateDispersions()` or
  `DESeq()`. log10 dispersion against log10 mean count, with the
  gene-wise estimates, the final ones, the outliers and the fitted
  trend.

- `"bcv"`: a `DGEList` after `estimateDisp()`. The biological
  coefficient of variation against average log2 CPM, with the trended
  and common values.

- `"ql"`: a `DGEGLM` from `glmQLFit()`. Quarter-root mean deviance
  against average log2 CPM, raw and squeezed, with the prior.

- `"voom"`: an `EList` from `voom(save.plot = TRUE)`. The square-root
  standard deviation against log2 count, with the lowess trend.

- `"sa"`: an `MArrayLM` after `eBayes()`. The square-root residual
  standard deviation against average log2 expression, with the prior.

- `"meansd"`: any `SummarizedExperiment`, `DGEList`, `EList` or matrix.
  The standard deviation against the mean, or its rank, with a running
  median.

Final dispersions are the gene-wise ones shrunk towards the fitted
trend. DESeq2 leaves a gene whose own dispersion is far above the trend
unshrunk; those are the outliers. A trend that does not follow the
points, or points that do not gather around it, means the model's
variance is off.

`"meansd"` checks a transformation: the running median is level when the
standard deviation no longer depends on the mean.

## See also

[`meanVarianceServer()`](https://j-andrews7.github.io/sciVizModules/reference/meanVarianceServer.md),
[`countDistributions()`](https://j-andrews7.github.io/sciVizModules/reference/countDistributions.md)

## Author

Jared Andrews

## Examples

``` r
set.seed(1)
mu <- 2^runif(500, 2, 12)
counts <- matrix(rnbinom(3000, mu = mu, size = 5), 500)
rownames(counts) <- paste0("gene", 1:500)
mv <- mean_variance(counts, transform = "log2")
head(mv)
#>    gene mean     value series
#> 1 gene1  132 0.9966808  Genes
#> 2 gene2  211 0.1543677  Genes
#> 3 gene3  308 0.9849345  Genes
#> 4 gene4  452 0.3054914  Genes
#> 5 gene5  106 0.3642014  Genes
#> 6 gene6  434 0.5273919  Genes
head(attr(mv, "trend"))
#>      x         y           name
#> 1 12.5 0.7381271 Running median
#> 2 25.0 0.7090203 Running median
#> 3 37.5 0.7165382 Running median
#> 4 50.0 0.7357353 Running median
#> 5 62.5 0.7019557 Running median
#> 6 75.0 0.7283249 Running median
```
