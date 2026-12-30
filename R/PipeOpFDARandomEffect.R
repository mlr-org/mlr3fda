#' @title Extract Random Effects from Functional Columns
#'
#' @name mlr_pipeops_fda.random_effect
#'
#' @description
#' This is the class that extracts random effects, specifically random intercepts and
#' random slopes, from functional columns. This PipeOp fits a linear mixed model, specifically
#' a random intercept and random slope model, using the [lme4::lmer()] function.
#' The target variable is the value of the functional feature which is regressed on the functional feature's argument
#' while subject id determines the grouping structure. After model estimation, the random effects are extracted and
#' assigned to the correct id.
#'
#' The model is only fitted during training.
#' The random effects of each curve are the best linear unbiased predictions given this model,
#' so during prediction they do not depend on the other curves in the data.
#'
#' @section State:
#' The `$state` is a named `list` with the `$state` elements inherited from
#' [`PipeOpTaskPreproc`][mlr3pipelines::PipeOpTaskPreproc], as well as:
#' * `models` :: named `list()`\cr
#'   The estimates of the mixed model of each functional column, a `list()` with the fixed effects `beta`,
#'   the covariance matrix `cov` of the random effects, and the residual standard deviation `sigma`.
#'
#' @section Parameters:
#' The parameters are the parameters inherited from [`PipeOpTaskPreprocSimple`][mlr3pipelines::PipeOpTaskPreprocSimple].
#'
#' @section Naming:
#' The new names append `_random_intercept` and `_random_slope` to the corresponding column name of the
#' functional feature.
#'
#' @export
#' @examplesIf requireNamespace("lme4", quietly = TRUE)
#' task = tsk("dti")
#' po_fre = po("fda.random_effect")
#' task_fre = po_fre$train(list(task))[[1L]]
PipeOpFDARandomEffect = R6Class(
  "PipeOpFDARandomEffect",
  inherit = PipeOpTaskPreprocSimple,
  public = list(
    #' @description Initializes a new instance of this Class.
    #' @param id (`character(1)`)\cr
    #'   Identifier of resulting object, default `"fda.random_effect"`.
    #' @param param_vals (named `list()`)\cr
    #'   List of hyperparameter settings, overwriting the hyperparameter settings that would
    #'   otherwise be set during construction. Default `list()`.
    initialize = function(id = "fda.random_effect", param_vals = list()) {
      super$initialize(
        id = id,
        param_vals = param_vals,
        packages = c("mlr3fda", "mlr3pipelines", "tf", "lme4"),
        feature_types = c("tfd_reg", "tfd_irreg"),
        tags = "fda"
      )
    }
  ),
  private = list(
    .get_state_dt = function(dt, levels, target) {
      models = map(dt, function(x) {
        model = lme4::lmer(value ~ arg + (1 + arg | id), data = as.data.frame(x, unnest = TRUE))
        list(beta = lme4::fixef(model), cov = lme4::VarCorr(model)$id, sigma = stats::sigma(model))
      })
      list(models = models)
    },

    .transform_dt = function(dt, levels) {
      setcbindlist(imap(dt, function(x, nm) {
        model = self$state$models[[nm]]
        args = tf::tf_arg(x)
        if (tf::is_reg(x)) {
          args = list(args)
        }
        # same as lme4::ranef(), but also works for curves that were not used to fit the model
        feats = rbindlist(pmap(list(args, tf::tf_evaluations(x)), function(arg, value) {
          z = cbind(1, arg)
          lhs = diag(model$sigma^2, 2L) + model$cov %*% crossprod(z)
          rhs = model$cov %*% crossprod(z, value - z %*% model$beta)
          as.list(solve(lhs, rhs))
        }))
        setnames(feats, sprintf("%s_%s", nm, c("random_intercept", "random_slope")))
      }))
    }
  )
)

#' @include zzz.R
register_po("fda.random_effect", PipeOpFDARandomEffect)
