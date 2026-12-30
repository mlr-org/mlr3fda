#' @title Dynamic Time Warping Distance Features
#'
#' @name mlr_pipeops_fda.dtw
#'
#' @description
#' This `PipeOp` extracts the dynamic time warping (DTW) distances between each curve and a set of reference curves.
#' DTW compares two curves after locally stretching and compressing their grids,
#' so that curves with a similar shape have a small distance even if their features are shifted (Sakoe and Chiba, 1978).
#'
#' The reference curves are drawn at random from the training data and are reused during prediction.
#' Set a seed (e.g. via [set.seed()]) before training for reproducible results.
#'
#' The distance is the square root of the summed squared differences along the optimal warping path.
#' The curves are not standardized, so differences in level and scale contribute to the distance.
#' Curves with missing values are never used as reference curves and get `NA`.
#'
#' To apply this `PipeOp` to irregular data, convert it to a regular grid first using [`PipeOpFDAInterpol`].
#'
#' @section State:
#' The `$state` is a named `list` with the `$state` elements inherited from
#' [`PipeOpTaskPreproc`][mlr3pipelines::PipeOpTaskPreproc], as well as:
#' * `refs` :: named `list()`\cr
#'   The reference curves for each functional column.
#' * `window` :: `numeric(1)`\cr
#'   The value of the `window` parameter during training.
#'
#' @section Parameters:
#' The parameters are the parameters inherited from [`PipeOpTaskPreprocSimple`][mlr3pipelines::PipeOpTaskPreprocSimple],
#' as well as the following parameters:
#' * `n_refs` :: `integer(1)`\cr
#'   The number of reference curves to draw for each functional column.
#'   If there are fewer curves in the training data, or if set to `Inf`, all of them are used.
#'   Initial value is `10`.
#' * `window` :: `numeric(1)`\cr
#'   The size of the warping window as a proportion of the number of grid points.
#'   Grid points are only matched if their positions differ by at most this size, rounded down.
#'   A value of `0` yields the Euclidean distance. Initial value is `0.05`.
#'
#' @section Naming:
#' The new names generally append a `_dtw_{number}` to the corresponding column name.
#' If a column was called `"x"` and there are three reference curves, the corresponding
#' new columns will be called `"x_dtw_1", "x_dtw_2", "x_dtw_3"`.
#'
#' @references `r format_bib("sakoe1978dynamic")`
#'
#' @export
#' @examples
#' task = tsk("fuel")
#' po_dtw = po("fda.dtw", n_refs = 3)
#' task_dtw = po_dtw$train(list(task))[[1L]]
#' task_dtw$data()
PipeOpFDADtw = R6Class(
  "PipeOpFDADtw",
  inherit = PipeOpTaskPreprocSimple,
  public = list(
    #' @description Initializes a new instance of this Class.
    #' @param id (`character(1)`)\cr
    #'   Identifier of resulting object, default `"fda.dtw"`.
    #' @param param_vals (named `list()`)\cr
    #'   List of hyperparameter settings, overwriting the hyperparameter settings that would
    #'   otherwise be set during construction. Default `list()`.
    initialize = function(id = "fda.dtw", param_vals = list()) {
      param_set = ps(
        n_refs = p_int(1L, special_vals = list(Inf), init = 10L, tags = c("train", "required")),
        window = p_dbl(0, 1, init = 0.05, tags = c("train", "required"))
      )

      super$initialize(
        id = id,
        param_set = param_set,
        param_vals = param_vals,
        packages = c("mlr3fda", "mlr3pipelines", "tf"),
        feature_types = "tfd_reg",
        tags = "fda"
      )
    }
  ),
  private = list(
    .get_state_dt = function(dt, levels, target) {
      pars = self$param_set$get_values(tags = "train")
      refs = imap(dt, function(x, nm) {
        candidates = which(stats::complete.cases(as.matrix(x)))
        if (length(candidates) == 0L) {
          error_input("Column '%s' has no complete curves to use as reference curves.", nm)
        }
        x[candidates[sample.int(length(candidates), min(pars$n_refs, length(candidates)))]]
      })
      list(refs = refs, window = pars$window)
    },

    .transform_dt = function(dt, levels) {
      window = self$state$window

      setcbindlist(imap(dt, function(x, nm) {
        refs = self$state$refs[[nm]]
        if (!isTRUE(all.equal(tf::tf_arg(x), tf::tf_arg(refs)))) {
          error_input("Grid of column '%s' does not match its grid during training.", nm)
        }
        mat = as.matrix(x)
        feats = setDT(map(unname(tf::tf_evaluations(refs)), \(ref) dtw_distance(mat, ref, window)))
        setnames(feats, sprintf("%s_dtw_%i", nm, seq_col(feats)))
      }))
    }
  )
)

# cost[[j + 1]] holds the cost of the best path to grid point j of ref, for all curves (rows of x) at once
dtw_distance = function(x, ref, window) {
  n = length(ref)
  # round first since e.g. 0.29 * 100 is slightly less than 29
  width = floor(round(window * n, 6L))
  empty = rep(list(Inf), n + 1L)
  cost = replace(empty, 1L, 0)
  for (i in seq_len(n)) {
    previous = cost
    cost = empty
    for (j in seq(max(1L, i - width), min(n, i + width))) {
      cost[[j + 1L]] = (x[, i] - ref[[j]])^2 + pmin(previous[[j]], previous[[j + 1L]], cost[[j]])
    }
  }
  unname(sqrt(cost[[n + 1L]]))
}

#' @include zzz.R
register_po("fda.dtw", PipeOpFDADtw)
