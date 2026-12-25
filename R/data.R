#' Example DESeq2 results from airway dataset
#'
#' A dataset containing differential expression results from comparing treated vs untreated
#' samples in the airway dataset using DESeq2.
#'
#' @format A data frame with 63677 rows and 7 columns:
#' \describe{
#'   \item{baseMean}{Mean of normalized counts for all samples}
#'   \item{log2FoldChange}{Log2 fold change between treated and untreated conditions}
#'   \item{lfcSE}{Standard error of the log2 fold change estimate}
#'   \item{stat}{Wald statistic}
#'   \item{pvalue}{Wald test p-value}
#'   \item{padj}{Benjamini-Hochberg adjusted p-value}
#'   \item{symbol}{Gene symbol}
#'   \item{ensembl}{Ensembl gene ID}
#' }
#'
#' @source Generated from the `airway` Bioconductor package using DESeq2.
#' The contrast compares dexamethasone treatment ("trt") vs untreated ("untrt").
#'
#' @examples
#' data(airway_deseq2)
#' head(airway_deseq2)
#'
#' @author Jacob Martin
#' @keywords datasets
"airway_deseq2"

#' Example edgeR results from airway dataset
#'
#' A dataset containing differential expression results from comparing treated vs untreated
#' samples in the airway dataset using edgeR (quasi-likelihood).
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{logFC}{Log2 fold change between treated and untreated conditions}
#'   \item{logCPM}{Log2 counts per million}
#'   \item{F}{Quasi-likelihood F statistic}
#'   \item{PValue}{Quasi-likelihood F-test p-value}
#'   \item{FDR}{Benjamini-Hochberg adjusted p-value}
#'   \item{ensembl}{Ensembl gene ID}
#'   \item{symbol}{Gene symbol}
#' }
#'
#' @source Generated from the `airway` Bioconductor package using edgeR.
#' The contrast compares dexamethasone treatment ("trt") vs untreated ("untrt").
#'
#' @examples
#' data(airway_edger)
#' head(airway_edger)
#'
#' @author Jacob Martin
#' @keywords datasets
"airway_edger"

#' Example limma-voom results from airway dataset
#'
#' A dataset containing differential expression results from comparing treated vs untreated
#' samples in the airway dataset using limma-voom.
#'
#' @format A data frame with columns:
#' \describe{
#'   \item{logFC}{Log2 fold change between treated and untreated conditions}
#'   \item{AveExpr}{Average log2 expression}
#'   \item{t}{Moderated t statistic}
#'   \item{P.Value}{Moderated t-test p-value}
#'   \item{adj.P.Val}{Benjamini-Hochberg adjusted p-value}
#'   \item{B}{Log-odds of differential expression}
#'   \item{ensembl}{Ensembl gene ID}
#'   \item{symbol}{Gene symbol}
#' }
#'
#' @source Generated from the `airway` Bioconductor package using limma.
#' The contrast compares dexamethasone treatment ("trt") vs untreated ("untrt").
#'
#' @examples
#' data(airway_voom)
#' head(airway_voom)
#'
#' @author Jacob Martin
#' @keywords datasets
"airway_voom"

#' Example survival dataset (NCCTG lung cancer)
#'
#' A lightly cleaned version of the NCCTG lung cancer dataset from the
#' `survival` package, provided as a ready-to-use example for the
#' [survivalCurve()] module. Each row is one patient with a follow-up time,
#' an event indicator, and a couple of grouping variables.
#'
#' @format A data frame with 228 rows and 5 columns:
#' \describe{
#'   \item{time}{Follow-up time in days}
#'   \item{status}{Event indicator following the [survival::Surv()] convention
#'     (1 = censored, 2 = dead)}
#'   \item{age}{Patient age in years}
#'   \item{sex}{Patient sex ("Male" or "Female")}
#'   \item{ph.ecog}{ECOG performance status, as a labelled factor}
#' }
#'
#' @source Derived from `survival::lung` (Loprinzi et al., North Central
#' Cancer Treatment Group).
#'
#' @examples
#' data(survival_lung)
#' head(survival_lung)
#'
#' @author Jacob Martin
#' @keywords datasets
"survival_lung"

