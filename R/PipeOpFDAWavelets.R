#' @title Discrete Wavelet Transform Features
#'
#' @name mlr_pipeops_fda.wavelets
#'
#' @description
#' This `PipeOp` extracts discrete wavelet transform coefficients from functional columns.
#' For more details, see [wavelets::dwt()], which is called internally.
#' The functional columns must be observed on the same grid during training and prediction.
#'
#' To apply this `PipeOp` to irregular data, convert it to a regular grid first using [`PipeOpFDAInterpol`].
#'
#' @section State:
#' The `$state` is a named `list` with the `$state` elements inherited from
#' [`PipeOpTaskPreproc`][mlr3pipelines::PipeOpTaskPreproc], as well as:
#' * `args` :: named `list()`\cr
#'   The grid of each functional column.
#'
#' @section Parameters:
#' The parameters are the parameters inherited from [`PipeOpTaskPreprocSimple`][mlr3pipelines::PipeOpTaskPreprocSimple],
#' as well as the following parameters:
#' * `filter` :: `character(1)` | `numeric()` | [wavelets::wt.filter()]\cr
#'   Specifies which filter should be used. Must be either a [wavelets::wt.filter()] object, an even numeric vector or a
#'   string. In case of a string must be one of `"d"`|`"la"`|`"bl"`|`"c"` followed by an even number for the level of
#'   the filter. The level of the filter needs to be smaller or equal than the time-series length.
#'   For more information and acceptable filters see `help(wt.filter)`. Default is `"la8"`.
#' * `n.levels` :: `integer(1)`\cr
#'   An integer specifying the level of the decomposition.
#' * `boundary` :: `character(1)`\cr
#'   Boundary to be used. `"periodic"` assumes circular time series, for `"reflection"` the series is extended to twice
#'   its length. Default is `"periodic"`.
#' * `fast` :: `logical(1)`\cr
#'   Should the pyramid algorithm be calculated with an internal C function? Default is `TRUE`.
#'
#' @export
#' @examplesIf requireNamespace("wavelets", quietly = TRUE)
#' task = tsk("fuel")
#' po_wavelets = po("fda.wavelets")
#' task_wavelets = po_wavelets$train(list(task))[[1L]]
#' task_wavelets$data()
PipeOpFDAWavelets = R6Class(
  "PipeOpFDAWavelets",
  inherit = PipeOpTaskPreprocSimple,
  public = list(
    #' @description Initializes a new instance of this Class.
    #' @param id (`character(1)`)\cr
    #'   Identifier of resulting object, default `"fda.wavelets"`.
    #' @param param_vals (named `list()`)\cr
    #'   List of hyperparameter settings, overwriting the hyperparameter settings that would
    #'   otherwise be set during construction. Default `list()`.
    initialize = function(id = "fda.wavelets", param_vals = list()) {
      param_set = ps(
        filter = p_uty(
          default = "la8",
          tags = c("train", "predict", "dwt"),
          custom_check = crate(function(x) {
            if (test_class(x, "wt.filter")) {
              return(TRUE)
            }
            if (test_string(x)) {
              choices = c(
                paste0("d", c(2, 4, 6, 8, 10, 12, 14, 16, 18, 20)),
                paste0("la", c(8, 10, 12, 14, 16, 18, 20)),
                paste0("bl", c(14, 18, 20)),
                paste0("c", c(6, 12, 18, 24, 30)),
                "haar"
              )
              return(check_choice(x, choices))
            }
            if (test_numeric(x, finite = TRUE, any.missing = FALSE, min.len = 2L) && length(x) %% 2L == 0L) {
              return(TRUE)
            }
            "Must be either a string, an even numeric vector, or a wavelet filter object"
          })
        ),
        n.levels = p_int(1L, tags = c("train", "predict", "dwt")),
        boundary = p_fct(default = "periodic", c("periodic", "reflection"), tags = c("train", "predict", "dwt")),
        fast = p_lgl(default = TRUE, tags = c("train", "predict", "dwt"))
      )

      super$initialize(
        id = id,
        param_set = param_set,
        param_vals = param_vals,
        packages = c("mlr3fda", "mlr3pipelines", "tf", "wavelets"),
        feature_types = "tfd_reg",
        tags = "fda"
      )
    }
  ),

  private = list(
    .get_state_dt = function(dt, levels, target) {
      list(args = map(dt, tf::tf_arg))
    },

    .transform_dt = function(dt, levels) {
      pars = self$param_set$get_values(tags = "dwt")

      setcbindlist(imap(dt, function(x, nm) {
        if (!isTRUE(all.equal(tf::tf_arg(x), self$state$args[[nm]]))) {
          error_input("Grid of column '%s' does not match its grid during training.", nm)
        }
        feats = map(tf::tf_evaluations(x), function(x) {
          # dwt() rejects integer input
          wt = invoke(wavelets::dwt, X = as.numeric(x), .args = pars)
          unlist(c(wt@W, wt@V[[wt@level]]), use.names = FALSE)
        })
        feats = setDT(transpose(feats))
        setnames(feats, sprintf("%s_wav_%i", nm, seq_col(feats)))
      }))
    }
  )
)

#' @include zzz.R
register_po("fda.wavelets", PipeOpFDAWavelets)
