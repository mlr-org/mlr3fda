#' @title B-spline Feature Extraction
#'
#' @name mlr_pipeops_fda.bsignal
#'
#' @description
#' This `PipeOp` extracts features from functional data using B-spline basis functions.
#' The extracted features are B-spline coefficients that represent the functional data in the B-spline basis space.
#' For more details, see [FDboost::bsignal()], which is called internally.
#' The grid of the functional columns must have the same range during training and prediction.
#'
#' @section State:
#' The `$state` is a named `list` with the `$state` elements inherited from
#' [`PipeOpTaskPreproc`][mlr3pipelines::PipeOpTaskPreproc], as well as:
#' * `ranges` :: named `list()`\cr
#'   The range of the grid of each functional column.
#'
#' @section Parameters:
#' The parameters are the parameters inherited from [`PipeOpTaskPreprocSimple`][mlr3pipelines::PipeOpTaskPreprocSimple],
#' as well as the following parameters:
#' * `inS` :: `character(1)`\cr
#'   Type of effect in the covariate index: one of `"smooth"`, `"linear"`, `"constant"`. Default is `"smooth"`.
#' * `knots` :: `numeric()`\cr
#'   Either the number of interior knots or a vector of their positions on the scale of the argument values.
#' * `boundary.knots` :: `numeric(2)`\cr
#'   Lower and upper boundary points at which to anchor the B-spline basis.
#'   Defaults to the range of the argument values.
#' * `degree` :: `integer(1)`\cr
#'   The degree of the regression spline. Default is `3L`.
#' * `differences` :: `integer(1)`\cr
#'   Order of difference penalty. Default is `1L`.
#' * `df` :: `numeric(1)`\cr
#'    Trace of the hat matrix, controlling smoothness. Default is `4`.
#' * `lambda` :: `any`\cr
#'   Smoothing parameter of the penalty term.
#' * `center` :: `logical(1)`\cr
#'   Reparameterize the unpenalized part to zero-mean? Default is `FALSE`.
#' * `cyclic` :: `logical(1)`\cr
#'   If true the fitted coefficient function coincides at the boundaries.
#' * `Z` :: `any`\cr
#'   Custom transformation matrix for the spline design.
#' * `penalty` :: `character(1)`\cr
#'   The penalty type: `"ps"` (P-spline) or `"pss"` (shrinkage). Default is `"ps"`.
#' * `check.ident` :: `logical(1)`\cr
#'   Use checks for identifiability of the effect. Default is `FALSE`.
#'
#' @export
#' @examplesIf requireNamespace("FDboost", quietly = TRUE) && requireNamespace("mboost", quietly = TRUE)
#' task = tsk("fuel")
#' po_bsignal = po("fda.bsignal")
#' task_bsignal = po_bsignal$train(list(task))[[1L]]
#' task_bsignal$data()
PipeOpFDABsignal = R6Class(
  "PipeOpFDABsignal",
  inherit = PipeOpTaskPreprocSimple,
  public = list(
    #' @description Initializes a new instance of this Class.
    #' @param id (`character(1)`)\cr
    #'   Identifier of resulting object, default `"fda.bsignal"`.
    #' @param param_vals (named `list()`)\cr
    #'   List of hyperparameter settings, overwriting the hyperparameter settings that would
    #'   otherwise be set during construction. Default `list()`.
    initialize = function(id = "fda.bsignal", param_vals = list()) {
      param_set = ps(
        inS = p_fct(default = "smooth", c("smooth", "linear", "constant"), tags = c("train", "predict", "bsignal")),
        knots = p_uty(
          default = 10L,
          tags = c("train", "predict", "bsignal"),
          custom_check = crate(\(x) check_numeric(x, min.len = 1L))
        ),
        boundary.knots = p_uty(
          default = NULL,
          special_vals = list(NULL),
          tags = c("train", "predict", "bsignal"),
          custom_check = crate(\(x) check_numeric(x, len = 2L, null.ok = TRUE))
        ),
        degree = p_int(default = 3L, tags = c("train", "predict", "bsignal")),
        differences = p_int(1L, default = 1L, tags = c("train", "predict", "bsignal")),
        df = p_dbl(default = 4, tags = c("train", "predict", "bsignal")),
        lambda = p_uty(default = NULL, tags = c("train", "predict", "bsignal")),
        center = p_lgl(default = FALSE, tags = c("train", "predict", "bsignal")),
        cyclic = p_lgl(default = FALSE, tags = c("train", "predict", "bsignal")),
        Z = p_uty(default = NULL, tags = c("train", "predict", "bsignal")),
        penalty = p_fct(default = "ps", c("ps", "pss"), tags = c("train", "predict", "bsignal")),
        check.ident = p_lgl(default = FALSE, tags = c("train", "predict", "bsignal"))
      )

      super$initialize(
        id = id,
        param_set = param_set,
        param_vals = param_vals,
        packages = c("mlr3fda", "mlr3pipelines", "tf", "mboost", "FDboost"),
        feature_types = "tfd_reg",
        tags = "fda"
      )
    }
  ),

  private = list(
    .get_state_dt = function(dt, levels, target) {
      list(ranges = map(dt, \(x) range(tf::tf_arg(x))))
    },

    .transform_dt = function(dt, levels) {
      pars = self$param_set$get_values(tags = "bsignal")

      setcbindlist(imap(dt, function(x, nm) {
        if (!isTRUE(all.equal(range(tf::tf_arg(x)), self$state$ranges[[nm]]))) {
          error_input("Grid range of column '%s' does not match its grid range during training.", nm)
        }
        blrn = invoke(FDboost::bsignal, x = as.matrix(x), s = tf::tf_arg(x), .args = pars)
        bsignal = mboost::extract(object = blrn, what = "design")
        feats = as.data.table(bsignal)
        setnames(feats, sprintf("%s_bsig_%i", nm, seq_col(feats)))
      }))
    }
  )
)

#' @include zzz.R
register_po("fda.bsignal", PipeOpFDABsignal)
