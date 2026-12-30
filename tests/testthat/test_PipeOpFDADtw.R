test_that("PipeOpFDADtw - basic properties", {
  pop = po("fda.dtw")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.dtw")
})

test_that("PipeOpFDADtw works", {
  withr::local_seed(1L)
  task = tsk("fuel")
  pop = po("fda.dtw", n_refs = 3L)
  task_dtw = train_pipeop(pop, list(task))[[1L]]
  expect_task(task_dtw)
  new_data = task_dtw$data()
  nms = c("heatan", "h2o", sprintf("NIR_dtw_%i", 1:3), sprintf("UVVIS_dtw_%i", 1:3))
  expect_named(new_data, nms, ignore.order = TRUE)
  expect_data_table(new_data, types = "numeric", nrows = task$nrow, any.missing = FALSE)
  expect_identical(predict_pipeop(pop, list(task))[[1L]]$data(), new_data)

  single = predict_pipeop(pop, list(task$clone()$filter(5L)))[[1L]]$data()
  expect_equal(single, new_data[5L])
})

test_that("PipeOpFDADtw n_refs works", {
  x = tf::tfd(matrix(c(1, 3, 2, 5, 4, 1, 2, 2, 7, 1, 0, 3), nrow = 3L), arg = 1:4)
  task = as_task_regr(data.table(x = x, y = 1:3), target = "y")
  for (n_refs in list(10L, Inf)) {
    new_data = train_pipeop(po("fda.dtw", n_refs = n_refs), list(task))[[1L]]$data(cols = sprintf("x_dtw_%i", 1:3))
    expect_identical(rowSums(new_data == 0), c(1, 1, 1))
  }
})

test_that("PipeOpFDADtw handles missing curves", {
  x = tf::tfd(matrix(c(1, 3, 2, 5, 4, 1, 2, 2, 7, 1, 0, 3), nrow = 3L), arg = 1:4)
  x[2L] = NA
  task = as_task_regr(data.table(x = x, y = 1:3), target = "y")
  new_data = train_pipeop(po("fda.dtw"), list(task))[[1L]]$data(cols = sprintf("x_dtw_%i", 1:2))
  expect_identical(rowSums(is.na(new_data)), c(0, 2, 0))

  task = as_task_regr(data.table(x = x[c(2L, 2L)], y = 1:2), target = "y")
  expect_error(train_pipeop(po("fda.dtw"), list(task)), "Column 'x' has no complete curves")

  # partially missing curves are not used as reference curves
  x = tf::tfd(rbind(c(4, 1, 2, 3), c(1, -1, 2, 3), c(1, 1, 2, 5)), arg = 1:4)
  x = suppressWarnings(sqrt(x))
  task = as_task_regr(data.table(x = x, y = 1:3), target = "y")
  new_data = train_pipeop(po("fda.dtw"), list(task))[[1L]]$data(cols = sprintf("x_dtw_%i", 1:2))
  expect_identical(rowSums(is.na(new_data)), c(0, 2, 0))
})

test_that("PipeOpFDADtw uses the parameters from training during prediction", {
  withr::local_seed(1L)
  task = tsk("fuel")
  pop = po("fda.dtw", n_refs = 2L, window = 0.1)
  new_data = train_pipeop(pop, list(task))[[1L]]$data()
  pop$param_set$set_values(n_refs = 3L, window = 0)
  expect_identical(predict_pipeop(pop, list(task))[[1L]]$data(), new_data)
})

test_that("PipeOpFDADtw requires the grid from training", {
  make_task = function(arg) {
    as_task_regr(data.table(x = tf::tfd(matrix(1:8, nrow = 2L), arg = arg), y = 1:2), target = "y")
  }
  pop = po("fda.dtw")
  train_pipeop(pop, list(make_task(1:4)))
  expect_error(predict_pipeop(pop, list(make_task(2:5))), "Grid of column 'x' does not match")
})

test_that("dtw_distance works", {
  x = rbind(c(0, 0, 1, 2, 1, 0), c(0, 1, 2, 1, 0, 0), c(1, 1, 2, 3, 2, 1))
  ref = c(0, 1, 2, 1, 0, 0)
  expect_equal(dtw_distance(x, ref, 0), sqrt(colSums((t(x) - ref)^2)))
  # a shift by one grid point is warped away, a shift in level is not
  expect_equal(dtw_distance(x, ref, 0.2), c(0, 0, sqrt(5)))

  # a peak shifted by 29 of 100 grid points needs a window of 0.29
  peak = function(i) replace(numeric(100L), i, 1)
  expect_identical(dtw_distance(t(peak(59L)), peak(30L), 0.29), 0)
  expect_gt(dtw_distance(t(peak(59L)), peak(30L), 0.289), 0)
})
