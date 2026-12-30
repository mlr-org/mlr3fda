#' @title Flatten Functional Columns
#'
#' @name mlr_pipeops_fda.flatten
#'
#' @description
#' Convert regular functional features (e.g. all individuals are observed at the same time-points)
#' to new columns, one for each input value to the function.
#' Regular functional columns must be observed on the same grid during training and prediction.
#'
#' For irregular functional columns, one column is created for each grid point that occurs in the training data.
#' Grid points at which a curve is not observed yield `NA`,
#' and grid points that only occur in the prediction data are ignored.
#'
#' @section State:
#' The `$state` is a named `list` with the `$state` elements inherited from
#' [`PipeOpTaskPreproc`][mlr3pipelines::PipeOpTaskPreproc], as well as:
#' * `args` :: named `list()`\cr
#'   The grid of each functional column.
#'   For irregular functional columns, these are all grid points that occur in the training data.
#'
#' @section Parameters:
#' The parameters are the parameters inherited from [`PipeOpTaskPreprocSimple`][mlr3pipelines::PipeOpTaskPreprocSimple].
#'
#' @section Naming:
#' The new names generally append `_1`, `_2`, ... to the corresponding column name.
#' However this can lead to name clashes with existing columns.
#' This is solved as follows:
#' If a column was called `"x"`, the corresponding new columns will
#' be called `"x_1"`, `"x_2"`, etc. In case of duplicates, unique names are obtained using `make.unique()`.
#'
#' @export
#' @examples
#' task = tsk("fuel")
#' pop = po("fda.flatten")
#' task_flat = pop$train(list(task))[[1L]]
PipeOpFDAFlatten = R6Class(
  "PipeOpFDAFlatten",
  inherit = PipeOpTaskPreprocSimple,
  public = list(
    #' @description Initializes a new instance of this Class.
    #' @param id (`character(1)`)\cr
    #'   Identifier of resulting object, default `"fda.flatten"`.
    #' @param param_vals (named `list()`)\cr
    #'   List of hyperparameter settings, overwriting the hyperparameter settings that would
    #'   otherwise be set during construction. Default `list()`.
    initialize = function(id = "fda.flatten", param_vals = list()) {
      super$initialize(
        id = id,
        param_vals = param_vals,
        packages = c("mlr3fda", "mlr3pipelines", "tf"),
        feature_types = c("tfd_reg", "tfd_irreg"),
        tags = "fda"
      )
    }
  ),
  private = list(
    .get_state_dt = function(dt, levels, target) {
      list(args = map(dt, \(x) sort(unique(unlist(tf::tf_arg(x))))))
    },

    .transform = function(task) {
      cols = self$state$dt_columns
      if (length(cols) == 0L) {
        return(task)
      }
      dt = task$data(cols = cols)

      dt_flat = setcbindlist(imap(dt, function(x, nm) {
        args = self$state$args[[nm]]
        if (tf::is_irreg(x)) {
          flat = suppressWarnings(as.matrix(x))
          flat = flat[, match(args, attr(flat, "arg")), drop = FALSE]
          # the matrix is logical if all curves are missing
          storage.mode(flat) = "double"
        } else {
          if (!isTRUE(all.equal(tf::tf_arg(x), args))) {
            error_input("Grid of column '%s' does not match its grid during training.", nm)
          }
          flat = as.matrix(x)
        }
        d = as.data.table(flat)
        setnames(d, sprintf("%s_%i", nm, seq_col(flat)))
      }))
      feature_names = names(dt_flat)

      if (anyDuplicated(c(task$col_info$id, feature_names))) {
        unique_names = make.unique(c(task$col_info$id, feature_names), sep = "_")
        feature_names = tail(unique_names, length(feature_names))
        setnames(dt_flat, feature_names)
        lg$debug("Renamed duplicate feature names in PipeOp '%s'.", self$id, feature_names = feature_names)
      }

      task$select(setdiff(task$feature_names, cols))$cbind(dt_flat)
    }
  )
)

#' @include zzz.R
register_po("fda.flatten", PipeOpFDAFlatten)
