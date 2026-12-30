# Generate the example over-representation analysis for the enrichmentMap and
# geneConceptNetwork modules.
#
# GO biological processes over-represented among the genes that dexamethasone
# raises and lowers in the airway experiment, tested by clusterProfiler from the
# DESeq2 results the package ships (airway_deseq2). The result keeps
# clusterProfiler's columns, gene symbols included, which is what the modules
# read. Terms of 15 to 300 genes, the 40 most significant per direction.
#
# Needs clusterProfiler and org.Hs.eg.db. Run from the package root.

suppressMessages({
    library(clusterProfiler)
    library(org.Hs.eg.db)
})

load("data/airway_deseq2.rda")
res <- airway_deseq2[!is.na(airway_deseq2$padj) & nzchar(airway_deseq2$symbol) & !is.na(airway_deseq2$symbol), ]
genes <- list(
    Induced = unique(res$symbol[res$padj < 0.01 & res$log2FoldChange > 1]),
    Repressed = unique(res$symbol[res$padj < 0.01 & res$log2FoldChange < -1])
)

ora <- compareCluster(
    genes,
    fun = "enrichGO", OrgDb = org.Hs.eg.db, keyType = "SYMBOL", ont = "BP",
    universe = unique(res$symbol), minGSSize = 15, maxGSSize = 300, pvalueCutoff = 0.05, qvalueCutoff = 0.05
)
example_ora <- as.data.frame(ora)
example_ora <- do.call(rbind, lapply(split(example_ora, example_ora$Cluster), function(d) {
    utils::head(d[order(d$pvalue), ], 40)
}))
example_ora$Cluster <- as.character(example_ora$Cluster)
rownames(example_ora) <- NULL

save(example_ora, file = "data/example_ora.rda", compress = "xz")
