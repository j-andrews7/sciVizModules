# Microbiome Profiles, Metagenomes and Resistance Genes

This guide covers feature tables from amplicon or shotgun profiling, the
reports Kraken 2 writes for one metagenome, and the resistance genes
found in assembled isolates.

| Input | Modules |
|----|----|
| `phyloseq` or `TreeSummarizedExperiment` object | `taxaAbundanceBar`, `alphaDiversity`, `betaOrdination`, `rarefactionCurves` |
| Kraken 2 or Bracken reports | `taxonomySunburst`, and the four above |
| AMRFinderPlus, ABRicate or RGI tables | `amrGenePresence` |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/microbiology.html)
of this vignette. `taxaAbundanceBar`, `alphaDiversity`, `betaOrdination`
and `amrGenePresence` run only in a Shiny app.

## Feature tables

DADA2, QIIME 2, mothur and MetaPhlAn output is usually gathered into a
`phyloseq` or a `TreeSummarizedExperiment` object, and the modules take
either:

``` r

# DADA2: a sequence table (samples by variants) and its taxonomy.
ps <- phyloseq::phyloseq(
    phyloseq::otu_table(seqtab.nochim, taxa_are_rows = FALSE),
    phyloseq::sample_data(samples),
    phyloseq::tax_table(taxa)
)

# QIIME 2 and MetaPhlAn, as a TreeSummarizedExperiment.
tse <- mia::importQIIME2(
    "table.qza", row.file = "taxonomy.qza", col.file = "metadata.tsv"
)
tse <- mia::importMetaPhlAn("merged_abundance_table.txt")
```

A plain list works too, with a `counts` matrix of features by samples,
and optional `taxonomy` and `samples` data frames whose row names match
it. The examples use the GlobalPatterns data that ship with phyloseq:

``` r

library(sciVizModules)
data(GlobalPatterns, package = "phyloseq")
GlobalPatterns
#> phyloseq-class experiment-level object
#> otu_table()   OTU Table:         [ 19216 taxa and 26 samples ]
#> sample_data() Sample Data:       [ 26 samples by 7 sample variables ]
#> tax_table()   Taxonomy Table:    [ 19216 taxa by 7 taxonomic ranks ]
#> phy_tree()    Phylogenetic Tree: [ 19216 tips and 19215 internal nodes ]
```

Pass the unfiltered counts. Rarefied richness and Chao1 need whole
numbers, and filtering out rare features changes every richness
estimate. A table of relative abundances, such as MetaPhlAn’s, still
gives the compositions, the ordination and the Shannon and Simpson
indices.

### Depth and diversity

Richness rises with the number of reads, so look at the rarefaction
curves first. The dashed line marks the shallowest sample, the greatest
depth at which all of them can be compared:

``` r

rarefactionCurves(GlobalPatterns, color.by = "SampleType")
```

