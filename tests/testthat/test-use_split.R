test_that("use_split() generates split and bootstrap code for small data", {
  withr::local_seed(1)
  expect_output(code <- use_split(mtcars, strata = mpg))

  expect_equal(code[1], "library(tidymodels)")
  expect_match(code, "^set\\.seed\\(\\d+\\)$", all = FALSE)
  expect_true(
    "mtcars_split <- initial_split(mtcars, strata = mpg)" %in% code
  )
  expect_true("mtcars_train <- training(mtcars_split)" %in% code)
  expect_true("mtcars_test <- testing(mtcars_split)" %in% code)
  expect_true(
    "mtcars_folds <- bootstraps(mtcars_train, times = 25, strata = mpg)" %in%
      code
  )
})

test_that("use_split() uses vfold for large data when resamples = 'auto'", {
  big <- data.frame(x = seq_len(1001))
  expect_output(code <- use_split(big))
  expect_true("big_folds <- vfold_cv(big_train, v = 10)" %in% code)
})

test_that("use_split() accepts strata as a string and custom times", {
  expect_output(
    code <- use_split(iris, strata = "Species", resamples = "vfold", times = 5)
  )
  expect_true(
    "iris_folds <- vfold_cv(iris_train, v = 5, strata = Species)" %in% code
  )
})

test_that("use_split() handles prop, prefix and resamples = 'none'", {
  expect_output(
    code <- use_split(mtcars, resamples = "none", prop = 0.8, prefix = "cars")
  )
  expect_true("cars_split <- initial_split(mtcars, prop = 0.8)" %in% code)
  expect_false(any(grepl("_folds", code)))
})

test_that("use_split() falls back to 'data' prefix for non-symbol data", {
  expect_output(code <- use_split(head(mtcars, 20)))
  expect_true(
    "data_split <- initial_split(head(mtcars, 20))" %in% code
  )
})

test_that("use_split() validates its inputs", {
  expect_error(use_split(1:10), "must be a data frame")
  expect_error(use_split(mtcars, strata = nope), "Can't find column")
  expect_error(use_split(mtcars, resamples = "loo"))
  expect_error(use_split(mtcars, times = 1), "times")
  expect_error(use_split(mtcars, times = 2.5), "times")
  expect_error(use_split(mtcars, prop = 1), "prop")
  expect_error(use_split(mtcars, prefix = ""), "prefix")
})

test_that("use_split() copies the code to the clipboard when asked", {
  skip_if_not_installed("clipr")
  copied <- NULL
  local_mocked_bindings(
    write_clip = function(content, ...) copied <<- content,
    .package = "clipr"
  )

  expect_message(
    expect_output(code <- use_split(mtcars, clipboard = TRUE)),
    "copied to the clipboard"
  )
  expect_equal(copied, code)
})
