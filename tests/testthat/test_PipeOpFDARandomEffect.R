test_that("PipeOpFDARandomEffect - basic properties", {
  pop = po("fda.random_effect")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.random_effect")
})

test_that("PipeOpFDARandomEffect works", {
  skip_if_not_installed("lme4")

  task = tsk("fuel")
  pop = po("fda.random_effect")
  task_fre = suppressWarnings(train_pipeop(pop, list(task))[[1L]])
  new_data = task_fre$data()
  expect_task(task_fre)
  expect_shape(new_data, dim = c(129L, 6L))
  expect_named(
    new_data,
    c("heatan", "h2o", "NIR_random_intercept", "NIR_random_slope", "UVVIS_random_intercept", "UVVIS_random_slope")
  )

  # irregular data works
  task = tsk("dti")
  pop = po("fda.random_effect")
  task_fre = train_pipeop(pop, list(task))[[1L]]
  new_data = task_fre$data()
  expect_task(task_fre)
  expect_shape(new_data, dim = c(340L, 6L))
  expect_named(
    new_data,
    c("pasat", "sex", "cca_random_intercept", "cca_random_slope", "rcst_random_intercept", "rcst_random_slope")
  )
})

test_that("PipeOpFDARandomEffect uses the model from training during prediction", {
  skip_if_not_installed("lme4")

  # regular and irregular data
  for (task in list(tsk("fuel")$select("NIR"), tsk("dti")$select("cca"))) {
    x = task$data(cols = task$feature_names)[[1L]]
    pop = po("fda.random_effect")
    new_data = suppressWarnings(train_pipeop(pop, list(task)))[[1L]]$data()[, 2:3]
    model = suppressWarnings(lme4::lmer(value ~ arg + (1 + arg | id), data = as.data.frame(x, unnest = TRUE)))
    expect_equal(new_data, as.data.table(lme4::ranef(model)$id), ignore_attr = TRUE)

    # features do not depend on the other curves
    for (rows in list(1L, 1:5)) {
      task_pred = predict_pipeop(pop, list(task$clone(deep = TRUE)$filter(rows)))[[1L]]
      expect_equal(task_pred$data()[, 2:3], new_data[rows])
    }
  }
})

test_that("PipeOpFDARandomEffect handles missing curves", {
  skip_if_not_installed("lme4")

  # regular and irregular data
  for (task in list(tsk("fuel")$select("NIR"), tsk("dti")$select("cca"))) {
    dt = task$data()
    dt[[task$feature_names]][2L] = NA
    task = as_task_regr(dt, target = task$target_names)
    pop = po("fda.random_effect")
    new_data = suppressWarnings(train_pipeop(pop, list(task)))[[1L]]$data()[, 2:3]
    expect_identical(which(rowSums(is.na(new_data)) > 0), 2L)

    task_pred = predict_pipeop(pop, list(task$clone(deep = TRUE)$filter(2L)))[[1L]]
    expect_equal(task_pred$data()[, 2:3], new_data[2L])
  }
})
