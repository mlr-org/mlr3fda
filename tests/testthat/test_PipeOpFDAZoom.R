test_that("PipeOpFDAZoom - basic properties", {
  pop = po("fda.zoom")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.zoom")
})

test_that("PipeOpFDAZoom works", {
  task = tsk("fuel")
  pop = po("fda.zoom", begin = 50, end = 100)
  task_zoom = train_pipeop(pop, list(task))[[1L]]
  new_data = task_zoom$data()
  expect_task(task_zoom)
  expect_shape(new_data, dim = c(129L, 4L))
  expect_identical(task_zoom$n_features, task$n_features)
  expect_named(new_data, c("heatan", "h2o", "NIR", "UVVIS"))
  expect_numeric(tf::tf_arg(new_data$NIR), lower = 50, upper = 100)
  expect_numeric(tf::tf_arg(new_data$UVVIS), lower = 50, upper = 100)
  expect_identical(tf::tf_domain(new_data$NIR), c(50, 100))
  expect_identical(tf::tf_domain(new_data$UVVIS), c(50, 100))
  expect_identical(new_data, predict_pipeop(pop, list(task))[[1L]]$data())

  # irregular data works
  task = tsk("dti")
  pop = po("fda.zoom", begin = 0.2, end = 0.8)
  new_data = train_pipeop(pop, list(task))[[1L]]$data()
  expect_identical(tf::tf_domain(new_data$cca), c(0.2, 0.8))
  expect_identical(tf::tf_domain(new_data$rcst), c(0.2, 0.8))
})

test_that("PipeOpFDAZoom works with affect_columns", {
  task = tsk("fuel")
  pop = po("fda.zoom", begin = 50, end = 100, affect_columns = selector_name("NIR"))
  expect_disjunct("affect_columns", names(pop$param_set$get_values(tags = "zoom")))
  new_data = train_pipeop(pop, list(task))[[1L]]$data()
  expect_identical(tf::tf_domain(new_data$NIR), c(50, 100))
  expect_identical(tf::tf_domain(new_data$UVVIS), tf::tf_domain(task$data(cols = "UVVIS")$UVVIS))
})

test_that("PipeOpFDAZoom input validation works", {
  task = tsk("fuel")
  pop = po("fda.zoom", begin = 100, end = 50)
  expect_error(train_pipeop(pop, list(task)), "'begin' must be smaller than 'end'.")
  pop = po("fda.zoom", begin = c(10, 20), end = c(50, 60, 70))
  expect_error(train_pipeop(pop, list(task)), "'begin' and 'end' must have the same length")
})

test_that("PipeOpFDAZoom works on a single irregular curve during prediction", {
  task = tsk("dti")
  pop = po("fda.zoom", begin = 0.1, end = 0.9)
  new_data = suppressWarnings(train_pipeop(pop, list(task)))[[1L]]$data(rows = 1L)
  task_pred = suppressWarnings(predict_pipeop(pop, list(task$clone(deep = TRUE)$filter(1L))))[[1L]]
  expect_equal(task_pred$data(), new_data)
})