#' Example single-cell RNA-seq dataset (simulated)
#'
#' A small, simulated [SingleCellExperiment::SingleCellExperiment] provided as a
#' ready-to-use example for the dittoSeq-based modules ([dittoDimPlotServer()],
#' [dittoScatterPlotServer()], [dittoPlotServer()], [dittoBarPlotServer()],
#' [dittoDimHexServer()], [dittoFreqPlotServer()], and
#' [dittoRidgeJitterServer()]).
#'
#' @format A [SingleCellExperiment::SingleCellExperiment] with 40 genes and 240
#' cells containing:
#' \describe{
#'   \item{assays}{`counts` and `logcounts`}
#'   \item{reducedDims}{`PCA`, `TSNE`, and `UMAP` embeddings}
#'   \item{colData}{`clustering`, `celltype`, `condition`, and
#'     `sample` (discrete), plus `nCount` and `percent.mito`
#'     (continuous)}
#' }
#'
#' @source Simulated in `data-raw/generate_example_sce.R`; no real
#' biological data are included.
#'
#' @examples
#' library(sciVizModules)
#' data(example_sce)
#' example_sce
#'
#' @author Jacob Martin
#' @keywords datasets
"example_sce"

#' Example functional enrichment results (simulated)
#'
#' A small, simulated `clusterProfiler`-style GO over-representation table
#' provided as ready-to-use example data for the [enrichmentDotPlotServer()]
#' module. Enrichment terms are tested across two gene clusters, mimicking the
#' output of `clusterProfiler::compareCluster()`.
#'
#' @format A data frame with 14 rows and 10 columns:
#' \describe{
#'   \item{Cluster}{Gene cluster the term was enriched in ("Upregulated" or
#'     "Downregulated"); used for the dot plot x-axis}
#'   \item{ONTOLOGY}{GO ontology ("BP")}
#'   \item{ID}{GO term identifier}
#'   \item{Description}{Human-readable enrichment term; used for the dot plot
#'     y-axis}
#'   \item{GeneRatio}{Fraction of query genes in the term, as a "count/total"
#'     string; parsed to a numeric ratio for dot size}
#'   \item{BgRatio}{Fraction of background genes in the term, as a
#'     "count/total" string}
#'   \item{pvalue}{Over-representation p-value}
#'   \item{p.adjust}{Benjamini-Hochberg adjusted p-value}
#'   \item{qvalue}{q-value}
#'   \item{Count}{Number of query genes in the term}
#' }
#'
#' @source Simulated in `data-raw/generate_example_enrichment.R`; no real
#' biological data are included.
#'
#' @examples
#' library(sciVizModules)
#' data(example_enrichment)
#' head(example_enrichment)
#'
#' @author Jacob Martin
#' @keywords datasets
"example_enrichment"

#' Example over-representation analysis with gene lists
#'
#' GO biological processes over-represented among the genes that dexamethasone
#' raises and lowers in the airway experiment, tested with clusterProfiler from
#' [airway_deseq2] (adjusted p-value below 0.01 and an absolute log2 fold change
#' above 1, against all tested genes). Each term lists its genes, which
#' [enrichmentMap()] and [geneConceptNetwork()] need.
#'
#' @format A data frame, as `as.data.frame()` gives it for a
#'   `clusterProfiler::compareCluster()` result:
#' \describe{
#'   \item{Cluster}{`"Induced"` or `"Repressed"` by dexamethasone}
#'   \item{ID, Description}{GO identifier and name}
#'   \item{GeneRatio, BgRatio}{Genes in the term among those tested, and among
#'     the background, as "count/total" strings}
#'   \item{RichFactor}{Share of the term's genes that are among those tested}
#'   \item{FoldEnrichment, oddsRatio}{GeneRatio over BgRatio, and the odds ratio
#'     of the same two-by-two table}
#'   \item{zScore}{Standard deviations of `Count` from its hypergeometric mean}
#'   \item{pvalue, p.adjust, qvalue}{Raw and adjusted p-values}
#'   \item{geneID}{The term's genes among those tested, as symbols separated by
#'     slashes}
#'   \item{Count}{Their number}
#' }
#'
#' @source `data-raw/generate_example_ora.R`, from [airway_deseq2] with
#'   clusterProfiler and org.Hs.eg.db. It keeps the 40 most significant terms
#'   per direction, of 15 to 300 genes.
#'
#' @references Himes BE et al. (2014). RNA-Seq transcriptome profiling identifies
#' CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function
#' in airway smooth muscle cells. *PLOS ONE* 9, e99625.
#'
#' @examples
#' library(sciVizModules)
#' data(example_ora)
#' head(example_ora[c("Cluster", "Description", "p.adjust", "geneID")])
#'
#' @author Jared Andrews
#' @keywords datasets
"example_ora"

