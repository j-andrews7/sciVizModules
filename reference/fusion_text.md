# Build ProteinPaint gene fusion text

Assembles the comma-separated text ProteinPaint's gene-fusion view takes
(see
[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)):
`gene5,isoform5,breakpoint5,gene3,isoform3,breakpoint3` and, when given,
the interstitial length. Vectorised over its arguments (length-one
arguments are recycled), so it builds one text per row of a table of
fusion calls.

## Usage

``` r
fusion_text(
  gene5,
  isoform5,
  breakpoint5,
  gene3,
  isoform3,
  breakpoint3,
  interstitial = NULL
)
```

## Arguments

- gene5, isoform5, breakpoint5:

  The 5' (N-terminal) partner's gene symbol, isoform (transcript ID) and
  breakpoint.

- gene3, isoform3, breakpoint3:

  The 3' (C-terminal) partner's.

- interstitial:

  Optional length, in amino acids, of an in-frame interstitial sequence
  between the partners. `NULL`, `NA` or blank adds nothing.

## Value

A character vector with one text per element, `NA` where any of the six
parts is missing (`NA`, blank, `"."` or `"NA"`) or contains a comma, or
the interstitial length is not a whole number.

## Details

The parts are cleaned up the way fusion callers tend to report them:
whitespace is trimmed; anything from a `^` on is dropped from a gene
(STAR-Fusion's `TPM3^ENSG00000143549.20`); version suffixes are stripped
from Ensembl and RefSeq IDs (`ENST00000651641.1` becomes
`ENST00000651641`, `NM_004327.4` becomes `NM_004327`), since
ProteinPaint matches isoforms exactly; a trailing strand is dropped from
a breakpoint (`chr1:154170400:-` becomes `chr1:154170400`); and numeric
breakpoints are written in full, not in scientific notation. Breakpoints
are otherwise passed on as given, so they must already be in the form
the view's position type expects: `chr:position` (1-based) for genomic
positions, a single integer for codon or RNA positions.

## See also

[`fusionView()`](https://j-andrews7.github.io/sciVizModules/reference/fusionView.md)

## Author

Jared Andrews

## Examples

``` r
fusion_text("TPM3", "ENST00000651641.1", "chr1:154170400",
    "NTRK1", "ENST00000524377.7", "chr1:156874571")
#> [1] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"

# STAR-Fusion style columns.
fusion_text("TPM3^ENSG00000143549.20", "ENST00000651641.1", "chr1:154170400:-",
    "NTRK1^ENSG00000198400.13", "ENST00000524377.7", "chr1:156874571:+")
#> [1] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"

# Codon positions, with a missing isoform in the second row.
fusion_text("PAX5", c("NM_016734", NA), 201, "JAK2", "NM_004972", 812)
#> [1] "PAX5,NM_016734,201,JAK2,NM_004972,812"
#> [2] NA                                     
```
