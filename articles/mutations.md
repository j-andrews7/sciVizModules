# Somatic Mutations and Gene Fusions

This guide covers three outputs of a tumour sequencing project:
annotated somatic variants in Mutation Annotation Format (MAF), a matrix
of substitution counts for signature analysis, and a table of fusion
calls.

| Input | Modules |
|----|----|
| MAF file or maftools `MAF` object | `oncoPlot`, `mafSummary`, `mutationLollipop` |
| 96-channel substitution counts | `mutationalProfile` |
| Fusion calls (STAR-Fusion, Arriba, …) | `fusionView` |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/mutations.html)
of this vignette. `mutationalProfile` runs only in a Shiny app.

## Variants in a MAF

vcf2maf, Funcotator and the GDC all write MAF files. Read one with
maftools, or as a plain table. The examples use the TCGA acute myeloid
leukaemia cohort that ships with maftools:

``` r

library(sciVizModules)
extdata <- function(file) system.file("extdata", file, package = "maftools")

laml <- read.delim(extdata("tcga_laml.maf.gz"), comment.char = "#")
clinical <- read.delim(extdata("tcga_laml_annot.tsv"))

laml <- merge(laml, clinical, by = "Tumor_Sample_Barcode")
laml[1:3, c(
    "Hugo_Symbol", "Variant_Classification", "Protein_Change", "FAB_classification"
)]
#>   Hugo_Symbol Variant_Classification Protein_Change FAB_classification
#> 1        NPM1        Frame_Shift_Ins       p.I269fs                 M4
#> 2       KRT74                 Silent        p.L305L                 M4
#> 3    ANKRD30A      Missense_Mutation        p.A649V                 M4
```

Merging the clinical table in makes its columns available as annotation
tracks. A `MAF` object from
`maftools::read.maf(maf, clinicalData = clinical)` carries them already.
For variants in a VCF, annotate and convert them with vcf2maf first.

The figures leave out silent variants, as `read.maf()` does. The protein
change is read from `HGVSp_Short`, `Protein_Change` or `AAChange`.

### The cohort

[`mafSummary()`](https://j-andrews7.github.io/sciVizModules/reference/mafSummary.md)
draws six panels. `panels` picks among them:

``` r

mafSummary(laml, panels = c("classification", "snv", "per.sample", "genes"))
```

``` r

oncoPlot(laml, top.n = 15, clinical.tracks = "FAB_classification")
```

### One gene

The lollipop plot counts each protein change along the gene. Domains
come from maftools when it is installed. For a gene or isoform it lacks,
pass a data frame with `start`, `end` and `label` columns as `domains`.

``` r

mutationLollipop(laml, gene = "DNMT3A", label.top = 4)
```

``` r

onco_defaults <- list(clinical.tracks = "FAB_classification")
lollipop_defaults <- list(gene = "DNMT3A", label.top = 4)

if (interactive()) {
    mafSummaryApp(list(LAML = laml))
    oncoPlotApp(list(LAML = laml), defaults = onco_defaults)
    mutationLollipopApp(list(LAML = laml), defaults = lollipop_defaults)
}
```

## Substitution spectra

`mutationalProfile` takes the count matrix that signature tools start
from. Channels are matched by name, so their order does not matter:

``` r

# MutationalPatterns: 96 channels by samples.
spectra <- MutationalPatterns::mut_matrix(vcf_list = granges, ref_genome = ref_genome)

# maftools: samples by 96 channels.
spectra <- maftools::trinucleotideMatrix(maf, ref_genome = ref_genome)$nmf_matrix

# SigProfilerMatrixGenerator: a channel column and a column per sample.
spectra <- read.delim("output/SBS/project.SBS96.all")
```

``` r

library(sciVizModules)
data(example_sbs96)
example_sbs96[1:3, 1:4]
#>   context Tumour_1 Tumour_2 Tumour_3
#> 1 A[C>A]A        6        2        6
#> 2 A[C>A]C        4        1       10
#> 3 A[C>A]G        5        2        3

if (interactive()) mutationalProfileApp(list(Tumours = example_sbs96))
```

The bars are each sample’s fraction of substitutions. Set
`y.data = "count"` to see the counts, since a spectrum built from few
mutations is noisy whatever its shape.

## Gene fusions

`fusionView` takes one row per sample and fusion. Combine the per-sample
files a caller writes, adding the sample name:

``` r

files <- Sys.glob(
    "star_fusion/*/star-fusion.fusion_predictions.abridged.coding_effect.tsv"
)

calls <- do.call(rbind, lapply(files, function(file) {
    # The header starts with "#", so check.names = FALSE keeps "#FusionName".
    calls <- read.delim(file, check.names = FALSE)
    if (nrow(calls)) cbind(sample = basename(dirname(file)), calls)
}))
```

The gene, breakpoint and read count columns of STAR-Fusion and similar
tables are detected by name. Drawing the fusion also needs an isoform
for each partner. In STAR-Fusion these are `CDS_LEFT_ID` and
`CDS_RIGHT_ID`, which it writes only with `--examine_coding_effect`. The
Columns tab sets any column that was not detected.

``` r

data(example_fusions)
example_fusions[1:3, c(
    "sample", "fusion", "breakpoint5", "breakpoint3", "junction_reads"
)]
#>      sample      fusion    breakpoint5    breakpoint3 junction_reads
#> 1 Sample_01 TPM3::NTRK1 chr1:154170400 chr1:156874571             48
#> 2 Sample_02   EML4::ALK  chr2:42295516  chr2:29223528             37
#> 3 Sample_03   BCR::ABL1 chr22:23290413 chr9:130854064             66
```

The module draws one sample’s call in ProteinPaint’s gene-fusion view,
above the reads that support the fusion in every sample with it:

``` r

reads <- c("junction_reads", "spanning_frags")
fusion_defaults <- list(fusion = "TPM3::NTRK1", count.cols = reads)

if (interactive()) fusionViewApp(example_fusions, defaults = fusion_defaults)
```

ProteinPaint’s viewer loads from its public server, and that server
receives the fusion’s genes, isoforms and breakpoints. Set `host` to use
an instance of your own. Set `genome` to `"hg19"` for calls on that
build.

Both halves can be drawn on their own:

``` r

bcr_abl <- example_fusions[example_fusions$fusion == "BCR::ABL1", ]
fusionReadSupport(bcr_abl, sample.col = "sample", count.cols = reads)
```

``` r

text <- fusion_text("TPM3", "ENST00000651641.1", "chr1:154170400",
    "NTRK1", "ENST00000524377.7", "chr1:156874571")
text
#> [1] "TPM3,ENST00000651641,chr1:154170400,NTRK1,ENST00000524377,chr1:156874571"

if (interactive()) fusionView(text, genome = "hg38")
```

## One app for the cohort

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("TCGA LAML"),
    tabsetPanel(
        module_tab("Cohort",
            oncoPlotInputsUI("onco", laml, defaults = onco_defaults),
            oncoPlotOutputUI("onco")
        ),
        module_tab("Gene",
            mutationLollipopInputsUI("gene", laml, defaults = lollipop_defaults),
            mutationLollipopOutputUI("gene")
        ),
        module_tab("Summary",
            mafSummaryInputsUI("summary", laml),
            mafSummaryOutputUI("summary")
        )
    )
)

server <- function(input, output, session) {
    oncoPlotServer("onco", reactive(laml), defaults = onco_defaults)
    mutationLollipopServer("gene", reactive(laml), defaults = lollipop_defaults)
    mafSummaryServer("summary", reactive(laml))
}

if (interactive()) shinyApp(ui, server)
```
