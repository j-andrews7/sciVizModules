# Generate the example gene set scores for the gsvaHeatmap module.
#
# GSVA scores of GO biological processes in the airway experiment, from log2 CPM
# of the genes with ten counts or more. Of the processes with 20 to 150 measured
# genes, it keeps the 30 that limma finds most changed by dexamethasone (within
# cell line), and 30 spread evenly over the rest, so the example holds both sets
# that differ and sets that do not.
#
# Needs airway, AnnotationDbi, edgeR, GO.db, GSVA, limma and org.Hs.eg.db. Run
# from the package root.

suppressMessages({
    library(SummarizedExperiment)
    library(GSVA)
    library(org.Hs.eg.db)
})

data("airway", package = "airway")
airway$dex <- relevel(airway$dex, ref = "untrt")
se <- airway[rowSums(assay(airway)) >= 10, ]
logcpm <- edgeR::cpm(edgeR::normLibSizes(edgeR::DGEList(assay(se))), log = TRUE)

go <- suppressMessages(AnnotationDbi::select(
    org.Hs.eg.db, keys = rownames(se), keytype = "ENSEMBL", columns = c("GOALL", "ONTOLOGYALL")
))
go <- unique(go[go$ONTOLOGYALL %in% "BP", c("ENSEMBL", "GOALL")])
sets <- split(go$ENSEMBL, go$GOALL)
sets <- sets[lengths(sets) >= 20 & lengths(sets) <= 150]
# GO holds many terms with the same genes; keep the first of each.
sets <- sets[!duplicated(lapply(sets, sort))]

scores <- gsva(gsvaParam(logcpm, sets), verbose = FALSE)

design <- model.matrix(~ cell + dex, as.data.frame(colData(se)))
fit <- limma::eBayes(limma::lmFit(scores, design))
ranked <- rownames(limma::topTable(fit, coef = "dextrt", number = Inf))
rest <- ranked[-seq_len(30)]
keep <- c(ranked[1:30], rest[round(seq(1, length(rest), length.out = 30))])

terms <- suppressMessages(AnnotationDbi::select(GO.db::GO.db, keys = keep, columns = "TERM"))
example_gsva <- SummarizedExperiment(
    assays = list(es = round(scores[keep, ], 4)),
    colData = DataFrame(cell = droplevels(se$cell), dex = se$dex, row.names = colnames(se)),
    rowData = DataFrame(GO = keep, genes = lengths(sets[keep]))
)
rownames(example_gsva) <- terms$TERM[match(keep, terms$GOID)]

save(example_gsva, file = "data/example_gsva.rda", compress = "xz")
