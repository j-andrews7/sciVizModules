# Reset, over every module in the gallery: it restores each control, and it
# leaves the session running whatever the data are.

.reset_modules <- function() {
    Filter(function(entry) !length(.sci_showcase_missing(entry)), .sci_module_showcase())
}

# Controls Reset does not send an update to: rows of a repeating input, which are
# rebuilt whole, and an order the VizModules bar and box plots keep on the server.
.reset_exempt <- c("auto.update", "download.format", "x.order")

.reset_misses <- function(entry) {
    data <- .sci_example_dataset(entry$dataset)
    inputs_ui <- get(paste0(entry$module, "InputsUI"), envir = asNamespace("sciVizModules"))
    # The Michaelis-Menten inputs are built from the measurements, not the bundle.
    ui_data <- if (identical(entry$module, "michaelisMenten")) Filter(is.data.frame, data)[[1]] else data
    ui <- ui_initial_values(suppressWarnings(inputs_ui("m", ui_data, defaults = entry$defaults)), "m-")

    session <- shiny::MockShinySession$new()
    sent <- character(0)
    record <- list(
        sendInputMessage = function(inputId, message) sent <<- c(sent, inputId),
        sendCustomMessage = function(type, message) sent <<- c(sent, unlist(message))
    )
    for (name in names(record)) {
        unlockBinding(name, session)
        assign(name, record[[name]], envir = session)
    }
    values <- ui$values[setdiff(names(ui$values), "auto.update")]
    args <- c(list(id = "m", data = shiny::reactive(data)), if (length(entry$defaults)) list(defaults = entry$defaults))
    open <- FALSE
    suppressWarnings(shiny::testServer(entry$server_fn, args = args, session = session, {
        do.call(session$setInputs, c(list(auto.update = TRUE), values))
        session$flushReact()
        sent <<- character(0)
        session$setInputs(reset = 1)
        session$flushReact()
        open <<- !session$isClosed()
    }))
    if (!open) {
        return("the session closed")
    }
    controls <- setdiff(grep("__ROWIDX__", ui$controls, value = TRUE, invert = TRUE), .reset_exempt)
    setdiff(controls, sub("^#?m-", "", sent))
}

# The data turn into something the module cannot use, then Reset is pressed. An
# error in an observer closes the session, so one still open came through both.
.survives <- function(entry, bad) {
    supplied <- shiny::reactiveVal(.sci_example_dataset(entry$dataset))
    args <- c(list(id = "m", data = supplied), if (length(entry$defaults)) list(defaults = entry$defaults))
    open <- FALSE
    try(suppressWarnings(shiny::testServer(entry$server_fn, args = args, {
        session$setInputs(auto.update = TRUE)
        session$flushReact()
        supplied(bad)
        session$flushReact()
        session$setInputs(reset = 1)
        session$flushReact()
        open <<- !session$isClosed()
    })), silent = TRUE)
    open
}

# A few minutes over every module, so it is left out where check time is limited.
.each_module <- function(part, check, of = 4) {
    skip_on_cran()
    skip_on_bioc()
    modules <- .reset_modules()
    for (entry in modules[seq_along(modules) %% of == part - 1]) check(entry)
}

.expect_reset <- function(entry) expect_identical(.reset_misses(entry), character(0), info = entry$module)

.expect_survives <- function(entry) {
    expect_true(.survives(entry, data.frame(a = 1:3, b = letters[1:3])), info = paste(entry$module, "wrong data"))
    data <- .sci_example_dataset(entry$dataset)
    if (is.data.frame(data)) {
        # As the gallery's table filter hands it over when nothing matches.
        data[] <- lapply(data, function(x) if (is.character(x)) factor(x) else x)
        expect_true(.survives(entry, droplevels(data[0, , drop = FALSE])), info = paste(entry$module, "no rows"))
    }
}

test_that("Reset restores every control, part 1", .each_module(1, .expect_reset))
test_that("Reset restores every control, part 2", .each_module(2, .expect_reset))
test_that("Reset restores every control, part 3", .each_module(3, .expect_reset))
test_that("Reset restores every control, part 4", .each_module(4, .expect_reset))

test_that("unusable data and Reset leave the session running, part 1", .each_module(1, .expect_survives))
test_that("unusable data and Reset leave the session running, part 2", .each_module(2, .expect_survives))
test_that("unusable data and Reset leave the session running, part 3", .each_module(3, .expect_survives))
test_that("unusable data and Reset leave the session running, part 4", .each_module(4, .expect_survives))