#' Example gene set scores (GSVA)
#'
#' GSVA scores of 60 GO biological processes in the eight samples of the airway
#' experiment, for [gsvaHeatmapServer()]. Thirty are those limma finds most
#' changed by dexamethasone and thirty are spread evenly over the rest, so the
#' sets are not a random sample of GO, and the share that differs says nothing
#' about the experiment.
#'
#' @format A `SummarizedExperiment` with 60 gene sets and 8 samples: assay `es`
#'   holds the scores, `colData` the cell line (`cell`) and treatment (`dex`),
#'   and `rowData` the GO identifier (`GO`) and number of measured genes
#'   (`genes`).
#'
#' @source `data-raw/generate_example_gsva.R`, from the airway package's counts
#'   with GSVA, edgeR, limma and org.Hs.eg.db.
#'
#' @references Himes BE et al. (2014). RNA-Seq transcriptome profiling identifies
#' CRISPLD2 as a glucocorticoid responsive gene that modulates cytokine function
#' in airway smooth muscle cells. *PLOS ONE* 9, e99625.
#'
#' @examples
#' library(sciVizModules)
#' data(example_gsva)
#' example_gsva
#'
#' @author Jared Andrews
#' @keywords datasets
"example_gsva"

#' Example Michaelis-Menten enzyme-kinetics observations (simulated)
#'
#' A small, self-contained set of enzyme-kinetics observations (substrate
#' concentration versus reaction velocity) provided as ready-to-use example
#' data for the [michaelisMentenServer()] module and [michaelisMentenPlot()].
#'
#' @format A data frame with 19 rows and 2 columns:
#' \describe{
#'   \item{S}{Substrate concentration (mM)}
#'   \item{v}{Reaction velocity (dE/min)}
#' }
#'
#' @source Simulated in `data-raw/generate_mm_kinetics.R`; no real
#' biological data are included.
#'
#' @seealso [sciVizModules::mm_kinetics_line],
#' [sciVizModules::mm_kinetics_fit]
#'
#' @examples
#' library(sciVizModules)
#' data(mm_kinetics)
#' head(mm_kinetics)
#'
#' @author Jacob Martin
#' @keywords datasets
"mm_kinetics"

#' Fitted Michaelis-Menten curve for the example kinetics data
#'
#' The fitted Michaelis-Menten curve for [mm_kinetics], predicted over a fine
#' grid of substrate concentrations. This is the pre-computed line (`mml`)
#' passed as the `model` argument to [michaelisMentenPlot()].
#'
#' @format A data frame with 100 rows and 2 columns:
#' \describe{
#'   \item{S}{Substrate concentration (mM)}
#'   \item{v}{Predicted reaction velocity (dE/min)}
#' }
#'
#' @source Predicted from [mm_kinetics_fit] in
#' `data-raw/generate_mm_kinetics.R`.
#'
#' @seealso [sciVizModules::mm_kinetics], [sciVizModules::mm_kinetics_fit]
#'
#' @examples
#' library(sciVizModules)
#' data(mm_kinetics_line)
#' head(mm_kinetics_line)
#'
#' @author Jacob Martin
#' @keywords datasets
"mm_kinetics_line"

