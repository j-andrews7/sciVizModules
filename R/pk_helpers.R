#' Non-compartmental analysis of one concentration-time profile
#'
#' Computes the standard NCA parameters the way PKNCA does by default:
#' \itemize{
#'   \item Cmax / Tmax (first time of the maximum), Clast / Tlast (last
#'     measurable concentration).
#'   \item AUC from the first to the last measurable time by the linear
#'     trapezoid, or "linear-up / log-down" (log trapezoid on decreasing
#'     segments between positive concentrations).
#'   \item lambda-z by log-linear regression on the terminal points after Tmax:
#'     the last 3 or more points with the best adjusted R-squared, preferring
#'     more points among fits within `adj.r2.tolerance` of the best, and
#'     requiring a positive slope estimate of elimination.
#'   \item Half-life = ln 2 / lambda-z; AUC to infinity = AUClast + Clast /
#'     lambda-z; CL/F = dose / AUCinf and Vz/F = dose / (lambda-z AUCinf) when
#'     a dose is given.
#' }
#'
#' @param time,conc Numeric vectors of one subject's sampling times and
#'   concentrations.
#' @param dose Dose, or `NULL`.
#' @param auc.method `"lin up/log down"` or `"linear"`.
#' @param min.points Minimum points in the terminal regression.
#' @param adj.r2.tolerance Tolerance on adjusted R-squared when preferring more points.
#' @return A one-row data frame of NCA parameters, with the terminal fit's
#'   intercept and first time for drawing it.
#'
#' @importFrom stats lm coef
#' @author Jared Andrews
#' @rdname INTERNAL_pk_nca
#' @keywords internal
.pk_nca <- function(time, conc, dose = NULL, auc.method = "lin up/log down", min.points = 3,
                    adj.r2.tolerance = 1e-4) {
    keep <- is.finite(time) & is.finite(conc)
    ord <- order(time[keep])
    t <- time[keep][ord]
    c <- conc[keep][ord]
    na_row <- data.frame(cmax = NA_real_, tmax = NA_real_, tlast = NA_real_, clast = NA_real_, auclast = NA_real_,
        lambda.z = NA_real_, half.life = NA_real_, r.squared.adj = NA_real_, lambda.z.points = NA_integer_,
        lambda.z.time.first = NA_real_, lambda.z.intercept = NA_real_, aucinf = NA_real_, cl.f = NA_real_,
        vz.f = NA_real_)
    if (length(t) < 2 || all(c <= 0)) {
        return(na_row)
    }

    out <- na_row
    out$cmax <- max(c)
    out$tmax <- t[which.max(c)]
    last <- max(which(c > 0))
    out$tlast <- t[last]
    out$clast <- c[last]

    seg <- seq_len(last - 1)
    dt <- diff(t[seq_len(last)])
    c1 <- c[seg]
    c2 <- c[seg + 1]
    lin <- dt * (c1 + c2) / 2
    if (identical(auc.method, "linear")) {
        out$auclast <- sum(lin)
    } else {
        logd <- c2 < c1 & c1 > 0 & c2 > 0
        logp <- ifelse(logd, dt * (c1 - c2) / (log(c1) - log(c2)), lin)
        out$auclast <- sum(logp)
    }

    post <- which(t > out$tmax & c > 0)
    if (length(post) >= min.points) {
        fits <- lapply(seq(min.points, length(post)), function(n) {
            idx <- utils::tail(post, n)
            y <- log(c[idx])
            fit <- stats::lm(y ~ t[idx])
            # Adjusted R-squared by hand: summary.lm() warns on an exact fit.
            r2 <- 1 - sum(stats::residuals(fit)^2) / sum((y - mean(y))^2)
            list(n = n, slope = unname(stats::coef(fit)[2]), intercept = unname(stats::coef(fit)[1]),
                adj = 1 - (1 - r2) * (n - 1) / (n - 2), first = t[idx[1]])
        })
        fits <- Filter(function(f) is.finite(f$slope) && f$slope < 0 && is.finite(f$adj), fits)
        if (length(fits)) {
            best <- max(vapply(fits, `[[`, 0, "adj"))
            ok <- Filter(function(f) f$adj >= best - adj.r2.tolerance, fits)
            chosen <- ok[[which.max(vapply(ok, `[[`, 0, "n"))]]
            out$lambda.z <- -chosen$slope
            out$half.life <- log(2) / out$lambda.z
            out$r.squared.adj <- chosen$adj
            out$lambda.z.points <- as.integer(chosen$n)
            out$lambda.z.time.first <- chosen$first
            out$lambda.z.intercept <- chosen$intercept
            out$aucinf <- out$auclast + out$clast / out$lambda.z
            if (!is.null(dose) && is.finite(dose)) {
                out$cl.f <- dose / out$aucinf
                out$vz.f <- dose / (out$lambda.z * out$aucinf)
            }
        }
    }
    out
}


