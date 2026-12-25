# Survival, Risk Models and Biomarkers

The clinical modules take the patient-level table, one row per subject,
and fit the statistics themselves. There is no model object to prepare.

| Module | Columns needed | Shows |
|----|----|----|
| `survivalCurve` | follow-up time, event status, optional group | Kaplan-Meier curves |
| `forestPlot` | outcome and covariates | Hazard ratios, odds ratios or coefficients |
| `rocCurve` | binary outcome, one or more numeric markers | ROC curves with their AUC |

The figures below are drawn in the [online
version](https://j-andrews7.github.io/sciVizModules/articles/clinical.html)
of this vignette.

## Preparing the table

``` r

library(sciVizModules)
data(survival_lung)
head(survival_lung, 3)
#>   time status age  sex      ph.ecog
#> 1  306      2  74 Male  Symptomatic
#> 2  455      2  68 Male Asymptomatic
#> 3 1010      1  56 Male Asymptomatic
```

- **Time** is numeric, from the start of follow-up to the event or
  censoring. Work it out from dates first:
  `as.numeric(last_contact - diagnosis)`.
- **Status** follows
  [`survival::Surv()`](https://rdrr.io/pkg/survival/man/Surv.html): 0
  and 1, or 1 and 2, with the higher value the event.
- **Groups and categorical covariates** should be factors. The first
  level is the reference in the forest plot, so set it with
  [`relevel()`](https://rdrr.io/r/stats/relevel.html).

## Survival curves

``` r

survivalCurve(survival_lung,
    time = "time", status = "status", group.by = "sex",
    risk.table = TRUE, surv.median.line = "hv"
)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

The p-value is the log-rank test across all the groups. With three or
more groups, `pairwise` also compares each pair, with p-values adjusted
for the number of comparisons:

``` r

fig <- survivalCurve(survival_lung,
    time = "time", status = "status", group.by = "ph.ecog", pairwise = TRUE
)
attr(fig, "pairwise")[, c("group1", "group2", "n1", "n2", "p.adj", "hr")]
#>         group1      group2  n1  n2        p.adj       hr
#> 1 Asymptomatic Symptomatic  63 113 0.1259818981 1.443870
#> 2 Asymptomatic In bed <50%  63  50 0.0002651444 2.453994
#> 3 Asymptomatic In bed >50%  63   1 0.0648428617 8.488960
#> 4  Symptomatic In bed <50% 113  50 0.0184190743 1.713596
#> 5  Symptomatic In bed >50% 113   1 0.0648428617 7.559676
#> 6  In bed <50% In bed >50%  50   1 0.2650263152 2.998818
```

Check the group sizes before reading the p-values. The “In bed \>50%”
group here is a single patient.
[`vignette("quick-start")`](https://j-andrews7.github.io/sciVizModules/articles/quick-start.md)
covers the pairwise tests in more detail.

``` r

km_defaults <- list(
    time = "time", status = "status", group.by = "sex",
    risk.table = TRUE, surv.median.line = "hv"
)

if (interactive()) {
    survivalCurveApp(list(Lung = survival_lung), defaults = km_defaults)
}
```

## Regression models

[`forestPlot()`](https://j-andrews7.github.io/sciVizModules/reference/forestPlot.md)
fits a Cox, logistic or linear model and draws its estimates. The
Kaplan-Meier curves above compare the sexes without allowing for
anything else. This model adjusts for age and performance status:

``` r

forestPlot(survival_lung,
    model = "cox", time = "time", status = "status",
    covariates = c("age", "sex", "ph.ecog")
)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

For a binary or continuous outcome, name it with `outcome`:

``` r

data(example_biomarkers)
head(example_biomarkers, 3)
#>     id disease marker_strong marker_moderate marker_weak age  sex
#> 1 P001 Disease         18.76            41.6        0.94  62 Male
#> 2 P002 Healthy          3.64            43.8        0.82  33 Male
#> 3 P003 Healthy          9.16            54.3        1.23  66 Male
```

``` r

forestPlot(example_biomarkers,
    model = "logistic", outcome = "disease",
    covariates = c("marker_strong", "age", "sex")
)
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
#> Warning in .local(x, ...): No method asJSON S3 class: formula
```

Set `multivariable = FALSE` to fit a separate model for each covariate.
The estimates for numeric covariates are per unit, so rescale a column
(age in decades, say) if that makes a clearer comparison.

``` r

cox_defaults <- list(
    model = "cox", time = "time", status = "status",
    covariates = c("age", "sex", "ph.ecog")
)

if (interactive()) {
    forestPlotApp(list(Lung = survival_lung), defaults = cox_defaults)
}
```

## Diagnostic markers

[`rocCurve()`](https://j-andrews7.github.io/sciVizModules/reference/rocCurve.md)
compares markers for one binary outcome. Name the level that counts as a
case with `positive`:

``` r

rocCurve(example_biomarkers,
    response = "disease", positive = "Disease",
    predictors = c("marker_strong", "marker_moderate", "marker_weak")
) |>
    plotly::layout(legend = list(orientation = "h", y = -0.2))
```

The AUCs and the cut-off that maximises Youden’s J are attached to the
figure:

``` r

roc <- rocCurve(example_biomarkers,
    response = "disease", positive = "Disease",
    predictors = c("marker_strong", "marker_weak")
)
attr(roc, "table")
#>       predictor       auc  ci.lower  ci.upper direction youden.threshold
#> 1 marker_strong 0.9315833 0.9013040 0.9618626         <            8.150
#> 2   marker_weak 0.6162096 0.5518363 0.6805830         <            0.975
#>   sensitivity specificity cases controls
#> 1   0.8943089   0.8587571   123      177
#> 2   0.6829268   0.5141243   123      177
```

A cut-off chosen and evaluated on the same patients looks better than it
will on new ones. Confirm it in a separate cohort.

The confidence intervals need the pROC package. To assess a model rather
than a single marker, add its predicted probabilities to the table as a
column and use that as a predictor.

``` r

roc_defaults <- list(
    response = "disease", positive = "Disease",
    predictors = c("marker_strong", "marker_moderate", "marker_weak")
)

if (interactive()) {
    rocCurveApp(list(Biomarkers = example_biomarkers), defaults = roc_defaults)
}
```

## One app for the cohort

Here one filtered table feeds both modules, so restricting it to a
subgroup refits the curves and the model together.
[`dataFilterUI()`](https://j-andrews7.github.io/VizModules/reference/dataFilterUI.html)
and
[`dataFilterServer()`](https://j-andrews7.github.io/VizModules/reference/dataFilterServer.html)
come from VizModules, which loads with this package:

``` r

module_tab <- function(title, inputs, output) {
    tabPanel(title, sidebarLayout(sidebarPanel(inputs), mainPanel(output)))
}

ui <- fluidPage(
    shinyjs::useShinyjs(),
    titlePanel("Lung cancer survival"),
    tabsetPanel(
        module_tab("Kaplan-Meier",
            survivalCurveInputsUI("km", survival_lung, defaults = km_defaults),
            survivalCurveOutputUI("km")
        ),
        module_tab("Cox model",
            forestPlotInputsUI("cox", survival_lung, defaults = cox_defaults),
            forestPlotOutputUI("cox")
        )
    ),
    dataFilterUI("filter")
)

server <- function(input, output, session) {
    patients <- dataFilterServer("filter", reactive(survival_lung))
    survivalCurveServer("km", patients, defaults = km_defaults)
    forestPlotServer("cox", patients, defaults = cox_defaults)
}

if (interactive()) shinyApp(ui, server)
```
