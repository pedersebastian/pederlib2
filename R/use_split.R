#' Generate code for splitting data into training, testing and resamples
#'
#' @description
#' `r lifecycle::badge("experimental")`
#'
#' In the spirit of the [usemodels](https://usemodels.tidymodels.org/)
#' package, `use_split()` writes the boilerplate code for an initial
#' training/testing split and a set of resamples of the training data. The
#' code is printed to the console (and optionally copied to the clipboard),
#' ready to be pasted into a script.
#'
#' @param data A data frame. The expression used is reused in the generated
#'   code, so pass the data by name (e.g. `use_split(mtcars)`).
#' @param strata Optional variable in `data` to stratify by, as a bare name or
#'   a string. Used both for the initial split and for the resamples.
#' @param resamples Type of resampling. One of `"auto"` (default), `"vfold"`,
#'   `"bootstraps"` or `"none"`. `"auto"` uses bootstraps for data with
#'   1000 rows or fewer and V-fold cross-validation otherwise.
#' @param times Number of resamples: number of folds for `"vfold"` (default
#'   10) or number of bootstrap samples for `"bootstraps"` (default 25).
#' @param prop Proportion of data to put in the training set. Passed on to
#'   `rsample::initial_split()`.
#' @param prefix Prefix for the generated object names. Defaults to the name
#'   of `data`, or `"data"` if `data` is not a plain name.
#' @param clipboard Should the code also be copied to the clipboard? Requires
#'   the clipr package.
#'
#' @returns The generated code as a character vector (one element per line),
#'   invisibly.
#' @export
#'
#' @examples
#' use_split(mtcars, strata = mpg)
#'
#' use_split(iris, strata = "Species", resamples = "vfold", times = 5)
#'
#' use_split(mtcars, resamples = "none", prop = 0.8, prefix = "cars")
use_split <- function(
  data,
  strata = NULL,
  resamples = c("auto", "vfold", "bootstraps", "none"),
  times = NULL,
  prop = 3 / 4,
  prefix = NULL,
  clipboard = FALSE
) {
  data_expr <- enexpr(data)
  if (!is.data.frame(data)) {
    cli::cli_abort(
      "{.arg data} must be a data frame, not {.obj_type_friendly {data}}."
    )
  }

  strata_quo <- enquo(strata)
  strata_name <- NULL
  if (!quo_is_null(strata_quo)) {
    strata_name <- as_name(strata_quo)
    if (!strata_name %in% names(data)) {
      cli::cli_abort(
        "Can't find column {.var {strata_name}} in {.arg data}."
      )
    }
  }

  resamples <- arg_match(resamples)
  if (resamples == "auto") {
    resamples <- if (nrow(data) <= 1000) "bootstraps" else "vfold"
  }

  if (is.null(times)) {
    times <- switch(resamples, vfold = 10L, bootstraps = 25L, NULL)
  } else if (
    !is.numeric(times) ||
      length(times) != 1 ||
      is.na(times) ||
      times != trunc(times) ||
      times < 2
  ) {
    cli::cli_abort("{.arg times} must be a single whole number >= 2.")
  }

  if (
    !is.numeric(prop) ||
      length(prop) != 1 ||
      is.na(prop) ||
      prop <= 0 ||
      prop >= 1
  ) {
    cli::cli_abort("{.arg prop} must be a single number between 0 and 1.")
  }

  if (is.null(prefix)) {
    prefix <- if (is_symbol(data_expr)) as_string(data_expr) else "data"
  }
  if (!is_string(prefix) || prefix == "") {
    cli::cli_abort("{.arg prefix} must be a single non-empty string.")
  }
  prefix <- make.names(prefix)

  code <- split_code(
    data_text = expr_text(data_expr),
    prefix = prefix,
    strata = strata_name,
    resamples = resamples,
    times = times,
    prop = prop
  )

  writeLines(code)

  if (clipboard) {
    check_installed("clipr", reason = "to copy code to the clipboard.")
    clipr::write_clip(code, object_type = "character")
    cli::cli_alert_success("Code copied to the clipboard.")
  }

  invisible(code)
}

split_code <- function(data_text, prefix, strata, resamples, times, prop) {
  strata_arg <- if (is.null(strata)) "" else paste0(", strata = ", strata)
  prop_arg <- if (isTRUE(all.equal(prop, 3 / 4))) {
    ""
  } else {
    paste0(", prop = ", format(prop, digits = 3))
  }
  split_name <- paste0(prefix, "_split")
  train_name <- paste0(prefix, "_train")

  code <- c(
    "library(tidymodels)",
    "",
    new_seed(),
    paste0(
      split_name,
      " <- initial_split(",
      data_text,
      prop_arg,
      strata_arg,
      ")"
    ),
    paste0(train_name, " <- training(", split_name, ")"),
    paste0(prefix, "_test <- testing(", split_name, ")")
  )

  if (resamples != "none") {
    resample_call <- switch(
      resamples,
      vfold = paste0("vfold_cv(", train_name, ", v = ", times, strata_arg, ")"),
      bootstraps = paste0(
        "bootstraps(",
        train_name,
        ", times = ",
        times,
        strata_arg,
        ")"
      )
    )
    code <- c(
      code,
      "",
      new_seed(),
      paste0(prefix, "_folds <- ", resample_call)
    )
  }

  code
}

new_seed <- function() {
  paste0("set.seed(", sample.int(1e5, 1), ")")
}
