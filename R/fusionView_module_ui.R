#' Input UI components for the fusionView module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `fusionViewServer()` and
#' `fusionViewOutputUI()` functions.
#'
#' @details The module shows one gene fusion at a time from a table of fusion
#' calls (one row per sample and fusion): the fusion as ProteinPaint's
#' gene-fusion view ([fusionView()]), drawn from one sample's call, above the
#' fusion's read support in every sample that carries it
#' ([fusionReadSupport()]). The inputs are organised into tabs via
#' [VizModules::organize_inputs()].
#'
#' The ProteinPaint view is **not a plotly figure**: it is drawn by
#' ProteinPaint's own client, loaded from the ProteinPaint server (`host`), so it
#' needs a network connection to that server, and it has no Figure Builder
#' support. Its image export is the **SVG** button on its own toolbar (beside
#' "Toggle chimeric view" and "Protein domains"); the module's Source Download
#' covers the read-support plot. The view is redrawn only when the fusion text,
#' genome, position type or host changes, never for a change to the plot's
#' styling.
#'
#' Each row's ProteinPaint text is taken from `text.col` when one is chosen,
#' else built from the six part columns with [fusion_text()], which strips
#' isoform versions and STAR-Fusion's gene and strand suffixes. Rows with a part
#' missing cannot be drawn, and only samples with a drawable row of the fusion
#' are offered in Sample. Breakpoints must match the Position Type: `chr:position`
#' for genomic positions, integers for codon and RNA positions.
#'
#' A parent app can drive `fusion` and `view.sample` from its own state (a row
#' picked in its table, say) by passing reactives in `defaults` to
#' [fusionViewServer()] (see [VizModules::setup_reactive_defaults()]); the
#' controls follow and stay editable.
#'
#' @section Plot parameters not implemented:
#' ProteinPaint draws no read counts, so these are plotted beside it, and the
#' view's own controls (chimeric view, domain legend, SVG download) live on its
#' toolbar rather than in these tabs. An interstitial sequence length can only be
#' given through a prebuilt `text.col`.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' Data tab:
#' - `fusion` - The fusion label to show (default: the fusion called in the most samples)
#' - `view.sample` - The sample whose call the ProteinPaint view draws (default: among
#'   the fusion's drawable rows, the one with the largest value of the first count column)
#' - `genome` - ProteinPaint genome, `"hg38"` or `"hg19"` (default: `"hg38"`)
#' - `position.type` - What the breakpoints are: `"genomic"` (`chr:position`, 1-based),
#'   `"codon"` or `"rna"` (default: `"genomic"`)
#' - `host` - ProteinPaint server (default: `"https://proteinpaint.stjude.org"`)
#'
#' Columns tab (each detected from the usual fusion caller column names; see
#' Details):
#' - `fusion.col` - Fusion label column (e.g. `"TPM3::NTRK1"`)
#' - `sample.col` - Sample column
#' - `text.col` - Column of prebuilt ProteinPaint text; when set it wins over the
#'   part columns (default: none)
#' - `gene5.col`, `isoform5.col`, `breakpoint5.col` - The 5' partner's gene,
#'   isoform and breakpoint columns
#' - `gene3.col`, `isoform3.col`, `breakpoint3.col` - The 3' partner's
#' - `count.cols` - Numeric columns drawn as the read-support bars (default: up to two
#'   read-count columns, e.g. junction reads and spanning fragments)
#'
#' Aesthetics tab:
#' - `palette.colours` - Named colours of the count columns (multiColorPicker)
#' - `show.values` - Label each bar with its value (default: TRUE)
#'
#' The Legend, Axes, Lines and Plotly tabs carry the shared VizModules inputs and
#' style the read-support plot.
#'
#' @section Plot parameters implementing new functionality:
#' - The ProteinPaint gene-fusion view of the selected call.
#' - The read-support plot sets the sample the view draws in bold.
#'
#' @param id The ID for the Shiny module.
#' @param data The data frame of fusion calls.
#' @param defaults A named list of default values for the inputs.
#' @param hide.inputs,hide.tabs Accepted so the module can be built with the
#'   same arguments as its server; hiding is done by [fusionViewServer()].
#' @param title An optional title for the UI grid.
#' @param columns Number of columns for the UI grid.
#' @param ... Not used.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [fusionView()], [fusionReadSupport()], [fusion_text()],
#' [sciVizModules::fusionViewOutputUI()], [sciVizModules::fusionViewServer()],
#' [sciVizModules::fusionViewApp()]
#' @examples
#' library(sciVizModules)
#' data(example_fusions)
#' fusionViewInputsUI("fusion", example_fusions)
fusionViewInputsUI <- function(id, data, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL,
                               title = "Fusion View Settings", columns = 2, ...) {
    ns <- NS(id)
    data <- as.data.frame(data)
    d <- .fusion_defaults(data, defaults)
    cols <- names(data)
    rows <- .fusion_view_rows(data, d, d$fusion)

    data_tab <- tagList(
        .sci_tip(viz_select_input(ns("fusion"), "Fusion",
            choices = .fusion_labels(data, d$fusion.col), selected = d$fusion
        ), "The fusion to show."),
        .sci_tip(viz_select_input(ns("view.sample"), "Sample",
            choices = .fusion_view_samples(rows, d$sample.col), selected = d$view.sample
        ), paste(
            "The sample whose call the ProteinPaint view draws. Only samples with a drawable call",
            "(isoforms and breakpoints present) are offered."
        )),
        .sci_tip(viz_select_input(ns("genome"), "Genome",
            choices = union(.pp_genomes, d$genome), selected = d$genome
        ), "ProteinPaint genome build of the breakpoints and isoforms."),
        .sci_tip(viz_select_input(ns("position.type"), "Position Type",
            choices = .pp_position_types, selected = d$position.type
        ), paste(
            "What the breakpoints are: genomic positions (chr:position, 1-based), codons,",
            "or positions along the transcript."
        )),
        .sci_tip(textInput(ns("host"), "ProteinPaint Server", value = d$host),
            "The ProteinPaint server the view is drawn from. It needs a network connection.")
    )

    columns_tab <- tagList(
        .sci_tip(viz_select_input(ns("fusion.col"), "Fusion Column", choices = cols, selected = d$fusion.col),
            "Column of fusion labels, e.g. TPM3::NTRK1."),
        .sci_tip(viz_select_input(ns("sample.col"), "Sample Column", choices = cols, selected = d$sample.col),
            "Column of sample names."),
        .sci_tip(viz_select_input(ns("text.col"), "ProteinPaint Text Column",
            choices = c("", cols), selected = d$text.col
        ), paste(
            "Optional column of prebuilt ProteinPaint text",
            "(gene5,isoform5,position5,gene3,isoform3,position3[,interstitial]). When set, it is used",
            "instead of the part columns below."
        )),
        .sci_tip(viz_select_input(ns("gene5.col"), "5' Gene Column", choices = c("", cols), selected = d$gene5.col),
            "The 5' (N-terminal) partner's gene symbol."),
        .sci_tip(viz_select_input(ns("isoform5.col"), "5' Isoform Column",
            choices = c("", cols), selected = d$isoform5.col
        ), "The 5' partner's transcript (Ensembl ENST or RefSeq NM_); versions are stripped."),
        .sci_tip(viz_select_input(ns("breakpoint5.col"), "5' Breakpoint Column",
            choices = c("", cols), selected = d$breakpoint5.col
        ), "The 5' partner's breakpoint, in the form the Position Type expects."),
        .sci_tip(viz_select_input(ns("gene3.col"), "3' Gene Column", choices = c("", cols), selected = d$gene3.col),
            "The 3' (C-terminal) partner's gene symbol."),
        .sci_tip(viz_select_input(ns("isoform3.col"), "3' Isoform Column",
            choices = c("", cols), selected = d$isoform3.col
        ), "The 3' partner's transcript (Ensembl ENST or RefSeq NM_); versions are stripped."),
        .sci_tip(viz_select_input(ns("breakpoint3.col"), "3' Breakpoint Column",
            choices = c("", cols), selected = d$breakpoint3.col
        ), "The 3' partner's breakpoint, in the form the Position Type expects."),
        .sci_tip(viz_select_input(ns("count.cols"), "Read Support Columns",
            choices = .fusion_numeric_cols(data), selected = d$count.cols, multiple = TRUE
        ), "Numeric columns drawn as bars for each sample, e.g. junction reads and spanning fragments.")
    )

    aes_tab <- tagList(
        uiOutput(ns("palette.selection")),
        .sci_tip(materialSwitch(ns("show.values"), "Bar Values", value = isTRUE(d$show.values), status = "success"),
            "Label each bar with its value.")
    )

    .sci_plot_inputs_ui(ns, "fusionView", data_tab, aes_tab, defaults, title, columns,
        extra_tabs = list("Columns" = columns_tab)
    )
}


#' Output UI components for the fusionView module
#'
#' The ProteinPaint gene-fusion view above the read-support plot.
#'
#' @param id The ID for the Shiny module.
#' @param resizable Logical; when `TRUE` (the default) the read-support plot can
#'   be resized by dragging.
#' @return A tagList of the ProteinPaint widget output and the plotly output.
#'
#' @import shiny
#'
#' @examples
#' fusionViewOutputUI("fusion")
#' @export
#' @author Jared Andrews
fusionViewOutputUI <- function(id, resizable = TRUE) {
    tagList(
        proteinpaintFusionOutput(NS(id)("proteinpaint")),
        .sci_plot_output_ui(id, "fusionView", resizable = resizable, height = "350px")
    )
}
