#' Check a numeric vector before calculation
#'
#' @param x Object supplied by the user.
#'
#' @return Numeric vector after removing missing values.
#' @keywords internal
validate_numeric_vector <- function(x) {
  if (!is.numeric(x)) {
    stop("`x` must be a numeric vector.", call. = FALSE)
  }

  if (length(x) == 0) {
    stop("`x` must contain at least one value.", call. = FALSE)
  }

  clean_x <- x[!is.na(x)]

  if (length(clean_x) == 0) {
    stop("`x` must contain at least one non-missing value.", call. = FALSE)
  }

  clean_x
}

#' Calculate the arithmetic mean
#'
#' Calculates the arithmetic mean after removing missing values.
#'
#' @param x A numeric vector.
#'
#' @return A numeric value.
#' @export
#'
#' @examples
#' calc_mean(c(1, 2, 3, 4, 5))
#' calc_mean(c(10, NA, 20))
calc_mean <- function(x) {
  clean_x <- validate_numeric_vector(x)

  mean(clean_x)
}

#' Calculate the median
#'
#' Calculates the median after removing missing values.
#'
#' @param x A numeric vector.
#'
#' @return A numeric value.
#' @export
#'
#' @examples
#' calc_median(c(1, 2, 3, 4, 5))
#' calc_median(c(1, 2, 3, 4))
calc_median <- function(x) {
  clean_x <- validate_numeric_vector(x)

  stats::median(clean_x)
}

#' Calculate the mode
#'
#' Calculates the statistical mode after removing missing values.
#'
#' If no value is repeated, `NA_real_` is returned. If there is a tie, all modal
#' values are returned in ascending order.
#'
#' @param x A numeric vector.
#'
#' @return Numeric vector containing the mode or modes.
#' @export
#'
#' @examples
#' calc_mode(c(1, 2, 2, 3, 4))
#' calc_mode(c(1, 1, 2, 2, 3))
#' calc_mode(c(1, 2, 3))
calc_mode <- function(x) {
  clean_x <- validate_numeric_vector(x)
  counts <- table(clean_x)
  max_count <- max(counts)

  if (max_count == 1) {
    return(NA_real_)
  }

  sort(as.numeric(names(counts[counts == max_count])))
}

#' Calculate the first quartile
#'
#' Calculates Q1 using R's default quantile method (`type = 7`).
#'
#' @param x A numeric vector.
#'
#' @return A numeric value.
#' @export
#'
#' @examples
#' calc_q1(c(1, 2, 3, 4, 5))
#' calc_q1(c(10, 20, NA, 40))
calc_q1 <- function(x) {
  clean_x <- validate_numeric_vector(x)

  stats::quantile(clean_x, probs = 0.25, names = FALSE, type = 7)
}

#' Calculate the third quartile
#'
#' Calculates Q3 using R's default quantile method (`type = 7`).
#'
#' @param x A numeric vector.
#'
#' @return A numeric value.
#' @export
#'
#' @examples
#' calc_q3(c(1, 2, 3, 4, 5))
#' calc_q3(c(10, 20, NA, 40))
calc_q3 <- function(x) {
  clean_x <- validate_numeric_vector(x)

  stats::quantile(clean_x, probs = 0.75, names = FALSE, type = 7)
}

#' Calculate the interquartile range
#'
#' Calculates the interquartile range as Q3 - Q1.
#'
#' @param x A numeric vector.
#'
#' @return A numeric value.
#' @export
#'
#' @examples
#' calc_iqr(c(1, 2, 3, 4, 5))
#' calc_iqr(c(10, 20, NA, 40))
calc_iqr <- function(x) {
  clean_x <- validate_numeric_vector(x)
  quartiles <- stats::quantile(clean_x, probs = c(0.25, 0.75), names = FALSE, type = 7)

  quartiles[2] - quartiles[1]
}
