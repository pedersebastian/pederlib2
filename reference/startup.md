# Start up

Attaches commonly used packages and sets ggplot2 defaults:

- tidyverse and readxl are always attached.

- With `tidymodels = TRUE`, the core tidymodels packages are attached
  too.

Geom defaults for points and rectangles are set to a dark blue, and
[`theme_pedr()`](https://pedersebastian.github.io/pederlib2/reference/theme_pedr.md)
becomes the active theme.

## Usage

``` r
startup(..., tidymodels = FALSE, quiet = FALSE)
```

## Arguments

- ...:

  **\[deprecated\]** Previously `startup(2)` attached tidymodels; use
  `tidymodels = TRUE` instead.

- tidymodels:

  If `TRUE`, also attach the core tidymodels packages.

- quiet:

  If `TRUE`, suppresses all messages.

## Value

The names of the attached packages, invisibly.

## Examples

``` r
startup()
#> ── Attaching packs: ────────────────────────────────────────────────────────────
#> 
#> ───────────────────────────────  * Tidyverse: *  ───────────────────────────────
#> — ✔ ggplot2      4.0.5     
#> — ✔ tibble       3.3.1     
#> — ✔ tidyr        1.3.2     
#> — ✔ readr        2.2.0     
#> — ✔ purrr        1.2.2     
#> — ✔ dplyr        1.2.1     
#> — ✔ stringr      1.6.0     
#> — ✔ forcats      1.0.1     
#> — ✔ lubridate    1.9.5     
#> ✔ readxl       1.6.0     
#> ✔ Geom defaults updated
#> ✔ Theme set to theme_pedr()
#> ! Can not find the font "BentonSans Regular", will use the standard font.
startup(tidymodels = TRUE, quiet = TRUE)
```
