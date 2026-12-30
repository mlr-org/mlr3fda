test_that("PipeOpFDABsignal - basic properties", {
  pop = po("fda.bsignal")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.bsignal")
})

test_that("PipeOpFDABsignal works", {
  skip_if_not_installed("FDboost")
  skip_if_not_installed("mboost")

  task = tsk("fuel")
  pop = po("fda.bsignal")
  task_bsignal = train_pipeop(pop, list(task))[[1L]]
  new_data = task_bsignal$data()
  expect_task(task_bsignal)
  expect_shape(new_data, dim = c(129L, 30L))
  expect_match(setdiff(names(new_data), c("heatan", "h2o")), "^(NIR|UVVIS)_bsig_[0-9]+$")

  # does not touch irreg
  task = tsk("dti")
  task_bsignal = train_pipeop(po("fda.bsignal"), list(task))[[1L]]
  expect_set_equal(task_bsignal$feature_names, task$feature_names)
})

test_that("PipeOpFDABsignal uses argument values", {
  skip_if_not_installed("FDboost")
  skip_if_not_installed("mboost")

  arg = c(0, 0.01, 0.05, 0.1, 0.2, 0.4, 0.6, 0.8, 0.9, 1)
  x = tf::tfd(matrix(sin(seq_len(50L)), nrow = 5L), arg = arg)
  task = as_task_regr(data.table(y = 1:5, x = x), target = "y")
  task_bsignal = train_pipeop(po("fda.bsignal", knots = 3L), list(task))[[1L]]
  new_data = task_bsignal$data(cols = task_bsignal$feature_names)
  expected = suppressMessages(FDboost::bsignal(as.matrix(x), s = arg, knots = 3L))
  expected = mboost::extract(expected, what = "design")
  expect_equal(unname(as.matrix(new_data)), unname(as.matrix(expected)))
})

test_that("PipeOpFDABsignal requires the grid range from training", {
  skip_if_not_installed("FDboost")
  skip_if_not_installed("mboost")

  make_task = function(arg) {
    x = tf::tfd(matrix(sin(seq_len(5L * length(arg))), nrow = 5L), arg = arg)
    as_task_regr(data.table(x = x, y = 1:5), target = "y")
  }
  pop = po("fda.bsignal", knots = 3L)
  train_pipeop(pop, list(make_task(seq(0, 1, length.out = 20L))))
  expect_task(predict_pipeop(pop, list(make_task(seq(0, 1, length.out = 30L))))[[1L]])
  expect_error(predict_pipeop(pop, list(make_task(seq(0, 2, length.out = 20L)))), "Grid range of column 'x' does not")
})
