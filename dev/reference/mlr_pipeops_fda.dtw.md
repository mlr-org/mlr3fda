# Dynamic Time Warping Distance Features

This `PipeOp` extracts the dynamic time warping (DTW) distances between
each curve and a set of reference curves. DTW compares two curves after
locally stretching and compressing their grids, so that curves with a
similar shape have a small distance even if their features are shifted
(Sakoe and Chiba, 1978).

The reference curves are drawn at random from the training data and are
reused during prediction. Set a seed (e.g. via
[`set.seed()`](https://rdrr.io/r/base/Random.html)) before training for
reproducible results.

The distance is the square root of the summed squared differences along
the optimal warping path. The curves are not standardized, so
differences in level and scale contribute to the distance. Curves with
missing values are never used as reference curves and get `NA`.

To apply this `PipeOp` to irregular data, convert it to a regular grid
first using
[`PipeOpFDAInterpol`](https://mlr3fda.mlr-org.com/dev/reference/mlr_pipeops_fda.interpol.md).

## State

The `$state` is a named `list` with the `$state` elements inherited from
[`PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html),
as well as:

- `refs` :: named [`list()`](https://rdrr.io/r/base/list.html)  
  The reference curves for each functional column.

- `window` :: `numeric(1)`  
  The value of the `window` parameter during training.

## Parameters

The parameters are the parameters inherited from
[`PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html),
as well as the following parameters:

- `n_refs` :: `integer(1)`  
  The number of reference curves to draw for each functional column. If
  there are fewer curves in the training data, or if set to `Inf`, all
  of them are used. Initial value is `10`.

- `window` :: `numeric(1)`  
  The size of the warping window as a proportion of the number of grid
  points. Grid points are only matched if their positions differ by at
  most this size, rounded down. A value of `0` yields the Euclidean
  distance. Initial value is `0.05`.

## Naming

The new names generally append a `_dtw_{number}` to the corresponding
column name. If a column was called `"x"` and there are three reference
curves, the corresponding new columns will be called
`"x_dtw_1", "x_dtw_2", "x_dtw_3"`.

## References

Sakoe H, Chiba S (1978). “Dynamic programming algorithm optimization for
spoken word recognition.” *IEEE Transactions on Acoustics, Speech, and
Signal Processing*, **26**(1), 43–49.
[doi:10.1109/TASSP.1978.1163055](https://doi.org/10.1109/TASSP.1978.1163055)
.

## Super classes

[`mlr3pipelines::PipeOp`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html)
-\>
[`mlr3pipelines::PipeOpTaskPreproc`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreproc.html)
-\>
[`mlr3pipelines::PipeOpTaskPreprocSimple`](https://mlr3pipelines.mlr-org.com/reference/PipeOpTaskPreprocSimple.html)
-\> `PipeOpFDADtw`

## Methods

### Public methods

- [`PipeOpFDADtw$new()`](#method-PipeOpFDADtw-initialize)

- [`PipeOpFDADtw$clone()`](#method-PipeOpFDADtw-clone)

Inherited methods

- [`mlr3pipelines::PipeOp$help()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-help)
- [`mlr3pipelines::PipeOp$predict()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-predict)
- [`mlr3pipelines::PipeOp$print()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-print)
- [`mlr3pipelines::PipeOp$train()`](https://mlr3pipelines.mlr-org.com/reference/PipeOp.html#method-train)

------------------------------------------------------------------------

### `PipeOpFDADtw$new()`

Initializes a new instance of this Class.

#### Usage

    PipeOpFDADtw$new(id = "fda.dtw", param_vals = list())

#### Arguments

- `id`:

  (`character(1)`)  
  Identifier of resulting object, default `"fda.dtw"`.

- `param_vals`:

  (named [`list()`](https://rdrr.io/r/base/list.html))  
  List of hyperparameter settings, overwriting the hyperparameter
  settings that would otherwise be set during construction. Default
  [`list()`](https://rdrr.io/r/base/list.html).

------------------------------------------------------------------------

### `PipeOpFDADtw$clone()`

The objects of this class are cloneable with this method.

#### Usage

    PipeOpFDADtw$clone(deep = FALSE)

#### Arguments

- `deep`:

  Whether to make a deep clone.

## Examples

``` r
task = tsk("fuel")
po_dtw = po("fda.dtw", n_refs = 3)
task_dtw = po_dtw$train(list(task))[[1L]]
task_dtw$data()
#>       heatan    h2o NIR_dtw_1 NIR_dtw_2 NIR_dtw_3 UVVIS_dtw_1 UVVIS_dtw_2
#>        <num>  <num>     <num>     <num>     <num>       <num>       <num>
#>   1: 26.7810 2.3000 6.4064899  8.318906 7.7800923   11.467796   11.843396
#>   2: 27.4720 3.0000 5.5764472  7.434033 6.6280564   10.457923    8.803671
#>   3: 23.8400 2.0002 1.0527655  1.110976 0.6712279    4.183105    2.324686
#>   4: 18.1680 1.8500 1.1797055  1.438815 0.6845009    6.276583    4.701128
#>   5: 17.5170 2.3898 1.7652852  2.774112 1.7335173    9.499340    7.937818
#>  ---                                                                     
#> 125: 23.8340 2.1100 1.4809659  2.955256 1.9771354    7.207981    5.840080
#> 126: 11.8050 1.6200 6.0219236  4.689318 4.4632888   11.525707   10.349363
#> 127:  8.8315 1.4200 7.5924905  6.197859 6.0317787   12.872657   11.807052
#> 128: 11.3450 1.4800 2.1559709  3.627266 2.7268434    6.086470    6.644801
#> 129: 28.9940 2.5000 0.7144865  2.570792 2.0988503    8.133654    6.352381
#>      UVVIS_dtw_3
#>            <num>
#>   1:   10.704002
#>   2:   10.862526
#>   3:    4.498390
#>   4:    6.699663
#>   5:    9.934389
#>  ---            
#> 125:    7.684003
#> 126:   12.073700
#> 127:   13.449219
#> 128:    5.349296
#> 129:    8.495711
```
