test_that("mean and median handle typical numeric input", {
  expect_equal(calc_mean(c(1, 2, 3, 4, 5)), 3)
  expect_equal(calc_mean(c(10, NA, 20)), 15)

  expect_equal(calc_median(c(1, 2, 3, 4, 5)), 3)
  expect_equal(calc_median(c(1, 2, 3, 4)), 2.5)
})

test_that("calc_mode handles one mode, ties, and no mode", {
  expect_equal(calc_mode(c(1, 2, 2, 3)), 2)
  expect_equal(calc_mode(c(1, 1, 2, 2, 3)), c(1, 2))
  expect_true(is.na(calc_mode(c(1, 2, 3))))
})

test_that("quartiles and IQR use the standard R definition", {
  x <- c(1, 2, 3, 4, 5)

  expect_equal(calc_q1(x), 2)
  expect_equal(calc_q3(x), 4)
  expect_equal(calc_iqr(x), 2)
})

test_that("single non-missing value is valid input", {
  expect_equal(calc_mean(5), 5)
  expect_equal(calc_median(5), 5)
  expect_true(is.na(calc_mode(5)))
  expect_equal(calc_q1(5), 5)
  expect_equal(calc_q3(5), 5)
  expect_equal(calc_iqr(5), 0)
})

test_that("invalid inputs fail before calculation", {
  expect_error(calc_mean(character()), "`x` must be a numeric vector")
  expect_error(calc_mean(numeric()), "`x` must contain at least one value")
  expect_error(calc_mean(c(NA_real_, NA_real_)), "`x` must contain at least one non-missing value")
})