#' Fitted Michaelis-Menten model for the example kinetics data
#'
#' An [stats::nls()] fit of \eqn{v = V_m S / (K + S)} to [mm_kinetics]. Its
#' coefficients (`K` and `Vm`) provide the Michaelis constant and maximum
#' velocity used for the K / Vmax annotations in the [michaelisMentenServer()]
#' module.
#'
#' @format An object of class `nls`.
#'
#' @source Fitted in `data-raw/generate_mm_kinetics.R`.
#'
#' @seealso [sciVizModules::mm_kinetics], [sciVizModules::mm_kinetics_line]
#'
#' @examples
#' library(sciVizModules)
#' data(mm_kinetics_fit)
#' coef(mm_kinetics_fit)
#'
#' @author Jacob Martin
#' @keywords datasets
"mm_kinetics_fit"

#' Example copy number segmentation results from sesame
#'
#' A self-contained `CNSegment` object generated by [sesame::cnSegmentation()]
#' from sesameData's `EPIC.1.SigDF` example and `EPIC.5.SigDF.normal` reference
#' samples. It carries everything the [cnSegmentPlot()] module needs from a
#' single object: platform `cytoBand` information for centromere placement, a
#' gene-level annotation for labeling, and per-bin gene overlaps for hover text.
#'
#' @format A list of class `"CNSegment"` with elements:
#' \describe{
#'   \item{seg.signals}{A data frame of called segments with `chrom`,
#'     `loc.start`, `loc.end`, and `seg.mean` columns (plus `ID`, `num.mark`,
#'     `pval`, `lcl`, and `ucl`, matching [sesame::cnSegmentation()]'s output)}
#'   \item{bin.coords}{A `GRanges` of hg38 genomic bins with chromosome
#'     `seqinfo`, plus `signal` (per-bin log2 signal ratio) and `genes` (a
#'     `CharacterList` of gene symbols overlapping the bin) metadata columns}
#'   \item{bin.signals}{A named numeric vector of per-bin log2 signal ratios}
#'   \item{genomeInfo}{A list with `seqLength`, `gapInfo`, `cytoBand` (a data
#'     frame with `chrom`, `chromStart`, `chromEnd`, `name`, and `gieStain`
#'     columns), and `genes` (a gene-level `GRanges` with a `gene_name` column)
#'     elements}
#' }
#'
#' @source Generated from `EPIC.1.SigDF`, `EPIC.5.SigDF.normal`, and
#' `genomeInfo.hg38` in the sesameData package by
#' \code{data-raw/generate_example_cn_segment.R}.
#'
#' @examples
#' library(sciVizModules)
#' data(example_cn_segment)
#' cnSegmentPlot(example_cn_segment)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_cn_segment"
#' Example multi-array DNA methylation cohort
#'
#' A [methylationCohort()] of real beta values from the example data in sesameData, on
#' three Infinium arrays, limited to the CpGs within 5 kb of DNMT1, ADA, MLH1, BRCA1,
#' TP53, and GNAS. It carries its own probe positions, transcripts, and cytobands.
#'
#' The arrays hold different samples, so differences between them are biology and
#' platform together. It shows how the module handles mixed arrays and is not a
#' comparison of them.
#'
#' @format A `methylationCohort` on hg38, with 23 samples: 10 normal pancreas samples
#' from TCGA on HM450, 5 of primary cells (PrEC and NAF) on EPIC, and 8 of four cell
#' lines (GM12878, K562, LNCaP, and HCT116) on EPICv2. Its sample table has these columns:
#' \describe{
#'   \item{sample}{The sample name.}
#'   \item{platform}{The array.}
#'   \item{cell.type}{The tissue or cell line.}
#'   \item{category}{Normal tissue, normal cells, or a cell line.}
#'   \item{global.beta}{The mean beta value over the CpGs of the whole array.}
#' }
#'
#' @source Generated from `HM450.10.TCGA.PAAD.normal`, `EPIC.5.SigDF.normal`,
#' `EPICv2.8.SigDF`, the array manifests, and `genomeInfo.hg38` in the sesameData package
#' by \code{data-raw/generate_example_methylation.R}.
#'
#' @examples
#' library(sciVizModules)
#' data(example_methylation)
#' example_methylation
#' methylationTrack(example_methylation, gene = "MLH1", group.by = "platform")
#'
#' @author Jared Andrews
#' @keywords datasets
"example_methylation"
#' Example dose-response data (simulated)
#'
#' A small, self-contained dose-response dataset: a serial dilution of doses
#' with triplicate percent-response readings and per-dose mean and standard
#' deviation. Provided as ready-to-use example data for the
#' [doseResponseServer()] module. The response follows a smooth sigmoidal
#' (log-logistic) shape suitable for [drc::drm()] fitting.
#'
#' @format A data frame with 9 rows and 6 columns:
#' \describe{
#'   \item{dose_uM}{Dose / concentration (uM)}
#'   \item{rep1_response_pct}{Percent response, replicate 1}
#'   \item{rep2_response_pct}{Percent response, replicate 2}
#'   \item{rep3_response_pct}{Percent response, replicate 3}
#'   \item{mean_response_pct}{Mean percent response across replicates}
#'   \item{sd_response_pct}{Standard deviation of percent response}
#' }
#'
#' @source Simulated in `data-raw/generate_dose_response.R`; no real
#' biological data are included.
#'
#' @seealso [sciVizModules::doseResponseApp()]
#'
#' @examples
#' library(sciVizModules)
#' data(dose_response)
#' head(dose_response)
#'
#' @author Jacob Martin
#' @keywords datasets
"dose_response"

