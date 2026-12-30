#' Server logic for the fusionView module
#'
#' Renders the selected fusion as ProteinPaint's gene-fusion view
#' ([fusionView()]), drawn from one sample's call, and the fusion's read support
#' in every sample carrying it as a plotly figure ([fusionReadSupport()]). The
#' plotted counts are included in the source-data download as the statistics
#' table.
#'
#' @details
#' The ProteinPaint view is re-rendered only when what it draws changes - the
#' fusion text, genome, position type or ProteinPaint server - so restyling the
#' read-support plot, or switching to a sample whose call has the same text,
#' leaves it alone. It is not a plotly figure and needs a network connection to
#' the ProteinPaint server; see [fusionView()].
#'
#' **Driving the view from a parent app.** `fusion` and `view.sample` can be
#' given in `defaults` as reactives, so a parent app can select a fusion (and,
#' optionally, the sample to draw) from its own table; the module renders once
#' per change and its controls follow and stay editable (see
#' [VizModules::setup_reactive_defaults()]). When the fusion changes, the view
#' draws the driven `view.sample` if that sample has a drawable call of the new
#' fusion, else the fusion's default sample (its drawable call with the largest
#' value of the first count column). A driven `view.sample` that does not carry
#' the current fusion is ignored.
#'
#' @param id The ID for the Shiny module.
#' @param data A `reactive` returning the data frame of fusion calls, one row per
#'   sample and fusion.
#' @param defaults A named list of default values for the inputs, typically the
#'   same list passed to [fusionViewInputsUI()]. An entry may also be a
#'   [shiny::reactive()], in which case the input tracks it.
#' @param hide.inputs A character vector of input IDs to hide (e.g. `"host"`).
#' @param hide.tabs A character vector of tab names to hide (e.g. `"Columns"`).
#' @return A list of reactives:
#'   \describe{
#'     \item{`selected`}{The call the ProteinPaint view draws, as a one-row data
#'       frame of `data`, or `NULL` when the fusion has no drawable call.}
#'     \item{`text`}{Its ProteinPaint text, or `NULL`.}
#'     \item{`source`}{The source-data list of the read-support plot (plot,
#'       plotted data, counts table, inputs).}
#'   }
#'
#' @import shiny
#' @importFrom shinyWidgets updateMaterialSwitch
#'
#' @seealso [fusionView()], [fusionReadSupport()], [sciVizModules::fusionViewInputsUI()],
#' [sciVizModules::fusionViewOutputUI()], [sciVizModules::fusionViewApp()]
#' @examples
#' library(sciVizModules)
#' if (interactive()) fusionViewApp()
#'
#' # A parent app picking the fusion and sample from its own table.
#' if (interactive()) {
#'     library(shiny)
#'     data(example_fusions)
#'     ui <- fluidPage(
#'         DT::DTOutput("calls"),
#'         fusionViewOutputUI("fusion"),
#'         fusionViewInputsUI("fusion", example_fusions)
#'     )
#'     server <- function(input, output, session) {
#'         output$calls <- DT::renderDT(
#'             example_fusions, selection = list(mode = "single", selected = 1)
#'         )
#'         # Defaults are read once when the server starts, so never req() in them.
#'         picked <- reactive(example_fusions[input$calls_rows_selected[1] %||% 1, ])
#'         fusionViewServer("fusion", reactive(example_fusions), defaults = list(
#'             fusion = reactive(picked()$fusion),
#'             view.sample = reactive(picked()$sample)
#'         ))
#'     }
#'     shinyApp(ui, server)
#' }
#' @export
#' @author Jared Andrews
fusionViewServer <- function(id, data, defaults = NULL, hide.inputs = NULL, hide.tabs = NULL) {
    default_palette_values <- default_palettes()[["choices"]][["Defaults"]][["dittoColors"]]

    .sci_plot_server(
        id, data, hide.inputs, hide.tabs, defaults,
        name = "fusionView",
        validate = .sci_require_df,
        setup = function(input, output, session, object, params) {
            palette_groups <- reactive(input$count.cols %||% character(0))
            palette_store <- setup_group_colors(
                input, "palette.colours", palette_groups, default_palette_values, defaults, params
            )
            output$palette.selection <- .sci_palette_picker_ui(input, session, palette_groups, palette_store,
                default_palette_values, defaults, "Bar Colors")

            # The part columns are moot while a text column is chosen.
            observeEvent(input$text.col, {
                if (nz_value(input$text.col)) {
                    hide_input(session, .fusion_part_keys)
                } else {
                    show_input(session, setdiff(.fusion_part_keys, hide.inputs))
                }
            })

            # Not in `state` as reactives of its own, so they stay out of the
            # read-support plot's cache key.
            view <- .fusion_view_state(input, output, session, object, params)
            list(palette_groups = palette_groups, palette_store = palette_store, view = view)
        },
        build = function(df, input, isolate_fn, state) {
            fusion.col <- isolate_fn(input$fusion.col)
            sample.col <- isolate_fn(input$sample.col)
            fusion <- isolate_fn(input$fusion)
            count.cols <- isolate_fn(input$count.cols)
            show.values <- isolate_fn(input$show.values)
            colors <- isolate_fn(state$palette_store())

            if (!nz_value(fusion.col) || !fusion.col %in% names(df)) stop("Choose a fusion column.", call. = FALSE)
            if (!nz_value(fusion)) stop("Choose a fusion.", call. = FALSE)
            rows <- df[!is.na(df[[fusion.col]]) & as.character(df[[fusion.col]]) == fusion, , drop = FALSE]
            if (!nrow(rows)) stop("There are no calls of ", fusion, " in the data.", call. = FALSE)

            fig <- fusionReadSupport(rows, sample.col, count.cols,
                colors = colors, show.values = !isFALSE(show.values), main = fusion
            )
            attr(fig, "table") <- cbind(fusion = fusion, attr(fig, "table"), stringsAsFactors = FALSE)
            fig
        },
        # The drawn call is set in bold: a layout change, so no redraw.
        style = function(fig, input, isolate_fn, state) {
            # A call not yet settled only means no highlight yet.
            drawn <- tryCatch(state$view$drawn(), error = function(e) NULL)
            table <- attr(fig, "table")
            if (!is.null(table) && identical(drawn$fusion, table$fusion[1]) && !is.na(drawn$label)) {
                fig$x$layout$yaxis <- utils::modifyList(
                    fig$x$layout$yaxis %||% list(), .fusion_label_axis(table$label, drawn$label)
                )
            }
            fig
        },
        reset = function(session, df, defaults, state) {
            d <- .fusion_defaults(df, defaults)
            for (k in c(.fusion_column_keys, "count.cols", "genome", "position.type")) {
                update_viz_select(session, k, selected = d[[k]])
            }
            labels <- .fusion_labels(df, d$fusion.col)
            samples <- .fusion_view_samples(.fusion_view_rows(df, d, d$fusion), d$sample.col)
            update_viz_select(session, "fusion", choices = labels, selected = d$fusion)
            update_viz_select(session, "view.sample", choices = samples, selected = d$view.sample)
            updateTextInput(session, "host", value = d$host)
            updateMaterialSwitch(session, "show.values", value = isTRUE(d$show.values))
            reset_group_colors(session, "palette.colours", defaults, state$palette_groups(), default_palette_values)
            state$view$reset(d$fusion, d$view.sample, labels, samples)
        },
        returns = function(state, source) {
            list(selected = state$view$selected, text = state$view$text, source = source)
        }
    )
}


