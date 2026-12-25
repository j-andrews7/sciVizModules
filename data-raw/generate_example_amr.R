# Generate the example AMRFinderPlus results shipped with sciVizModules.
#
# A simulated table in the layout `amrfinder --plus --name <isolate>` writes
# (version 4 column names), for read_amr() and the amrGenePresence module: 18
# isolates of three hospital pathogens from three wards. Gene symbols, product
# names and drug classes are real; which isolate carries what, and every
# identity, coverage and coordinate, is simulated.

set.seed(20261216)

isolates <- data.frame(
    isolate = sprintf("ISO%02d", 1:18),
    species = rep(c("Escherichia coli", "Klebsiella pneumoniae", "Enterococcus faecium"), c(7, 6, 5)),
    ward = c("ICU", "ICU", "Surgery", "Oncology", "Surgery", "Oncology", "ICU", "ICU", "ICU", "ICU", "Surgery",
        "Oncology", "Surgery", "Oncology", "Oncology", "Oncology", "ICU", "Surgery")
)

# symbol, name, type, subtype, class, subclass, reference length (amino acids)
genes <- utils::read.csv(strip.white = TRUE, text = "
symbol,name,type,subtype,class,subclass,length
blaEC,BlaEC family class C beta-lactamase,AMR,AMR,BETA-LACTAM,CEPHALOSPORIN,377
blaTEM-1,broad-spectrum class A beta-lactamase TEM-1,AMR,AMR,BETA-LACTAM,BETA-LACTAM,286
blaCTX-M-15,extended-spectrum class A beta-lactamase CTX-M-15,AMR,AMR,BETA-LACTAM,CEPHALOSPORIN,291
blaOXA-1,oxacillin-hydrolyzing class D beta-lactamase OXA-1,AMR,AMR,BETA-LACTAM,CEPHALOSPORIN,276
blaSHV-11,broad-spectrum class A beta-lactamase SHV-11,AMR,AMR,BETA-LACTAM,BETA-LACTAM,286
blaKPC-3,carbapenem-hydrolyzing class A beta-lactamase KPC-3,AMR,AMR,BETA-LACTAM,CARBAPENEM,293
blaNDM-5,subclass B1 metallo-beta-lactamase NDM-5,AMR,AMR,BETA-LACTAM,CARBAPENEM,270
aac(3)-IIa,aminoglycoside N-acetyltransferase AAC(3)-IIa,AMR,AMR,AMINOGLYCOSIDE,GENTAMICIN,286
aadA5,ANT(3'')-Ia family aminoglycoside nucleotidyltransferase AadA5,AMR,AMR,AMINOGLYCOSIDE,STREPTOMYCIN,262
aac(6')-Ib-cr5,fluoroquinolone-acetylating aminoglycoside 6'-N-acetyltransferase AAC(6')-Ib-cr5,AMR,AMR,AMINOGLYCOSIDE/QUINOLONE,AMIKACIN/KANAMYCIN/QUINOLONE/TOBRAMYCIN,199
aac(6')-Ii,aminoglycoside N-acetyltransferase AAC(6')-Ii,AMR,AMR,AMINOGLYCOSIDE,AMINOGLYCOSIDE,182
ant(6)-Ia,aminoglycoside nucleotidyltransferase ANT(6)-Ia,AMR,AMR,AMINOGLYCOSIDE,STREPTOMYCIN,302
gyrA_S83L,quinolone resistant DNA gyrase GyrA,AMR,POINT,QUINOLONE,QUINOLONE,875
qnrS1,quinolone resistance pentapeptide repeat protein QnrS1,AMR,AMR,QUINOLONE,QUINOLONE,218
oqxB,multidrug efflux RND transporter permease subunit OqxB,AMR,AMR,PHENICOL/QUINOLONE,PHENICOL/QUINOLONE,1050
dfrA17,trimethoprim-resistant dihydrofolate reductase DfrA17,AMR,AMR,TRIMETHOPRIM,TRIMETHOPRIM,157
dfrG,trimethoprim-resistant dihydrofolate reductase DfrG,AMR,AMR,TRIMETHOPRIM,TRIMETHOPRIM,165
sul1,sulfonamide-resistant dihydropteroate synthase Sul1,AMR,AMR,SULFONAMIDE,SULFONAMIDE,279
sul2,sulfonamide-resistant dihydropteroate synthase Sul2,AMR,AMR,SULFONAMIDE,SULFONAMIDE,271
tet(A),tetracycline efflux MFS transporter Tet(A),AMR,AMR,TETRACYCLINE,TETRACYCLINE,399
tet(M),tetracycline resistance ribosomal protection protein Tet(M),AMR,AMR,TETRACYCLINE,TETRACYCLINE,639
mph(A),Mph(A) family macrolide 2'-phosphotransferase,AMR,AMR,MACROLIDE,MACROLIDE,301
erm(B),23S rRNA (adenine(2058)-N(6))-methyltransferase Erm(B),AMR,AMR,MACROLIDE,MACROLIDE,245
msr(C),ABC-F type ribosomal protection protein Msr(C),AMR,AMR,MACROLIDE,MACROLIDE,492
vanA,D-alanine--(R)-lactate ligase VanA,AMR,AMR,GLYCOPEPTIDE,VANCOMYCIN,343
vanX-A,D-Ala-D-Ala dipeptidase VanX-A,AMR,AMR,GLYCOPEPTIDE,VANCOMYCIN,202
fosA,FosA family fosfomycin resistance glutathione transferase,AMR,AMR,FOSFOMYCIN,FOSFOMYCIN,139
qacEdelta1,quaternary ammonium compound efflux SMR transporter QacE delta 1,STRESS,BIOCIDE,QUATERNARY AMMONIUM,QUATERNARY AMMONIUM,115
terD,tellurium resistance membrane protein TerD,STRESS,METAL,TELLURIUM,TELLURIUM,192
iutA,ferric aerobactin receptor IutA,VIRULENCE,VIRULENCE,,,732
ybtP,yersiniabactin ABC transporter ATP-binding/permease protein YbtP,VIRULENCE,VIRULENCE,,,600
")

# How often each species carries each gene. Genes of one plasmid or cassette
# travel together, so each group is drawn once per isolate.
carriage <- list(
    "Escherichia coli" = list(
        list(1, "blaEC"), list(0.6, "blaTEM-1"), list(0.6, c("blaCTX-M-15", "blaOXA-1", "aac(6')-Ib-cr5")),
        list(0.4, "aac(3)-IIa"), list(0.55, c("aadA5", "dfrA17", "sul1", "qacEdelta1", "mph(A)")),
        list(0.6, "gyrA_S83L"), list(0.4, c("sul2", "tet(A)")), list(0.15, "blaNDM-5"), list(0.5, "iutA"),
        list(0.4, "ybtP")
    ),
    "Klebsiella pneumoniae" = list(
        list(1, c("blaSHV-11", "fosA", "oqxB")), list(0.5, c("blaCTX-M-15", "blaOXA-1", "aac(6')-Ib-cr5")),
        list(0.5, "blaKPC-3"), list(0.5, c("sul1", "qacEdelta1", "dfrA17")), list(0.4, "qnrS1"),
        list(0.5, "blaTEM-1"), list(0.4, "terD"), list(0.6, "ybtP"), list(0.3, "iutA")
    ),
    "Enterococcus faecium" = list(
        list(1, c("aac(6')-Ii", "msr(C)")), list(0.6, c("vanA", "vanX-A")), list(0.7, "erm(B)"),
        list(0.6, "tet(M)"), list(0.5, "ant(6)-Ia"), list(0.5, "dfrG")
    )
)

hits <- do.call(rbind, lapply(seq_len(nrow(isolates)), function(i) {
    found <- unlist(lapply(carriage[[isolates$species[i]]], function(set) {
        if (stats::runif(1) < set[[1]]) set[[2]]
    }))
    g <- genes[match(found, genes$symbol), ]
    n <- nrow(g)
    exact <- stats::runif(n) < 0.6
    identity <- ifelse(exact, 100, round(stats::runif(n, 96, 99.8), 2))
    partial <- stats::runif(n) < 0.08
    aligned <- ifelse(partial, round(g$length * stats::runif(n, 0.6, 0.88)), g$length)
    start <- sample(1000:90000, n)
    data.frame(
        Name = isolates$isolate[i], `Protein id` = "NA",
        `Contig id` = paste0(isolates$isolate[i], "_contig", sample(1:60, n, TRUE)),
        Start = start, Stop = start + 3L * aligned + 2L, Strand = sample(c("+", "-"), n, TRUE),
        `Element symbol` = g$symbol, `Element name` = g$name,
        Scope = ifelse(g$type == "AMR", "core", "plus"), Type = g$type, Subtype = g$subtype,
        Class = ifelse(nzchar(g$class), g$class, "NA"), Subclass = ifelse(nzchar(g$subclass), g$subclass, "NA"),
        Method = ifelse(g$subtype == "POINT", "POINTX", ifelse(partial, "PARTIALX", ifelse(exact, "EXACTX", "BLASTX"))),
        `Target length` = aligned, `Reference sequence length` = g$length,
        `% Coverage of reference` = round(aligned / g$length * 100, 2), `% Identity to reference` = identity,
        `Alignment length` = aligned, check.names = FALSE, stringsAsFactors = FALSE
    )
}))

dir.create("inst/extdata", showWarnings = FALSE, recursive = TRUE)
con <- gzfile("inst/extdata/example_amrfinder.tsv.gz", "wb")
utils::write.table(hits, con, sep = "\t", quote = FALSE, row.names = FALSE)
close(con)
con <- file("inst/extdata/example_amr_isolates.tsv", "wb")
utils::write.table(isolates, con, sep = "\t", quote = FALSE, row.names = FALSE, eol = "\n")
close(con)