#' Example PCAtools `pca` object (airway RNA-seq)
#'
#' A principal component analysis of the airway RNA-seq experiment, in the form
#' [PCAtools::pca()] returns, used by the PCAtools modules ([pcaBiplotServer()],
#' [pcaScreePlotServer()], [pcaLoadingsPlotServer()], [pcaPairsPlotServer()] and
#' [pcaEigencorPlotServer()]). Eight samples (four airway smooth muscle cell
#' lines, each untreated or treated with dexamethasone); the PCA is on the
#' variance-stabilised counts of the 500 most variable genes. The object is a
#' plain list, so it loads without PCAtools installed.
#'
#' @format A `pca` object (a list) with elements:
#' \describe{
#'   \item{rotated}{Sample scores: a data frame of 8 samples by 8 components}
#'   \item{loadings}{Gene loadings: a data frame of 500 genes (named by symbol) by 8 components}
#'   \item{variance}{Percentage of variance explained by each component}
#'   \item{sdev}{Component standard deviations}
#'   \item{metadata}{Sample metadata: `dex` (treatment), `cell` (cell line),
#'     `avgLength` (mean read length), `lib.size` (total counts) and
#'     `size.factor` (DESeq2 size factor)}
#'   \item{xvars, yvars, components}{Sample names, gene names and component names}
#' }
#'
#' @source Generated by `data-raw/generate_example_pca.R` from the `airway`
#' Bioconductor data package (Himes et al., 2014, PLoS One 9:e99625).
#'
#' @examples
#' data(example_pca)
#' round(example_pca$variance, 1)
#' head(example_pca$metadata)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_pca"

#' Example GWAS summary statistics (simulated)
#'
#' Simulated genome-wide association summary statistics for the
#' [manhattanPlotServer()] and [gwasQQPlotServer()] modules: about 15,000
#' variants across the 22 autosomes, spread in proportion to chromosome length,
#' with null p-values except for a genome-wide significant locus on chromosome 3,
#' a weaker one on chromosome 11 and a suggestive one on chromosome 7. The
#' columns follow qqman's naming. No real genotypes or individuals are involved.
#'
#' @format A data frame with 15,098 rows and 4 columns:
#' \describe{
#'   \item{SNP}{Variant identifier}
#'   \item{CHR}{Chromosome (1-22)}
#'   \item{BP}{Base-pair position}
#'   \item{P}{Association p-value}
#' }
#'
#' @source Simulated in `data-raw/generate_example_gwas.R`.
#'
#' @examples
#' data(example_gwas)
#' head(example_gwas)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_gwas"