[`alpha_diversity()`](https://j-andrews7.github.io/sciVizModules/reference/alpha_diversity.md)
computes the indices the `alphaDiversity` module plots. `Rarefied` is
the richness expected at one depth. Set the depth where the shallowest
sample worth keeping still reaches it:

``` r

alpha <- alpha_diversity(GlobalPatterns, depth = 50000)
head(alpha[c("sample", "Reads", "Observed", "Rarefied", "Shannon", "SampleType")])
#>    sample   Reads Observed  Rarefied  Shannon SampleType
#> 1     CL3  864077     6964 3346.9591 6.576517       Soil
#> 2     CC1 1135457     7679 3657.8185 6.776603       Soil
#> 3     SV1  697509     5729 2707.2673 6.498494       Soil
#> 4 M31Fcsw 1543451     2667  714.7623 3.828368      Feces
#> 5 M11Fcsw 2076476     2574  558.8992 3.287666      Feces
#> 6 M31Plmr  718943     3214 1254.0072 4.289269       Skin
```

``` r

alpha_defaults <- list(
    var = "Shannon", group.by = "SampleType", ad.depth = 50000
)

if (interactive()) {
    alphaDiversityApp(list(GP = GlobalPatterns), defaults = alpha_defaults)
}
```

The module’s Stats tab tests for differences between groups. Observed
richness and Chao1 are not comparable between samples of different
depths, and denoisers such as DADA2 drop the singletons that Chao1
depends on.

### Composition

`taxaAbundanceBar` sums the counts at a taxonomic rank and keeps the
most abundant taxa by name. The others are pooled as `Other`, and
features without a name at that rank are `Unclassified`:

``` r

taxa_defaults <- list(
    ta.rank = "Phylum", ta.top.n = 10, facet.by = "SampleType"
)

if (interactive()) {
    taxaAbundanceBarApp(list(GP = GlobalPatterns), defaults = taxa_defaults)
}
```

### Differences between samples

[`beta_ordination()`](https://j-andrews7.github.io/sciVizModules/reference/beta_ordination.md)
returns the coordinates, the distances and the variance each axis
explains:

``` r

ord <- beta_ordination(GlobalPatterns, distance = "bray")
round(ord$variance[1:3], 1)
#> Axis1 Axis2 Axis3 
#>  14.7  12.2  10.6
```

The `betaOrdination` module draws them and prints a PERMANOVA of the
groups the points are coloured by:

``` r

beta_defaults <- list(
    bo.distance = "bray", color.by = "SampleType", bo.permanova = TRUE
)

if (interactive()) {
    betaOrdinationApp(list(GP = GlobalPatterns), defaults = beta_defaults)
}
```

A PERMANOVA assumes independent samples, so do not use it across
repeated samples of one subject. It is also sensitive to groups that
differ in spread rather than in position, especially when their sizes
are unequal.
[`vegan::betadisper()`](https://vegandevs.github.io/vegan/reference/betadisper.html)
checks the spread. `ord$distance` can be passed to it, or to
[`vegan::adonis2()`](https://vegandevs.github.io/vegan/reference/adonis.html)
for a design with covariates.

## Kraken 2 reports

Kraken 2 writes one report per sample with `--report`, and Bracken
writes re-estimated reports in the same layout with `-w`:

``` bash
kraken2 --db k2_standard --paired --gzip-compressed \
    --report before.k2report --output before.kraken2 \
    before_R1.fastq.gz before_R2.fastq.gz
```

[`read_kraken_report()`](https://j-andrews7.github.io/sciVizModules/reference/read_kraken_report.md)
reads any number of them into one table. These two are simulated, a
stool sample before and after antibiotics:

``` r

library(sciVizModules)
files <- system.file(
    "extdata", c("example_kraken_before.txt.gz", "example_kraken_after.txt.gz"),
    package = "sciVizModules"
)
reads <- read_kraken_report(files, sample.names = c("Before", "After"))
reads[c(6, 9), c("sample", "name", "rank", "percent", "clade_reads")]
#>   sample             name rank percent clade_reads
#> 6 Before        Bacillota    P   32.07       80185
#> 9 Before Oscillospiraceae    F   14.46       36153
```

[`taxonomySunburst()`](https://j-andrews7.github.io/sciVizModules/reference/taxonomySunburst.md)
draws one sample, coloured by phylum. Click a taxon to zoom in. A gap
outside a taxon is reads that Kraken could not place any more precisely:

``` r

taxonomySunburst(reads, sample = "After", min.percent = 0.2)
```

``` r

sunburst_defaults <- list(sample = "After", min.percent = 0.2)

if (interactive()) {
    taxonomySunburstApp(list(Stool = reads), defaults = sunburst_defaults)
    taxaAbundanceBarApp(list(Stool = reads), defaults = list(ta.rank = "Genus"))
}
```

The same table goes into the feature-table modules, as above. To add
sample metadata, build the list yourself or use `kraken-biom` and
[`phyloseq::import_biom()`](https://rdrr.io/pkg/phyloseq/man/import_biom.html).

## Resistance genes

[`read_amr()`](https://j-andrews7.github.io/sciVizModules/reference/read_amr.md)
recognises the tables of AMRFinderPlus (versions 3 and 4), ABRicate and
RGI:

``` bash
amrfinder --plus --nucleotide iso01.fasta --organism Escherichia \
    --name ISO01 --output iso01.tsv

abricate --db card iso*.fasta > abricate.tsv

rgi main --input_sequence iso01.fasta --output_file iso01 --clean
```

``` r

hits <- read_amr(Sys.glob("amrfinder/*.tsv"))
```

Give AMRFinderPlus `--name`. Without it, and for RGI, the isolate is
named after the file. The example is a simulated AMRFinderPlus table of
18 isolates:

``` r

extdata <- function(file) system.file("extdata", file, package = "sciVizModules")
hits <- read_amr(extdata("example_amrfinder.tsv.gz"))
head(hits[c("isolate", "gene", "class", "type", "identity", "coverage")], 3)
#>   isolate        gene       class type identity coverage
#> 1   ISO01       blaEC Beta-lactam  AMR    97.08   100.00
#> 2   ISO01 blaCTX-M-15 Beta-lactam  AMR   100.00   100.00
#> 3   ISO01    blaOXA-1 Beta-lactam  AMR    98.03    81.16
```

Any further column with one value per isolate can annotate the heatmap:

``` r

isolates <- read.delim(extdata("example_amr_isolates.tsv"))
hits <- merge(hits, isolates, by = "isolate")

amr_defaults <- list(
    amr.types = "AMR",
    column_split_by = "Annotation", column_split_cols = "species"
)

if (interactive()) amrGenePresenceApp(list(Isolates = hits), defaults = amr_defaults)
```

Isolates in which nothing was found have no rows in these tables, so
they do not appear. A gene that was not found is not proof of
susceptibility either: the reports cover the genes in the tool’s
database and the assembled part of the genome.

## One app for a study

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

curve_defaults <- list(color.by = "SampleType")

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Microbiology"),
    tabsetPanel(
        module_tab("Depth",
            rarefactionCurvesInputsUI("depth", GlobalPatterns, curve_defaults),
            rarefactionCurvesOutputUI("depth")
        ),
        module_tab("Diversity",
            alphaDiversityInputsUI("alpha", GlobalPatterns, alpha_defaults),
            alphaDiversityOutputUI("alpha")
        ),
        module_tab("Composition",
            taxaAbundanceBarInputsUI("taxa", GlobalPatterns, taxa_defaults),
            taxaAbundanceBarOutputUI("taxa")
        ),
        module_tab("Ordination",
            betaOrdinationInputsUI("beta", GlobalPatterns, beta_defaults),
            betaOrdinationOutputUI("beta")
        ),
        module_tab("Metagenome",
            taxonomySunburstInputsUI("kraken", reads, sunburst_defaults),
            taxonomySunburstOutputUI("kraken")
        ),
        module_tab("Resistance",
            amrGenePresenceInputsUI("amr", hits, amr_defaults),
            amrGenePresenceOutputUI("amr")
        )
    )
)

server <- function(input, output, session) {
    gp <- reactive(GlobalPatterns)
    rarefactionCurvesServer("depth", gp, defaults = curve_defaults)
    alphaDiversityServer("alpha", gp, defaults = alpha_defaults)
    taxaAbundanceBarServer("taxa", gp, defaults = taxa_defaults)
    betaOrdinationServer("beta", gp, defaults = beta_defaults)
    taxonomySunburstServer("kraken", reactive(reads), defaults = sunburst_defaults)
    amrGenePresenceServer("amr", reactive(hits), defaults = amr_defaults)
}

if (interactive()) shinyApp(ui, server)
```
