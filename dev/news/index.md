# Changelog

## mlr3fda (development version)

- feat: Regular functional columns in new data are now converted to
  irregular if the column was irregular during training, e.g. in
  `$predict_newdata()`.
- fix: `PipeOpFDABsignal` now errors if the range of the grid differs
  between training and prediction, since the features are integrals over
  this range.
- fix: `PipeOpFDADerive`, `PipeOpFDAScaleRange`, `PipeOpFDASmooth`, and
  `PipeOpFDAZoom` now always return irregular functional columns as
  irregular, so prediction no longer errors if all curves in the
  prediction data share the same grid, e.g. for a single curve.
- fix: `PipeOpFDAFlatten`, `PipeOpFDAFourier`, and `PipeOpFDAWavelets`
  now error if the grid of a regular functional column differs between
  training and prediction, instead of silently returning features for a
  different grid.
- fix: `PipeOpFDAFlatten` now creates the columns for irregular
  functional columns from the grid points in the training data, instead
  of from those in the prediction data, which resulted in errors or
  misaligned features.
- fix: `PipeOpFDAFlatten` no longer errors during prediction if all
  curves of an irregular functional column are missing.
- fix: `PipeOpFDARandomEffect` now uses the mixed model from training
  during prediction, instead of fitting a new model to the prediction
  data, which made the features depend on the other curves and errored
  for a single curve.
- fix: `PipeOpFDARandomEffect` now returns `NA` for missing curves
  instead of erroring.
- feat: New `PipeOpFDADtw` for extracting dynamic time warping distances
  between functional columns and a set of reference curves.

## mlr3fda 0.8.1

CRAN release: 2026-12-19

- Compatibility with new Rcatch22 version 1.0.0, which renames ten
  catch22 features and changes most feature values, so
  `PipeOpFDACatch22` returns different column names and values with it.
- fix: `PipeOpFDAWavelets` no longer errors on functional columns with
  integer values.
- perf: `PipeOpFDAWavelets` is now almost twice as fast.
- perf: `PipeOpFPCA` is now faster, especially during prediction.

## mlr3fda 0.8.0

CRAN release: 2026-11-04

- fix: Stricter parameter checks with informative errors in
  `PipeOpFDACor`, `PipeOpFDADerive`, `PipeOpFDAExtract`,
  `PipeOpFDAIntegrate`, `PipeOpFDAInterpol`, `PipeOpFDAScaleRange`,
  `PipeOpFDASmooth`, `PipeOpFDAWavelets`, and `PipeOpFDAZoom`.
- fix: `PipeOpFDABsignal` now uses the argument values instead of index
  positions, which changes the features for grids other than
  `1, ..., p`.
- fix: `PipeOpFDAInterpol` now determines the `"union"`, `"intersect"`,
  and `"minmax"` grids during training and reuses them during
  prediction, instead of computing them from the prediction data.
- fix: `PipeOpFDARegister` no longer fails during prediction when the
  `"srvf"` method gets `fdasrvf::time_warping()` arguments such as
  `penalty_method` or `centroid_type` in `args`.
- fix: `PipeOpFDAScaleRange` now keeps the evaluator and maps the domain
  to `[lower, upper]`.
- fix: `PipeOpFDAScaleRange` now stores its state under `$state$trafos`.
- fix: `PipeOpFDAWavelets` no longer supports irregular functional data,
  where coefficients of curves with different lengths were misaligned.
  Use `PipeOpFDAInterpol` first.
- fix: `PipeOpFPCA` now uses the `n_components` from training during
  prediction.

## mlr3fda 0.7.2

CRAN release: 2026-08-21

- docs: Various documentation improvements.
- fix: `PipeOp`s no longer forward `affect_columns` to their backend
  functions.
- fix: `PipeOpFDAInterpol` now reports which `grid`, `left`, and `right`
  combination is invalid instead of failing with an opaque assertion.
- fix: `PipeOpFDAInterpol` now errors when `left` and `right` fall
  outside the domain of a functional column.

## mlr3fda 0.7.1

CRAN release: 2026-07-15

- Compatibility with new tf version 0.5.0.

## mlr3fda 0.7.0

CRAN release: 2026-07-02

- fix: `PipeOpFDAWavelets` no longer errors when `filter` is a
  `wt.filter` object or a numeric vector. Generated columns are now
  named `<column>_wav_<i>` regardless of the filter.
- fix: `PipeOpFDAZoom` now accepts a one-sided `begin` or `end` instead
  of requiring both.
- fix: `as.data.table(mlr_pipeops)` no longer errors with
  `object 'value' not found` when mlr3fda is loaded.
- feat: New `PipeOpFDACatch22` for extracting the catch22 time series
  features from functional columns via
  [`Rcatch22::catch22_all()`](https://rdrr.io/pkg/Rcatch22/man/catch22_all.html).
- feat: New `PipeOpFDAIntegrate` for extracting the definite integral of
  functional columns via
  [`tf::tf_integrate()`](https://tidyfun.github.io/tf/reference/tf_integrate.html).

## mlr3fda 0.6.0

CRAN release: 2026-06-01

- fix: Add mlr3fda to `mlr_reflections$loaded_packages` to fix errors
  when using mlr3fda in parallel.
- feat: New `PipeOpFDADepth` for computing the data depth of functional
  columns via
  [`tf::tf_depth()`](https://tidyfun.github.io/tf/reference/tf_depth.html).
- feat: New `PipeOpFDADerive` for computing derivatives of functional
  columns via
  [`tf::tf_derive()`](https://tidyfun.github.io/tf/reference/tf_derive.html).
- feat: `PipeOpFDAExtract` gained the `"sd"` feature for extracting the
  standard deviation.
- perf: `PipeOpFDAFourier` is now several times faster.

## mlr3fda 0.5.0

CRAN release: 2026-05-03

- feat: New `PipeOpFDARegister` for aligning functional columns to a
  learned template via
  [`tf::tf_register()`](https://tidyfun.github.io/tf/reference/tf_register.html).

## mlr3fda 0.4.0

CRAN release: 2026-03-30

- fix: The `fuel` task now correctly names the scalar column `h2o`
  instead of `h20`.
- feat: `Mlr3Error` and `Mlr3Warning` classes for errors and warnings.
- feat: New `PipeOpFDAFourier` for extracting fast Fourier transform
  features from functional columns.

## mlr3fda 0.3.0

CRAN release: 2025-10-15

- mlr3fda now depends on R 4.1.0 instead of R 3.1.0 to reflect tf
  requiring 4.1.0.
- New PipeOps:
  - `PipeOpFDABsignal`
  - `PipeOpFDARandomEffect`
  - `PipeOpFDATsfeatures`
  - `PipeOpFDAWavelets`
  - `PipeOpFDAZoom`

## mlr3fda 0.2.0

CRAN release: 2024-07-22

- New PipeOps:
  - `PipeOpFDACor`
  - `PipeOpFDAScaleRange`
- mlr3fda now depends on mlr3pipelines.

## mlr3fda 0.1.1

CRAN release: 2024-04-09

- Fix CRAN issues.

## mlr3fda 0.1.0

CRAN release: 2024-04-04

Initial CRAN release.
