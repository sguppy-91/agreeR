set.seed(123)
# larger n than the other test files: BCa intervals warn
# ("extreme order statistics used as endpoints") with very small samples
n <- 200
a <- rnorm(n, 50, 5)
b <- a + rnorm(n, 1, 1)
dat <- data.frame(a = a, b = b)

test_that("mape returns a one-row tibble with the MAPE estimate and CI", {
  res <- mape(dat, reference = "a", comparison = "b", R = 500)

  expect_s3_class(res, "tbl_df")
  expect_named(res, c("parameter", "estimate", "lower_ci", "upper_ci"))
  expect_equal(nrow(res), 1L)
  expect_equal(res$parameter, "MAPE")
  expect_true(res$lower_ci < res$upper_ci)
})

test_that("mape point estimate matches the closed-form MAPE", {
  res <- mape(dat, reference = "a", comparison = "b", R = 500)

  expect_equal(res$estimate, mean(abs((a - b) / a)) * 100)
})

test_that("mape works with arbitrary column names", {
  dat2 <- data.frame(actual_1RM = a, Gen_V30 = b)
  res <- mape(dat2, reference = "actual_1RM", comparison = "Gen_V30", R = 500)

  expect_equal(res$estimate, mean(abs((a - b) / a)) * 100)
  expect_true(is.finite(res$lower_ci) && is.finite(res$upper_ci))
})

test_that("mape returns wider intervals for higher conf", {
  res95 <- mape(dat, reference = "a", comparison = "b", conf = 0.95, R = 500)
  res90 <- mape(dat, reference = "a", comparison = "b", conf = 0.90, R = 500)

  expect_equal(res95$estimate, res90$estimate)
  width95 <- res95$upper_ci - res95$lower_ci
  width90 <- res90$upper_ci - res90$lower_ci
  expect_true(width95 > width90)
})

test_that("mape supports percentile bootstrap intervals", {
  res <- mape(dat, reference = "a", comparison = "b", R = 500, ci_type = "perc")

  expect_equal(nrow(res), 1L)
  expect_equal(res$parameter, "MAPE")
  expect_true(res$lower_ci < res$upper_ci)
})

test_that("mape drops missing values when na_rm = TRUE", {
  dat_na <- dat
  dat_na$a[1] <- NA
  res <- mape(dat_na, reference = "a", comparison = "b", R = 500)

  expect_equal(res$estimate, mean(abs((dat_na$a - dat_na$b) / dat_na$a), na.rm = TRUE) * 100)
})

test_that("mape with na_rm = FALSE matches on complete data", {
  res_default <- mape(dat, reference = "a", comparison = "b", R = 500)
  res_no_rm <- mape(dat, reference = "a", comparison = "b", na_rm = FALSE, R = 500)

  expect_equal(res_no_rm$estimate, res_default$estimate)
})

test_that("mape rejects an invalid ci_type", {
  expect_error(mape(dat, reference = "a", comparison = "b", ci_type = "bogus"))
})

test_that("mape errors on a zero reference value", {
  dat_zero <- dat
  dat_zero$a[1] <- 0

  expect_error(
    mape(dat_zero, reference = "a", comparison = "b", R = 100),
    "zero"
  )
})

test_that("mape errors on missing values when na_rm = FALSE", {
  dat_na <- dat
  dat_na$a[1] <- NA

  expect_error(
    mape(dat_na, reference = "a", comparison = "b", na_rm = FALSE, R = 100),
    "na_rm"
  )
})

test_that("mape errors when no complete pairs remain", {
  dat_all_na <- dat
  dat_all_na$a <- NA_real_

  expect_error(
    mape(dat_all_na, reference = "a", comparison = "b", R = 100),
    "No complete pairs"
  )
})

test_that("mape drops an incomplete pair before the zero-reference check", {
  dat_mixed <- dat
  dat_mixed$a[1] <- 0
  dat_mixed$b[1] <- NA

  res <- mape(dat_mixed, reference = "a", comparison = "b", R = 500)
  expect_equal(
    res$estimate,
    mean(abs((dat_mixed$a[-1] - dat_mixed$b[-1]) / dat_mixed$a[-1])) * 100
  )
})
