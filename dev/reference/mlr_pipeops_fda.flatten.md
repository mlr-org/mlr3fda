# Flatten Functional Columns

Convert regular functional features (e.g. all individuals are observed
at the same time-points) to new columns, one for each input value to the
function. Regular functional columns must be observed on the same grid
during training and prediction.

For irregular functional columns, one column is created for each grid
point that occurs in the training data. Grid points at which a curve is
not observed yield `NA`, and grid points that only occur in the
prediction data are ignored.

## State

The `$state` is a named `list` with the `$state` elements inherited from
[`PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html),
as well as:

- `args` :: named [`list()`](https://rdrr.io/r/base/list.html)  
  The grid of each functional column. For irregular functional columns,
  these are all grid points that occur in the training data.

## Parameters

The parameters are the parameters inherited from
[`PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html).

## Naming

The new names generally append `_1`, `_2`, ... to the corresponding
column name. However this can lead to name clashes with existing
columns. This is solved as follows: If a column was called `"x"`, the
corresponding new columns will be called `"x_1"`, `"x_2"`, etc. In case
of duplicates, unique names are obtained using
[`make.unique()`](https://rdrr.io/r/base/make.unique.html).

## Super classes

[`mlr3pipelines::PipeOp`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html)
-\>
[`mlr3pipelines::PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html)
-\>
[`mlr3pipelines::PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html)
-\> `PipeOpFDAFlatten`

## Methods

### Public methods

- [`PipeOpFDAFlatten$new()`](#method-PipeOpFDAFlatten-initialize)

- [`PipeOpFDAFlatten$clone()`](#method-PipeOpFDAFlatten-clone)

Inherited methods

- [`mlr3pipelines::PipeOp$help()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-help)
- [`mlr3pipelines::PipeOp$predict()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-predict)
- [`mlr3pipelines::PipeOp$print()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-print)
- [`mlr3pipelines::PipeOp$train()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-train)

------------------------------------------------------------------------

### `PipeOpFDAFlatten$new()`

Initializes a new instance of this Class.

#### Usage

    PipeOpFDAFlatten$new(id = "fda.flatten", param_vals = list())

#### Arguments

- `id`:

  (`character(1)`)  
  Identifier of resulting object, default `"fda.flatten"`.

- `param_vals`:

  (named [`list()`](https://rdrr.io/r/base/list.html))  
  List of hyperparameter settings, overwriting the hyperparameter
  settings that would otherwise be set during construction. Default
  [`list()`](https://rdrr.io/r/base/list.html).

------------------------------------------------------------------------

### `PipeOpFDAFlatten$clone()`

The objects of this class are cloneable with this method.

#### Usage

    PipeOpFDAFlatten$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
task = tsk("fuel")
pop = po("fda.flatten")
task_flat = pop$train(list(task))[[1L]]
```
