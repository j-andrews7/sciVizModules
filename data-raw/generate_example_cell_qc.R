# Per-cell QC metrics of four simulated samples, for scQC.
#
# The columns are those of scuttle::perCellQCMetrics(sce, subsets = list(Mito = )).
# Each sample is a mix of intact cells, damaged cells (which have lost cytoplasmic
# RNA, so have few counts and a high mitochondrial share) and near-empty droplets.
# "Donor 3" is the poor sample, and "Donor 4" was sequenced more deeply, so one
# cut-off does not suit them all.

set.seed(20261225)

simulate_sample <- function(sample, n, depth, damaged, empty) {
    kind <- sample(c("intact", "damaged", "empty"), n, TRUE, c(1 - damaged - empty, damaged, empty))
    log_sum <- log(depth) + rnorm(n, 0, 0.33)
    log_sum[kind == "damaged"] <- log(depth * 0.3) + rnorm(sum(kind == "damaged"), 0, 0.45)
    log_sum[kind == "empty"] <- log(depth * 0.08) + rnorm(sum(kind == "empty"), 0, 0.35)
    total <- round(exp(log_sum))

    # Detected genes saturate with depth.
    genes <- 6500 * (1 - exp(-(total / 9000)^0.75))
    detected <- round(genes * exp(rnorm(n, 0, 0.07)))

    mito <- rbeta(n, 5, 95)
    mito[kind == "damaged"] <- rbeta(sum(kind == "damaged"), 6, 14)
    mito[kind == "empty"] <- rbeta(sum(kind == "empty"), 3, 27)
    mito_sum <- rbinom(n, total, mito)

    data.frame(
        sample = sample, sum = total, detected = pmin(detected, total),
        subsets_Mito_sum = mito_sum, subsets_Mito_percent = round(100 * mito_sum / total, 3)
    )
}

example_cell_qc <- rbind(
    simulate_sample("Donor 1", 620, 7500, 0.05, 0.02),
    simulate_sample("Donor 2", 540, 6800, 0.06, 0.03),
    simulate_sample("Donor 3", 480, 5200, 0.22, 0.05),
    simulate_sample("Donor 4", 700, 13000, 0.04, 0.02)
)
barcode <- function(n) {
    vapply(seq_len(n), function(i) paste(sample(c("A", "C", "G", "T"), 12, TRUE), collapse = ""), character(1))
}
rownames(example_cell_qc) <- make.unique(barcode(nrow(example_cell_qc)))
example_cell_qc$sample <- factor(example_cell_qc$sample)

save(example_cell_qc, file = "data/example_cell_qc.rda", compress = "xz")
