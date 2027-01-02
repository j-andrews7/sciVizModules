#' Create an interactive Kaplan-Meier survival curve
#'
#' Fits a Kaplan-Meier survival curve with [survival::survfit()] and draws it as
#' an interactive `plotly` figure. The curves and their confidence bands are drawn
#' by [VizModules::linePlot()] from the curve's step coordinates, so the band takes
#' its line's colour, sits underneath it and toggles with it from the legend.
#'
#' @details The input `data` should be in the "tidy" survival format: one row per
#' subject with a numeric follow-up `time` column and a `status` (event) indicator.
#' The status column is read as follows, and any other coding is an error, since a
#' guess could count the censored subjects as events:
#' - Numeric: `0`/`1` where `1` is the event, or `1`/`2` where `2` is, as
#'   [survival::Surv()] does. A column of `1`s alone is all events. Text or a
#'   factor holding these numbers is read the same way.
#' - Logical: `TRUE` is the event.
#' - cBioPortal's coded text (`"1:DECEASED"`, `"0:LIVING"`): by its number.
#' - Other text or a factor, ignoring case: "dead", "death", "died", "deceased",
#'   "event", "progressed", "progression", "relapsed", "relapse", "recurred",
#'   "recurrence", "yes" and "true" are events; "alive", "living", "censored",
#'   "event free", "disease free", "no event", "none", "no" and "false" are
#'   censored; blank, "unknown" and "not reported" are missing.
#'
#' When `group.by` is supplied the curve is stratified by that column and the
#' log-rank test p-value (from [survival::survdiff()]) can be shown via `pval`.
#'
#' **Comparing three or more groups.** The log-rank test above is a global test:
#' it asks whether survival differs anywhere among the groups, not which groups
#' differ. With `pairwise = TRUE` and three or more groups, each pair is also
#' tested on its own subjects (a log-rank test of the two groups, as
#' survminer's `pairwise_survdiff()` computes), and the results are listed on
#' the plot and returned as attribute `"pairwise"`. To read them:
#' - The p-values are adjusted for the number of comparisons made
#'   (`p.adjust.method`, default Holm, which keeps the chance of any false
#'   positive among them at the nominal level; `"BH"` controls the false
#'   discovery rate instead and suits screening many groups; `"none"` overstates
#'   significance). Testing only the comparisons that matter (`pairs`, each
#'   group against a control, say) costs less power. The adjustment covers only
#'   the comparisons in this call: picking them after looking at the curves, or
#'   regrouping the data until something is significant, is not accounted for.
#' - A p-value does not say how large a difference is. Each pair also gets the
#'   hazard ratio (`hr`) of `group2` relative to `group1`, from a Cox model of
#'   the pair, with its 95% confidence interval: above 1, `group2` has the
#'   higher hazard (shorter survival). The interval is not adjusted for
#'   multiplicity, and being a Wald interval it can disagree slightly with the
#'   log-rank p-value near the significance cut-off.
#' - The log-rank test is most sensitive when one group's hazard is a constant
#'   multiple of the other's (proportional hazards). Curves that cross can hide
#'   a real difference, and the hazard ratio then averages over opposite
#'   effects, so read the tests against the curves.
#' - Groups with few subjects or events give unstable results; in
#'   `survival_lung`, `ph.ecog`'s "In bed >50%" group is a single subject, yet
#'   two of its three comparisons have an unadjusted p-value below 0.05. Check `n1`, `n2`, `events1` and
#'   `events2`, and drop or merge sparse groups before testing.
#' - The tests ignore any order among the groups (stage, dose), for which a trend
#'   test is more powerful, and they are unadjusted for other covariates: see
#'   [modelForestPlot()] for a Cox model with covariates.
#'
#' The figure is built natively in plotly rather than converted from a ggplot:
#' [plotly::ggplotly()] cannot draw the stepped confidence band survminer uses.
#'
#' @param data A data frame containing at least the `time` and `status` columns.
#' @param time The name of the numeric follow-up time column.
#' @param status The name of the event/status indicator column.
#' @param group.by Optional name of a categorical column to stratify the curves
#'   by. When `NULL` or `""` a single overall survival curve (named "All") is drawn.
#' @param conf.int Logical; draw a confidence band around each curve (default `TRUE`).
#' @param conf.level Confidence level of the band, between 0 and 1 (default 0.95),
#'   passed to [survival::survfit()] as its `conf.int`.
#' @param conf.type How the band is computed, one of `"log"` (the
#'   [survival::survfit()] default), `"log-log"` or `"plain"`.
#' @param conf.int.opacity Fill opacity of the band, between 0 and 1 (default 0.25).
#' @param pval Logical; display the log-rank test p-value. Only applied when
#'   `group.by` defines more than one group (default `TRUE`).
#' @param risk.table Logical; append a "number at risk" table beneath the curve
#'   (default `FALSE`). The table has no gridlines; its time axis zooms with the
#'   curve's.
#' @param censor Logical; draw censoring marks (default `TRUE`).
#' @param surv.median.line Character; draw median survival reference lines. One
#'   of `"none"`, `"hv"`, `"h"`, or `"v"` (default `"none"`). Drawn only for the
#'   survival probability and percentage curves.
#' @param fun Optional transformation of the survival curve. One of `NULL` or
#'   `"survival"` (survival probability), `"pct"` (survival percentage), `"event"`
#'   (cumulative events, `1 - S`), or `"cumhaz"` (cumulative hazard, `-log(S)`).
#'   The band is transformed with the curve.
#' @param palette.selection Optional vector of colors for the strata, named by
#'   stratum level (an unnamed vector is used in level order).
#' @param line.size Numeric width of the survival curves in pixels (default `2`).
#' @param break.time.by Optional numeric spacing between x-axis tick marks, which
#'   also sets the times the risk table counts at.
#' @param legend.title Legend title. Defaults to `group.by` when stratified.
#' @param pairwise Logical; also test each pair of groups (default `FALSE`). Only
#'   applied when `group.by` defines three or more groups; with two, the pairwise
#'   test is the global one. See Details for how to read the results.
#' @param pairs Optional list of length-2 character vectors naming the pairs to
#'   test, e.g. `list(c("Asymptomatic", "Symptomatic"))`, as for
#'   [VizModules::compute_pairwise_stats()]. `NULL` (the default) tests every
#'   pair. The p-values are adjusted across the pairs tested.
#' @param p.adjust.method A [stats::p.adjust()] method for the pairwise p-values
#'   (default `"holm"`).
#'
#' @return A [plotly::plot_ly()] object containing the interactive survival curve,
#'   with a per-stratum summary (subjects, events, median survival and its
#'   confidence interval, and the log-rank test) as attribute `"table"`. With
#'   `pairwise`, attribute `"pairwise"` holds a row per comparison: `group1`,
#'   `group2`, their subjects (`n1`, `n2`) and events (`events1`, `events2`),
#'   the log-rank `chisq` and `p.value`, the adjusted `p.adj` and its
#'   `p.adjust.method`, and the hazard ratio of `group2` relative to `group1`
#'   (`hr`) with its 95% confidence interval (`hr.lower`, `hr.upper`), `NA` when
#'   a group has no events or the model has no finite estimate.
#'
#' @importFrom survival Surv survfit survdiff
#' @importFrom stats as.formula
#' @import plotly
#'
#' @export
#' @author Jacob Martin, Jared Andrews
#' @seealso [survival::survfit()], [VizModules::linePlot()],
#' [sciVizModules::survivalCurveInputsUI()], [sciVizModules::survivalCurveServer()],
#' [sciVizModules::survivalCurveApp()]
#' @examples
#' library(sciVizModules)
#' data(survival_lung)
#' fig <- survivalCurve(survival_lung,
#'     time = "time", status = "status", group.by = "sex"
#' )
#' if (interactive()) fig
#'
#' # Cumulative events with a number-at-risk table.
#' fig2 <- survivalCurve(survival_lung,
#'     time = "time", status = "status", group.by = "sex",
#'     fun = "event", risk.table = TRUE
#' )
#'
#' # Four performance-status groups, each pair compared.
#' fig3 <- survivalCurve(survival_lung,
#'     time = "time", status = "status", group.by = "ph.ecog", pairwise = TRUE
#' )
#' attr(fig3, "pairwise")
survivalCurve <- function(data,
                          time,
                          status,
                          group.by = NULL,
                          conf.int = TRUE,
                          conf.level = 0.95,
                          conf.type = c("log", "log-log", "plain"),
                          conf.int.opacity = 0.25,
                          pval = TRUE,
                          risk.table = FALSE,
                          censor = TRUE,
                          surv.median.line = "none",
                          fun = NULL,
                          palette.selection = NULL,
                          line.size = 2,
                          break.time.by = NULL,
                          legend.title = NULL,
                          pairwise = FALSE,
                          pairs = NULL,
                          p.adjust.method = "holm") {
    conf.type <- match.arg(conf.type)
    stopifnot(is.data.frame(data))
    if (!time %in% names(data)) stop("Time column '", time, "' not found in data.")
    if (!status %in% names(data)) stop("Status column '", status, "' not found in data.")
    if (nz_value(group.by) && !group.by %in% names(data)) {
        stop("Grouping column '", group.by, "' not found in data.")
    }
    p.adjust.method <- match.arg(p.adjust.method, stats::p.adjust.methods)
    if (!is.numeric(conf.level) || length(conf.level) != 1 || is.na(conf.level) ||
        conf.level <= 0 || conf.level >= 1) {
        conf.level <- 0.95
    }
    if (is.null(fun) || identical(fun, "survival")) fun <- NULL

    df <- as.data.frame(data)

    # Standardize the time and status columns onto fixed names so the survival
    # formula does not have to deal with awkward user-supplied column names.
    df[[".surv_time"]] <- .as_number(df[[time]])
    df[[".surv_status"]] <- .normalize_survival_status(df[[status]])

    has_group <- nz_value(group.by)
    df[[".stratum"]] <- if (has_group) as.character(df[[group.by]]) else "All"

    # Drop rows that cannot contribute to the fit.
    keep <- !is.na(df[[".surv_time"]]) & !is.na(df[[".surv_status"]]) & !is.na(df[[".stratum"]])
    df <- df[keep, , drop = FALSE]
    if (nrow(df) == 0) {
        stop("No non-missing time/status observations available to fit a survival curve.")
    }

    # Levels in the column's own order, keeping only those with subjects, so the
    # fit's strata line up with them one to one.
    lv <- .surv_levels(if (has_group) data[[group.by]] else df[[".stratum"]])
    lv <- lv[lv %in% df[[".stratum"]]]
    df[[".stratum"]] <- factor(df[[".stratum"]], levels = lv)
    fml <- stats::as.formula("survival::Surv(.surv_time, .surv_status) ~ .stratum")

    fit <- survival::survfit(fml, data = df, conf.int = conf.level, conf.type = conf.type)
    km <- .km_frame(fit, lv, fun)
    steps <- .km_steps(km)

    palette <- .km_palette(lv, palette.selection)
    if (is.null(legend.title)) {
        legend.title <- if (has_group) group.by else ""
    }

    fig <- VizModules::linePlot(
        steps,
        x = "time", y = "surv",
        palette.selection = palette,
        colour.group.by = ".stratum",
        plot.mode = "lines",
        x.title = "Time",
        y.title = .km_axis_title(fun),
        error.type = "columns",
        error.lower = "lower",
        error.upper = "upper",
        error.bar = FALSE,
        error.ribbon = isTRUE(conf.int),
        error.ribbon.opacity = conf.int.opacity
    )
    fig <- plotly::plotly_build(fig)

    # The curves (not their bands) take the line width, and every trace joins
    # its stratum's legend group, so one legend click toggles a curve, its band
    # and its censoring marks together.
    for (i in seq_along(fig$x$data)) {
        tr <- fig$x$data[[i]]
        if (is.null(tr$legendgroup) && !is.null(tr$name)) fig$x$data[[i]]$legendgroup <- tr$name
        if (!identical(tr$fill, "toself")) {
            fig$x$data[[i]]$line$width <- line.size
            fig$x$data[[i]]$hovertemplate <- paste0("%{x}, %{y:.3f}<extra>", tr$name, "</extra>")
        }
    }

    if (isTRUE(censor)) {
        fig$x$data <- c(fig$x$data, .km_censor_traces(km, palette))
    }
    if (is.null(fun) || identical(fun, "pct")) {
        med <- .km_median_trace(fit, lv, surv.median.line, y = if (is.null(fun)) 0.5 else 50)
        if (!is.null(med)) fig$x$data <- c(fig$x$data, list(med))
    }

    logrank <- if (has_group && length(lv) > 1) .km_logrank(df) else NULL
    # With two groups the one pairwise test is the global test.
    pw <- if (isTRUE(pairwise) && has_group && length(lv) >= 3) .km_pairwise(df, lv, pairs, p.adjust.method)
    lines <- if (isTRUE(pval) && !is.null(logrank)) .km_pvalue_text(logrank$p) else character(0)
    if (!is.null(pw)) {
        lines <- c(if (length(lines)) paste("Log-rank", lines), .km_pairwise_text(pw))
    }
    if (length(lines)) {
        # Bottom left, clear of falling survival curves; top left for rising ones.
        rising <- isTRUE(fun %in% c("event", "cumhaz"))
        ann <- list(
            x = 0.08, y = if (rising) 0.95 else 0.1, xref = "paper", yref = "paper",
            xanchor = "left", yanchor = if (rising) "top" else "bottom",
            text = paste(lines, collapse = "<br>"), showarrow = FALSE, font = list(size = 14, color = "black")
        )
        if (!is.null(pw)) {
            # Several lines that may sit over the curves: kept legible on a
            # backing, and draggable out of the way like any annotation.
            ann$align <- "left"
            ann$font$size <- 12
            ann$bgcolor <- "rgba(255,255,255,0.85)"
            ann$hovertext <- .km_pairwise_hover(pw)
        }
        fig$x$layout$annotations <- c(fig$x$layout$annotations, list(ann))
    }

    fig$x$layout$legend$title$text <- legend.title
    break.time.by <- if (is.numeric(break.time.by) && length(break.time.by) == 1 && isTRUE(break.time.by > 0)) {
        break.time.by
    }
    if (!is.null(break.time.by)) {
        fig$x$layout$xaxis$tick0 <- 0
        fig$x$layout$xaxis$dtick <- break.time.by
    }

    if (isTRUE(risk.table)) {
        fig <- .km_add_risk_table(fig, fit, lv, km, break.time.by)
    }

    attr(fig, "table") <- .km_summary_table(fit, lv, logrank)
    attr(fig, "pairwise") <- pw
    fig
}


