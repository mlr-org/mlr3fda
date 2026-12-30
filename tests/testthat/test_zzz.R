test_that("as.data.table(mlr_pipeops) works with fda PipeOps registered", {
  dt = as.data.table(mlr_pipeops)
  fda_keys = names(mlr3fda_pipeops)
  fda_rows = dt[get("key") %chin% fda_keys]

  expect_data_table(fda_rows, nrows = length(fda_keys))
  expect_false(anyNA(fda_rows$label))
})

test_that("regular columns in new data are converted to irregular", {
  task = tsk("dti")
  learner = as_learner(po("fda.extract", features = list("mean"), drop = TRUE) %>>% lrn("regr.rpart"))
  learner$train(task)

  newdata = task$data(rows = 1L)
  newdata$cca = tf::tfd(newdata$cca)
  expect_class(newdata$cca, "tfd_reg")
  expect_equal(learner$predict_newdata(newdata)$response, learner$predict(task, row_ids = 1L)$response)
})
