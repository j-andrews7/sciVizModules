# Generate the example Kraken 2 reports shipped with sciVizModules.
#
# Two simulated reports in the layout `kraken2 --report` writes, for
# read_kraken_report() and the taxonomySunburst module: a stool metagenome
# before and after a course of broad-spectrum antibiotics, in which obligate
# anaerobes give way to Enterococcus and Enterobacteriaceae. The taxa and their
# NCBI taxonomy IDs are real, but every read count is simulated; this is not a
# real patient's data.

set.seed(20261215)

# depth, rank code, taxid, name; a taxon belongs to the last one above it with a
# smaller depth, as in the report itself.
taxonomy <- utils::read.csv(strip.white = TRUE, comment.char = "#", text = "
depth,rank,taxid,name
0,R,1,root
1,R1,131567,cellular organisms
2,D,2,Bacteria
3,D1,1783272,Terrabacteria group
4,P,1239,Bacillota
5,C,186801,Clostridia
6,O,186802,Eubacteriales
7,F,216572,Oscillospiraceae
8,G,216851,Faecalibacterium
9,S,853,Faecalibacterium prausnitzii
8,G,1263,Ruminococcus
9,S,40518,Ruminococcus bromii
7,F,186803,Lachnospiraceae
8,G,572511,Blautia
9,S,40520,Blautia obeum
9,S,418240,Blautia wexlerae
8,G,841,Roseburia
9,S,166486,Roseburia intestinalis
8,G,1766253,Agathobacter
9,S,39491,Agathobacter rectalis
7,F,186804,Peptostreptococcaceae
8,G,1870884,Clostridioides
9,S,1496,Clostridioides difficile
5,C,91061,Bacilli
6,O,186826,Lactobacillales
7,F,81852,Enterococcaceae
8,G,1350,Enterococcus
9,S,1352,Enterococcus faecium
9,S,1351,Enterococcus faecalis
7,F,1300,Streptococcaceae
8,G,1301,Streptococcus
9,S,1304,Streptococcus salivarius
5,C,909932,Negativicutes
6,O,1843489,Veillonellales
7,F,31977,Veillonellaceae
8,G,29465,Veillonella
9,S,29466,Veillonella parvula
4,P,201174,Actinomycetota
5,C,1760,Actinomycetes
6,O,85004,Bifidobacteriales
7,F,31953,Bifidobacteriaceae
8,G,1678,Bifidobacterium
9,S,216816,Bifidobacterium longum
9,S,1680,Bifidobacterium adolescentis
5,C,84998,Coriobacteriia
6,O,84999,Coriobacteriales
7,F,84107,Coriobacteriaceae
8,G,102106,Collinsella
9,S,74426,Collinsella aerofaciens
3,P,976,Bacteroidota
4,C,200643,Bacteroidia
5,O,171549,Bacteroidales
6,F,815,Bacteroidaceae
7,G,816,Bacteroides
8,S,818,Bacteroides thetaiotaomicron
8,S,820,Bacteroides uniformis
8,S,817,Bacteroides fragilis
7,G,909656,Phocaeicola
8,S,821,Phocaeicola vulgatus
8,S,357276,Phocaeicola dorei
6,F,171550,Rikenellaceae
7,G,239759,Alistipes
8,S,28117,Alistipes putredinis
6,F,2005525,Tannerellaceae
7,G,375288,Parabacteroides
8,S,823,Parabacteroides distasonis
3,P,1224,Pseudomonadota
4,C,1236,Gammaproteobacteria
5,O,91347,Enterobacterales
6,F,543,Enterobacteriaceae
7,G,561,Escherichia
8,S,562,Escherichia coli
7,G,570,Klebsiella
8,S,573,Klebsiella pneumoniae
7,G,544,Citrobacter
8,S,546,Citrobacter freundii
3,P,74201,Verrucomicrobiota
4,C,203494,Verrucomicrobiia
5,O,48461,Verrucomicrobiales
6,F,1647988,Akkermansiaceae
7,G,239934,Akkermansia
8,S,239935,Akkermansia muciniphila
2,D,2759,Eukaryota
3,K,33208,Metazoa
4,P,7711,Chordata
5,C,40674,Mammalia
6,O,9443,Primates
7,F,9604,Hominidae
8,G,9605,Homo
9,S,9606,Homo sapiens
1,D,10239,Viruses
2,P,2731618,Uroviricota
3,C,2731619,Caudoviricetes
")

# Relative abundance of each species before and after.
before <- c(
    "853" = 12, "40518" = 5, "40520" = 4, "418240" = 5, "166486" = 4, "39491" = 7, "1496" = 0, "1352" = 0.05,
    "1351" = 0.1, "1304" = 0.6, "29466" = 0.3, "216816" = 4, "1680" = 5, "74426" = 2, "818" = 5, "820" = 7,
    "817" = 2, "821" = 11, "357276" = 5, "28117" = 5, "823" = 3, "562" = 0.8, "573" = 0.1, "546" = 0.02,
    "239935" = 3, "9606" = 0.6, "2731619" = 0.5
)
after <- c(
    "853" = 0.2, "40518" = 0.05, "40520" = 0.3, "418240" = 0.4, "166486" = 0.05, "39491" = 0.1, "1496" = 3,
    "1352" = 34, "1351" = 7, "1304" = 1.5, "29466" = 1.2, "216816" = 0.1, "1680" = 0.05, "74426" = 0.05,
    "818" = 2, "820" = 0.3, "817" = 1, "821" = 1, "357276" = 0.3, "28117" = 0.1, "823" = 4, "562" = 14, "573" = 17,
    "546" = 2, "239935" = 0.5, "9606" = 4, "2731619" = 1.2
)

parent <- vapply(seq_len(nrow(taxonomy)), function(i) {
    above <- which(taxonomy$depth[seq_len(i - 1)] < taxonomy$depth[i])
    if (length(above)) max(above) else 0L
}, numeric(1))

write_report <- function(abundance, depth, unclassified, file) {
    p <- abundance / sum(abundance) * exp(stats::rnorm(length(abundance), 0, 0.05))
    reads <- stats::setNames(as.integer(stats::rmultinom(1, round(depth * (1 - unclassified)), p)), names(abundance))
    direct <- integer(nrow(taxonomy))
    # A k-mer shared by relatives places a read above the species: about half
    # stay at the species, and the rest climb a level or more.
    for (id in names(reads)) {
        at <- match(id, taxonomy$taxid)
        left <- reads[[id]]
        while (at > 0 && left > 0) {
            stays <- if (parent[at] == 0) left else stats::rbinom(1, left, if (taxonomy$rank[at] == "S") 0.6 else 0.75)
            direct[at] <- direct[at] + stays
            left <- left - stays
            at <- parent[at]
        }
    }
    clade <- direct
    for (i in rev(seq_along(clade))) if (parent[i] > 0) clade[parent[i]] <- clade[parent[i]] + clade[i]

    n_un <- depth - clade[1]
    keep <- clade > 0
    rows <- c(
        sprintf("%6.2f\t%d\t%d\tU\t0\tunclassified", n_un / depth * 100, n_un, n_un),
        sprintf("%6.2f\t%d\t%d\t%s\t%s\t%s%s", clade / depth * 100, clade, direct, taxonomy$rank, taxonomy$taxid,
            strrep("  ", taxonomy$depth), taxonomy$name)[keep]
    )
    con <- gzfile(file, "wb")
    writeLines(rows, con)
    close(con)
}

dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)
write_report(before, 250000, 0.22, "inst/extdata/example_kraken_before.txt.gz")
write_report(after, 180000, 0.09, "inst/extdata/example_kraken_after.txt.gz")
