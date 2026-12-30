# Read Kraken 2 or Bracken reports

Reads one or more sample reports of Kraken 2 (`--report`) into a tidy
data frame with one row per taxon and sample. The standard six-column
report, the eight-column one of `--report-minimizer-data` and the
re-estimated reports Bracken writes in the same format (`-w`) are
recognised. Files may be gzip-compressed.

## Usage

``` r
read_kraken_report(files, sample.names = NULL)
```

## Arguments

- files:

  Paths to reports. Names, when given, become the sample names.

- sample.names:

  Sample names, one per file. Default: the names of `files`, or the file
  names without their extensions.

## Value

A data frame with `sample`, `name`, `rank` (Kraken's rank code, e.g.
`"P"` for phylum or `"G1"` for a level below genus), `taxid`, `percent`
(of the sample's reads), `clade_reads` (reads assigned to the taxon or
anything below it), `taxon_reads` (reads assigned to the taxon itself),
`depth` (its level in the tree) and `lineage` (the taxonomy IDs from the
root down to the taxon, separated by `/`). An eight-column report adds
`minimizers` and `distinct_minimizers`.

## See also

[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md),
[`taxaAbundanceBarServer()`](https://j-andrews7.github.io/sciVizModules/reference/taxaAbundanceBarServer.md)

## Author

Jared Andrews

## Examples

``` r
files <- system.file("extdata", c("example_kraken_before.txt.gz", "example_kraken_after.txt.gz"),
    package = "sciVizModules")
reads <- read_kraken_report(files, sample.names = c("Before", "After"))
head(reads)
#>   sample                name rank   taxid percent clade_reads taxon_reads depth
#> 1 Before        unclassified    U       0   22.00       55000       55000     0
#> 2 Before                root    R       1   78.00      195000          20     0
#> 3 Before  cellular organisms   R1  131567   77.57      193932          11     1
#> 4 Before            Bacteria    D       2   77.05      192631          38     2
#> 5 Before Terrabacteria group   D1 1783272   41.12      102803          33     3
#> 6 Before           Bacillota    P    1239   32.07       80185          92     4
#>                   lineage
#> 1                       0
#> 2                       1
#> 3                1/131567
#> 4              1/131567/2
#> 5      1/131567/2/1783272
#> 6 1/131567/2/1783272/1239
```
