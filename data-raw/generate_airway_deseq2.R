# DESeq2 results for the airway experiment, dexamethasone against untreated.
#
# To keep the file small, only the genes DESeq2 tested are kept (those its
# independent filtering or outlier check left without an adjusted p-value are
# dropped), and the numbers are rounded to four significant digits.
# vignette("rnaseq") makes the edgeR and limma-voom tables of the same contrast.

library(airway)
library(DESeq2)

data("airway")
airway$dex <- relevel(airway$dex, ref = "untrt")

dds <- DESeqDataSet(airway, design = ~dex)
dds <- DESeq(dds)
res <- results(dds, contrast = c("dex", "trt", "untrt"))

airway_deseq2 <- as.data.frame(res)
airway_deseq2$ensembl <- row.names(airway_deseq2)
airway_deseq2$symbol <- rowData(dds)$symbol

airway_deseq2 <- airway_deseq2[!is.na(airway_deseq2$padj), ]
numbers <- vapply(airway_deseq2, is.numeric, logical(1))
airway_deseq2[numbers] <- lapply(airway_deseq2[numbers], signif, 4)

save(airway_deseq2, file = "data/airway_deseq2.rda", compress = "xz")
