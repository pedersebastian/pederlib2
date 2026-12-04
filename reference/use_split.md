# Generate code for splitting data into training, testing and resamples

**\[experimental\]**

In the spirit of the [usemodels](https://usemodels.tidymodels.org/)
package, `use_split()` writes the boilerplate code for an initial
training/testing split and a set of resamples of the training data. The
code is printed to the console (and optionally copied to the clipboard),
ready to be pasted into a script.

## Usage

``` r
use_split(
  data,
  strata = NULL,
  resamples = c("auto", "vfold", "bootstraps", "none"),
  times = NULL,
  prop = 3/4,
  prefix = NULL,
  clipboard = FALSE
)
```

## Arguments

- data:

  A data frame. The expression used is reused in the generated code, so
  pass the data by name (e.g. `use_split(mtcars)`).

- strata:

  Optional variable in `data` to stratify by, as a bare name or a
  string. Used both for the initial split and for the resamples.

- resamples:

  Type of resampling. One of `"auto"` (default), `"vfold"`,
  `"bootstraps"` or `"none"`. `"auto"` uses bootstraps for data with
  1000 rows or fewer and V-fold cross-validation otherwise.

- times:

  Number of resamples: number of folds for `"vfold"` (default 10) or
  number of bootstrap samples for `"bootstraps"` (default 25).

- prop:

  Proportion of data to put in the training set. Passed on to
  [`rsample::initial_split()`](https://rsample.tidymodels.org/reference/initial_split.html).

- prefix:

  Prefix for the generated object names. Defaults to the name of `data`,
  or `"data"` if `data` is not a plain name.

- clipboard:

  Should the code also be copied to the clipboard? Requires the clipr
  package.

## Value

The generated code as a character vector (one element per line),
invisibly.

## Examples

``` r
use_split(mtcars, strata = mpg)
#> library(tidymodels)
#> 
#> set.seed(54679)
#> mtcars_split <- initial_split(mtcars, strata = mpg)
#> mtcars_train <- training(mtcars_split)
#> mtcars_test <- testing(mtcars_split)
#> 
#> set.seed(75839)
#> mtcars_folds <- bootstraps(mtcars_train, times = 25, strata = mpg)

use_split(iris, strata = "Species", resamples = "vfold", times = 5)
#> library(tidymodels)
#> 
#> set.seed(30566)
#> iris_split <- initial_split(iris, strata = Species)
#> iris_train <- training(iris_split)
#> iris_test <- testing(iris_split)
#> 
#> set.seed(18991)
#> iris_folds <- vfold_cv(iris_train, v = 5, strata = Species)

use_split(mtcars, resamples = "none", prop = 0.8, prefix = "cars")
#> library(tidymodels)
#> 
#> set.seed(50628)
#> cars_split <- initial_split(mtcars, prop = 0.8)
#> cars_train <- training(cars_split)
#> cars_test <- testing(cars_split)
```