#' Which call the fusionView module draws, and its ProteinPaint widget
#'
#' Holds the drawn fusion and sample server-side (`chosen`), so the
#' ProteinPaint view never draws a sample left over from the previous fusion
#' while the Sample control catches up, and renders the widget from it.
#'
#' * When the fusion (or the data or column mapping) changes, the drawn sample
#'   is kept if it still has a drawable call of the fusion; on a change of
#'   fusion it is the driven or initial `view.sample` when that has one, else
#'   the fusion's default sample. The Sample control's choices follow.
#' * A sample picked in the control (or driven by the parent) is drawn when it
#'   has a drawable call of the current fusion, and ignored otherwise.
#' * The drawn call and the widget's arguments pass through reactive values that
#'   ignore a value identical to the one they hold, so the widget is
#'   re-rendered only when its text, genome, position type or host changes.
#'   Both follow Auto Update, as the plot does.
#'
#' @param input,output,session,object,params As in [.sci_plot_server()]'s `setup`.
#' @return A list of the reactives `drawn` (fusion, row, text, label, message),
#'   `selected` and `text`, and `reset(fusion, sample, labels, samples)`, which
#'   puts the drawn call back with the controls' Reset.
#'
#' @import shiny
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_view_state
#' @keywords internal
.fusion_view_state <- function(input, output, session, object, params) {
    current <- function(key) if (!is.null(params) && params$has(key)) params$get(key) else input[[key]]
    driven <- function(key) !is.null(params) && params$has(key)
    mapping <- function() stats::setNames(lapply(.fusion_column_keys, current), .fusion_column_keys)
    # Typed URLs are debounced; until the debounce first catches up (it starts
    # from the value it saw before the control reported), the reported value is
    # used as is, so the first view neither waits nor flashes an error.
    host_typed <- .sci_debounced_input(input, "host", params)
    host <- reactive(host_typed() %||% current("host"))

    chosen <- reactiveVal(list(fusion = NULL, sample = NULL))
    sent <- new.env(parent = emptyenv())

    # The fusion choices follow the data and the fusion column. The first run
    # sees what the UI was built from.
    observeEvent(list(object(), input$fusion.col), {
        req(!is.null(input$fusion.col))
        labels <- .fusion_labels(object(), input$fusion.col)
        if (is.null(sent$labels)) {
            sent$labels <- labels
            return()
        }
        if (identical(labels, sent$labels)) {
            return()
        }
        sent$labels <- labels
        now <- isolate(current("fusion"))
        selected <- if (isTRUE(now %in% labels)) {
            now
        } else {
            .fusion_default_label(object(), input$fusion.col, input$sample.col)
        }
        freezeReactiveValue(input, "fusion")
        update_viz_select(session, "fusion", choices = labels, selected = selected)
    })

    # A change of fusion, data or mapping settles which sample is drawn.
    observe({
        df <- object()
        cols <- mapping()
        fusion <- current("fusion")
        count.col <- (current("count.cols") %||% character(0))[1]
        req(!is.null(fusion), !is.null(cols$sample.col))
        rows <- .fusion_view_rows(df, cols, fusion)
        samples <- .fusion_view_samples(rows, cols$sample.col)

        isolate({
            ch <- chosen()
            first <- is.null(ch$fusion)
            requested <- current("view.sample")
            sample <- if (identical(ch$fusion, fusion) && isTRUE(ch$sample %in% samples)) {
                ch$sample
            } else if ((first || driven("view.sample")) && isTRUE(requested %in% samples)) {
                requested
            } else {
                i <- .fusion_pick(rows, cols$sample.col, count.col)
                if (is.na(i)) "" else as.character(rows[[cols$sample.col]][i])
            }
            chosen(list(fusion = fusion, sample = sample))

            shown <- input$view.sample
            if (first && identical(sample, shown)) {
                sent$samples <- samples
            } else if (!identical(samples, sent$samples) || !identical(sample, shown)) {
                sent$samples <- samples
                update_viz_select(session, "view.sample", choices = samples, selected = sample)
            }
        })
    }, priority = 800)

    # A sample picked in the control, or driven by the parent.
    observeEvent(current("view.sample"), {
        requested <- current("view.sample")
        ch <- chosen()
        if (is.null(ch$fusion) || !nz_value(requested) || identical(requested, ch$sample)) {
            return()
        }
        cols <- mapping()
        samples <- .fusion_view_samples(.fusion_view_rows(object(), cols, ch$fusion), cols$sample.col)
        if (requested %in% samples) chosen(list(fusion = ch$fusion, sample = requested))
    }, priority = 700, ignoreInit = TRUE)

    # The call drawn now, whatever Auto Update says.
    view_now <- reactive({
        ch <- chosen()
        req(!is.null(ch$fusion))
        df <- object()
        cols <- mapping()
        rows <- .fusion_view_rows(df, cols, ch$fusion)
        i <- .fusion_pick(rows, cols$sample.col, (current("count.cols") %||% character(0))[1], ch$sample)
        if (is.na(i)) {
            return(list(
                fusion = ch$fusion, row = NULL, text = NULL, label = NA_character_,
                message = if (!nz_value(ch$fusion)) {
                    "No fusion selected."
                } else if (!nrow(rows)) {
                    paste0("There are no calls of ", ch$fusion, " in the data.")
                } else {
                    paste0(
                        "No call of ", ch$fusion, " has the isoforms and breakpoints ProteinPaint needs. ",
                        "Check the column mapping."
                    )
                }
            ))
        }
        row <- rows[i, setdiff(names(rows), ".text"), drop = FALSE]
        list(
            fusion = ch$fusion, row = row, text = rows$.text[i],
            label = .fusion_row_labels(rows[[cols$sample.col]])[i], message = NULL
        )
    })

    drawn <- .fusion_settled(reactive({
        isolate_fn <- setup_auto_update_logic(input, params)
        isolate_fn(view_now())
    }))

    widget_args <- .fusion_settled(reactive({
        isolate_fn <- setup_auto_update_logic(input, params)
        v <- drawn()
        args <- list(
            text = v$text, message = v$message,
            genome = isolate_fn(input$genome) %||% "hg38",
            position.type = isolate_fn(input$position.type) %||% "genomic",
            host = .pp_host(isolate_fn(host()) %||% .pp_default_host)
        )
        if (is.null(args$host)) {
            args$text <- NULL
            args$message <- "The ProteinPaint server must be given as an http(s) URL."
            args$host <- .pp_default_host
        }
        args
    }))

    output$proteinpaint <- renderProteinpaintFusion({
        args <- widget_args()
        .fusion_widget(args)
    })

    list(
        drawn = drawn,
        selected = reactive(drawn()$row),
        text = reactive(drawn()$text),
        reset = function(fusion, sample, labels, samples) {
            sent$labels <- labels
            sent$samples <- samples
            chosen(list(fusion = fusion, sample = sample))
        }
    )
}


