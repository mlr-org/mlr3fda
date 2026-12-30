test_that("PipeOpFDASmooth - basic properties", {
  pop = po("fda.smooth")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.smooth")
})

test_that("PipeOpFDASmooth - args must not contain method or verbose", {
  expect_error(po("fda.smooth", args = list(verbose = TRUE)), "disjunct")
  expect_error(po("fda.smooth", args = list(method = "rollmean")), "disjunct")
})

test_that("PipeOpFDASmooth", {
  test_cca = function(method, args) {
    po_smooth = po("fda.smooth")
    x = task2$data(cols = "cca")$cca

    po_smooth$param_set$set_values(method = method, args = args)
    observed_train = train_pipeop(po_smooth, list(task2))[[1L]]$data(cols = "cca")[[1L]]
    observed_predict = predict_pipeop(po_smooth, list(task2))[[1L]]$data(cols = "cca")[[1L]]

    expected = suppressMessages(invoke(tf::tf_smooth, x = x, method = method, .args = args))

    expect_equal(observed_train, expected)
    expect_equal(observed_predict, expected)
  }

  test_nir = function(method, args) {
    po_smooth = po("fda.smooth")
    x = task1$data(cols = "NIR")$NIR

    po_smooth$param_set$set_values(method = method, args = args)
    observed_train = train_pipeop(po_smooth, list(task1))[[1L]]$data(cols = "NIR")[[1L]]
    observed_predict = predict_pipeop(po_smooth, list(task1))[[1L]]$data(cols = "NIR")[[1L]]

    expected = suppressMessages(invoke(tf::tf_smooth, x = x, method = method, .args = args))

    expect_equal(observed_train, expected)
    expect_equal(observed_predict, expected)
  }

  # regular
  task1 = tsk("fuel")
  task1$col_roles$feature = "NIR"
  # irregular
  task2 = tsk("dti")
  task2$col_roles$feature = "cca"

  test_nir("lowess", list(f = 0.3))
  test_cca("lowess", list(f = 0.2))

  test_nir("rollmean", list(k = 5))
  test_nir("rollmedian", list())
  test_nir("savgol", list())

  # verbose parameter is respected
  po_smooth = po("fda.smooth")
  po_smooth$param_set$set_values(verbose = TRUE)
  expect_message(train_pipeop(po_smooth, list(task1)), "smoother span")
  po_smooth = po("fda.smooth")
  po_smooth$param_set$set_values(verbose = FALSE)
  expect_no_message(train_pipeop(po_smooth, list(task1)))
})

test_that("PipeOpFDASmooth works on a single irregular curve during prediction", {
  task = tsk("dti")
  pop = po("fda.smooth")
  new_data = suppressWarnings(train_pipeop(pop, list(task)))[[1L]]$data(rows = 1L)
  task_pred = suppressWarnings(predict_pipeop(pop, list(task$clone(deep = TRUE)$filter(1L))))[[1L]]
  expect_equal(task_pred$data(), new_data)
})
