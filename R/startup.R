#' Start up
#'
#' @description
#' Attaches commonly used packages and sets ggplot2 defaults:
#' - tidyverse and readxl are always attached.
#' - With `tidymodels = TRUE`, the core tidymodels packages are attached too.
#'
#' Geom defaults for points and rectangles are set to a dark blue, and
#' [theme_pedr()] becomes the active theme.
#'
#' @param ... `r lifecycle::badge("deprecated")` Previously `startup(2)`
#'   attached tidymodels; use `tidymodels = TRUE` instead.
#' @param tidymodels If `TRUE`, also attach the core tidymodels packages.
#' @param quiet If `TRUE`, suppresses all messages.
#'
#' @returns The names of the attached packages, invisibly.
#' @export
#'
#' @examplesIf rlang::is_installed(c("tidyverse", "readxl"))
#' startup()
#'
#' @examplesIf rlang::is_installed(c("tidyverse", "readxl", "tidymodels"))
#' startup(tidymodels = TRUE, quiet = TRUE)
startup <- function(..., tidymodels = FALSE, quiet = FALSE) {
  if (rlang::dots_n(...) > 0) {
    dots <- unlist(rlang::dots_list(...))
    lifecycle::deprecate_warn(
      when = "0.2.0",
      what = "startup(...)",
      with = "startup(tidymodels)"
    )
    tidymodels <- tidymodels || 2 %in% dots
  }
  if (!rlang::is_bool(tidymodels)) {
    cli::cli_abort("{.arg tidymodels} must be `TRUE` or `FALSE`.")
  }
  if (!rlang::is_bool(quiet)) {
    cli::cli_abort("{.arg quiet} must be `TRUE` or `FALSE`.")
  }

  type_1 <- c(
    "ggplot2",
    "tibble",
    "tidyr",
    "readr",
    "purrr",
    "dplyr",
    "stringr",
    "forcats",
    "lubridate"
  )

  type_2 <- c(
    "broom",
    "dials",
    "infer",
    "modeldata",
    "parsnip",
    "recipes",
    "rsample",
    "tailor",
    "tune",
    "workflows",
    "workflowsets",
    "yardstick"
  )

  attached_pkg <- c(type_1, "readxl")

  rlang::check_installed(c("tidyverse", "readxl"))
  if (tidymodels) {
    rlang::check_installed(type_2)
  }

  ggplot2::update_geom_defaults("rect", list(fill = "#1d3557", alpha = 0.9))
  ggplot2::update_geom_defaults("point", list(color = "#1d3557", alpha = 0.9))
  # Hold back theme_pedr()'s messages (e.g. a missing font) so `quiet`
  # can silence them and they are shown after the package overview.
  theme_msgs <- character()
  theme <- withCallingHandlers(
    theme_pedr(),
    message = function(cnd) {
      theme_msgs <<- c(theme_msgs, conditionMessage(cnd))
      invokeRestart("muffleMessage")
    }
  )
  ggplot2::theme_set(theme)

  for (pkg in c("tidyverse", "readxl")) {
    attach_pkg(pkg)
  }

  type_1_info <- c(
    cli::rule(center = cli::col_blue(" * Tidyverse: * ")),
    print_pkgs(type_1, indent = TRUE),
    print_pkgs("readxl", indent = FALSE)
  )

  type_2_info <- NULL
  if (tidymodels) {
    for (pkg in type_2) {
      attach_pkg(pkg)
    }
    type_2_info <- c(
      cli::rule(center = cli::col_blue(" * Tidymodels: * ")),
      print_pkgs(type_2, indent = TRUE)
    )
    attached_pkg <- c(attached_pkg, type_2)
  }

  msg <- c(
    cli::rule(cli::style_bold("Attaching packs:")),
    "",
    type_1_info,
    if (!is.null(type_2_info)) c("", type_2_info)
  )

  if (!quiet) {
    message(paste(msg, collapse = "\n"))
    cli::cli_alert_success("Geom defaults updated")
    cli::cli_alert_success("Theme set to theme_pedr()")
    for (msg in theme_msgs) {
      message(msg, appendLF = FALSE)
    }
  }
  invisible(attached_pkg)
}

attach_pkg <- function(pkg) {
  suppressWarnings(
    suppressPackageStartupMessages(
      library(pkg, character.only = TRUE, warn.conflicts = FALSE)
    )
  )
}

print_pkgs <- function(pkgs, indent = FALSE) {
  vapply(pkgs, print_pkg, character(1), indent = indent, USE.NAMES = FALSE)
}

print_pkg <- function(pkg, indent = FALSE, symbol = cli::symbol$tick) {
  version <- as.character(utils::packageVersion(pkg))

  out <- paste0(
    cli::col_green(symbol),
    " ",
    cli::col_blue(format(pkg, width = 12)),
    " ",
    cli::ansi_align(version, 10)
  )
  if (indent) {
    return(paste0(
      cli::style_bold(cli::symbol$em_dash),
      " ",
      out
    ))
  }
  out
}
