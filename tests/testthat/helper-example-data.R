# Example data that other packages already ship, read the way the package's
# apps read it. Each skips the calling test when its package is not installed.

# The airway RNA-seq counts (airway package), `dex` relevelled to untrt first.
airway_se <- function() {
    testthat::skip_if_not_installed("airway")
    .se_example()
}

# The TCGA LAML somatic mutations maftools ships, with their clinical data, as
# a MAF data frame.
laml_df <- function() {
    testthat::skip_if_not_installed("maftools")
    .maf_example()
}

# A small microbiome experiment: 30 features in 8 samples of two groups, the
# groups' taxa differing, with a three-level taxonomy.
small_microbiome <- function() {
    set.seed(3)
    means <- rexp(30, 1 / 40)
    group <- rep(c("A", "B"), each = 4)
    shift <- outer(rep(c(1, 4, 0.3), 10), group == "B", function(s, b) ifelse(b, s, 1))
    counts <- matrix(rpois(240, means * shift), 30, dimnames = list(paste0("F", 1:30), paste0("s", 1:8)))
    list(
        counts = counts,
        taxonomy = data.frame(
            Phylum = paste0("p__P", rep(1:3, each = 10)), Genus = paste0("g__G", rep(1:10, 3)),
            row.names = rownames(counts)
        ),
        samples = data.frame(group = group, age = 1:8, row.names = colnames(counts))
    )
}
