# Phoneme Classification Task

The task contains a single functional covariate and 5 equally big
classes (aa, ao, dcl, iy, sh). The aim is to predict the class of the
phoneme from the functional feature, which is a log-periodogram.  
This is a subset of the full dataset, which is contained in the package
`fda.usc`.

## Format

[R6::R6Class](https://r6.r-lib.org/reference/R6Class.html) inheriting
from
[mlr3::TaskClassif](https://mlr3.mlr-org.com/reference/TaskClassif.html).

## Dictionary

This [mlr3::Task](https://mlr3.mlr-org.com/reference/Task.html) can be
instantiated via the
[dictionary](https://mlr3misc.mlr-org.com/reference/Dictionary.html)
[mlr3::mlr_tasks](https://mlr3.mlr-org.com/reference/mlr_tasks.html) or
with the associated sugar function
[`mlr3::tsk()`](https://mlr3.mlr-org.com/reference/mlr_sugar.html):

    mlr_tasks$get("phoneme")
    tsk("phoneme")

## Meta Information

- Task type: “classif”

- Dimensions: 250x2

- Properties: “multiclass”

- Has Missings: `FALSE`

- Target: “class”

- Features: “X”

## References

Ferraty F, Vieu P (2003). “Curves discrimination: a nonparametric
functional approach.” *Computational Statistics & Data Analysis*,
**44**(1-2), 161–173.
[doi:10.1016/S0167-9473(03)00032-X](https://doi.org/10.1016/S0167-9473%2803%2900032-X)
.

## See also

- Chapter in the [mlr3book](https://mlr3book.mlr-org.com/):
  <https://mlr3book.mlr-org.com/chapters/chapter2/data_and_basic_modeling.html>

- Package [mlr3data](https://CRAN.R-project.org/package=mlr3data) for
  more toy tasks.

- Package [mlr3oml](https://CRAN.R-project.org/package=mlr3oml) for
  downloading tasks from <https://www.openml.org>.

- Package [mlr3viz](https://CRAN.R-project.org/package=mlr3viz) for some
  generic visualizations.

- [Dictionary](https://mlr3misc.mlr-org.com/reference/Dictionary.html)
  of [Tasks](https://mlr3.mlr-org.com/reference/Task.html):
  [mlr3::mlr_tasks](https://mlr3.mlr-org.com/reference/mlr_tasks.html)

- `as.data.table(mlr_tasks)` for a table of available
  [Tasks](https://mlr3.mlr-org.com/reference/Task.html) in the running
  session (depending on the loaded packages).

- [mlr3fselect](https://CRAN.R-project.org/package=mlr3fselect) and
  [mlr3filters](https://CRAN.R-project.org/package=mlr3filters) for
  feature selection and feature filtering.

- Extension packages for additional task types:

  - Unsupervised clustering:
    [mlr3cluster](https://CRAN.R-project.org/package=mlr3cluster)

  - Probabilistic supervised regression and survival analysis:
    <https://mlr3proba.mlr-org.com/>.

Other Task:
[`mlr_tasks_dti`](https://mlr3fda.mlr-org.com/dev/reference/mlr_tasks_dti.md),
[`mlr_tasks_fuel`](https://mlr3fda.mlr-org.com/dev/reference/mlr_tasks_fuel.md)
