# Structural Biology Results

This guide goes from the files that structure prediction and molecular
dynamics write to the three structural biology modules. Each file type
has a reader.

| Files | Reader | Module |
|----|----|----|
| AlphaFold or ColabFold confidence scores | [`read_alphafold()`](https://j-andrews7.github.io/sciVizModules/reference/read_alphafold.md) | `alphafoldConfidence` |
| PDB or mmCIF structure | [`read_structure()`](https://j-andrews7.github.io/sciVizModules/reference/read_structure.md) | `structureViewer` |
| GROMACS `.xvg` | [`read_xvg()`](https://j-andrews7.github.io/sciVizModules/reference/read_xvg.md) | `mdTrajectoryMetrics` |

The readers accept gzipped files. The figures below are drawn in the
[online
version](https://j-andrews7.github.io/sciVizModules/articles/structural-biology.html)
of this vignette.

## Prediction confidence

[`read_alphafold()`](https://j-andrews7.github.io/sciVizModules/reference/read_alphafold.md)
takes whichever files you have. From the AlphaFold Protein Structure
Database, those are the predicted aligned error (PAE) and confidence
JSON files. The package includes the ones for human p53 (UniProt
P04637):

``` r

library(sciVizModules)
extdata <- function(file) {
    system.file("extdata", file, package = "sciVizModules")
}

p53_confidence <- read_alphafold(
    pae = extdata("AF-P04637-F1-predicted_aligned_error_v6.json.gz"),
    confidence = extdata("AF-P04637-F1-confidence_v6.json.gz")
)
p53_confidence
#> AlphaFold confidence: 393 residues 
#>   mean pLDDT: 75.1 
#>   PAE: 393 x 393
```

ColabFold writes both scores to one file per model. A structure alone
also works, since AlphaFold stores the pLDDT in the B-factor column, but
it has no PAE to draw:

``` r

read_alphafold(pae = "protein_scores_rank_001_alphafold2_ptm_model_1_seed_000.json")
read_alphafold(structure = "protein_unrelaxed_rank_001_alphafold2_ptm_model_1_seed_000.pdb")
```

``` r

alphafoldConfidence(p53_confidence)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

The track above is the pLDDT, the confidence in each residue’s local
structure. The heatmap is the PAE, the expected error in the position of
one residue when the prediction is aligned on another. In p53, the
DNA-binding domain (about residues 100 to 290) is a confident block, and
the pale areas away from it mean its placement relative to the rest is
not reliable.

## The structure

``` r

p53 <- read_structure(extdata("AF-P04637-F1-model_v6.pdb.gz"))
p53
#> Structure (pdb): 393 residues in 1 chain (A)
#>   AlphaFold model; mean pLDDT 75.1
```

An AlphaFold model is coloured by pLDDT unless you choose otherwise, and
an experimental structure by chain. `highlight` picks out residues by
number. These are the hotspots most often mutated in cancer:

``` r

structureViewer(p53, highlight = "175, 245, 248, 249, 273, 282")
```

This is a 3D NGL widget. As a module it has its own PNG button in place
of the source data download the plotly modules have.

``` r

hotspots <- list(highlight.residues = "175, 245, 248, 249, 273, 282")

if (interactive()) {
    alphafoldConfidenceApp(list(p53 = p53_confidence))
    structureViewerApp(list(p53 = p53), defaults = hotspots)
}
```

## Molecular dynamics

The GROMACS analysis tools write `.xvg` files:

``` bash
gmx rms    -s md.tpr -f md.xtc -o rmsd.xvg
gmx gyrate -s md.tpr -f md.xtc -o gyrate.xvg
gmx rmsf   -s md.tpr -f md.xtc -o rmsf.xvg -res
```

[`read_xvg()`](https://j-andrews7.github.io/sciVizModules/reference/read_xvg.md)
returns a long table that takes its labels from the file. Name each
replicate with `series`, and stack them:

``` r

files <- extdata(sprintf("example_rmsd_rep%d.xvg.gz", 1:3))
rmsd <- do.call(rbind, Map(read_xvg, files, series = paste("replica", 1:3)))
rownames(rmsd) <- NULL
head(rmsd, 3)
#>     x   value    series metric   x.label   y.label              file
#> 1   0 0.00000 replica 1   RMSD Time (ps) RMSD (nm) example_rmsd_rep1
#> 2 100 0.01225 replica 1   RMSD Time (ps) RMSD (nm) example_rmsd_rep1
#> 3 200 0.01587 replica 1   RMSD Time (ps) RMSD (nm) example_rmsd_rep1
```

`smooth.window` draws a running mean over the faded raw trace, and the
unit arguments convert the axes:

``` r

mdTrajectoryMetrics(rmsd,
    smooth.window = 25, time.unit = "ps to ns", length.unit = "nm to A"
)
```

Other metrics over time can go in the same table. `facet = "metric"`
gives each its own panel. `gmx gyrate` also writes the radius around
each axis, so keep the total (`Rg`), and name it after the replicate it
came from so that the panels share colours and a legend:

``` r

gyrate <- read_xvg(extdata("example_gyrate.xvg.gz"))
gyrate <- gyrate[gyrate$series == "Rg", ]
gyrate$series <- "replica 1"
gyrate$metric <- "Rg"

mdTrajectoryMetrics(rbind(rmsd, gyrate),
    facet = "metric", smooth.window = 25, time.unit = "ps to ns"
)
```

RMSF is per residue rather than over time, so plot it separately. The
per-series summary attached to the figure includes the mean over the
second half of the run, a quick check that a trajectory has settled:

``` r

attr(mdTrajectoryMetrics(rmsd), "table")
#>   panel     group points      mean         sd mean.second.half
#> 1   all replica 1   1001 0.2214405 0.04080176        0.2312960
#> 2   all replica 2   1001 0.2735124 0.04929417        0.2928536
#> 3   all replica 3   1001 0.2270201 0.03977105        0.2398708
```

``` r

md_defaults <- list(smooth.window = 25)

if (interactive()) {
    rmsf <- read_xvg(extdata("example_rmsf.xvg.gz"))
    mdTrajectoryMetricsApp(list(RMSD = rmsd, RMSF = rmsf))
}
```

Other packages’ output works too, as a data frame with columns for the
time, the value and the series.

## One app for the protein

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("p53"),
    tabsetPanel(
        module_tab("Structure",
            structureViewerInputsUI("viewer", p53, defaults = hotspots),
            structureViewerOutputUI("viewer")
        ),
        module_tab("Confidence",
            alphafoldConfidenceInputsUI("confidence", p53_confidence),
            alphafoldConfidenceOutputUI("confidence")
        ),
        module_tab("Dynamics",
            mdTrajectoryMetricsInputsUI("md", rmsd, defaults = md_defaults),
            mdTrajectoryMetricsOutputUI("md")
        )
    )
)

server <- function(input, output, session) {
    structureViewerServer("viewer", reactive(p53), defaults = hotspots)
    alphafoldConfidenceServer("confidence", reactive(p53_confidence))
    mdTrajectoryMetricsServer("md", reactive(rmsd), defaults = md_defaults)
}

if (interactive()) shinyApp(ui, server)
```

AlphaFold Protein Structure Database files are available under CC-BY
4.0. Cite Jumper et al. (2021) and Varadi et al. (2024) when you use
them.
