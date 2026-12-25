# Pharmacology and Plate Assays

This guide follows a compound through the usual assays, from a plate
screen to dose-response, enzyme kinetics and pharmacokinetics.

| Assay            | Module                | Takes                             |
|------------------|-----------------------|-----------------------------------|
| Plate screen     | `plateHeatmap`        | One row per well                  |
| Dose-response    | `doseResponse`        | One row per dose or per replicate |
| Enzyme kinetics  | `michaelisMenten`     | Observations with a fitted curve  |
| Pharmacokinetics | `pkConcentrationTime` | One row per sample                |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/pharmacology.html)
of this vignette. `doseResponse` runs only in a Shiny app.

## Plate reader output

Plate readers often export a grid with the plate’s rows and columns. The
module takes a long table, one row per well, which a few lines make from
a grid:

``` r

grid <- matrix(
    round(rnorm(96, 5000, 400)),
    nrow = 8, dimnames = list(LETTERS[1:8], 1:12)
)

wells <- data.frame(
    well = paste0(rownames(grid)[row(grid)], colnames(grid)[col(grid)]),
    signal = as.vector(grid)
)
head(wells, 3)
#>   well signal
#> 1   A1   4440
#> 2   B1   5102
#> 3   C1   4025
```

Then add a plate column if there are several, and a column that marks
the control wells. `example_plate` is a simulated screen on two 384-well
plates:

``` r

library(sciVizModules)
data(example_plate)
head(example_plate, 3)
#>      plate well     type compound signal
#> 1 Plate_01  A01   sample CMP-0001   7878
#> 2 Plate_01  A02 negative     DMSO   8248
#> 3 Plate_01  A03   sample CMP-0002   8722
```

``` r

plateHeatmap(example_plate,
    well = "well", value = "signal", plate = "plate",
    control = "type", positive = "positive", negative = "negative",
    normalise = "percent.inhibition"
)
```

Each plate’s title gives its Z’-factor, from the control wells. The
first plate has a strong edge effect. `normalise = "bscore"` removes row
and column effects like this one, and `marginals = TRUE` shows them:

``` r

plateHeatmap(example_plate,
    well = "well", value = "signal", plate = "plate",
    control = "type", positive = "positive", negative = "negative",
    normalise = "bscore", marginals = TRUE
)
```

``` r

plate_defaults <- list(normalise = "percent.inhibition")

if (interactive()) {
    plateHeatmapApp(list(Screen = example_plate), defaults = plate_defaults)
}
```

## Dose-response

The module needs a dose column and a response column, and fits a
four-parameter log-logistic curve with the drc package. The dose is
drawn on a log10 axis.

``` r

data(dose_response)
head(dose_response, 3)
#>   dose_uM rep1_response_pct rep2_response_pct rep3_response_pct
#> 1     0.1                99               100                98
#> 2     0.3                98                97                99
#> 3     1.0                95                94                96
#>   mean_response_pct sd_response_pct
#> 1                99               1
#> 2                98               1
#> 3                95               1
```

This table has the replicates in columns. To fit the curve to every
replicate rather than to their mean, stack them:

``` r

reps <- c("rep1_response_pct", "rep2_response_pct", "rep3_response_pct")
dose_long <- data.frame(
    dose_uM = rep(dose_response$dose_uM, times = length(reps)),
    response = unlist(dose_response[reps], use.names = FALSE),
    replicate = rep(c("1", "2", "3"), each = nrow(dose_response))
)

if (interactive()) {
    doseResponseApp(list(Mean = dose_response))
    doseResponseApp(list(Replicates = dose_long))
}
```

A vehicle control at a dose of zero has no place on a log axis.
Normalise to it and leave it out of the table.

## Enzyme kinetics

`michaelisMenten` draws a model you have fitted, so it takes three
pieces: the observations, the fitted curve over a fine grid, and the fit
itself for its constants.

