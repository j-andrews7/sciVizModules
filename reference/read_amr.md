# Read antimicrobial-resistance gene reports

Reads the per-isolate tables of the common resistance-gene finders into
one tidy data frame with a row per gene hit: AMRFinderPlus (NCBI),
ABRicate and RGI (CARD). The tool is recognised from the column names.
Files may be gzip-compressed.

## Usage

``` r
read_amr(files, isolates = NULL)
```

## Arguments

- files:

  Paths to reports, all from the same tool or not. Names, when given,
  become the isolate names of tables that do not carry their own.

- isolates:

  Isolate names, one per file, used in place of the names in the tables.
  Default: the table's own, then the names of `files`, then the file
  names without their extensions.

## Value

A data frame with `isolate`, `gene`, `product`, `class` (drug class),
`type` (AMRFinderPlus: `"AMR"`, `"STRESS"` or `"VIRULENCE"`; otherwise
`"AMR"`), `identity` and `coverage` (percent), `method`, `contig` and
`tool`. Merge in columns describing the isolates (species, sequence
type) to annotate them in
[`amrGenePresenceServer()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceServer.md).

## Details

Each file is one isolate unless its table says otherwise: AMRFinderPlus
run with `--name` and ABRicate run on several assemblies both name the
isolate in their first column, so a concatenated table is read as it is.

AMRFinderPlus renamed its columns in version 4 (`Gene symbol` became
`Element symbol`), and both versions are read.

## See also

[`amrGenePresenceServer()`](https://j-andrews7.github.io/sciVizModules/reference/amrGenePresenceServer.md)

## Author

Jared Andrews

## Examples

``` r
hits <- read_amr(system.file("extdata", "example_amrfinder.tsv.gz", package = "sciVizModules"))
head(hits)
#>   isolate           gene
#> 1   ISO01          blaEC
#> 2   ISO01    blaCTX-M-15
#> 3   ISO01       blaOXA-1
#> 4   ISO01 aac(6')-Ib-cr5
#> 5   ISO01          aadA5
#> 6   ISO01         dfrA17
#>                                                                            product
#> 1                                              BlaEC family class C beta-lactamase
#> 2                                extended-spectrum class A beta-lactamase CTX-M-15
#> 3                               oxacillin-hydrolyzing class D beta-lactamase OXA-1
#> 4 fluoroquinolone-acetylating aminoglycoside 6'-N-acetyltransferase AAC(6')-Ib-cr5
#> 5                   ANT(3'')-Ia family aminoglycoside nucleotidyltransferase AadA5
#> 6                            trimethoprim-resistant dihydrofolate reductase DfrA17
#>                      class type identity coverage   method         contig
#> 1              Beta-lactam  AMR    97.08   100.00   BLASTX  ISO01_contig4
#> 2              Beta-lactam  AMR   100.00   100.00   EXACTX ISO01_contig50
#> 3              Beta-lactam  AMR    98.03    81.16 PARTIALX  ISO01_contig3
#> 4 Aminoglycoside/quinolone  AMR   100.00   100.00   EXACTX ISO01_contig31
#> 5           Aminoglycoside  AMR    97.36   100.00   BLASTX ISO01_contig24
#> 6             Trimethoprim  AMR   100.00   100.00   EXACTX  ISO01_contig5
#>            tool
#> 1 AMRFinderPlus
#> 2 AMRFinderPlus
#> 3 AMRFinderPlus
#> 4 AMRFinderPlus
#> 5 AMRFinderPlus
#> 6 AMRFinderPlus
```
