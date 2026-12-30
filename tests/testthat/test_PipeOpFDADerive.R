test_that("PipeOpFDADerive - basic properties", {
  pop = po("fda.derive")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.derive")
  expect_identical(pop$param_set$values$order, 1L)
})

test_that("PipeOpFDADerive works on regular data", {
  task = tsk("fuel")
  pop = po("fda.derive")
  task_deriv = train_pipeop(pop, list(task))[[1L]]
  new_data = task_deriv$data()
  expect_task(task_deriv)
  expect_identical(task_deriv$n_features, task$n_features)
  expect_class(new_data$NIR, "tfd_reg")
  expect_class(new_data$UVVIS, "tfd_reg")
  expect_identical(new_data, predict_pipeop(pop, list(task))[[1L]]$data())
})

test_that("PipeOpFDADerive second-order derivative", {
  task = tsk("fuel")
  pop = po("fda.derive", order = 2L)
  new_data = train_pipeop(pop, list(task))[[1L]]$data()
  expect_class(new_data$NIR, "tfd_reg")
  expect_class(new_data$UVVIS, "tfd_reg")
})

test_that("PipeOpFDADerive works on irregular data", {
  task = tsk("dti")
  pop = po("fda.derive")
  new_data = train_pipeop(pop, list(task))[[1L]]$data()
  expect_class(new_data$cca, "tfd_irreg")
  expect_class(new_data$rcst, "tfd_irreg")
})

test_that("PipeOpFDADerive validates parameters", {
  expect_error(po("fda.derive", order = 0L), "order")
  expect_error(po("fda.derive", order = -1L), "order")
  expect_error(po("fda.derive", arg = c(10, 10, 20)), "duplicated")
})

test_that("PipeOpFDADerive works with affect_columns", {
  task = tsk("fuel")
  pop = po("fda.derive", order = 2L, affect_columns = selector_name("NIR"))
  expect_disjunct("affect_columns", names(pop$param_set$get_values(tags = "derive")))
  task_deriv = train_pipeop(pop, list(task))[[1L]]
  expect_task(task_deriv)
  expect_set_equal(task_deriv$feature_names, task$feature_names)
})

test_that("PipeOpFDADerive works on a single irregular curve during prediction", {
  task = tsk("dti")
  pop = po("fda.derive")
  new_data = suppressWarnings(train_pipeop(pop, list(task)))[[1L]]$data(rows = 1L)
  task_pred = suppressWarnings(predict_pipeop(pop, list(task$clone(deep = TRUE)$filter(1L))))[[1L]]
  expect_equal(task_pred$data(), new_data)
})
