# ProteinPaint gene fusion view

Draws one gene fusion with the gene-fusion view of ProteinPaint (St.
Jude Children's Research Hospital; <https://proteinpaint.stjude.org>,
<https://github.com/stjude/proteinpaint>): the two partner proteins, the
retained parts, the junction and the protein domains, with a toggle to
the chimeric protein. Unlike most modules in this package this is not a
plotly figure - plotly has no protein fusion graphic - so it has no
Figure Builder support and no plotly export.

## Usage

``` r
fusionView(
  text,
  genome = "hg38",
  position.type = "genomic",
  host = "https://proteinpaint.stjude.org",
  width = NULL,
  height = NULL,
  elementId = NULL
)
```

## Arguments

- text:

  The fusion, as ProteinPaint text (see Details and
  [`fusion_text()`](https://j-andrews7.github.io/sciVizModules/reference/fusion_text.md)).
  `NULL`, `NA` or `""` shows a message instead.

- genome:

  ProteinPaint genome build, e.g. `"hg38"` or `"hg19"`.

- position.type:

  What the positions in `text` are: `"genomic"`, `"codon"` or `"rna"`.

- host:

  The ProteinPaint server.

- width, height:

  Widget size, as CSS units or numbers of pixels. The default height is
  `"auto"`, so the element grows to fit the view.

- elementId:

  Optional element id.

## Value

A `proteinpaintFusion` htmlwidget.

## Details

**Network dependency.** The view is drawn by ProteinPaint's own client,
loaded from `host` (`<host>/bin/proteinpaint.js`) the first time a view
is shown on a page, and the gene models and protein domains are fetched
from that server. Nothing is bundled with the package, so the widget
needs a network connection to `host` (or a local ProteinPaint server
given as `host`). If the script cannot be loaded the element shows a
short message instead. ProteinPaint attaches its own stylesheets to the
page when it loads.

**Image export.** The view carries its own toolbar: "Toggle chimeric
view", "Protein domains" (the domain legend) and "SVG", which downloads
the view as an SVG image. That button is this widget's image export.

**The fusion text.** `text` is ProteinPaint's comma-separated
description of one fusion:
`gene5,isoform5,position5,gene3,isoform3,position3`, optionally followed
by the in-frame interstitial sequence's length in amino acids. Build it
with
[`fusion_text()`](https://j-andrews7.github.io/sciVizModules/reference/fusion_text.md).
`position.type` says what the positions are: `"genomic"`
(`chr:position`, 1-based, on `genome`), `"codon"` (the partner's codon)
or `"rna"` (a position along the transcript). Isoforms must be
unversioned Ensembl (`ENST...`) or RefSeq (`NM_...`) IDs known to the
ProteinPaint genome; an isoform it does not know is reported in the
element ("no match to isoform"), as is any other error ProteinPaint
finds in the text. The gene symbols shown are ProteinPaint's, looked up
from the isoforms.

ProteinPaint draws no read counts;
[`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md)
plots those, and the fusionView module
([`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md))
shows the two together.

## References

Zhou X, Edmonson MN, Wilkinson MR, et al. Exploring genomic alteration
in pediatric cancer using ProteinPaint. *Nat Genet*. 2016;48(1):4-6.
[doi:10.1038/ng.3466](https://doi.org/10.1038/ng.3466)

## See also

[`fusion_text()`](https://j-andrews7.github.io/sciVizModules/reference/fusion_text.md),
[`fusionReadSupport()`](https://j-andrews7.github.io/sciVizModules/reference/fusionReadSupport.md),
[`fusionViewServer()`](https://j-andrews7.github.io/sciVizModules/reference/fusionViewServer.md),
[`proteinpaintFusionOutput()`](https://j-andrews7.github.io/sciVizModules/reference/proteinpaintFusion-shiny.md)

## Author

Jared Andrews

## Examples

``` r
w <- fusionView("TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571")
# Drawing it needs a browser and a connection to the ProteinPaint server.
if (interactive()) w

# ProteinPaint's own codon-position example, on hg19.
w19 <- fusionView("PAX5,NM_016734,201,JAK2,NM_004972,812", genome = "hg19", position.type = "codon")
```