#' Example GSEA input (fgsea example data)
#'
#' A gene set enrichment analysis bundle for the [gseaEnrichmentPlotServer()]
#' module, in the form the module takes: gene-level statistics, gene sets, and
#' their fgsea results. Built from the example data of the fgsea package
#' (`exampleRanks`, `examplePathways`; MIT licence): a ranked list of about
#' 12,000 mouse genes (Entrez IDs) and the 40 Reactome pathways fgsea ranks most
#' significant for it.
#'
#' @format A list with three elements:
#' \describe{
#'   \item{stats}{Named numeric vector of gene-level statistics (names are Entrez IDs)}
#'   \item{pathways}{Named list of 40 gene sets (vectors of Entrez IDs)}
#'   \item{results}{The [fgsea::fgsea()] results for those sets: `pathway`,
#'     `pval`, `padj`, `log2err`, `ES`, `NES`, `size`, `leadingEdge`}
#' }
#'
#' @source Generated by `data-raw/generate_example_gsea.R` from the fgsea
#' package (Korotkevich et al., 2016, bioRxiv, doi:10.1101/060012).
#'
#' @examples
#' data(example_gsea)
#' head(example_gsea$results[, c("pathway", "NES", "padj")])
#'
#' @author Jared Andrews
#' @keywords datasets
"example_gsea"

#' Example diagnostic biomarker data (simulated)
#'
#' A simulated diagnostic study for the [rocCurveServer()] module: 300 patients
#' with a binary disease outcome and three serum markers that separate the
#' groups strongly, moderately and weakly. No real patients are involved.
#'
#' @format A data frame with 300 rows and 7 columns:
#' \describe{
#'   \item{id}{Patient identifier}
#'   \item{disease}{Outcome, a factor: "Healthy" or "Disease"}
#'   \item{marker_strong}{Marker with strong discrimination (AUC about 0.93)}
#'   \item{marker_moderate}{Marker with moderate discrimination (AUC about 0.75)}
#'   \item{marker_weak}{Marker with weak discrimination (AUC about 0.62)}
#'   \item{age}{Age in years}
#'   \item{sex}{Sex, a factor}
#' }
#'
#' @source Simulated in `data-raw/generate_example_biomarkers.R`.
#'
#' @examples
#' data(example_biomarkers)
#' head(example_biomarkers)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_biomarkers"

#' Example assay plates
#'
#' A simulated luminescence screen on two 384-well plates, for the
#' [plateHeatmap()] module. Column 2 holds 16 negative (DMSO) control wells and
#' column 23 holds 16 positive (fully inhibited) control wells on each plate.
#' The first plate carries a strong evaporation edge effect, which the B-score
#' normalisation removes, and the second a mild one; each holds a few hits.
#'
#' @format A data frame with 768 rows and 5 columns:
#' \describe{
#'   \item{plate}{Plate identifier, `"Plate_01"` or `"Plate_02"`}
#'   \item{well}{Well identifier, `"A01"` to `"P24"`}
#'   \item{type}{`"sample"`, `"negative"` or `"positive"`}
#'   \item{compound}{Compound identifier (simulated)}
#'   \item{signal}{Luminescence readout}
#' }
#'
#' @source Simulated in `data-raw/generate_example_plate.R`.
#'
#' @examples
#' data(example_plate)
#' head(example_plate)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_plate"

