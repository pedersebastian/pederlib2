test_that("Checking clean version", {
  expect_setequal(.packages(), base_pkg)
})

# startup() changes global ggplot2 state; restore it so later tests
# (e.g. the vdiffr snapshots) don't depend on test order.
local_ggplot2_state <- function(env = parent.frame()) {
  old_theme <- ggplot2::theme_get()
  withr::defer(
    {
      ggplot2::reset_geom_defaults()
      ggplot2::theme_set(old_theme)
    },
    envir = env
  )
}

test_that("startup() attaches packages", {
  skip_if_not_installed("tidyverse")
  skip_if_not_installed("readxl")
  local_ggplot2_state()

  expect_setequal(startup(quiet = TRUE), type_1_pkg)

  skip_if_not_installed("tidymodels")
  expect_setequal(startup(2, quiet = TRUE), c(type_1_pkg, type_2_pkg))
})

test_that("startup() sets theme and geom defaults", {
  skip_if_not_installed("tidyverse")
  skip_if_not_installed("readxl")
  local_ggplot2_state()

  startup(quiet = TRUE)

  expect_equal(
    ggplot2::get_geom_defaults("point")$colour,
    "#1d3557"
  )
  expect_equal(ggplot2::theme_get(), theme_pedr())
})

test_that("startup() reports what it did unless quiet", {
  skip_if_not_installed("tidyverse")
  skip_if_not_installed("readxl")
  local_ggplot2_state()

  msgs <- capture_messages(capture_output(startup()))
  expect_match(msgs, "Attaching packs", all = FALSE)
  expect_match(msgs, "Theme set to", all = FALSE)
  expect_silent(startup(quiet = TRUE))
})