#' Non-compartmental analysis per subject
#'
#' @param data The concentration-time data.
#' @param time,conc,subject Column names.
#' @param dose Dose column, or `NULL`.
#' @param group Group column, or `NULL`.
#' @param auc.method Passed to [.pk_nca()].
#' @return A data frame with one row per subject: `subject`, `group`, then the
#'   [.pk_nca()] parameters.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pk_nca_table
#' @keywords internal
.pk_nca_table <- function(data, time, conc, subject, dose = NULL, group = NULL, auc.method = "lin up/log down") {
    pieces <- split(data, as.character(data[[subject]]), drop = TRUE)
    rows <- lapply(names(pieces), function(s) {
        d <- pieces[[s]]
        dv <- if (!is.null(dose) && dose %in% names(d)) .as_number(d[[dose]][1]) else NULL
        nca <- .pk_nca(.as_number(d[[time]]), .as_number(d[[conc]]), dv, auc.method)
        cbind(data.frame(subject = s, group = if (!is.null(group)) as.character(d[[group]][1]) else "All",
            stringsAsFactors = FALSE), nca)
    })
    out <- do.call(rbind, rows)
    rownames(out) <- NULL
    out
}


#' Nominal sampling times for averaging across subjects
#'
#' Sampling times often differ slightly between subjects (0.25 h nominal taken
#' at 0.27 h), and subjects miss samples. Times that are mostly shared between
#' subjects are a schedule already and are used as they are. Otherwise times are
#' merged into clusters, closest first, and each sample takes its cluster's
#' median. Two clusters are merged only when no subject has a sample in both and
#' they are closer to each other than any of their samples is to the same subject's
#' nearest other sample.
#'
#' @param time Sampling times.
#' @param subject Subject ids.
#' @param shared The proportion of samples at a time another subject shares from
#'   which the times count as a schedule.
#' @return Nominal times, aligned with `time`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pk_nominal_time
#' @keywords internal
.pk_nominal_time <- function(time, subject, shared = 0.8) {
    at <- sort(unique(time))
    members <- lapply(split(as.character(subject), factor(time, levels = at)), unique)
    if (length(members) < 2 || length(unique(subject)) < 2 ||
        mean(lengths(members)[match(time, at)] > 1) >= shared) {
        return(time)
    }

    # Each sample's distance to its subject's nearest other sampling time, and
    # the smallest of them at each time.
    spacing <- stats::ave(time, as.character(subject), FUN = function(v) {
        u <- sort(unique(v))
        gap <- pmin(c(Inf, diff(u)), c(diff(u), Inf))
        gap[match(v, u)]
    })
    spacing <- as.vector(tapply(spacing, factor(time, levels = at), min))
    from <- at
    to <- at

    # Gaps between the neighbouring clusters that may be merged, `Inf` for the rest.
    between <- function(i) {
        gap <- from[i + 1] - to[i]
        ok <- gap < min(spacing[i], spacing[i + 1]) && !any(members[[i]] %in% members[[i + 1]])
        if (ok) gap else Inf
    }
    gaps <- vapply(seq_len(length(at) - 1), between, numeric(1))
    while (length(gaps) && any(is.finite(gaps))) {
        i <- which.min(gaps)
        to[i] <- to[i + 1]
        spacing[i] <- min(spacing[i], spacing[i + 1])
        members[[i]] <- c(members[[i]], members[[i + 1]])
        from <- from[-(i + 1)]
        to <- to[-(i + 1)]
        spacing <- spacing[-(i + 1)]
        members <- members[-(i + 1)]
        gaps <- gaps[-i]
        for (j in intersect(c(i - 1, i), seq_along(gaps))) gaps[j] <- between(j)
    }
    stats::ave(time, findInterval(time, from), FUN = stats::median)
}