#' The ProteinPaint widget for the module's drawn call
#'
#' @param args A list of `text`, `message`, `genome`, `position.type` and `host`.
#' @return A [fusionView()] widget, carrying `message` for the element to show
#'   when there is no text.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_widget
#' @keywords internal
.fusion_widget <- function(args) {
    position.type <- if (isTRUE(args$position.type %in% .pp_position_types)) args$position.type else "genomic"
    genome <- if (nz_value(args$genome)) args$genome else "hg38"
    widget <- fusionView(args$text, genome = genome, position.type = position.type, host = args$host)
    widget$x$message <- args$message
    widget
}


#' A reactive that only invalidates its readers when its value changes
#'
#' Passes `x` through a [shiny::reactiveVal()], which ignores a value
#' `identical()` to the one it holds, so a reader (the ProteinPaint widget, which
#' redraws from scratch) runs only for a real change. The value is read at a
#' priority above the outputs', so a change reaches them in the same flush. An
#' error, `req()`'s silent one included, is held like a value and raised to the
#' readers.
#'
#' @param x A reactive.
#' @param priority The observer priority.
#' @return A reactive returning `x`'s value.
#'
#' @import shiny
#' @author Jared Andrews
#' @rdname INTERNAL_fusion_settled
#' @keywords internal
.fusion_settled <- function(x, priority = 500) {
    held <- reactiveVal(NULL)
    observe(held(tryCatch(x(), error = identity)), priority = priority)
    reactive({
        value <- held()
        req(!is.null(value))
        if (inherits(value, "error")) stop(value)
        value
    })
}
