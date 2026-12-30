# Example DESeq2 results from airway dataset

A dataset containing differential expression results from comparing
treated vs untreated samples in the airway dataset using DESeq2. To keep
the package small it holds only the genes DESeq2 tested, those with an
adjusted p-value, with numbers rounded to four significant digits.
[`vignette("rnaseq")`](https://j-andrews7.github.io/sciVizModules/articles/rnaseq.md)
shows how to make it, and the edgeR and limma-voom results of the same
contrast.

## Usage

``` r
data(airway_deseq2)
```

## Format

A data frame with 18585 rows and 8 columns:

- baseMean:

  Mean of normalized counts for all samples

- log2FoldChange:

  Log2 fold change between treated and untreated conditions

- lfcSE:

  Standard error of the log2 fold change estimate

- stat:

  Wald statistic

- pvalue:

  Wald test p-value

- padj:

  Benjamini-Hochberg adjusted p-value

- symbol:

  Gene symbol

- ensembl:

  Ensembl gene ID

## Source

Generated from the `airway` Bioconductor package using DESeq2. The
contrast compares dexamethasone treatment ("trt") vs untreated
("untrt").

## Author

Jacob Martin

## Examples

``` r
data(airway_deseq2)
head(airway_deseq2)
#>                 baseMean log2FoldChange  lfcSE    stat  pvalue   padj
#> ENSG00000000003   708.60       -0.37880 0.1731 -2.1880 0.02866 0.1393
#> ENSG00000000419   520.30        0.20380 0.1006  2.0250 0.04282 0.1834
#> ENSG00000000457   237.20        0.03404 0.1263  0.2696 0.78750 0.9306
#> ENSG00000000460    57.93       -0.11720 0.3012 -0.3890 0.69730 0.8954
#> ENSG00000000971  5817.00        0.44100 0.2589  1.7030 0.08856 0.2993
#> ENSG00000001036  1282.00       -0.24190 0.1197 -2.0220 0.04317 0.1843
#>                         ensembl   symbol
#> ENSG00000000003 ENSG00000000003   TSPAN6
#> ENSG00000000419 ENSG00000000419     DPM1
#> ENSG00000000457 ENSG00000000457    SCYL3
#> ENSG00000000460 ENSG00000000460 C1orf112
#> ENSG00000000971 ENSG00000000971      CFH
#> ENSG00000001036 ENSG00000001036    FUCA2
```
