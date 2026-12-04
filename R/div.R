#' List locales
#'
#' @returns a list of locale found
#' @export
#'
#' @examplesIf .Platform$OS.type != "windows"
#' list_locale()
list_locale <- function() {
  if (is_windows()) {
    cli::cli_abort("{.fn list_locale} is not supported on Windows.")
  }
  sort(system("locale -a", intern = TRUE))
}

is_windows <- function() .Platform$OS.type == "windows"


#' Komma
#'
#' @param ... passed on to scales::comma_format
#'
#' @returns a function to use in label argument in scales in ggplot2
#' @export
#'
#' @examples
#' library(ggplot2)
#' ggplot(mtcars, aes(drat)) +
#'   geom_histogram() +
#'   scale_x_continuous(labels = komma()) +
#'   theme_minimal()
komma <- function(...) {
  scales::comma_format(decimal.mark = ",", big.mark = ".", ...)
}
