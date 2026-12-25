#' Create a standalone Shiny app for the geneConceptNetwork module
#'
#' Generates a Shiny application with a selector over the supplied enrichment
#' results, a read-only preview of the selected result's terms, and the network
#' with its settings.
#'
#' When `object_list` is not provided (or `NULL`), the app launches with the
#' bundled `example_ora`, its genes coloured by their fold changes in
#' `airway_deseq2`, on the settings the module gallery ([sciModuleGalleryApp()])
#' opens this module on.
#'
#' @param object_list An optional named list of inputs, as
#'   [geneConceptNetworkInputsUI()] takes them.
#' @inheritParams volcanoPlotApp
#' @return A Shiny app object.
#'
#' @seealso [geneConceptNetwork()], [sciVizModules::geneConceptNetworkInputsUI()],
#' [sciVizModules::geneConceptNetworkOutputUI()], [sciVizModules::geneConceptNetworkServer()]
#'
#' @export
#' @author Jared Andrews
#' @examples
#' library(sciVizModules)
#' app <- geneConceptNetworkApp()
#' if (interactive()) shiny::runApp(app)
geneConceptNetworkApp <- function(object_list = NULL, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    if (is.null(object_list)) {
        example <- .sci_module_example("cnet", defaults)
        object_list <- example$data_list
        defaults <- example$defaults
    }
    .sci_object_app(
        geneConceptNetworkInputsUI, geneConceptNetworkOutputUI, geneConceptNetworkServer, object_list,
        "Gene-Concept Network",
        validate = function(x) .cnet_input(x, arg = "object_list element"),
        preview = .cnet_preview,
        select_label = "Select Enrichment:",
        preview_title = "Enriched Terms",
        preview_note = "Read-only preview of the terms, most significant first.",
        defaults = defaults, hide.inputs = hide.inputs, hide.tabs = hide.tabs
    )
}


#' Terms of a gene-concept network input, for a preview table
#'
#' @param x As [geneConceptNetworkInputsUI()] takes it.
#' @return A data frame of the terms.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_cnet_preview
#' @keywords internal
.cnet_preview <- function(x) {
    sets <- .cnet_input(x)$sets
    out <- data.frame(
        term = sets$terms$term, p = sets$terms$p, genes = sets$terms$count, group = sets$terms$group,
        members = vapply(sets$genes, paste, character(1), collapse = ", "), stringsAsFactors = FALSE,
        row.names = NULL
    )
    names(out)[2] <- sets$p.name %||% "p"
    out[!vapply(out, function(v) all(is.na(v)), logical(1))]
}