# The interval choices of the group-mean display; the values are what
# pkConcentrationTime() accepts, the names what the module's selects display.
.pk_error_type_choices <- c(
    "Standard deviation (SD)" = "sd",
    "Standard error of the mean (SEM)" = "sem",
    "95% confidence interval" = "ci95"
)
.pk_ci_method_choices <- c("t distribution" = "t", "Normal approximation" = "normal")

# The interval controls, which apply only to the group-mean display.
.pk_error_inputs <- c("error.bar", "error.ribbon", "error.bar.type", "error.ribbon.opacity")


#' Group means and their intervals at each nominal time
#'
#' The frame [pkConcentrationTime()]'s mean mode hands [VizModules::linePlot()]:
#' each group's mean concentration at each nominal time, with the interval
#' [VizModules::error_bar_halfwidth()] gives around it as bound columns. A time
#' with one sample has no interval. Concentrations of zero (below the limit of
#' quantification, usually) count towards the means on either axis. On a log axis
#' a mean of zero is left out, and a lower bound at or below zero is raised to the
#' smallest concentration above it, so the bar runs to the foot of the axis
#' instead of stretching it towards zero.
#'
#' @param plotted The concentrations being plotted, with `.group`, `.nominal` and
#'   `.conc` columns.
#' @param type,ci.method The interval, as for [VizModules::error_bar_halfwidth()].
#' @param log.y Logical; whether the concentration axis is logarithmic.
#' @return A data frame with columns `group`, `time`, `mean`, `sd`, `n`,
#'   `halfwidth`, `lower` and `upper`, ordered by group and time.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pk_mean_summary
#' @keywords internal
.pk_mean_summary <- function(plotted, type = "sd", ci.method = "t", log.y = FALSE) {
    cells <- split(plotted, list(plotted$.group, plotted$.nominal), drop = TRUE)
    summ <- do.call(rbind, lapply(cells, function(d) {
        data.frame(
            group = d$.group[1], time = d$.nominal[1], mean = mean(d$.conc),
            sd = if (nrow(d) > 1) stats::sd(d$.conc) else NA_real_, n = nrow(d),
            halfwidth = VizModules::error_bar_halfwidth(d$.conc, type, ci.method),
            stringsAsFactors = FALSE
        )
    }))
    summ$lower <- summ$mean - summ$halfwidth
    summ$upper <- summ$mean + summ$halfwidth
    if (isTRUE(log.y)) {
        summ <- summ[summ$mean > 0, , drop = FALSE]
        positive <- plotted$.conc[plotted$.conc > 0]
        clip <- !is.na(summ$lower) & summ$lower <= 0
        if (length(positive)) summ$lower[clip] <- min(positive)
    }
    summ <- summ[order(summ$group, summ$time), , drop = FALSE]
    rownames(summ) <- NULL
    summ
}


#' Detect the columns of concentration-time data
#'
#' @param data The data frame.
#' @return A list with `subject`, `time`, `conc`, `dose`, `group` (column names or `""`).
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pk_columns
#' @keywords internal
.pk_columns <- function(data) {
    pick <- function(candidates, numeric = FALSE) {
        hit <- .detect_column(data, candidates, numeric = numeric)
        if (is.null(hit)) {
            idx <- match(tolower(candidates), tolower(names(data)))
            idx <- idx[!is.na(idx)]
            if (length(idx)) hit <- names(data)[idx[1]]
        }
        hit %||% ""
    }
    list(
        subject = pick(c("Subject", "ID", "USUBJID", "SUBJID", "Animal", "Individual")),
        time = pick(c("Time", "TIME", "TAD", "time_h", "Hour"), numeric = TRUE),
        conc = pick(c("conc", "Conc", "DV", "concentration", "CONC", "Concentration"), numeric = TRUE),
        dose = pick(c("Dose", "DOSE", "AMT", "dose_mg"), numeric = TRUE),
        group = pick(c("Treatment", "TRT", "ARM", "Group", "Cohort", "Formulation"))
    )
}


#' A select's value, or the first choice if it is not one
#'
#' @param value The input value.
#' @param choices The select's choices.
#' @return One of `choices`.
#'
#' @author Jared Andrews
#' @rdname INTERNAL_pk_choice
#' @keywords internal
.pk_choice <- function(value, choices) {
    if (isTRUE(value %in% choices)) value else unname(choices[1])
}
