#' Input UI components for the amrGenePresence module
#'
#' This should be placed in the UI where the inputs should be shown, with an `id`
#' that matches the `id` used in the `amrGenePresenceServer()` and
#' `amrGenePresenceOutputUI()` functions.
#'
#' @details The module shows which antimicrobial-resistance genes each isolate
#' carries, from the output of AMRFinderPlus, ABRicate or RGI ([read_amr()]): a
#' gene by isolate heatmap, split by drug class, with isolates carrying the same
#' genes clustered together. Any further column of the table that holds one value
#' per isolate (species, sequence type, ward) can annotate the isolates.
#'
#' A gene that was not found is not proof of susceptibility, and a gene that was
#' is not proof of resistance: a report covers the genes in the tool's database
#' and the assembled part of the genome, and says nothing of expression.
#'
#' The heatmap is drawn by [VizModules::ComplexHeatmap_HeatmapInputsUI()], so
#' its colour, clustering, label and annotation controls all apply; those inputs
#' are documented there.
#'
#' **This module is not plotly.** It renders through InteractiveComplexHeatmap,
#' so the shared plotly tabs do not apply, and it needs ComplexHeatmap,
#' InteractiveComplexHeatmap and circlize.
#'
#' @section Plot parameters and defaults:
#' The following parameters can be accessed via UI inputs and/or the `defaults` argument:
#'
#' - `amr.value` - `"presence"` or `"identity"`, the best hit's percent identity
#'   (UI: "Value", default: `"presence"`). A gene found without an identity, as
#'   by AMRFinderPlus's HMMs, takes the NA colour (`na_col`, default `"#E3B778"`)
#' - `amr.types` - Element types kept (UI: "Element Types", default: `"AMR"`;
#'   AMRFinderPlus run with `--plus` also reports `"STRESS"` and `"VIRULENCE"`)
#' - `amr.min.identity`, `amr.min.coverage` - Lowest percent identity and
#'   coverage kept (UI: "Minimum Identity", "Minimum Coverage"; default: 0, the
#'   tool's own cut-offs)
#' - `amr.min.isolates` - Fewest isolates a gene must be in (UI: "Minimum
#'   Isolates", default: 1)
#' - `amr.accessory` - Leave out genes found in every isolate (UI: "Accessory
#'   Genes Only", default: FALSE)
#' - Wrapped heatmap defaults set here: no scaling, Jaccard (`"binary"`)
#'   clustering, rows split and annotated by `class`, and the first two isolate
#'   columns that group isolates as annotations
#' - All other [VizModules::ComplexHeatmap_HeatmapInputsUI()] parameters, except
#'   `matrix.cols` and `rowname.col`, which the module sets
#'
#' @inheritParams rocCurveInputsUI
#' @param data A data frame from [read_amr()], or one of the tools' own tables.
#' @return A Shiny tagList containing the UI elements
#'
#' @import shiny
#' @importFrom shinyWidgets materialSwitch
#'
#' @export
#' @author Jared Andrews
#' @seealso [read_amr()], [VizModules::ComplexHeatmap_HeatmapInputsUI()],
#' [sciVizModules::amrGenePresenceOutputUI()], [sciVizModules::amrGenePresenceServer()],
#' [sciVizModules::amrGenePresenceApp()]
#' @examples
#' library(sciVizModules)
#' if (requireNamespace("ComplexHeatmap", quietly = TRUE)) {
#'     hits <- read_amr(system.file("extdata", "example_amrfinder.tsv.gz", package = "sciVizModules"))
#'     amrGenePresenceInputsUI("amr", hits)
#' }
amrGenePresenceInputsUI <- function(id, data, defaults = NULL, title = "AMR Gene Settings", columns = 2) {
    ns <- NS(id)
    d <- .amr_defaults(data, defaults)
    frame <- .amr_heatmap_data(data, d$amr.value, d$amr.types, d$amr.min.identity, d$amr.min.coverage,
        d$amr.min.isolates, d$amr.accessory)

    extras <- tagList(
        .sci_tip(viz_select_input(ns("amr.value"), "Value",
            choices = c("Presence" = "presence", "Percent identity" = "identity"), selected = d$amr.value
        ), "Show whether each gene was found, or how closely its best hit matches the reference."),
        .sci_tip(viz_select_input(ns("amr.types"), "Element Types", choices = .amr_types(data),
            selected = d$amr.types, multiple = TRUE
        ), "The kinds of element shown. AMRFinderPlus can also report stress and virulence genes."),
        .sci_tip(numericInput(ns("amr.min.identity"), "Minimum Identity", value = d$amr.min.identity,
            min = 0, max = 100, step = 1), "Hits below this percent identity to the reference are dropped."),
        .sci_tip(numericInput(ns("amr.min.coverage"), "Minimum Coverage", value = d$amr.min.coverage,
            min = 0, max = 100, step = 1), "Hits covering less of the reference than this percentage are dropped."),
        .sci_tip(numericInput(ns("amr.min.isolates"), "Minimum Isolates", value = d$amr.min.isolates,
            min = 1, step = 1), "Genes found in fewer isolates are left out."),
        .sci_tip(materialSwitch(ns("amr.accessory"), "Accessory Genes Only", value = isTRUE(d$amr.accessory),
            status = "success"), "Leave out genes found in every isolate, which cannot tell isolates apart.")
    )

    .heatmap_wrapper_inputs_ui(id, extras, frame, .amr_heat_defaults(frame, defaults), title, columns)
}


#' Output UI components for the amrGenePresence module
#'
#' This should be placed in the UI where the plot should be shown. The heatmap
#' is an InteractiveComplexHeatmap widget, not a plotly figure.
#'
#' @inheritParams sampleDistanceHeatmapOutputUI
#' @param width1,height1 Size of the main heatmap in pixels.
#' @return A Shiny tagList with the heatmap widget.
#'
#' @examples
#' if (requireNamespace("InteractiveComplexHeatmap", quietly = TRUE)) {
#'     amrGenePresenceOutputUI("amr")
#' }
#' @importFrom VizModules ComplexHeatmap_HeatmapOutputUI
#' @export
#' @author Jared Andrews
amrGenePresenceOutputUI <- function(id, resizable = TRUE, width1 = 600, height1 = 600, ...) {
    ComplexHeatmap_HeatmapOutputUI(id, resizable = resizable, width1 = width1, height1 = height1, ...)
}
