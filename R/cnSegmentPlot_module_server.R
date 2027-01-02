#' Server logic for the cnSegmentPlot module
#'
#' This module builds a genome-wide copy number segment plot with
#' [cnSegmentPlot()] from a `CNSegment` object (as returned by
#' [sesame::cnSegmentation()]), renders it as an interactive `plotly` figure,
#' and adds user-selected genes as draggable Plotly annotations.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning a `CNSegment` object (as returned by
#'   [sesame::cnSegmentation()]), or a named list of them to compare several
#'   samples stacked vertically over a shared genomic x-axis. Gene labels are
#'   taken from `seg$genomeInfo$genes` and chromosome tick/guide positions from
#'   `seg$genomeInfo$cytoBand`; genes overlapping each bin are read from the
#'   `bin.coords$genes` metadata column when present.
#' @param hide.inputs A character vector of input IDs to hide.
#' @param hide.tabs A character vector of tab names to hide.
#' @param defaults A named list of default values used when resetting the
#'   inputs. Individual entries may be a [shiny::reactive()]/`reactiveVal`, in
#'   which case the parameter follows the parent app's state and is resolved
#'   server-side (a single render, control kept in sync and still editable);
#'   see [VizModules::setup_reactive_defaults()].
#' @return The `moduleServer` function for the cnSegmentPlot module.
#'
#' @import shiny
#' @import plotly
#' @importFrom methods is
#' @importFrom colourpicker updateColourInput
#' @importFrom GenomicRanges mcols
#' @importFrom stats complete.cases
#' @import VizModules
#' @importFrom utils modifyList
#'
#' @seealso [sciVizModules::cnSegmentPlot()],
#' [sciVizModules::cnSegmentPlotInputsUI()],
#' [sciVizModules::cnSegmentPlotOutputUI()], [sciVizModules::cnSegmentPlotApp()]
#'
#'
#' @examples
#' library(sciVizModules)
#' if (interactive()) cnSegmentPlotApp()
#' @export
#' @author Jared Andrews
cnSegmentPlotServer <- function(id, data, hide.inputs = NULL, hide.tabs = NULL, defaults = NULL) {
    stopifnot(is.reactive(data))
    data_reactive <- data

    base_defaults <- .cn_seg_base_defaults()

    if (!is.null(defaults)) {
        defaults <- modifyList(base_defaults, defaults)
    } else {
        defaults <- base_defaults
    }

    moduleServer(id, function(input, output, session) {
        # Resolve any reactive `defaults` entries (e.g. a parent-driven title)
        # into a server-side store so they update in the same reactive flush as
        # the data -> a single render. NULL when no defaults are reactive, in
        # which case behavior is unchanged. See setup_reactive_defaults().
        params <- setup_reactive_defaults(defaults, input, session)
        plot_source <- session$ns("cnSegmentPlot")
        edit_store <- setup_manual_edits(input, session, plot_source)

        hide_input(session, hide.inputs)
        if (!is.null(hide.tabs)) {
            for (tab.name in hide.tabs) hideTab(inputId = "cnSegmentPlotTabsetPanel", target = tab.name)
        }

        # The module consumes one CNSegment object per sample, normalized to a
        # named list so single- and multi-sample data take the same path. Gene
        # labels come from a `genomeInfo$genes` annotation; centromeres are
        # derived internally from `genomeInfo$cytoBand` by cnSegmentPlot().
        seg_obj <- reactive(.cn_seg_as_list(data_reactive()))
        genes_obj <- reactive(.cn_seg_genes(seg_obj()))

        # "Genes to Label" and "Plot Title" are free text, so they report on
        # every keystroke; without this, typing a gene list redraws every panel
        # once per character. See .sci_debounced_input().
        label_genes_text <- .sci_debounced_input(input, "label.genes", params)
        main_text <- .sci_debounced_input(input, "main", params)

        # The y-limits are pushed back to the client by the reset handler, and
        # the echo of a value the module itself set would otherwise rebuild the
        # plot. Reading a server-side store instead makes that echo a no-op while
        # a limit the user types comes straight through. No `headroom`: this
        # module draws no significance brackets. See VizModules::setup_axis_range().
        y_range_store <- setup_axis_range(
            input, session,
            min_key = "y.min", max_key = "y.max", params = params
        )

        observeEvent(input$reset, {
            seg.list <- .sci_soft_errors(seg_obj())
            req(seg.list)

            sample.choices <- names(seg.list)
            seq.choices <- .cn_seg_seq_choices(seg.list)
            hover.choices <- .cn_seg_hover_choices(seg.list)

            updateTextInput(session, "main", value = get_default(defaults, "main", ""))
            update_viz_select(session, "samples",
                choices = sample.choices, selected = get_default(defaults, "samples", sample.choices))
            update_viz_select(session, "to.plot",
                choices = seq.choices, selected = get_default(defaults, "to.plot", character(0)))
            update_viz_select(session, "hover.text.cols",
                choices = hover.choices, selected = get_default(defaults, "hover.text.cols", c("signal", "genes")))

            genes <- .sci_soft_errors(genes_obj())
            if (!is.null(genes) && length(genes) > 0 && !is.null(input$id.col)) {
                id.col.choices <- names(mcols(genes))
                default.id.col <- get_default(defaults, "id.col",
                    if ("hgnc_symbol" %in% id.col.choices) {
                        "hgnc_symbol"
                    } else if ("gene_name" %in% id.col.choices) {
                        "gene_name"
                    } else {
                        id.col.choices[1]
                    })
                update_viz_select(session, "id.col", choices = id.col.choices, selected = default.id.col)
                updateTextInput(session, "label.genes", value = get_default(defaults, "label.genes", ""))
            }

            updateNumericInput(session, "point.size", value = get_default(defaults, "point.size", 1.5))
            updateNumericInput(session, "point.alpha", value = get_default(defaults, "point.alpha", 0.8))
            updateColourInput(session, "color.low", value = get_default(defaults, "color.low", "#d400ff"))
            updateColourInput(session, "color.zero",
                value = get_default(defaults, "color.zero", "#C2C2C2"))
            updateColourInput(session, "color.high",
                value = get_default(defaults, "color.high", "#00b100"))
            updateNumericInput(session, "color.limit.low", value = get_default(defaults, "color.limit.low", -0.4))
            updateNumericInput(session, "color.limit.high", value = get_default(defaults, "color.limit.high", 0.4))
            updateColourInput(session, "color.seg", value = get_default(defaults, "color.seg", "#0000FF"))
            updateNumericInput(session, "seg.line.width", value = get_default(defaults, "seg.line.width", 1))
            updateColourInput(session, "centromere.color",
                value = get_default(defaults, "centromere.color", "#B3B3B3"))
            updateNumericInput(session, "centromere.width",
                value = get_default(defaults, "centromere.width", 0.3))
            update_viz_select(session, "centromere.linetype",
                selected = get_default(defaults, "centromere.linetype", "dashed"))
            updateColourInput(session, "border.color",
                value = get_default(defaults, "border.color", "#000000"))
            updateNumericInput(session, "border.width",
                value = get_default(defaults, "border.width", 0.3))
            update_viz_select(session, "border.linetype",
                selected = get_default(defaults, "border.linetype", "solid"))
            updateColourInput(session, "gene.line.color",
                value = get_default(defaults, "gene.line.color", "#666666"))
            updateNumericInput(session, "gene.line.width",
                value = get_default(defaults, "gene.line.width", 0.3))
            update_viz_select(session, "gene.line.linetype",
                selected = get_default(defaults, "gene.line.linetype", "dotted"))
            updateNumericInput(session, "label.size", value = get_default(defaults, "label.size", 10))
            y.min.default <- get_default(defaults, "y.min", NA)
            y.max.default <- get_default(defaults, "y.max", NA)
            # Seed the store beside the updates, so the client's echo is a no-op.
            y_range_store(list(min = y.min.default, max = y.max.default))
            updateNumericInput(session, "y.min", value = y.min.default)
            updateNumericInput(session, "y.max", value = y.max.default)
            updateCheckboxInput(session, "free.y", value = get_default(defaults, "free.y", FALSE))

            reset_axes_inputs(session, defaults)
            reset_plotly_inputs(session, defaults)
            reset_lines_inputs(session, defaults = defaults)
            reset_manual_edits(edit_store)
        })

        # What is drawn, cached by cached_structure(): it runs again only for a
        # change to the data, to `extra`, or to an input read here as
        # isolate_fn(input$key). A styling change re-runs generate_*() alone.
        draw_cnSegmentPlot <- function(isolate_fn) {
            seg.list <- seg_obj()
            req(seg.list)

            # Panels follow the order the samples were selected in; an empty or
            # absent selection plots every sample supplied.
            selected <- intersect(isolate_fn(input$samples), names(seg.list))
            if (length(selected) > 0) {
                seg.list <- seg.list[selected]
            }
            multi <- length(seg.list) > 1L

            to.plot <- isolate_fn(input$to.plot)
            hover.text.cols <- isolate_fn(input$hover.text.cols)
            if (is.null(hover.text.cols) || length(hover.text.cols) == 0) hover.text.cols <- "signal"

            id.col <- blank_to_null(isolate_fn(input$id.col))

            genes <- genes_obj()
            label.genes <- isolate_fn(label_genes_text())
            if (is.null(label.genes)) label.genes <- ""
            genes.to.label <- .cn_seg_select_genes(genes, id.col, label.genes)

            color.limit.low <- isolate_fn(input$color.limit.low)
            color.limit.high <- isolate_fn(input$color.limit.high)
            # Both limits, or a scale that follows the data.
            color.limits <- c(na_to_null(color.limit.low), na_to_null(color.limit.high))
            if (length(color.limits) < 2) color.limits <- NULL

            y.range <- isolate_fn(y_range_store())
            y.min <- y.range$min
            if (is.null(y.min) || length(y.min) != 1 || is.na(y.min)) y.min <- NULL
            y.max <- y.range$max
            if (is.null(y.max) || length(y.max) != 1 || is.na(y.max)) y.max <- NULL

            fig <- cnSegmentPlot(
                seg = seg.list,
                genes = genes.to.label,
                id.col = id.col,
                to.plot = to.plot,
                hover.text.cols = hover.text.cols,
                point.size = na_to_null(isolate_fn(input$point.size)) %||% 1.5,
                point.alpha = na_to_null(isolate_fn(input$point.alpha)) %||% 0.8,
                color.low = isolate_fn(input$color.low),
                color.zero = isolate_fn(input$color.zero),
                color.high = isolate_fn(input$color.high),
                color.limits = color.limits,
                color.seg = isolate_fn(input$color.seg),
                seg.line.width = na_to_null(isolate_fn(input$seg.line.width)) %||% 1,
                centromere.color = isolate_fn(input$centromere.color),
                centromere.width = na_to_null(isolate_fn(input$centromere.width)) %||% 0.3,
                centromere.linetype = isolate_fn(input$centromere.linetype),
                border.color = isolate_fn(input$border.color),
                border.width = na_to_null(isolate_fn(input$border.width)) %||% 0.3,
                border.linetype = isolate_fn(input$border.linetype),
                gene.line.color = isolate_fn(input$gene.line.color),
                gene.line.width = na_to_null(isolate_fn(input$gene.line.width)) %||% 0.3,
                gene.line.linetype = isolate_fn(input$gene.line.linetype),
                # Per-panel borders follow the Axes tab's axis border controls,
                # so a stacked plot boxes its panels the same way a single-panel
                # one boxes its axes -- one source of truth, no double-drawing.
                panel.border.color = isolate_fn(input$axis.linecolor),
                panel.border.width = if (isTRUE(isolate_fn(input$axis.showline))) {
                    isolate_fn(input$axis.linewidth)
                } else {
                    0
                },
                panel.border.mirror = isTRUE(isolate_fn(input$axis.mirror)),
                label.size = na_to_null(isolate_fn(input$label.size)) %||% 10,
                free.y = isTRUE(isolate_fn(input$free.y)),
                y.min = y.min,
                y.max = y.max,
                main = isolate_fn(main_text())
            )
            list(fig = fig, multi = multi)
        }
        # genes_obj() derives from seg_obj(), so the data covers it.
        base_cnSegmentPlot <- cached_structure(draw_cnSegmentPlot, input, session, seg_obj,
            params = params, extra = function() list(label_genes_text(), main_text(), y_range_store())
        )

        # How it looks: re-run for a styling change, without redrawing.
        generate_cnSegmentPlot <- reactive({
            isolate_fn <- setup_auto_update_logic(input, params)
            base <- base_cnSegmentPlot()
            # A stacked plot is multi-panel, so ggplotly already renders its shared
            # axis titles as annotations, which this styles.
            apply_uniform_styling(
                base$fig, input, isolate_fn,
                facet.by = if (base$multi) "sample", ggplot.axis.styling = FALSE
            )
        })

        # seg_obj() validates the supplied data, so it is in the guard: a malformed
        # `data` reactive should surface as the module's message plot rather than a
        # raw Shiny error.
        output$cnSegmentPlot <- .sci_render_plotly(generate_cnSegmentPlot, input, plot_source, edit_store, session,
            guard = function() req(seg_obj())
        )

        AllInputs <- reactive({
            reactiveValuesToList(input)
        })

        plot_source_reactive <- reactive({
            source_data <- collect_source_data(
                plot_reactive = generate_cnSegmentPlot,
                inputs_reactive = AllInputs()
            )

            # collect_source_data() narrows the frame to the plotted aesthetics,
            # which drops the facet variable. Without it a stacked download is
            # just pooled bins with no way to tell the samples apart, so put the
            # column back, matching that function's own row filtering.
            full_data <- as.data.frame(plotly_data(source_data$plot))
            if (!is.null(full_data$sample) && is.null(source_data$plot_data$sample)) {
                keep_rows <- stats::complete.cases(
                    full_data[, names(source_data$plot_data), drop = FALSE]
                )
                source_data$plot_data <- cbind(
                    sample = full_data$sample[keep_rows], source_data$plot_data
                )
            }

            source_data
        })

        output$download.source <- create_source_download_handler(
            data_list = plot_source_reactive,
            filename_base = "cnSegmentPlot_source"
        )

        return(plot_source_reactive)
    })
}
