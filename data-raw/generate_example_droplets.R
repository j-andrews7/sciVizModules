# Barcodes of two simulated droplet runs, called by DropletUtils::emptyDrops(),
# for barcodeRankPlot.
#
# DropletUtils' own simulator makes the counts: empty droplets hold a little
# ambient RNA, and large and small cells hold more. The second run has fewer
# cells and more ambient RNA. Needs DropletUtils.

library(DropletUtils)
set.seed(20261225)

run <- function(sample, nempty, nlarge, nsmall, empty.rate) {
    counts <- DropletUtils:::simCounts(
        ngenes = 200, nempty = nempty, empty.prof = seq_len(200), empty.rate = empty.rate,
        nlarge = nlarge, large.prof = empty.prof, large.shape = 10, large.rate = 0.004,
        nsmall = nsmall, small.prof = runif(200), small.shape = 20, small.rate = 0.04
    )
    called <- emptyDrops(counts, lower = 100, niters = 10000)
    data.frame(sample = sample, Total = called$Total, PValue = called$PValue, FDR = called$FDR)
}
empty.prof <- runif(200)

example_droplets <- rbind(
    run("Run 1", nempty = 9000, nlarge = 1100, nsmall = 250, empty.rate = 0.04),
    run("Run 2", nempty = 7000, nlarge = 450, nsmall = 150, empty.rate = 0.02)
)
example_droplets$PValue <- signif(example_droplets$PValue, 4)
example_droplets$FDR <- signif(example_droplets$FDR, 4)
example_droplets$sample <- factor(example_droplets$sample)

save(example_droplets, file = "data/example_droplets.rda", compress = "xz")