#' Example single-base-substitution spectra (simulated)
#'
#' Simulated 96-channel mutational spectra for six tumours, for the
#' [mutationalProfileServer()] module. Each tumour mixes three synthetic
#' processes (an ageing-like C>T at CpG, an APOBEC-like C>T and C>G in TpCpW, and
#' a smoking-like broad C>A) in different proportions, plus a flat background.
#' The profiles are shaped after familiar ones but are not copied from any
#' published signature catalogue.
#'
#' @format A data frame with 96 rows and 7 columns:
#' \describe{
#'   \item{context}{Trinucleotide channel, e.g. `"A[C>A]A"`, in the order
#'     MutationalPatterns and maftools use}
#'   \item{Tumour_1, Tumour_2, Tumour_3, Tumour_4, Tumour_5, Tumour_6}{Substitution
#'     counts per channel, one column per tumour}
#' }
#'
#' @source Simulated in `data-raw/generate_example_sbs96.R`.
#'
#' @examples
#' data(example_sbs96)
#' head(example_sbs96)
#' colSums(example_sbs96[-1])
#'
#' @author Jared Andrews
#' @keywords datasets
"example_sbs96"

#' Example gene fusion calls (synthetic)
#'
#' Synthetic fusion calls for the [fusionViewServer()] module, one row per
#' sample and fusion, in the shape of a fusion caller's output. The sample IDs
#' and every count are made up. The fusions are real recurrent ones at canonical
#' exon boundaries on hg38, on the Ensembl canonical (MANE Select) transcripts:
#' TPM3::NTRK1 (TPM3 exon 8 to NTRK1 exon 10), EML4::ALK (EML4 exon 13 or exon 6
#' to ALK exon 20, variants 1 and 3a) and BCR::ABL1 (BCR exon 14 or exon 13 to
#' ABL1 exon 2, e14a2 and e13a2). One sample carries both BCR::ABL1 junctions.
#'
#' @format A data frame with 9 rows and 11 columns:
#' \describe{
#'   \item{sample}{Sample identifier (made up)}
#'   \item{fusion}{Fusion label, `"<5' gene>::<3' gene>"`}
#'   \item{gene5, gene3}{The 5' and 3' partner genes}
#'   \item{isoform5, isoform3}{The partners' Ensembl transcripts, with their
#'     versions, as fusion callers report them}
#'   \item{breakpoint5, breakpoint3}{The breakpoints, `chr:position` (hg38,
#'     1-based): the last transcribed base of the 5' partner's exon and the first
#'     of the 3' partner's}
#'   \item{junction_reads}{Reads spanning the fusion junction (made up)}
#'   \item{spanning_frags}{Fragments whose mates fall either side of it (made up)}
#'   \item{FFPM}{Fusion fragments per million total fragments (made up)}
#' }
#'
#' @source Built in `data-raw/generate_example_fusions.R`, with exon coordinates
#'   from the Ensembl REST API (release 116).
#'
#' @examples
#' data(example_fusions)
#' head(example_fusions)
#' with(example_fusions, fusion_text(gene5, isoform5, breakpoint5, gene3, isoform3, breakpoint3))
#'
#' @author Jared Andrews
#' @keywords datasets
"example_fusions"


#' Per-cell quality metrics of four simulated samples
#'
#' The metrics `scuttle::perCellQCMetrics()` computes, for [scQC()]. Each sample is
#' a mix of intact cells, damaged cells (few counts, many of them mitochondrial)
#' and near-empty droplets. `Donor 3` is a poor sample, and `Donor 4` was sequenced
#' more deeply, so one cut-off does not suit them all.
#'
#' @format A data frame with 2,340 cells in rows, named by barcode, and 5 columns:
#' \describe{
#'   \item{sample}{Sample.}
#'   \item{sum}{Total count of the cell.}
#'   \item{detected}{Genes with a count.}
#'   \item{subsets_Mito_sum, subsets_Mito_percent}{Mitochondrial counts, and
#'     their percentage of the total.}
#' }
#'
#' @source Simulated by `data-raw/generate_example_cell_qc.R`.
#'
#' @examples
#' library(sciVizModules)
#' data(example_cell_qc)
#' head(example_cell_qc)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_cell_qc"


