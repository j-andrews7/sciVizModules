# Generate the example `example_fusions` dataset shipped with sciVizModules.
#
# Synthetic gene fusion calls for the fusionView module: one row per sample x
# fusion, in the shape of a fusion caller's output (STAR-Fusion, Arriba). The
# sample IDs and every read count are made up; no real patient or cohort is
# involved.
#
# The fusions themselves are textbook recurrent ones at canonical exon
# boundaries, on the Ensembl canonical (MANE Select) transcripts, hg38:
#
#   TPM3::NTRK1  TPM3 exon 8 :: NTRK1 exon 10
#   EML4::ALK    EML4 exon 13 :: ALK exon 20 (variant 1) and exon 6 :: exon 20 (variant 3a)
#   BCR::ABL1    BCR exon 14 :: ABL1 exon 2 (e14a2, "b3a2") and exon 13 :: exon 2 (e13a2, "b2a2")
#
# Each breakpoint is the last transcribed base of the 5' partner's exon and the
# first transcribed base of the 3' partner's exon (on a minus-strand gene, the
# exon's lowest and highest coordinate respectively), 1-based. The exon
# coordinates were taken from the Ensembl REST API (release 116 transcripts:
# TPM3 ENST00000651641.1, NTRK1 ENST00000524377.7, EML4 ENST00000318522.10,
# ALK ENST00000389048.8, BCR ENST00000305877.13, ABL1 ENST00000318560.6), and
# match the gene models of the ProteinPaint hg38 genome, which lists all six
# transcripts as its default isoforms. Every junction is in frame (each 5'
# segment ends one base into a codon, and each 3' exon starts one base into
# one).
#
# Isoforms carry their Ensembl version, as fusion callers report them;
# fusion_text() strips it, since ProteinPaint matches unversioned IDs.

tx <- list(
    TPM3 = "ENST00000651641.1", NTRK1 = "ENST00000524377.7",
    EML4 = "ENST00000318522.10", ALK = "ENST00000389048.8",
    BCR = "ENST00000305877.13", ABL1 = "ENST00000318560.6"
)

junctions <- list(
    TPM3_NTRK1 = list(gene5 = "TPM3", breakpoint5 = "chr1:154170400", gene3 = "NTRK1", breakpoint3 = "chr1:156874571"),
    EML4_ALK_v1 = list(gene5 = "EML4", breakpoint5 = "chr2:42295516", gene3 = "ALK", breakpoint3 = "chr2:29223528"),
    EML4_ALK_v3a = list(gene5 = "EML4", breakpoint5 = "chr2:42264731", gene3 = "ALK", breakpoint3 = "chr2:29223528"),
    BCR_ABL1_e14a2 = list(gene5 = "BCR", breakpoint5 = "chr22:23290413", gene3 = "ABL1",
        breakpoint3 = "chr9:130854064"),
    BCR_ABL1_e13a2 = list(gene5 = "BCR", breakpoint5 = "chr22:23289621", gene3 = "ABL1",
        breakpoint3 = "chr9:130854064")
)

# sample, junction, junction reads, spanning fragments, total fragments (millions)
calls <- data.frame(
    sample = c(
        "Sample_01", "Sample_04", "Sample_07",
        "Sample_02", "Sample_05",
        "Sample_03", "Sample_03", "Sample_06", "Sample_08"
    ),
    junction = c(
        "TPM3_NTRK1", "TPM3_NTRK1", "TPM3_NTRK1",
        "EML4_ALK_v1", "EML4_ALK_v3a",
        "BCR_ABL1_e14a2", "BCR_ABL1_e13a2", "BCR_ABL1_e13a2", "BCR_ABL1_e14a2"
    ),
    junction_reads = c(48L, 15L, 31L, 37L, 12L, 66L, 9L, 20L, 7L),
    spanning_frags = c(22L, 9L, 4L, 18L, 7L, 41L, 3L, 13L, 2L),
    million_frags = c(62.1, 48.7, 71.3, 55.0, 39.8, 80.2, 80.2, 58.4, 44.6),
    stringsAsFactors = FALSE
)

parts <- do.call(rbind, lapply(calls$junction, function(j) as.data.frame(junctions[[j]], stringsAsFactors = FALSE)))

example_fusions <- data.frame(
    sample = calls$sample,
    fusion = paste0(parts$gene5, "::", parts$gene3),
    gene5 = parts$gene5,
    isoform5 = unlist(tx[parts$gene5], use.names = FALSE),
    breakpoint5 = parts$breakpoint5,
    gene3 = parts$gene3,
    isoform3 = unlist(tx[parts$gene3], use.names = FALSE),
    breakpoint3 = parts$breakpoint3,
    junction_reads = calls$junction_reads,
    spanning_frags = calls$spanning_frags,
    FFPM = round((calls$junction_reads + calls$spanning_frags) / calls$million_frags, 3),
    stringsAsFactors = FALSE
)
example_fusions <- example_fusions[order(example_fusions$sample, example_fusions$fusion), ]
rownames(example_fusions) <- NULL

save(example_fusions, file = "data/example_fusions.rda", compress = "xz")