# How a text status column names its events, its censored subjects and its missing
# values, in lower case with separators as single spaces.
.surv_event_words <- c(
    "dead", "death", "died", "deceased", "event", "progressed", "progression", "relapsed", "relapse",
    "recurred", "recurrence", "recurred progressed", "yes", "y", "true", "t"
)
.surv_censored_words <- c(
    "alive", "living", "censored", "censor", "event free", "eventfree", "progression free", "relapse free",
    "disease free", "diseasefree", "no event", "none", "no", "n", "false", "f"
)
.surv_missing_words <- c("", "na", "n a", "unknown", "not reported", "not available")

#' Normalize a survival status/event indicator to 0/1
#'
#' Reads the codings [survivalCurve()] documents as 0 (censored) and 1 (event),
#' and stops on any other rather than guess which value is the event.
#'
#' @param x A status vector.
#' @return A numeric vector of 0 (censored) and 1 (event) values.
#'
#' @author Jacob Martin, Jared Andrews
#' @rdname INTERNAL_normalize_survival_status
#' @keywords internal
.normalize_survival_status <- function(x) {
    hint <- "Code the status as 0 (censored) and 1 (event), or as 1 and 2."
    if (is.logical(x)) {
        return(as.numeric(x))
    }

    if (!is.numeric(x)) {
        chr <- trimws(as.character(x))
        words <- trimws(gsub("[[:space:]_./-]+", " ", tolower(chr)))
        chr[words %in% .surv_missing_words] <- NA
        # cBioPortal's "1:DECEASED" and "0:LIVING".
        coded <- !is.na(chr) & grepl("^[0-9]+[[:space:]]*:", chr)
        if (all(coded | is.na(chr))) chr <- sub("[[:space:]]*:.*$", "", chr)
        number <- suppressWarnings(as.numeric(chr))
        if (anyNA(number[!is.na(chr)])) {
            out <- ifelse(words %in% .surv_event_words, 1, ifelse(words %in% .surv_censored_words, 0, NA_real_))
            unread <- unique(chr[is.na(out) & !is.na(chr)])
            if (length(unread)) {
                stop("Cannot tell whether a status of ", paste(dQuote(utils::head(unread, 3), FALSE), collapse = ", "),
                    " is an event. ", hint, call. = FALSE)
            }
            return(out)
        }
        x <- number
    }

    x <- as.numeric(x)
    vals <- sort(unique(x[!is.na(x)]))
    if (all(vals %in% c(0, 1))) {
        return(x)
    }
    # 1/2 coding, where 2 is the event.
    if (all(vals %in% c(1, 2))) {
        return(x - 1)
    }
    stop("Cannot tell which status values are events: the column holds ",
        paste(utils::head(vals, 4), collapse = ", "), if (length(vals) > 4) ", ...", ". ", hint, call. = FALSE)
}
