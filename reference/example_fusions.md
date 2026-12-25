# Example gene fusion calls (synthetic)

Synthetic fusion calls for the
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md)
module, one row per sample and fusion, in the shape of a fusion caller's
output. The sample IDs and every count are made up. The fusions are real
recurrent ones at canonical exon boundaries on hg38, on the Ensembl
canonical (MANE Select) transcripts: TPM3::NTRK1 (TPM3 exon 8 to NTRK1
exon 10), EML4::ALK (EML4 exon 13 or exon 6 to ALK exon 20, variants 1
and 3a) and BCR::ABL1 (BCR exon 14 or exon 13 to ABL1 exon 2, e14a2 and
e13a2). One sample carries both BCR::ABL1 junctions.

## Usage

``` r
data(example_fusions)
```

## Format

A data frame with 9 rows and 11 columns:

- sample:

  Sample identifier (made up)

- fusion:

  Fusion label, `"<5' gene>::<3' gene>"`

- gene5, gene3:

  The 5' and 3' partner genes

- isoform5, isoform3:

  The partners' Ensembl transcripts, with their versions, as fusion
  callers report them

- breakpoint5, breakpoint3:

  The breakpoints, `chr:position` (hg38, 1-based): the last transcribed
  base of the 5' partner's exon and the first of the 3' partner's

- junction_reads:

  Reads spanning the fusion junction (made up)

- spanning_frags:

  Fragments whose mates fall either side of it (made up)

- FFPM:

  Fusion fragments per million total fragments (made up)

## Source

Built in `data-raw/generate_example_fusions.R`, with exon coordinates
from the Ensembl REST API (release 116).

## Author

Jared Andrews

## Examples

``` r
data(example_fusions)
head(example_fusions)
#>      sample      fusion gene5           isoform5    breakpoint5 gene3
#> 1 Sample_01 TPM3::NTRK1  TPM3  ENST00000651641.1 chr1:154170400 NTRK1
#> 2 Sample_02   EML4::ALK  EML4 ENST00000318522.10  chr2:42295516   ALK
#> 3 Sample_03   BCR::ABL1   BCR ENST00000305877.13 chr22:23290413  ABL1
#> 4 Sample_03   BCR::ABL1   BCR ENST00000305877.13 chr22:23289621  ABL1
#> 5 Sample_04 TPM3::NTRK1  TPM3  ENST00000651641.1 chr1:154170400 NTRK1
#> 6 Sample_05   EML4::ALK  EML4 ENST00000318522.10  chr2:42264731   ALK
#>            isoform3    breakpoint3 junction_reads spanning_frags  FFPM
#> 1 ENST00000524377.7 chr1:156874571             48             22 1.127
#> 2 ENST00000389048.8  chr2:29223528             37             18 1.000
#> 3 ENST00000318560.6 chr9:130854064             66             41 1.334
#> 4 ENST00000318560.6 chr9:130854064              9              3 0.150
#> 5 ENST00000524377.7 chr1:156874571             15              9 0.493
#> 6 ENST00000389048.8  chr2:29223528             12              7 0.477
with(example_fusions, fusion_text(gene5, isoform5, breakpoint5, gene3, isoform3, breakpoint3))
#> [1] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"
#> [2] "EML4,ENST00000318522,chr2:42295516,ALK,ENST00000389048,chr2:29223528"    
#> [3] "BCR,ENST00000305877,chr22:23290413,ABL1,ENST00000318560,chr9:130854064"  
#> [4] "BCR,ENST00000305877,chr22:23289621,ABL1,ENST00000318560,chr9:130854064"  
#> [5] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"
#> [6] "EML4,ENST00000318522,chr2:42264731,ALK,ENST00000389048,chr2:29223528"    
#> [7] "BCR,ENST00000305877,chr22:23289621,ABL1,ENST00000318560,chr9:130854064"  
#> [8] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"
#> [9] "BCR,ENST00000305877,chr22:23290413,ABL1,ENST00000318560,chr9:130854064"  
```
