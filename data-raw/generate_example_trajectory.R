# 500 simulated cells differentiating along two lineages, ordered by slingshot,
# for pseudotimeExpression.
#
# Cells share a path until its middle, then take lineage A or B. Slingshot orders
# them from the first two principal components of 200 genes, and the 12 genes
# named after their pattern are kept. Needs slingshot and scuttle.

library(slingshot)
library(SingleCellExperiment)
set.seed(20261225)

n <- 500
time <- sort(runif(n))
branch <- ifelse(time < 0.45, "stem", sample(c("A", "B"), n, TRUE, c(0.55, 0.45)))
late <- pmax(0, time - 0.45) / 0.55
rise <- function(x, at, width) stats::plogis((x - at) / width)

patterns <- list(
    Early = function() 3 * (1 - rise(time, runif(1, 0.2, 0.45), 0.07)),
    Transient = function() 3.2 * exp(-((time - runif(1, 0.38, 0.5)) / 0.11)^2),
    Late = function() 2.8 * rise(time, runif(1, 0.4, 0.6), 0.08),
    LineageA = function() 3.4 * rise(late, runif(1, 0.1, 0.35), 0.07) * (branch == "A"),
    LineageB = function() 3.4 * rise(late, runif(1, 0.1, 0.35), 0.07) * (branch == "B"),
    Constant = function() rep(1.6, n)
)
pattern <- rep(names(patterns), c(35, 25, 30, 40, 40, 30))
signal <- vapply(pattern, function(p) patterns[[p]](), numeric(n))
colnames(signal) <- paste0(pattern, ave(seq_along(pattern), pattern, FUN = seq_along))

depth <- exp(rnorm(n, 0, 0.25))
mu <- 2^(t(signal) + rnorm(ncol(signal), 0, 0.3))
counts <- matrix(rnbinom(length(mu), mu = t(t(mu) * depth), size = 4), nrow(mu),
    dimnames = list(colnames(signal), sprintf("Cell%03d", seq_len(n))))

sce <- SingleCellExperiment(assays = list(counts = counts))
sce <- scuttle::logNormCounts(sce)
reducedDim(sce, "PCA") <- round(stats::prcomp(t(logcounts(sce)))$x[, 1:2], 3)
cluster <- ifelse(time < 0.25, "Stem", ifelse(time < 0.58, "Progenitor", ifelse(late < 0.6,
    paste("Early", branch), paste("Late", branch))))
sce$cluster <- factor(cluster, c("Stem", "Progenitor", "Early A", "Late A", "Early B", "Late B"))
sce$sample <- factor(sample(c("Donor 1", "Donor 2"), n, TRUE))
sce <- slingshot(sce, clusterLabels = "cluster", reducedDim = "PCA", start.clus = "Stem",
    end.clus = c("Late A", "Late B"))
print(slingLineages(sce))
print(cor(time, sce$slingPseudotime_1, use = "complete.obs"))
print(cor(time, sce$slingPseudotime_2, use = "complete.obs"))

# The ordering slingshot() keeps in the column data needs TrajectoryUtils to be
# read, so only the pseudotimes are kept.
sce$slingshot <- NULL
keep <- c("Early1", "Early2", "Transient1", "Transient2", "Late1", "Late2", "LineageA1", "LineageA2",
    "LineageB1", "LineageB2", "Constant1", "Constant2")
example_trajectory <- sce[keep, sample(ncol(sce))]
logcounts(example_trajectory) <- round(as.matrix(logcounts(example_trajectory)), 3)
storage.mode(counts(example_trajectory)) <- "integer"
example_trajectory$slingPseudotime_1 <- round(example_trajectory$slingPseudotime_1, 3)
example_trajectory$slingPseudotime_2 <- round(example_trajectory$slingPseudotime_2, 3)
S4Vectors::metadata(example_trajectory) <- list()

save(example_trajectory, file = "data/example_trajectory.rda", compress = "xz")
