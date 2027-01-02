# Smoke tests for the dose-response and Michaelis-Menten modules.
#
# The pure default helpers are covered in test-pharma-helpers.R; these exercise
# the public trio and the `*App()` factory. Anything needing the drc engine is
# skipped when that Suggested package is unavailable.

test_that("all dose-response and Michaelis-Menten functions are exported", {
    for (m in c("doseResponse", "michaelisMenten")) {
        for (suffix in c("InputsUI", "OutputUI", "Server", "App")) {
            expect_true(paste0(m, suffix) %in% getNamespaceExports("sciVizModules"), info = paste0(m, suffix))
        }
    }
    expect_true("michaelisMentenPlot" %in% getNamespaceExports("sciVizModules"))
})

test_that("OutputUI builds a container and honours resizable", {
    for (m in c("doseResponse", "michaelisMenten")) {
        out_fn <- get(paste0(m, "OutputUI"))
        expect_true("resizable" %in% names(formals(out_fn)), info = m)
        ui <- out_fn("test", resizable = FALSE)
        expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list", "shiny.tag.function")))
    }
})

test_that("doseResponseInputsUI builds from the bundled dose_response data", {
    data(dose_response, package = "sciVizModules")
    ui <- doseResponseInputsUI("dr", dose_response)
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list")))

    # The wrapped scatter module's mapping controls should be present.
    html <- as.character(ui)
    expect_true(grepl("dr-x.by", html, fixed = TRUE))
    expect_true(grepl("dr-y.by", html, fixed = TRUE))
})

test_that("doseResponseServer hides the tabs a single curve has no use for, plus the caller's", {
    data(dose_response, package = "sciVizModules")
    captured <- NULL
    local_mocked_bindings(
        dittoViz_scatterPlotServer = function(id, data, hide.inputs, hide.tabs, defaults, fig.fn) {
            captured <<- list(hide.tabs = hide.tabs, defaults = defaults, fig.fn = fig.fn)
        }
    )
    shiny::testServer(doseResponseServer, args = list(
        data = shiny::reactive(dose_response), hide.tabs = "Legend"
    ), expr = {
        session$setInputs(reset = 1)
        expect_false(session$isClosed())
    })
    expect_identical(captured$fig.fn, .dose_response_layers)
    # The switch is this module's own; the scatter module has no such input.
    expect_false("log.dose" %in% names(captured$defaults))
    # Marginals of the doses say nothing: they are the design, not a result.
    expect_true(all(c("Trajectory", "Marginals", "Legend") %in% captured$hide.tabs))
})

test_that("the dose-response axes and model follow a dataset with other column names", {
    data(dose_response, package = "sciVizModules")
    other <- data.frame(`Dose (uM)` = c(1, 10, 100), Viability = c(90, 50, 10), check.names = FALSE)
    seen <- NULL
    supplied <- shiny::reactiveVal(dose_response)
    local_mocked_bindings(dittoViz_scatterPlotServer = function(id, data, ..., defaults) seen <<- defaults)
    shiny::testServer(function(input, output, session) doseResponseServer("dr", supplied), {
        session$flushReact()
        first <- seen$x.by()
        expect_true(first %in% names(dose_response))
        expect_match(seen$custom.models$model1$formula, first, fixed = TRUE)

        supplied(other)
        session$flushReact()
        expect_identical(c(seen$x.by(), seen$y.by()), c("Dose (uM)", "Viability"))
        sent <- list()
        local_mocked_bindings(updateMultiDynamicInput = function(session, inputId, elements, ...) {
            sent[[inputId]] <<- elements
        })
        session$setInputs(`dr-reset` = 1)
        expect_identical(sent$custom.models$model1$formula, "Viability ~ `Dose (uM)`")
    })
})

test_that("michaelisMentenInputsUI builds from the bundled kinetics data", {
    data(mm_kinetics, package = "sciVizModules")
    ui <- michaelisMentenInputsUI("mm", mm_kinetics)
    expect_true(inherits(ui, c("shiny.tag", "shiny.tag.list")))

    html <- as.character(ui)
    for (key in c("mm-x", "mm-y", "mm-linetype")) {
        expect_true(grepl(key, html, fixed = TRUE), info = key)
    }
})

test_that("michaelisMentenPlot() builds a ggplot from the bundled data", {
    # The standalone plot function stays Shiny-free and returns a ggplot; the
    # module converts it with ggplotly() and annotates it with the fit.
    data(mm_kinetics, package = "sciVizModules")
    data(mm_kinetics_line, package = "sciVizModules")

    gg <- michaelisMentenPlot(data = mm_kinetics, model = mm_kinetics_line)
    expect_s3_class(gg, "ggplot")
})

test_that("michaelisMentenPlot() validates its two data frames", {
    data(mm_kinetics, package = "sciVizModules")
    expect_error(michaelisMentenPlot(data = "not a frame", model = mm_kinetics))
    expect_error(michaelisMentenPlot(data = mm_kinetics, model = mm_kinetics, x = "nope"))
})

test_that("the drc model backend is registered at load", {
    # .onLoad() registers it so the wrapped scatter module can fit a
    # dose-response curve. drc itself is only reached inside the backend's
    # fit(), so registration does not depend on it being installed.
    backends <- VizModules::list_model_backends()
    expect_true("drm" %in% c(as.character(backends), names(backends)))
})

test_that("*App() factories return a shiny app object", {
    app <- doseResponseApp()
    expect_s3_class(app, "shiny.appobj")

    app2 <- michaelisMentenApp()
    expect_s3_class(app2, "shiny.appobj")
})

test_that("michaelisMenten applies the Plotly tab's shape styling", {
    data(mm_kinetics, package = "sciVizModules")
    data(mm_kinetics_line, package = "sciVizModules")

    shiny::testServer(
        michaelisMentenServer,
        args = list(data = shiny::reactive(list(data = mm_kinetics, model = mm_kinetics_line))),
        expr = {
            do.call(session$setInputs, c(
                list(auto.update = TRUE, x = "S", y = "v", download.format = "png"),
                test_axes_inputs(), test_shape_inputs()
            ))
            newshape <- plotly::plotly_build(generate_michaelisMentenPlot())$x$layout$newshape
            expect_identical(newshape$fillcolor, "#FF0000")
            expect_identical(newshape$line$color, "#00FF00")
            expect_identical(newshape$line$dash, "dash")
            expect_identical(newshape$opacity, 0.5)
        }
    )
})
