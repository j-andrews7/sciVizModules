# A SingleR annotation of 420 simulated blood cells, for annotationHeatmap.
#
# Ten cell types in four lineages are simulated on a tree, so related types have
# similar profiles and SingleR's scores for them are close. A few cells mix two
# types, as doublets do. SingleR() then annotates the cells against a simulated
# reference. Needs SingleR and scuttle.

library(SingleR)
library(SummarizedExperiment)
set.seed(20261225)

lineage <- c(
    "Naive B" = "B", "Memory B" = "B", "Plasma" = "B",
    "CD4 T" = "T", "CD8 T" = "T", "NK" = "T",
    "CD14 monocyte" = "M", "CD16 monocyte" = "M", "Dendritic" = "M",
    "Platelet" = "P"
)
n_genes <- 1200
base <- rnorm(n_genes, 1.2, 1.1)
bump <- function(p, sd) ifelse(runif(n_genes) < p, rnorm(n_genes, 0, sd), 0)
by_lineage <- vapply(unique(lineage), function(l) bump(0.15, 1.6), numeric(n_genes))
profile <- vapply(names(lineage), function(ct) base + by_lineage[, lineage[[ct]]] + bump(0.08, 1.4), numeric(n_genes))
rownames(profile) <- paste0("Gene", seq_len(n_genes))

ref <- do.call(cbind, lapply(names(lineage), function(ct) {
    matrix(profile[, ct] + rnorm(n_genes * 4, 0, 0.3), n_genes, dimnames = list(rownames(profile), rep(ct, 4)))
}))
ref_labels <- colnames(ref)
ref <- log2(2^ref + 1)

share <- c(0.13, 0.07, 0.03, 0.24, 0.15, 0.10, 0.17, 0.05, 0.04, 0.02)
truth <- sample(names(lineage), 420, TRUE, share)
other <- sample(names(lineage), 420, TRUE, share)
mixed <- runif(420) < 0.05
counts <- vapply(seq_along(truth), function(i) {
    mu <- 2^profile[, truth[i]]
    if (mixed[i]) mu <- (mu + 2^profile[, other[i]]) / 2
    depth <- exp(rnorm(1, log(2500), 0.4))
    rnbinom(n_genes, mu = mu / sum(mu) * depth, size = 2)
}, numeric(n_genes))
dimnames(counts) <- list(rownames(profile), sprintf("Cell%03d", seq_along(truth)))
logcounts <- scuttle::normalizeCounts(counts)

example_singler <- SingleR(test = logcounts, ref = ref, labels = ref_labels, de.method = "classic")
print(table(truth, example_singler$labels))
print(sum(is.na(example_singler$pruned.labels)))
example_singler$scores <- round(example_singler$scores, 4)
example_singler$delta.next <- round(example_singler$delta.next, 4)
S4Vectors::metadata(example_singler) <- list()

# Cell metadata of the user's own, added to the result as columns. The clusters
# are those of a coarse clustering, which joins related types.
coarse <- c(B = "1", T = "2", M = "3", P = "4")[lineage[truth]]
coarse[truth == "NK"] <- "5"
example_singler$cluster <- factor(unname(coarse))
example_singler$sample <- factor(sample(c("Donor A", "Donor B"), 420, TRUE))

save(example_singler, file = "data/example_singler.rda", compress = "xz")
