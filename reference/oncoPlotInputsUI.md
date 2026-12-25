# Input UI components for the oncoPlot module

This should be placed in the UI where the inputs should be shown, with
an `id` that matches the `id` used in the
[`oncoPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlotServer.md)
and
[`oncoPlotOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlotOutputUI.md)
functions.

## Usage

``` r
oncoPlotInputsUI(
  id,
  data,
  defaults = NULL,
  title = "Oncoplot Settings",
  columns = 2
)
```

## Arguments

- id:

  The ID for the Shiny module.

- data:

  A maftools `MAF` object or a data frame in MAF columns.

- defaults:

  A named list of default values for the inputs.

- title:

  An optional title for the UI grid.

- columns:

  Number of columns for the UI grid.

## Value

A Shiny tagList containing the UI elements

## Details

The module draws
[`oncoPlot()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlot.md):
the gene-by-sample grid of non-synonymous mutations, coloured by variant
class, with each sample's mutation burden above, each gene's mutation
frequency to the right and sample annotations as tracks below. Its data
is a maftools `MAF` object or a data frame in MAF columns (see
[`oncoPlot()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlot.md));
in the apps and the gallery it is a data frame, so filtering the data
table (to a subtype, say) redraws the plot. The inputs are organised
into tabs via
[`VizModules::organize_inputs()`](https://j-andrews7.github.io/VizModules/reference/organize_inputs.html).

## Plot parameters and defaults

The following parameters can be accessed via UI inputs and/or the
`defaults` argument:

- `genes` - Genes to show; empty for the `top.n` most often mutated
  (default: empty)

- `top.n` - Number of most often mutated genes (default: 20)

- `clinical.tracks` - Sample annotations drawn as tracks (default: none)

- `sort.samples` - Sort samples into the oncoplot waterfall (default:
  TRUE)

- `include.unmutated` - Keep samples with none of the genes mutated
  (default: TRUE)

- `show.tmb` - Per-sample mutation count bar (default: TRUE)

- `show.gene.bar` - Per-gene frequency bar (default: TRUE)

- `show.sample.names` - Label the samples (default: FALSE)

- `background.color` - Colour of unmutated tiles (default: "#ECF0F1", as
  maftools)

- `palette.colours` - Named variant-class colours (multiColorPicker;
  default: maftools' oncoplot palette)

The Legend, Axes and Plotly tabs carry the shared VizModules inputs; the
Axes tab starts with gridlines and axis lines off (`show.grid.x`,
`show.grid.y` and `axis.showline` FALSE).

## See also

[`oncoPlot()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlot.md),
[`oncoPlotOutputUI()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlotOutputUI.md),
[`oncoPlotServer()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlotServer.md),
[`oncoPlotApp()`](https://j-andrews7.github.io/sciVizModules/reference/oncoPlotApp.md)

## Author

Jared Andrews

## Examples

``` r
library(sciVizModules)
if (requireNamespace("maftools", quietly = TRUE)) {
    # The TCGA LAML cohort maftools ships, with its clinical annotations.
    laml <- read.delim(system.file("extdata", "tcga_laml.maf.gz", package = "maftools"),
        comment.char = "#")
    clinical <- read.delim(system.file("extdata", "tcga_laml_annot.tsv", package = "maftools"))
    laml <- merge(laml, clinical, by = "Tumor_Sample_Barcode")
    oncoPlotInputsUI("onco", laml)
}
#> <h3>Oncoplot Settings</h3>
#> <div class="tabbable vizmodules-input-tabs">
#>   <ul class="nav nav-tabs shiny-tab-input" id="onco-oncoPlotTabsetPanel" data-tabsetid="8505">
#>     <li class="active">
#>       <a href="#tab-8505-1" data-toggle="tab" data-bs-toggle="tab" data-value="Data">Data</a>
#>     </li>
#>     <li>
#>       <a href="#tab-8505-2" data-toggle="tab" data-bs-toggle="tab" data-value="Aesthetics">Aesthetics</a>
#>     </li>
#>     <li>
#>       <a href="#tab-8505-3" data-toggle="tab" data-bs-toggle="tab" data-value="Legend">Legend</a>
#>     </li>
#>     <li>
#>       <a href="#tab-8505-4" data-toggle="tab" data-bs-toggle="tab" data-value="Axes">Axes</a>
#>     </li>
#>     <li>
#>       <a href="#tab-8505-5" data-toggle="tab" data-bs-toggle="tab" data-value="Plotly">Plotly</a>
#>     </li>
#>   </ul>
#>   <div class="tab-content" data-tabsetid="8505">
#>     <div class="tab-pane active" data-value="Data" id="tab-8505-1">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify3191377">
#>             <label class="control-label" id="onco-genes-label" for="onco-genes">Genes</label>
#>             <div id="onco-genes" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="onco-genes">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["FLT3","DNMT3A","NPM1","IDH2","IDH1","TET2","RUNX1","TP53","NRAS","CEBPA","WT1","PTPN11","KIT","KRAS","U2AF1","SMC3","PHF6","SMC1A","STAG2","TTN","FAM5C","ASXL1","RAD21","PLCE1","EZH2","CACNA1B","CACNA1E","COL12A1","CSMD1","DIS3","DNAH9","FCGBP","GBP4","KDM6A","MUC16","PTPRT","SMG1","SPEN","SUZ12","HNRNPK","MUC5B","ADAM11","APOB","ARAP2","ATP10B","BCOR","BMPER","BSN","C10orf28","CACNA2D3","CADM2","CADPS","CALR","CBFB","CBL","CD74","CECR2","CHD4","CMYA5","CNTN5","CNTNAP4","CRISPLD1","CSMD3","CUL1","DCLK1","DDR2","DDX41","DLC1","DOCK2","DRD2","DST","E2F8","EED","EGFR","ETV6","FAM154B","FAM40B","FAM57B","FAM65A","FRYL","GALNTL4","GATA2","GIGYF2","GJB3","GPR112","GRID1","GRIK2","GRIK4","GRM3","GRM8","GSTK1","HECW1","ILDR1","KCNA4","KCNK13","KCNU1","KDM3B","KDR","KIAA0240","KIAA1683","KIF2B","MAP2","MED12","MEFV","MTA2","MTMR8","MTUS2","NF1","NMUR2","NR2E1","NRXN3","OR11H12","OR13H1","PDCD2L","PHIP","PKHD1L1","PLEKHH1","PPP1R3A","PRAMEF2","PRPF8","PSME4","RBBP4","RBM16","RFC3","RIMS1","RNF213","RYR3","SCN1A","SEMA3A","SEMA4A","SETBP1","SI","TCEAL6","TET1","THRAP3","TNC","TOP3B","TRPM3","TTBK1","TUBA3C","UNC5B","WAC","ZBTB33","ZC3H18","ZNF687","CBX7","ABCA10","ABCA4","ABCB11","ABCC3","ABCF1","ABCG4","ABCG8","ABL1","ACOXL","ACPL2","ACSM2A","ACSS3","ACTBL2","ACTL7A","ACVR2B","ADAMTS1","ADAMTS12","ADAMTS16","ADAMTS17","ADAMTSL1","ADCY10","ADCY3","ADCY5","ADNP","ADRBK1","ADSS","AFF2","AFF4","AGBL2","AGXT2","AKAP12","AKAP13","AKAP5","AKD1","AKR7A2","ALDH1A3","ALG13","ALG6","ALMS1","ALPK3","ALS2CR11","AMOT","ANG","ANK2","ANK3","ANKRD12","ANKRD13A","ANKRD24","ANKRD26","ANKRD30A","ANO2","ANO3","AP1G2","AP1M1","AP3S2","AQP5","ARC","ARHGAP18","ARHGAP35","ARHGAP39","ARHGAP5","ARHGEF1","ARHGEF10L","ARHGEF11","ARHGEF19","ARHGEF5","ARHGEF6","ARID1A","ARID2","ARID4B","ARL3","ARSF","ASB11","ASB15","ASB4","ASTL","ASXL2","ASXL3","ATF7IP","ATG16L1","ATG4C","ATP11B","ATP13A5","ATP1B4","ATP2A2","ATP2B2","ATP2B3","ATP2C1","ATP6AP2","ATP6V1C1","ATP6V1G3","ATRNL1","ATXN7L1","AURKB","AURKC","B3GALT5","B4GALNT3","BAAT","BAI1","BAIAP2L1","BBS12","BCAN","BCHE","BCMO1","BCORL1","BECN1","BICD1","BLZF1","BMP10","BMP5","BMP6","BNC2","BOD1L","BPTF","BRCC3","BRMS1","BRPF1","BRS3","BRWD3","BTBD16","BTD","BUB1","BUB3","C10orf118","C10orf120","C10orf18","C10orf76","C11orf41","C11orf70","C12orf11","C12orf63","C13orf18","C15orf57","C15orf60","C16orf57","C19orf46","C19orf62","C1RL","C1orf103","C1orf105","C1orf168","C1orf183","C1orf51","C2","C20orf24","C20orf26","C22orf42","C2orf89","C3","C3orf67","C4BPB","C5","C6orf106","C6orf118","C6orf142","C6orf170","C6orf174","C7","C7orf10","C8orf80","C8orf84","C9orf171","C9orf43","C9orf78","C9orf93","CACNA1G","CACNA1S","CACNA2D4","CACNG2","CADM3","CAGE1","CAMK1G","CAMKV","CAMTA1","CAND1","CAPN6","CAPRIN2","CARD18","CASC5","CASP10","CASZ1","CATSPER4","CBX5","CC2D2A","CCBE1","CCDC150","CCDC24","CCDC57","CCDC60","CCDC67","CCL11","CCL16","CCL20","CCL21","CCNG2","CD109","CD320","CD70","CDC42","CDH16","CDH24","CDH4","CDHR2","CDON","CELSR1","CELSR3","CENPB","CENPF","CENPN","CEP170","CEP290","CFHR2","CGN","CHIC2","CHIT1","CHST6","CIC","CKAP4","CLCN1","CLCN6","CLDN11","CLDN14","CLDN18","CLPX","CLVS2","CNGA3","CNOT6","CNOT6L","CNTLN","CNTN6","CNTNAP5","COL11A2","COL22A1","COL25A1","COL27A1","COL2A1","COL5A3","COL7A1","COL9A1","COPS2","CORIN","CPNE3","CR1","CRB1","CRISPLD2","CROCC","CSF3R","CSTF2T","CTCF","CTNNA2","CTSG","CUL3","CUL9","CXorf58","CYBB","CYLC1","CYP26A1","CYP4A22","CYP4F12","CYP4F2","DAAM2","DAB2","DAG1","DAOA","DAXX","DAZAP2","DBX2","DCAF6","DCAF8","DCHS2","DCT","DCTD","DDX1","DDX17","DDX23","DDX53","DDX60","DHX32","DHX34","DIAPH2","DIO2","DLD","DLX3","DMD","DMRT3","DNAH11","DNAH3","DNAH5","DNAI1","DNAJC7","DNM2","DNMT1","DNMT3B","DOCK1","DOCK10","DOCK5","DOCK8","DOCK9","DOK2","DOPEY2","DSCAM","DUOXA2","DUSP1","DUSP26","DYNC1H1","DYNC2H1","DYRK4","DYSF","ECM2","EDC4","EFCAB6","EFTUD1","EGFL8","EGFLAM","EHD2","ELF1","ELF4","ELL","ELMOD1","ELN","ENC1","ENTPD1","EPB41L3","EPB41L5","EPGN","EPHA10","EPHA2","EPHA3","EPHA8","EPHB1","ESCO2","ETF1","ETV3","EWSR1","EXD1","EYA4","EZR","FAM115A","FAM123A","FAM171A1","FAM194A","FAM19A4","FAM47A","FAM48A","FAM90A1","FANCC","FANCI","FANCM","FAT1","FAT2","FAT4","FBN1","FBXO11","FBXO30","FCHSD1","FEZF2","FGD6","FGL2","FILIP1","FKBP8","FKTN","FLG","FLRT2","FLT1","FN1","FNDC1","FNIP2","FOXP4","FREM2","FRZB","FSD2","FZD1","G6PC","GABBR1","GABRA4","GABRB1","GABRG2","GABRR1","GALNT2","GANC","GATAD2B","GBP1","GCLM","GCM2","GCN1L1","GDF10","GDPD4","GDPD5","GEMIN4","GJB4","GLIS3","GLRA1","GNA15","GNAI2","GNB1","GNRHR","GPATCH8","GPBP1","GPR101","GPR115","GPR124","GPR125","GPR128","GPR183","GPR6","GPR98","GPRC5B","GPRC6A","GPX2","GRB10","GREM2","GRIK3","GRWD1","GSTM3","GUCA2A","GUCY2C","GUCY2D","GYG2","GZMB","HADH","HCFC1","HCLS1","HCN1","HDAC2","HDAC3","HEATR4","HEATR7B2","HELZ","HERC1","HERC2","HIST1H3D","HIVEP1","HIVEP2","HK1","HKR1","HLA-B","HMCN1","HNRNPUL1","HOOK3","HPS5","HSD17B1","HSD3B1","HSPA13","HSPA4","HSPB7","HSPG2","HTR5A","HYAL4","HYDIN","IFI44","IGHMBP2","IGSF5","IGSF9B","IKZF1","IKZF4","IL17RD","IL1R1","IL1RL2","IMMP2L","IMPG2","IPO7","ISLR","ITGA10","ITGAV","ITGAX","ITPR1","ITPR3","JAK3","JAM2","JMJD1C","JMJD5","KATNAL2","KCNE3","KCNH2","KCNH5","KCNH8","KCNJ6","KCNN3","KCNQ2","KCNQ3","KCNT1","KCNT2","KDM2B","KHDRBS3","KIAA0802","KIAA0831","KIAA0892","KIAA1109","KIAA1217","KIAA1267","KIAA1529","KIDINS220","KIF1C","KIF27","KLF15","KLHDC3","KLHDC7A","KLHL12","KLHL18","KLHL2","KLK7","KLRK1","KPRP","KRT13","KRT19","KRT20","KRT27","KRT79","KRTAP10-8","KRTAP24-1","KRTAP26-1","KRTAP4-2","KSR2","LAMA1","LAMA2","LAMA3","LAMA5","LARP4B","LARS","LAS1L","LBXCOR1","LCE1B","LEO1","LGTN","LILRB2","LIMA1","LIMS2","LMOD1","LNX1","LPA","LPPR1","LPPR4","LRBA","LRCH3","LRFN3","LRIG3","LRIT1","LRP1B","LRP5","LRRC15","LRRC2","LRRC37B","LRRC43","LRRC58","LRRFIP1","LRRTM2","LRWD1","LTA4H","LTBP3","LUZP2","LYRM5","LZTS1","MAEL","MAGEL2","MAGI1","MAGI3","MAP1B","MAP6","MAPK1","MAT1A","MAX","MBOAT1","MBTPS1","MCART2","MCHR2","MCM10","MDFI","MDH1B","MDM2","MECR","MED14","MED21","MEGF10","MEPE","METTL3","MEX3B","MFN1","MFSD6","MGA","MGAT4C","MGAT5B","MICAL2","MIER3","MLL2","MLL3","MLLT4","MMP25","MNDA","MORC3","MPI","MPL","MPND","MRE11A","MST1R","MTMR3","MUC17","MUC6","MXRA5","MYB","MYC","MYCBP2","MYEOV","MYF5","MYH14","MYH15","MYH6","MYLK","MYLK2","MYO1F","MYO3A","MYO5B","MYOC","MYST4","N4BP1","NAA15","NAE1","NAPA","NAPSA","NAT8L","NAV1","NBEAL1","NCCRP1","NCKAP5","NCOA3","NCOA7","NEB","NECAB2","NFKBIL2","NID2","NIPSNAP1","NKRF","NLRC4","NLRP11","NLRP8","NMNAT2","NOMO2","NONO","NOS1","NOTCH1","NOTCH2","NOTCH2NL","NOX3","NPAS4","NPC1","NPNT","NRAP","NRCAM","NRF1","NRK","NRXN1","NTRK3","NTSR2","NUMA1","NUP93","NXF3","OBSCN","ODZ2","ODZ3","OIT3","OLFML3","OPRM1","OR1J2","OR2AG1","OR2M2","OR2M3","OR2T10","OR3A2","OR4B1","OR4C15","OR4Q3","OR51A7","OR51L1","OR51S1","OR52D1","OR52E8","OR5AR1","OR5AS1","OR5K3","OR5M1","OR5W2","OR6B2","OR7D4","OR8A1","OR8B12","ORAI1","OSBP2","OSTalpha","OTOA","OXA1L","P2RY2","PA2G4","PABPC3","PAPPA2","PARD3","PARP14","PARP2","PARP6","PAX3","PCDH1","PCDH11X","PCDH15","PCDHA1","PCDHA4","PCDHA8","PCDHB1","PCDHB11","PCDHB16","PCDHB3","PCDHB6","PCDHGA10","PCDHGA3","PCDHGA5","PCDHGC4","PCLO","PDC","PDCL3","PDGFRA","PDGFRB","PDK4","PDS5B","PDXDC1","PEAR1","PEX13","PGBD1","PGM3","PHACTR1","PHLPP1","PI4KA","PIK3CB","PIWIL4","PKD2L1","PKHD1","PKIB","PKNOX1","PLA2G2D","PLA2G4C","PLA2G4D","PLCH2","PLCZ1","PLEC","PLEKHG2","PLOD1","PLRG1","PLXNA4","PLXND1","PMPCB","POC1A","POLA2","POLR2E","POLR3B","POM121C","POM121L12","POSTN","POU5F1","POU6F2","PPAP2A","PPIC","PPL","PPP1R9A","PPP2R2B","PPPDE2","PRAMEF16","PRDM16","PRDM9","PRKAA2","PRKCG","PRKD3","PRODH2","PRPF3","PRPF4B","PRR21","PRUNE2","PRX","PTAR1","PTPN14","PTPN5","PTPRE","PTPRG","PTPRN","PUS1","PXDNL","PYGO2","QRICH2","R3HDM1","RAB11FIP1","RAB17","RAB23","RAB25","RALGAPA2","RAP1B","RAP1GDS1","RAPGEF2","RASSF7","RASSF9","RBKS","RBM41","RBM9","RBMX","RCAN2","RCC2","RFC1","RFX3","RFX4","RGL1","RGNEF","RIF1","RIN2","RIT1","RNASEN","RNF111","RNF25","RP1","RPL32","RPL4","RPL6","RPL9","RPS3A","RPS6KA6","RSRC2","RTN4RL1","RUFY1","RUNX1T1","RYR1","SACS","SAGE1","SAP130","SBF2","SCAND3","SCARA3","SCARA5","SCARB1","SCEL","SCML2","SCN3A","SCTR","SDK1","SDK2","SDR42E1","SECISBP2L","SEL1L2","SELENBP1","SEMA6D","SENP7","SERPINA12","SERPINB12","SERPINB4","SETD2","SF3B1","SFRS2","SFRS6","SH2B3","SH3BP4","SH3TC2","SHANK1","SHQ1","SHROOM2","SIDT2","SIGLEC1","SLAMF7","SLC12A1","SLC12A3","SLC13A1","SLC15A1","SLC16A14","SLC17A3","SLC17A7","SLC18A1","SLC18A2","SLC1A1","SLC24A3","SLC24A4","SLC27A6","SLC30A6","SLC37A2","SLC38A6","SLC39A5","SLC43A1","SLC4A3","SLC6A20","SLC6A9","SLC7A13","SLC7A7","SLCO3A1","SLCO5A1","SLFNL1","SLITRK1","SLPI","SLTM","SMAD9","SMARCA2","SMC5","SMEK1","SMOC2","SMURF2","SNCAIP","SNED1","SNRNP200","SON","SORCS3","SOS1","SOX5","SPACA1","SPAM1","SPATA21","SPATS2L","SPDYA","SPEG","SPESP1","SPG11","SPHKAP","SPRR4","SPTLC2","SRCRB4D","SREBF2","SRRM2","SSSCA1","SSTR4","ST8SIA4","STC2","STEAP1","STEAP2","STK32A","STK33","STK36","STRC","STRN","STT3B","STX3","STXBP5L","SUDS3","SULF1","SULT1B1","SULT1C2","SUMO2","SUPT5H","SYNE1","SYNJ1","SYT1","SYT17","SYTL4","SYTL5","TACC2","TBC1D2","TBC1D21","TBC1D4","TBC1D8","TBC1D8B","TBX15","TBX18","TCEANC","TCEB3B","TCERG1L","TCF4","TCHHL1","TCL1A","TCTE3","TDRD10","TEK","TFAM","TGFBI","THEG","THOC5","THRB","TJAP1","TJP1","TLE6","TLR4","TM7SF4","TM9SF4","TMCO5A","TMEM104","TMEM108","TMEM18","TMEM198","TMEM200A","TMEM231","TMEM47","TMEM55A","TMPRSS13","TMTC2","TMTC4","TNNC2","TP73","TPH1","TPO","TPRG1","TPTE2","TRA2B","TRAM1L1","TRIM24","TRIM45","TRIM48","TRIO","TRIP4","TRNT1","TRO","TROAP","TRPC1","TRPC4AP","TRPM4","TRPM8","TSHZ3","TSKS","TSPAN2","TSPYL5","TTC26","TTLL2","TUBA1A","TUBGCP6","TUFT1","TUSC3","TYRO3","UBE2R2","UBN2","UBP1","UGT1A10","UNC45B","UPF1","UQCC","UQCR10","USP10","USP11","USP24","USP34","USP48","USP6","USP9X","VARS2","VASH1","VCAM1","VCAN","VIPR1","VLDLR","VPS13B","VPS13C","VPS13D","VPS26B","VPS72","VWA3B","VWCE","WAPAL","WBSCR17","WDR27","WDR35","WEE1","WEE2","WIPF1","WLS","WNK1","WNK3","WNK4","WRN","WSCD1","WSCD2","XIRP1","XIRP2","XKR4","YEATS2","ZBED4","ZBTB7B","ZC3HC1","ZFC3H1","ZFHX3","ZFHX4","ZFP42","ZMYND10","ZNF133","ZNF213","ZNF229","ZNF236","ZNF254","ZNF260","ZNF311","ZNF324B","ZNF37A","ZNF394","ZNF420","ZNF43","ZNF460","ZNF462","ZNF485","ZNF486","ZNF502","ZNF518B","ZNF548","ZNF616","ZNF638","ZNF642","ZNF646","ZNF677","ZNF689","ZNF75D","ZNF827","ZNF99","ZPBP"],"value":["FLT3","DNMT3A","NPM1","IDH2","IDH1","TET2","RUNX1","TP53","NRAS","CEBPA","WT1","PTPN11","KIT","KRAS","U2AF1","SMC3","PHF6","SMC1A","STAG2","TTN","FAM5C","ASXL1","RAD21","PLCE1","EZH2","CACNA1B","CACNA1E","COL12A1","CSMD1","DIS3","DNAH9","FCGBP","GBP4","KDM6A","MUC16","PTPRT","SMG1","SPEN","SUZ12","HNRNPK","MUC5B","ADAM11","APOB","ARAP2","ATP10B","BCOR","BMPER","BSN","C10orf28","CACNA2D3","CADM2","CADPS","CALR","CBFB","CBL","CD74","CECR2","CHD4","CMYA5","CNTN5","CNTNAP4","CRISPLD1","CSMD3","CUL1","DCLK1","DDR2","DDX41","DLC1","DOCK2","DRD2","DST","E2F8","EED","EGFR","ETV6","FAM154B","FAM40B","FAM57B","FAM65A","FRYL","GALNTL4","GATA2","GIGYF2","GJB3","GPR112","GRID1","GRIK2","GRIK4","GRM3","GRM8","GSTK1","HECW1","ILDR1","KCNA4","KCNK13","KCNU1","KDM3B","KDR","KIAA0240","KIAA1683","KIF2B","MAP2","MED12","MEFV","MTA2","MTMR8","MTUS2","NF1","NMUR2","NR2E1","NRXN3","OR11H12","OR13H1","PDCD2L","PHIP","PKHD1L1","PLEKHH1","PPP1R3A","PRAMEF2","PRPF8","PSME4","RBBP4","RBM16","RFC3","RIMS1","RNF213","RYR3","SCN1A","SEMA3A","SEMA4A","SETBP1","SI","TCEAL6","TET1","THRAP3","TNC","TOP3B","TRPM3","TTBK1","TUBA3C","UNC5B","WAC","ZBTB33","ZC3H18","ZNF687","CBX7","ABCA10","ABCA4","ABCB11","ABCC3","ABCF1","ABCG4","ABCG8","ABL1","ACOXL","ACPL2","ACSM2A","ACSS3","ACTBL2","ACTL7A","ACVR2B","ADAMTS1","ADAMTS12","ADAMTS16","ADAMTS17","ADAMTSL1","ADCY10","ADCY3","ADCY5","ADNP","ADRBK1","ADSS","AFF2","AFF4","AGBL2","AGXT2","AKAP12","AKAP13","AKAP5","AKD1","AKR7A2","ALDH1A3","ALG13","ALG6","ALMS1","ALPK3","ALS2CR11","AMOT","ANG","ANK2","ANK3","ANKRD12","ANKRD13A","ANKRD24","ANKRD26","ANKRD30A","ANO2","ANO3","AP1G2","AP1M1","AP3S2","AQP5","ARC","ARHGAP18","ARHGAP35","ARHGAP39","ARHGAP5","ARHGEF1","ARHGEF10L","ARHGEF11","ARHGEF19","ARHGEF5","ARHGEF6","ARID1A","ARID2","ARID4B","ARL3","ARSF","ASB11","ASB15","ASB4","ASTL","ASXL2","ASXL3","ATF7IP","ATG16L1","ATG4C","ATP11B","ATP13A5","ATP1B4","ATP2A2","ATP2B2","ATP2B3","ATP2C1","ATP6AP2","ATP6V1C1","ATP6V1G3","ATRNL1","ATXN7L1","AURKB","AURKC","B3GALT5","B4GALNT3","BAAT","BAI1","BAIAP2L1","BBS12","BCAN","BCHE","BCMO1","BCORL1","BECN1","BICD1","BLZF1","BMP10","BMP5","BMP6","BNC2","BOD1L","BPTF","BRCC3","BRMS1","BRPF1","BRS3","BRWD3","BTBD16","BTD","BUB1","BUB3","C10orf118","C10orf120","C10orf18","C10orf76","C11orf41","C11orf70","C12orf11","C12orf63","C13orf18","C15orf57","C15orf60","C16orf57","C19orf46","C19orf62","C1RL","C1orf103","C1orf105","C1orf168","C1orf183","C1orf51","C2","C20orf24","C20orf26","C22orf42","C2orf89","C3","C3orf67","C4BPB","C5","C6orf106","C6orf118","C6orf142","C6orf170","C6orf174","C7","C7orf10","C8orf80","C8orf84","C9orf171","C9orf43","C9orf78","C9orf93","CACNA1G","CACNA1S","CACNA2D4","CACNG2","CADM3","CAGE1","CAMK1G","CAMKV","CAMTA1","CAND1","CAPN6","CAPRIN2","CARD18","CASC5","CASP10","CASZ1","CATSPER4","CBX5","CC2D2A","CCBE1","CCDC150","CCDC24","CCDC57","CCDC60","CCDC67","CCL11","CCL16","CCL20","CCL21","CCNG2","CD109","CD320","CD70","CDC42","CDH16","CDH24","CDH4","CDHR2","CDON","CELSR1","CELSR3","CENPB","CENPF","CENPN","CEP170","CEP290","CFHR2","CGN","CHIC2","CHIT1","CHST6","CIC","CKAP4","CLCN1","CLCN6","CLDN11","CLDN14","CLDN18","CLPX","CLVS2","CNGA3","CNOT6","CNOT6L","CNTLN","CNTN6","CNTNAP5","COL11A2","COL22A1","COL25A1","COL27A1","COL2A1","COL5A3","COL7A1","COL9A1","COPS2","CORIN","CPNE3","CR1","CRB1","CRISPLD2","CROCC","CSF3R","CSTF2T","CTCF","CTNNA2","CTSG","CUL3","CUL9","CXorf58","CYBB","CYLC1","CYP26A1","CYP4A22","CYP4F12","CYP4F2","DAAM2","DAB2","DAG1","DAOA","DAXX","DAZAP2","DBX2","DCAF6","DCAF8","DCHS2","DCT","DCTD","DDX1","DDX17","DDX23","DDX53","DDX60","DHX32","DHX34","DIAPH2","DIO2","DLD","DLX3","DMD","DMRT3","DNAH11","DNAH3","DNAH5","DNAI1","DNAJC7","DNM2","DNMT1","DNMT3B","DOCK1","DOCK10","DOCK5","DOCK8","DOCK9","DOK2","DOPEY2","DSCAM","DUOXA2","DUSP1","DUSP26","DYNC1H1","DYNC2H1","DYRK4","DYSF","ECM2","EDC4","EFCAB6","EFTUD1","EGFL8","EGFLAM","EHD2","ELF1","ELF4","ELL","ELMOD1","ELN","ENC1","ENTPD1","EPB41L3","EPB41L5","EPGN","EPHA10","EPHA2","EPHA3","EPHA8","EPHB1","ESCO2","ETF1","ETV3","EWSR1","EXD1","EYA4","EZR","FAM115A","FAM123A","FAM171A1","FAM194A","FAM19A4","FAM47A","FAM48A","FAM90A1","FANCC","FANCI","FANCM","FAT1","FAT2","FAT4","FBN1","FBXO11","FBXO30","FCHSD1","FEZF2","FGD6","FGL2","FILIP1","FKBP8","FKTN","FLG","FLRT2","FLT1","FN1","FNDC1","FNIP2","FOXP4","FREM2","FRZB","FSD2","FZD1","G6PC","GABBR1","GABRA4","GABRB1","GABRG2","GABRR1","GALNT2","GANC","GATAD2B","GBP1","GCLM","GCM2","GCN1L1","GDF10","GDPD4","GDPD5","GEMIN4","GJB4","GLIS3","GLRA1","GNA15","GNAI2","GNB1","GNRHR","GPATCH8","GPBP1","GPR101","GPR115","GPR124","GPR125","GPR128","GPR183","GPR6","GPR98","GPRC5B","GPRC6A","GPX2","GRB10","GREM2","GRIK3","GRWD1","GSTM3","GUCA2A","GUCY2C","GUCY2D","GYG2","GZMB","HADH","HCFC1","HCLS1","HCN1","HDAC2","HDAC3","HEATR4","HEATR7B2","HELZ","HERC1","HERC2","HIST1H3D","HIVEP1","HIVEP2","HK1","HKR1","HLA-B","HMCN1","HNRNPUL1","HOOK3","HPS5","HSD17B1","HSD3B1","HSPA13","HSPA4","HSPB7","HSPG2","HTR5A","HYAL4","HYDIN","IFI44","IGHMBP2","IGSF5","IGSF9B","IKZF1","IKZF4","IL17RD","IL1R1","IL1RL2","IMMP2L","IMPG2","IPO7","ISLR","ITGA10","ITGAV","ITGAX","ITPR1","ITPR3","JAK3","JAM2","JMJD1C","JMJD5","KATNAL2","KCNE3","KCNH2","KCNH5","KCNH8","KCNJ6","KCNN3","KCNQ2","KCNQ3","KCNT1","KCNT2","KDM2B","KHDRBS3","KIAA0802","KIAA0831","KIAA0892","KIAA1109","KIAA1217","KIAA1267","KIAA1529","KIDINS220","KIF1C","KIF27","KLF15","KLHDC3","KLHDC7A","KLHL12","KLHL18","KLHL2","KLK7","KLRK1","KPRP","KRT13","KRT19","KRT20","KRT27","KRT79","KRTAP10-8","KRTAP24-1","KRTAP26-1","KRTAP4-2","KSR2","LAMA1","LAMA2","LAMA3","LAMA5","LARP4B","LARS","LAS1L","LBXCOR1","LCE1B","LEO1","LGTN","LILRB2","LIMA1","LIMS2","LMOD1","LNX1","LPA","LPPR1","LPPR4","LRBA","LRCH3","LRFN3","LRIG3","LRIT1","LRP1B","LRP5","LRRC15","LRRC2","LRRC37B","LRRC43","LRRC58","LRRFIP1","LRRTM2","LRWD1","LTA4H","LTBP3","LUZP2","LYRM5","LZTS1","MAEL","MAGEL2","MAGI1","MAGI3","MAP1B","MAP6","MAPK1","MAT1A","MAX","MBOAT1","MBTPS1","MCART2","MCHR2","MCM10","MDFI","MDH1B","MDM2","MECR","MED14","MED21","MEGF10","MEPE","METTL3","MEX3B","MFN1","MFSD6","MGA","MGAT4C","MGAT5B","MICAL2","MIER3","MLL2","MLL3","MLLT4","MMP25","MNDA","MORC3","MPI","MPL","MPND","MRE11A","MST1R","MTMR3","MUC17","MUC6","MXRA5","MYB","MYC","MYCBP2","MYEOV","MYF5","MYH14","MYH15","MYH6","MYLK","MYLK2","MYO1F","MYO3A","MYO5B","MYOC","MYST4","N4BP1","NAA15","NAE1","NAPA","NAPSA","NAT8L","NAV1","NBEAL1","NCCRP1","NCKAP5","NCOA3","NCOA7","NEB","NECAB2","NFKBIL2","NID2","NIPSNAP1","NKRF","NLRC4","NLRP11","NLRP8","NMNAT2","NOMO2","NONO","NOS1","NOTCH1","NOTCH2","NOTCH2NL","NOX3","NPAS4","NPC1","NPNT","NRAP","NRCAM","NRF1","NRK","NRXN1","NTRK3","NTSR2","NUMA1","NUP93","NXF3","OBSCN","ODZ2","ODZ3","OIT3","OLFML3","OPRM1","OR1J2","OR2AG1","OR2M2","OR2M3","OR2T10","OR3A2","OR4B1","OR4C15","OR4Q3","OR51A7","OR51L1","OR51S1","OR52D1","OR52E8","OR5AR1","OR5AS1","OR5K3","OR5M1","OR5W2","OR6B2","OR7D4","OR8A1","OR8B12","ORAI1","OSBP2","OSTalpha","OTOA","OXA1L","P2RY2","PA2G4","PABPC3","PAPPA2","PARD3","PARP14","PARP2","PARP6","PAX3","PCDH1","PCDH11X","PCDH15","PCDHA1","PCDHA4","PCDHA8","PCDHB1","PCDHB11","PCDHB16","PCDHB3","PCDHB6","PCDHGA10","PCDHGA3","PCDHGA5","PCDHGC4","PCLO","PDC","PDCL3","PDGFRA","PDGFRB","PDK4","PDS5B","PDXDC1","PEAR1","PEX13","PGBD1","PGM3","PHACTR1","PHLPP1","PI4KA","PIK3CB","PIWIL4","PKD2L1","PKHD1","PKIB","PKNOX1","PLA2G2D","PLA2G4C","PLA2G4D","PLCH2","PLCZ1","PLEC","PLEKHG2","PLOD1","PLRG1","PLXNA4","PLXND1","PMPCB","POC1A","POLA2","POLR2E","POLR3B","POM121C","POM121L12","POSTN","POU5F1","POU6F2","PPAP2A","PPIC","PPL","PPP1R9A","PPP2R2B","PPPDE2","PRAMEF16","PRDM16","PRDM9","PRKAA2","PRKCG","PRKD3","PRODH2","PRPF3","PRPF4B","PRR21","PRUNE2","PRX","PTAR1","PTPN14","PTPN5","PTPRE","PTPRG","PTPRN","PUS1","PXDNL","PYGO2","QRICH2","R3HDM1","RAB11FIP1","RAB17","RAB23","RAB25","RALGAPA2","RAP1B","RAP1GDS1","RAPGEF2","RASSF7","RASSF9","RBKS","RBM41","RBM9","RBMX","RCAN2","RCC2","RFC1","RFX3","RFX4","RGL1","RGNEF","RIF1","RIN2","RIT1","RNASEN","RNF111","RNF25","RP1","RPL32","RPL4","RPL6","RPL9","RPS3A","RPS6KA6","RSRC2","RTN4RL1","RUFY1","RUNX1T1","RYR1","SACS","SAGE1","SAP130","SBF2","SCAND3","SCARA3","SCARA5","SCARB1","SCEL","SCML2","SCN3A","SCTR","SDK1","SDK2","SDR42E1","SECISBP2L","SEL1L2","SELENBP1","SEMA6D","SENP7","SERPINA12","SERPINB12","SERPINB4","SETD2","SF3B1","SFRS2","SFRS6","SH2B3","SH3BP4","SH3TC2","SHANK1","SHQ1","SHROOM2","SIDT2","SIGLEC1","SLAMF7","SLC12A1","SLC12A3","SLC13A1","SLC15A1","SLC16A14","SLC17A3","SLC17A7","SLC18A1","SLC18A2","SLC1A1","SLC24A3","SLC24A4","SLC27A6","SLC30A6","SLC37A2","SLC38A6","SLC39A5","SLC43A1","SLC4A3","SLC6A20","SLC6A9","SLC7A13","SLC7A7","SLCO3A1","SLCO5A1","SLFNL1","SLITRK1","SLPI","SLTM","SMAD9","SMARCA2","SMC5","SMEK1","SMOC2","SMURF2","SNCAIP","SNED1","SNRNP200","SON","SORCS3","SOS1","SOX5","SPACA1","SPAM1","SPATA21","SPATS2L","SPDYA","SPEG","SPESP1","SPG11","SPHKAP","SPRR4","SPTLC2","SRCRB4D","SREBF2","SRRM2","SSSCA1","SSTR4","ST8SIA4","STC2","STEAP1","STEAP2","STK32A","STK33","STK36","STRC","STRN","STT3B","STX3","STXBP5L","SUDS3","SULF1","SULT1B1","SULT1C2","SUMO2","SUPT5H","SYNE1","SYNJ1","SYT1","SYT17","SYTL4","SYTL5","TACC2","TBC1D2","TBC1D21","TBC1D4","TBC1D8","TBC1D8B","TBX15","TBX18","TCEANC","TCEB3B","TCERG1L","TCF4","TCHHL1","TCL1A","TCTE3","TDRD10","TEK","TFAM","TGFBI","THEG","THOC5","THRB","TJAP1","TJP1","TLE6","TLR4","TM7SF4","TM9SF4","TMCO5A","TMEM104","TMEM108","TMEM18","TMEM198","TMEM200A","TMEM231","TMEM47","TMEM55A","TMPRSS13","TMTC2","TMTC4","TNNC2","TP73","TPH1","TPO","TPRG1","TPTE2","TRA2B","TRAM1L1","TRIM24","TRIM45","TRIM48","TRIO","TRIP4","TRNT1","TRO","TROAP","TRPC1","TRPC4AP","TRPM4","TRPM8","TSHZ3","TSKS","TSPAN2","TSPYL5","TTC26","TTLL2","TUBA1A","TUBGCP6","TUFT1","TUSC3","TYRO3","UBE2R2","UBN2","UBP1","UGT1A10","UNC45B","UPF1","UQCC","UQCR10","USP10","USP11","USP24","USP34","USP48","USP6","USP9X","VARS2","VASH1","VCAM1","VCAN","VIPR1","VLDLR","VPS13B","VPS13C","VPS13D","VPS26B","VPS72","VWA3B","VWCE","WAPAL","WBSCR17","WDR27","WDR35","WEE1","WEE2","WIPF1","WLS","WNK1","WNK3","WNK4","WRN","WSCD1","WSCD2","XIRP1","XIRP2","XKR4","YEATS2","ZBED4","ZBTB7B","ZC3HC1","ZFC3H1","ZFHX3","ZFHX4","ZFP42","ZMYND10","ZNF133","ZNF213","ZNF229","ZNF236","ZNF254","ZNF260","ZNF311","ZNF324B","ZNF37A","ZNF394","ZNF420","ZNF43","ZNF460","ZNF462","ZNF485","ZNF486","ZNF502","ZNF518B","ZNF548","ZNF616","ZNF638","ZNF642","ZNF646","ZNF677","ZNF689","ZNF75D","ZNF827","ZNF99","ZPBP"]}},"config":{"multiple":true,"search":true,"selectedValue":[],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3191377', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Genes to show, in place of the most often mutated ones. Leave empty to use Top Genes.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4307965">
#>             <label class="control-label" id="onco-top.n-label" for="onco-top.n">Top Genes</label>
#>             <input id="onco-top.n" type="number" class="shiny-input-number form-control" value="20" data-update-on="change" min="1" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4307965', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Number of most often mutated genes shown when no genes are chosen.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify9163004">
#>             <label class="control-label" id="onco-clinical.tracks-label" for="onco-clinical.tracks">Sample Tracks</label>
#>             <div id="onco-clinical.tracks" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="close">
#>               <script type="application/json" data-for="onco-clinical.tracks">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["FAB_classification","days_to_last_followup","Overall_Survival_Status"],"value":["FAB_classification","days_to_last_followup","Overall_Survival_Status"]}},"config":{"multiple":true,"search":false,"selectedValue":[],"hideClearButton":false,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":true,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":false,"disableOptionGroupCheckbox":false,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9163004', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Sample annotations drawn as tracks below the grid.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify8421652">
#>             <div class="material-switch">
#>               <label for="onco-sort.samples" style="padding-right: 10px;">Sort Samples</label>
#>               <input id="onco-sort.samples" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="onco-sort.samples"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8421652', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Sort the samples into the oncoplot waterfall, by their mutations in gene order.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify9530339">
#>             <div class="material-switch">
#>               <label for="onco-include.unmutated" style="padding-right: 10px;">Unmutated Samples</label>
#>               <input id="onco-include.unmutated" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="onco-include.unmutated"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9530339', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Keep samples with none of the shown genes mutated.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify3136254">
#>             <div class="material-switch">
#>               <label for="onco-show.tmb" style="padding-right: 10px;">Mutation Burden Bar</label>
#>               <input id="onco-show.tmb" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="onco-show.tmb"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3136254', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Draw each sample&#39;s non-synonymous variant count above the grid.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify8803836">
#>             <div class="material-switch">
#>               <label for="onco-show.gene.bar" style="padding-right: 10px;">Gene Frequency Bar</label>
#>               <input id="onco-show.gene.bar" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="onco-show.gene.bar"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8803836', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Draw the percentage of samples each gene is mutated in.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify2994848">
#>             <div class="material-switch">
#>               <label for="onco-show.sample.names" style="padding-right: 10px;">Sample Names</label>
#>               <input id="onco-show.sample.names" type="checkbox"/>
#>               <label class="switch label-success bg-success" for="onco-show.sample.names"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify2994848', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Label each sample on the x-axis.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Aesthetics" id="tab-8505-2">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div id="onco-palette.selection" class="shiny-html-output"></div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify4408169">
#>             <label class="control-label" for="onco-background.color">Unmutated Color</label>
#>             <input id="onco-background.color" type="text" class="form-control shiny-colour-input" data-init-value="#ECF0F1" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4408169', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Colour of tiles where the gene is not mutated.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Legend" id="tab-8505-3">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-material-switch-input" id="tipify4457041">
#>             <div class="material-switch">
#>               <label for="onco-legend.show" style="padding-right: 10px;">Show Legend</label>
#>               <input id="onco-legend.show" type="checkbox" checked="checked"/>
#>               <label class="switch label-success bg-success" for="onco-legend.show"></label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4457041', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Show the legend. Turning it off also hides colorbars and any point size legend.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify4294309">
#>             <label class="control-label" id="onco-legend.font.family-label" for="onco-legend.font.family">Legend Font</label>
#>             <div id="onco-legend.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-legend.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4294309', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font family of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify8614284">
#>             <label class="control-label" for="onco-legend.font.color">Legend Font Color</label>
#>             <input id="onco-legend.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8614284', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font color of the legend title and entry labels.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7890478">
#>             <label class="control-label" id="onco-legend.title.size-label" for="onco-legend.title.size">Legend Title Size</label>
#>             <input id="onco-legend.title.size" type="number" class="shiny-input-number form-control" value="14" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7890478', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend title.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3662304">
#>             <label class="control-label" id="onco-legend.text.size-label" for="onco-legend.text.size">Legend Text Size</label>
#>             <input id="onco-legend.text.size" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="0" step="1"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3662304', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Font size of the legend entry labels.'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Axes" id="tab-8505-4">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-title.font.family-label" for="onco-title.font.family">Title Font</label>
#>             <div id="onco-title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-title.font.color">Title Color</label>
#>             <input id="onco-title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-title.font.size-label" for="onco-title.font.size">Title Size</label>
#>             <input id="onco-title.font.size" type="number" class="shiny-input-number form-control" value="26" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.title.horizontal.position-label" for="onco-axis.title.horizontal.position">Title position</label>
#>             <input id="onco-axis.title.horizontal.position" type="number" class="shiny-input-number form-control" value="0.5" data-update-on="change" min="0" max="1" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.title.font.size-label" for="onco-axis.title.font.size">Axis Title Size</label>
#>             <input id="onco-axis.title.font.size" type="number" class="shiny-input-number form-control" value="18" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-axis.title.font.color">Axis Title Color</label>
#>             <input id="onco-axis.title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-axis.title.font.family-label" for="onco-axis.title.font.family">Axis Title Font</label>
#>             <div id="onco-axis.title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-axis.title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="onco-axis.showline" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Show Axis Borders</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="onco-axis.mirror" type="checkbox" class="shiny-input-checkbox" checked="checked"/>
#>                 <span>Mirror Axis Borders</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="onco-show.grid.x" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Show X Gridlines</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="onco-show.grid.y" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Show Y Gridlines</span>
#>               </label>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-grid.color">Gridline Color</label>
#>             <input id="onco-grid.color" type="text" class="form-control shiny-colour-input" data-init-value="#CCCCCC" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-axis.linecolor">Axis Line Color</label>
#>             <input id="onco-axis.linecolor" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.linewidth-label" for="onco-axis.linewidth">Axis Line Width</label>
#>             <input id="onco-axis.linewidth" type="number" class="shiny-input-number form-control" value="0.5" data-update-on="change" min="0" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.tickfont.size.x-label" for="onco-axis.tickfont.size.x">X Tick Label Size</label>
#>             <input id="onco-axis.tickfont.size.x" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.tickfont.size.y-label" for="onco-axis.tickfont.size.y">Y Tick Label Size</label>
#>             <input id="onco-axis.tickfont.size.y" type="number" class="shiny-input-number form-control" value="12" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-axis.tickfont.color.x">X Tick Label Color</label>
#>             <input id="onco-axis.tickfont.color.x" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-axis.tickfont.color.y">Y Tick Label Color</label>
#>             <input id="onco-axis.tickfont.color.y" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-axis.tickfont.family-label" for="onco-axis.tickfont.family">Tick Label Font</label>
#>             <div id="onco-axis.tickfont.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-axis.tickfont.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.tickangle.x-label" for="onco-axis.tickangle.x">X Tick Label Angle</label>
#>             <input id="onco-axis.tickangle.x" type="number" class="shiny-input-number form-control" value="0" data-update-on="change" min="-180" max="180" step="15"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.tickangle.y-label" for="onco-axis.tickangle.y">Y Tick Label Angle</label>
#>             <input id="onco-axis.tickangle.y" type="number" class="shiny-input-number form-control" value="0" data-update-on="change" min="-180" max="180" step="15"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-axis.ticks-label" for="onco-axis.ticks">Tick Position</label>
#>             <div id="onco-axis.ticks" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-axis.ticks">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Outside","Inside","(none)"],"value":["outside","inside",""]}},"config":{"multiple":false,"search":false,"selectedValue":"outside","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-axis.tickcolor">Tick Mark Color</label>
#>             <input id="onco-axis.tickcolor" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.ticklen-label" for="onco-axis.ticklen">Tick Mark Length</label>
#>             <input id="onco-axis.ticklen" type="number" class="shiny-input-number form-control" value="5" data-update-on="change" min="0" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-axis.tickwidth-label" for="onco-axis.tickwidth">Tick Mark Width</label>
#>             <input id="onco-axis.tickwidth" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" step="0.1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3387799">
#>             <div class="checkbox">
#>               <label>
#>                 <input id="onco-axis.scientific" type="checkbox" class="shiny-input-checkbox"/>
#>                 <span>Scientific Notation Ticks</span>
#>               </label>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3387799', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Write numeric tick labels as powers of ten. Off, they are never in scientific notation.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify9619562">
#>             <label class="control-label" id="onco-axis.padding.x-label" for="onco-axis.padding.x">X Axis Padding</label>
#>             <input id="onco-axis.padding.x" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="0" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify9619562', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Space between the data and the edges of the plot area along X, as a fraction of the data&#39;s extent at each end. 0 fills the plot area. Leave blank for the default.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8873374">
#>             <label class="control-label" id="onco-axis.padding.y-label" for="onco-axis.padding.y">Y Axis Padding</label>
#>             <input id="onco-axis.padding.y" type="number" class="shiny-input-number form-control" value="NA" data-update-on="change" min="0" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8873374', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Space between the data and the edges of the plot area along Y, as a fraction of the data&#39;s extent at each end. 0 fills the plot area. Leave blank for the default.'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container">
#>             <label class="control-label" id="onco-facet.title.font.size-label" for="onco-facet.title.font.size">Facet Subplot Title Size</label>
#>             <input id="onco-facet.title.font.size" type="number" class="shiny-input-number form-control" value="18" data-update-on="change" min="1" step="1"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour">
#>             <label class="control-label" for="onco-facet.title.font.color">Facet Title Color</label>
#>             <input id="onco-facet.title.font.color" type="text" class="form-control shiny-colour-input" data-init-value="#000000" data-show-colour="both" data-palette="square"/>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-facet.title.font.family-label" for="onco-facet.title.font.family">Facet Title Font</label>
#>             <div id="onco-facet.title.font.family" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-facet.title.font.family">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"],"value":["Arial","Balto","Courier New","Droid Sans","Droid Serif","Droid Sans Mono","Gravitas One","Old Standard TT","Open Sans","Overpass","PT Sans Narrow","Raleway","Times New Roman","Verdana","sans-serif","serif","monospace"]}},"config":{"multiple":false,"search":true,"selectedValue":"Arial","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>       </div>
#>     </div>
#>     <div class="tab-pane" data-value="Plotly" id="tab-8505-5">
#>       <div class="vizmodules-input-grid" style="--viz-input-columns: 2;">
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;">
#>             <label class="control-label" id="onco-download.format-label" for="onco-download.format">Download Format</label>
#>             <div id="onco-download.format" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-download.format">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["svg","png","jpeg","webp"],"value":["svg","png","jpeg","webp"]}},"config":{"multiple":false,"search":false,"selectedValue":"svg","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify4318412">
#>             <label class="control-label" id="onco-margin.t-label" for="onco-margin.t">Margin Top</label>
#>             <input id="onco-margin.t" type="number" class="shiny-input-number form-control" value="40" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4318412', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum top margin of the plot in pixels; it grows to fit the plot title'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify8925788">
#>             <label class="control-label" id="onco-margin.b-label" for="onco-margin.b">Margin Bottom</label>
#>             <input id="onco-margin.b" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify8925788', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum bottom margin of the plot in pixels; it grows to fit the X axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1908250">
#>             <label class="control-label" id="onco-margin.l-label" for="onco-margin.l">Margin Left</label>
#>             <input id="onco-margin.l" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1908250', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum left margin of the plot in pixels; it grows to fit the Y axis title and tick labels'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify7535412">
#>             <label class="control-label" id="onco-margin.r-label" for="onco-margin.r">Margin Right</label>
#>             <input id="onco-margin.r" type="number" class="shiny-input-number form-control" value="30" data-update-on="change" min="0" step="5"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify7535412', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Minimum right margin of the plot in pixels; it grows to fit the size legend'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify1867189">
#>             <label class="control-label" for="onco-shape.fill">Shape Fill</label>
#>             <input id="onco-shape.fill" type="text" class="form-control shiny-colour-input" data-init-value="rgba(0, 0, 0, 0)" data-show-colour="both" data-palette="square" data-allow-alpha="true"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1867189', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Interior fill color for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" data-shiny-input-type="colour" id="tipify4893102">
#>             <label class="control-label" for="onco-shape.line.color">Shape Line Color</label>
#>             <input id="onco-shape.line.color" type="text" class="form-control shiny-colour-input" data-init-value="black" data-show-colour="both" data-palette="square" data-allow-alpha="true"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify4893102', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Outline color for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify1323064">
#>             <label class="control-label" id="onco-shape.line.width-label" for="onco-shape.line.width">Shape Line Width</label>
#>             <input id="onco-shape.line.width" type="number" class="shiny-input-number form-control" value="4" data-update-on="change" min="0" step="0.25"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify1323064', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Outline width for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container sw-virtual-select-input" style="width:100%;" id="tipify6215600">
#>             <label class="control-label" id="onco-shape.linetype-label" for="onco-shape.linetype">Shape Linetype</label>
#>             <div id="onco-shape.linetype" class="virtual-select" style="width:100%;max-width:none;display:block;" data-update="change">
#>               <script type="application/json" data-for="onco-shape.linetype">{"stateInput":false,"options":{"type":["transpose"],"choices":{"label":["solid","dot","dash","longdash","dashdot","longdashdot"],"value":["solid","dot","dash","longdash","dashdot","longdashdot"]}},"config":{"multiple":false,"search":false,"selectedValue":"solid","hideClearButton":true,"autoSelectFirstOption":false,"showSelectedOptionsFirst":false,"showValueAsTags":false,"optionsCount":10,"noOfDisplayValues":50,"allowNewOption":false,"disableSelectAll":true,"disableOptionGroupCheckbox":true,"disabled":false,"dropboxWrapper":"body","zIndex":1060}}</script>
#>             </div>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify6215600', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Line dash style for shapes drawn on the plot using Plotly&#39;s drawing tools'})}, 500)});</script>
#>         </div>
#>         <div class="vizmodules-input-cell">
#>           <div class="form-group shiny-input-container" id="tipify3441610">
#>             <label class="control-label" id="onco-shape.opacity-label" for="onco-shape.opacity">Shape Opacity</label>
#>             <input id="onco-shape.opacity" type="number" class="shiny-input-number form-control" value="1" data-update-on="change" min="0" max="1" step="0.01"/>
#>           </div>
#>           <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('tipify3441610', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Opacity of shapes drawn on the plot, where 0 is fully transparent and 1 is fully opaque'})}, 500)});</script>
#>         </div>
#>       </div>
#>     </div>
#>   </div>
#> </div>
#> <div class="module-tack" style="margin-top: 12px;">
#>   <div class="module-tack-switch" style="margin-bottom: 4px;">
#>     <div class="form-group shiny-input-container sw-material-switch-input">
#>       <div class="material-switch">
#>         <label for="onco-auto.update" style="padding-right: 10px;">Auto Update</label>
#>         <input id="onco-auto.update" type="checkbox" checked="checked"/>
#>         <label class="switch label-success bg-success" for="onco-auto.update"></label>
#>       </div>
#>     </div>
#>   </div>
#>   <div class="module-tack-buttons" style="display: flex; flex-wrap: wrap; gap: 8px;">
#>     <button class="btn btn-default action-button btn-primary" id="onco-update" style="flex: 1 1 45%;" type="button"><span class="action-label">Update</span></button>
#>     <button class="btn btn-default action-button btn-secondary" id="onco-reset" style="flex: 1 1 45%;" type="button"><span class="action-label">Reset</span></button>
#>     <a aria-disabled="true" class="btn btn-default shiny-download-link disabled btn-secondary viz-source-download" data-viz-source-ns="onco-" download href="" id="onco-download.source" style="flex: 1 1 100%;" tabindex="-1" target="_blank">
#>       <i class="far fa-file-code" role="presentation" aria-label="file-code icon"></i>
#>       Source Download
#>     </a>
#>     <script>$(document).ready(function() {setTimeout(function() {shinyBS.addTooltip('onco-download.source', 'tooltip', {'container': 'body', 'placement': 'top', 'trigger': 'hover', 'title': 'Download the plot as a self-contained HTML file and as SVG and PNG images of it as it looks now, along with the plot source data and statistics (if applicable) as CSV files.'})}, 500)});</script>
#>   </div>
#> </div>
```
