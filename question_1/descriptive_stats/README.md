# descriptiveStats

`descriptiveStats` is a small R package for calculating common descriptive statistics.

## Functions

- `calc_mean(x)`: arithmetic mean
- `calc_median(x)`: median
- `calc_mode(x)`: statistical mode
- `calc_q1(x)`: first quartile
- `calc_q3(x)`: third quartile
- `calc_iqr(x)`: interquartile range

All functions expect a numeric vector. Missing values are removed before calculation. Empty vectors, non-numeric inputs, and vectors with only missing values return informative errors.

For `calc_mode()`, if there is no repeated value, the function returns `NA_real_`. If multiple values are tied for the highest frequency, all modes are returned in ascending order.

## Installation

From the repository root:

```r
devtools::install("question_1/descriptive_stats")
```

## Example

```r
library(descriptiveStats)

x <- c(1, 2, 2, 3, 4, 5, 5, 5, 6, 10)

calc_mean(x)
calc_median(x)
calc_mode(x)
calc_q1(x)
calc_q3(x)
calc_iqr(x)
```

## Tests

From the repository root:

```r
devtools::test("question_1/descriptive_stats")
```
