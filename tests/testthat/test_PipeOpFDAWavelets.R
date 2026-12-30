test_that("PipeOpFDAWavelets - basic properties", {
  pop = po("fda.wavelets")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.wavelets")
})

test_that("PipeOpFDAWavelets input validation", {
  skip_if_not_installed("wavelets")
  snapshot_variant = if (packageVersion("paradox") >= "2.0.0") "paradox-2" else NULL
  expect_no_error(po("fda.wavelets", filter = wavelets::wt.filter()))
  expect_no_error(po("fda.wavelets", filter = "la8"))
  expect_no_error(po("fda.wavelets", filter = 1:10))
  expect_snapshot(po("fda.wavelets", filter = "la4"), error = TRUE, variant = snapshot_variant)
  expect_snapshot(po("fda.wavelets", filter = "invalid_filter"), error = TRUE, variant = snapshot_variant)
  expect_snapshot(po("fda.wavelets", filter = c(1, 2, 3)), error = TRUE, variant = snapshot_variant)
  expect_snapshot(po("fda.wavelets", filter = list("la8")), error = TRUE, variant = snapshot_variant)
  expect_error(po("fda.wavelets", filter = numeric(0L)), "filter: Must be either a string")
  expect_error(po("fda.wavelets", filter = c(NA, 1)), "filter: Must be either a string")
  expect_error(po("fda.wavelets", n.levels = 0L), "n.levels")
})

test_that("PipeOpFDAWavelets works", {
  skip_if_not_installed("wavelets")
  task = tsk("fuel")

  pop = po("fda.wavelets")
  task_wav = train_pipeop(pop, list(task))[[1L]]
  new_data = task_wav$data()
  expect_task(task_wav)
  expect_shape(new_data, dim = c(task$nrow, 362L))
  expect_match(setdiff(names(new_data), c("heatan", "h2o")), "_wav_[0-9]+$")

  pop = po("fda.wavelets", filter = "haar", boundary = "reflection")
  task_wav = train_pipeop(pop, list(task))[[1L]]
  new_data = task_wav$data()
  expect_task(task_wav)
  expect_data_table(new_data, types = "numeric")
  expect_shape(new_data, dim = c(task$nrow, 726L))
  expect_match(setdiff(names(new_data), c("heatan", "h2o")), "_wav_[0-9]+$")

  # does not touch irreg
  task = tsk("dti")
  pop = po("fda.wavelets")
  task_wav = train_pipeop(pop, list(task))[[1L]]
  expect_set_equal(task_wav$feature_names, task$feature_names)
})

test_that("PipeOpFDAWavelets works with integer values", {
  skip_if_not_installed("wavelets")
  values = matrix(as.integer(round(100 * sin(seq_len(64L)))), nrow = 2L)
  task_int = as_task_regr(data.table(y = c(1, 2), f = tf::tfd(values, arg = 1:32)), target = "y")
  task_dbl = as_task_regr(data.table(y = c(1, 2), f = tf::tfd(values + 0, arg = 1:32)), target = "y")
  data_int = train_pipeop(po("fda.wavelets"), list(task_int))[[1L]]$data()
  data_dbl = train_pipeop(po("fda.wavelets"), list(task_dbl))[[1L]]$data()
  expect_identical(data_int, data_dbl)
})

test_that("PipeOpFDAWavelets requires the grid from training", {
  skip_if_not_installed("wavelets")
  make_task = function(arg) {
    as_task_regr(data.table(x = tf::tfd(matrix(1:16, nrow = 2L), arg = arg), y = 1:2), target = "y")
  }
  pop = po("fda.wavelets")
  train_pipeop(pop, list(make_task(1:8)))
  expect_task(predict_pipeop(pop, list(make_task(1:8)))[[1L]])
  expect_error(predict_pipeop(pop, list(make_task(2:9))), "Grid of column 'x' does not match")

  pop = po("fda.wavelets")
  train_pipeop(pop, list(make_task(0:7 * 0.1)))
  expect_task(predict_pipeop(pop, list(make_task(cumsum(c(0, rep(0.1, 7L))))))[[1L]])
})
