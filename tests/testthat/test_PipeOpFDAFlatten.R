test_that("PipeOpFDAFlatten - basic properties", {
  pop = po("fda.flatten")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.flatten")
})

test_that("PipeOpFDAFlatten works", {
  task = tsk("fuel")
  pop = po("fda.flatten")
  x = train_pipeop(pop, list(task))[[1L]]
  expected_features = c(
    "h2o",
    paste0("UVVIS_", 1:134),
    paste0("NIR_", 1:231)
  )
  expect_set_equal(x$feature_names, expected_features)

  pop = po("fda.flatten")
  pop$param_set$values$affect_columns = selector_name("UVVIS")
  x = train_pipeop(pop, list(task))[[1L]]
  expected_features = c(
    "h2o",
    paste0("UVVIS_", 1:134),
    "NIR"
  )
  expect_set_equal(x$feature_names, expected_features)

  pop = po("fda.flatten")
  pop$param_set$values$affect_columns = selector_name("..xyz")
  x = train_pipeop(pop, list(task))[[1L]]
  expected_features = c("h2o", "UVVIS", "NIR")
  expect_set_equal(x$feature_names, expected_features)
})

test_that("PipeOpFDAFlatten works with name clashes", {
  dt = tsk("fuel")$select("NIR")$data(1)
  dt$NIR_1 = 1
  task = as_task_regr(dt, target = "heatan")
  pop = po("fda.flatten")
  taskout = train_pipeop(pop, train_pipeop(pop, list(task)))[[1L]]
  expect_subset("NIR_1_1", taskout$feature_names)
})

test_that("PipeOpFDAFlatten works with tfr and tfi", {
  # tfr works
  dt = data.table(
    id = rep(1:2, each = 5L),
    arg = rep(1:5, 2L),
    value = c(1, 2, 5, 5, 7, 3, 5, 10, 2, 12)
  )
  f = tf::tfd(dt, id = "id", arg = "arg", value = "value")
  dt = data.table(y = 1:2, f = f)
  task = as_task_regr(dt, target = "y")
  pop = po("fda.flatten")
  task_flat = train_pipeop(pop, list(task))[[1L]]
  expected = data.table(
    y = 1:2,
    f_1 = c(1, 3),
    f_2 = c(2, 5),
    f_3 = c(5, 10),
    f_4 = c(5, 2),
    f_5 = c(7, 12)
  )
  expect_set_equal(c("f_1", "f_2", "f_3", "f_4", "f_5"), task_flat$feature_names)
  expect_equal(task_flat$data(), expected)

  # tfi works
  dt = data.table(
    id = c(rep(1L, 3L), rep(2L, 6L)),
    arg = c(3:5, 1:6),
    value = c(2, 5, 6, 1, 3, 4, 5, 6, 7)
  )
  f = tf::tfd(dt, id = "id", arg = "arg", value = "value")
  dt = data.table(y = 1:2, f = f)
  task = as_task_regr(dt, target = "y")
  pop = po("fda.flatten")
  task_flat = train_pipeop(pop, list(task))[[1L]]
  expected = data.table(
    y = 1:2,
    f_1 = c(NA, 1),
    f_2 = c(NA, 3),
    f_3 = c(2, 4),
    f_4 = c(5, 5),
    f_5 = c(6, 6),
    f_6 = c(NA, 7)
  )
  expect_set_equal(c("f_1", "f_2", "f_3", "f_4", "f_5", "f_6"), task_flat$feature_names)
  expect_equal(task_flat$data(), expected)
})

test_that("PipeOpFDAFlatten requires the grid from training", {
  make_task = function(arg) {
    as_task_regr(data.table(x = tf::tfd(matrix(1:16, nrow = 2L), arg = arg), y = 1:2), target = "y")
  }
  pop = po("fda.flatten")
  train_pipeop(pop, list(make_task(1:8)))
  expect_task(predict_pipeop(pop, list(make_task(1:8)))[[1L]])
  expect_error(predict_pipeop(pop, list(make_task(2:9))), "Grid of column 'x' does not match")

  pop = po("fda.flatten")
  train_pipeop(pop, list(make_task(0:7 * 0.1)))
  expect_task(predict_pipeop(pop, list(make_task(cumsum(c(0, rep(0.1, 7L))))))[[1L]])
})

test_that("PipeOpFDAFlatten uses the training grid for irregular columns", {
  make_task = function(args) {
    x = tf::as.tfd_irreg(tf::tfd(map(args, \(arg) arg * 10), arg = args, domain = c(0, 10)))
    as_task_regr(data.table(x = x, y = seq_along(args)), target = "y")
  }
  pop = po("fda.flatten")
  train_pipeop(pop, list(make_task(list(c(1, 2, 3), c(1, 3)))))
  predict_data = function(args) predict_pipeop(pop, list(make_task(args)))[[1L]]$data(cols = c("x_1", "x_2", "x_3"))

  expect_equal(predict_data(list(c(1, 3))), data.table(x_1 = 10, x_2 = NA_real_, x_3 = 30))
  # grid points that are not in the training data are ignored
  expect_equal(predict_data(list(c(2, 4), c(1, 5))), data.table(x_1 = c(NA, 10), x_2 = c(20, NA), x_3 = NA_real_))
  expect_equal(predict_data(list(c(5, 6, 7))), data.table(x_1 = NA_real_, x_2 = NA_real_, x_3 = NA_real_))

  # only missing curves
  task = make_task(list(c(1, 2, 3), c(1, 3)))
  dt = task$data()
  dt$x[2L] = NA
  task = as_task_regr(dt, target = "y")$filter(2L)
  new_data = predict_pipeop(pop, list(task))[[1L]]$data(cols = c("x_1", "x_2", "x_3"))
  expect_equal(new_data, data.table(x_1 = NA_real_, x_2 = NA_real_, x_3 = NA_real_))
})