#' Barcodes of two simulated droplet runs
#'
#' The total count of every barcode with the calls of `DropletUtils::emptyDrops()`,
#' for [barcodeRankPlot()]. The second run has fewer cells and more ambient RNA.
#'
#' @format A data frame with 17,950 barcodes in rows and 4 columns:
#' \describe{
#'   \item{sample}{Run.}
#'   \item{Total}{Total count of the barcode.}
#'   \item{PValue}{p-value against the ambient profile. Missing for barcodes with
#'     100 counts or fewer, which are not tested.}
#'   \item{FDR}{False discovery rate.}
#' }
#'
#' @source Counts simulated and called with DropletUtils by
#'   `data-raw/generate_example_droplets.R`.
#'
#' @examples
#' library(sciVizModules)
#' data(example_droplets)
#' table(example_droplets$sample, example_droplets$FDR <= 0.001, useNA = "ifany")
#'
#' @author Jared Andrews
#' @keywords datasets
"example_droplets"


#' A SingleR annotation of simulated blood cells
#'
#' `SingleR::SingleR()`'s result for 420 cells of ten types in four lineages, for
#' [annotationHeatmapServer()]. A few cells mix two types, as doublets do.
#'
#' @format A `DataFrame` with 420 cells in rows and 6 columns:
#' \describe{
#'   \item{scores}{A matrix of the cells' scores for each of the ten labels.}
#'   \item{labels}{The label given.}
#'   \item{delta.next}{Its margin over the next label.}
#'   \item{pruned.labels}{The label, or missing where SingleR pruned it.}
#'   \item{cluster, sample}{Cell metadata, added to SingleR's result.}
#' }
#'
#' @source Cells and reference simulated, and annotated with SingleR, by
#'   `data-raw/generate_example_singler.R`.
#'
#' @examples
#' library(sciVizModules)
#' data(example_singler)
#' table(example_singler$labels, example_singler$cluster)
#'
#' @author Jared Andrews
#' @keywords datasets
"example_singler"


#' Simulated cells along two lineages
#'
#' 500 cells that share a path and then part into lineages A and B, ordered by
#' `slingshot::slingshot()`, for [pseudotimeExpression()].
#'
#' @format A `SingleCellExperiment` with 12 genes and 500 cells:
#' \describe{
#'   \item{genes}{Named after their pattern: `Early`, `Transient`, `Late`,
#'     `LineageA`, `LineageB` and `Constant`, two of each.}
#'   \item{assays}{`counts` and `logcounts`.}
#'   \item{cell metadata}{`cluster`, `sample`, and `slingPseudotime_1` and
#'     `slingPseudotime_2`, which are missing for cells outside the lineage.}
#'   \item{reduced dimensions}{`PCA`, two components of all 200 simulated genes.}
#' }
#'
#' @source Simulated and ordered by `data-raw/generate_example_trajectory.R`.
#'
#' @examples
#' library(sciVizModules)
#' data(example_trajectory)
#' example_trajectory
#'
#' @author Jared Andrews
#' @keywords datasets
"example_trajectory"


#' Simulated Visium spots of a mouse brain section
#'
#' The Visium spots that lie on the tissue of the brain section whose image
#' SpatialExperiment ships, for [spatialSpotPlotServer()]. The regions were
#' outlined by hand on the image, and the counts of the ten genes simulated from
#' them, so neither says anything about a real brain. The image is not part of the
#' data; [spatialSpotPlotApp()] adds it when SpatialExperiment is installed.
#'
#' @format A `SingleCellExperiment` with 10 genes and 2,671 spots:
#' \describe{
#'   \item{genes}{One per region (`Cortex1`, ...), `GradientX`, `GradientY`,
#'     `Patchy` and `Constant`.}
#'   \item{assays}{`counts` and `logcounts`.}
#'   \item{cell metadata}{`sample_id`, the spot's `array_row` and `array_col`,
#'     `region`, and `total` count.}
#'   \item{reduced dimensions}{`spatial`, the spots' positions in the pixels of
#'     the full-resolution image, where converted AnnData objects have them.}
#' }
#'
#' @source Simulated by `data-raw/generate_example_spatial.R`, on the positions and
#'   image of the 10x Genomics Visium mouse brain section in SpatialExperiment.
#'
#' @examples
#' library(sciVizModules)
#' data(example_spatial)
#' example_spatial
#'
#' @author Jared Andrews
#' @keywords datasets
"example_spatial"
