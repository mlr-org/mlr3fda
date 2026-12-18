test_that("PipeOpFDATsfeatures - basic properties", {
  pop = po("fda.tsfeats")
  expect_pipeop(pop)
  expect_identical(pop$id, "fda.tsfeats")
})

test_that("PipeOpFDATsfeatures works", {
  skip_if_not_installed("tsfeatures")

  task = tsk("fuel")
  pop = po("fda.tsfeats")
  task_tsfeats = train_pipeop(pop, list(task))[[1L]]
  new_data = task_tsfeats$data()
  expect_task(task_tsfeats)
  expect_shape(new_data, dim = c(129L, 34L))
  expect_match(setdiff(names(new_data), c("heatan", "h2o")), "^(NIR|UVVIS)_")

  # single feature works
  pop = po("fda.tsfeats", features = "entropy")
  task_tsfeats = train_pipeop(pop, list(task))[[1L]]
  new_data = task_tsfeats$data()
  expect_data_table(new_data, types = "numeric")
  expect_shape(new_data, dim = c(129L, 4L))
  expect_named(new_data, c("heatan", "h2o", "NIR_entropy", "UVVIS_entropy"))

  # multiple features work
  pop = po("fda.tsfeats", features = c("frequency", "stl_features"))
  task_tsfeats = train_pipeop(pop, list(task))[[1L]]
  new_data = task_tsfeats$data()
  expect_data_table(new_data, types = "numeric")
  expect_shape(new_data, dim = c(129L, 20L))
  expect_match(setdiff(names(new_data), c("heatan", "h2o")), "NIR_|UVVIS_")

  # irregular data works
  task = tsk("dti")
  pop = po("fda.tsfeats")
  task_tsfeats = train_pipeop(pop, list(task))[[1L]]
  new_data = task_tsfeats$data()
  expect_task(task_tsfeats)
})