``` r

data(mm_kinetics)
fit <- nls(v ~ Vm * S / (K + S),
    data = mm_kinetics, start = list(K = 0.5, Vm = 0.005)
)
coef(fit)
#>           K          Vm 
#> 0.439802073 0.005425234

curve <- data.frame(S = seq(0, max(mm_kinetics$S), length.out = 100))
curve$v <- predict(fit, newdata = curve)
```

``` r

michaelisMentenPlot(mm_kinetics, curve, x = "S", y = "v")
```

![](pharmacology_files/figure-html/mm-1.png)

[`michaelisMentenPlot()`](https://j-andrews7.github.io/sciVizModules/reference/michaelisMentenPlot.md)
returns a ggplot. The module makes it interactive, and adds K and Vmax
from the fit given as `stats`:

``` r

if (interactive()) michaelisMentenApp(mm_kinetics, model = curve, stats = fit)
```

## Pharmacokinetics

The module takes a table of concentrations with a subject, time and
concentration column, and optionally a dose and treatment group. It
recognises NONMEM-style names (`ID`, `TIME`, `DV`, `AMT`) as well as
plain ones. In a NONMEM dataset, keep only the observation rows
(`EVID == 0`), and carry each subject’s dose onto them.

``` r

pkConcentrationTime(datasets::Theoph,
    time = "Time", conc = "conc", subject = "Subject", dose = "Dose",
    log.y = TRUE, show.lambda = TRUE
)
```

It computes each subject’s non-compartmental parameters, by the rules
PKNCA uses by default:

``` r

pk <- pkConcentrationTime(datasets::Theoph,
    time = "Time", conc = "conc", subject = "Subject", dose = "Dose"
)
head(attr(pk, "table"), 3)
#>   subject group  cmax tmax tlast clast   auclast   lambda.z half.life
#> 1       1   All 10.50 1.12 24.37  3.28 147.23475 0.04845700 14.304378
#> 2      10   All 10.21 3.55 23.70  2.42 135.57607 0.07495982  9.246916
#> 3      11   All  8.00 0.98 24.08  0.86  77.89347 0.09545856  7.261237
#>   r.squared.adj lambda.z.points lambda.z.time.first    aucinf       cl.f
#> 1     0.9999995               3                9.05 214.92363 0.01870432
#> 2     0.9990174               3                9.38 167.86003 0.03276539
#> 3     0.9999965               3                9.03  86.90262 0.05661510
#>        vz.f
#> 1 0.3859983
#> 2 0.4371061
#> 3 0.5930856
```

The dashed lines in the figure are the terminal fits that the half-lives
come from. Check that each covers the terminal phase before using its
half-life.

``` r

pk_defaults <- list(log.y = TRUE, show.lambda = TRUE)

if (interactive()) {
    pkConcentrationTimeApp(
        list(Theophylline = as.data.frame(datasets::Theoph)),
        defaults = pk_defaults
    )
}
```

## One app for the assays

Each module has its own `id`, and `*InputsUI()` and `*Server()` share
one `defaults` list. The input function of `michaelisMenten` takes the
observations, and its server takes all three pieces:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}
kinetics <- list(data = mm_kinetics, model = curve, stats = fit)

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Compound profile"),
    tabsetPanel(
        module_tab("Screen",
            plateHeatmapInputsUI("plate", example_plate, defaults = plate_defaults),
            plateHeatmapOutputUI("plate")
        ),
        module_tab("Dose-response",
            doseResponseInputsUI("dose", dose_long),
            doseResponseOutputUI("dose")
        ),
        module_tab("Kinetics",
            michaelisMentenInputsUI("mm", mm_kinetics),
            michaelisMentenOutputUI("mm")
        )
    )
)

server <- function(input, output, session) {
    plateHeatmapServer("plate", reactive(example_plate), defaults = plate_defaults)
    doseResponseServer("dose", reactive(dose_long))
    michaelisMentenServer("mm", reactive(kinetics))
}

if (interactive()) shinyApp(ui, server)
```
