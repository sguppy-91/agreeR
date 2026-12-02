set.seed(123)
# larger n than the other test files: BCa intervals for extreme centiles
# warn ("extreme order statistics used as endpoints") with very small samples
n <- 200
a <- rnorm(n, 50, 5)
b <- a + rnorm(n, 1, 1)
dat <- data.frame(a = a, b = b)

test_that("centile_loa returns median bias and centile limits of agreement", {
  res <- centile_loa(dat, reference = "a", comparison = "b", R = 500)

  expect_s3_class(res, "tbl_df")
  expect_named(res, c("metric", "estimate", "lower_ci", "upper_ci"))
  expect_equal(nrow(res), 3L)
  expect_equal(res$metric, c("Median bias", "Lower LOA", "Upper LOA"))

  diff <- a - b
  expect_equal(res$estimate[1], median(diff))
  expect_equal(res$estimate[2], unname(quantile(diff, 0.025)))
  expect_equal(res$estimate[3], unname(quantile(diff, 0.975)))
  expect_true(all(res$lower_ci < res$upper_ci))
})

test_that("centile_loa orders the limits around the median bias", {
  res <- centile_loa(dat, reference = "a", comparison = "b", R = 500)
  expect_true(res$estimate[2] < res$estimate[1])
  expect_true(res$estimate[1] < res$estimate[3])
})

test_that("centile_loa respects the conf level for the centiles", {
  res95 <- centile_loa(dat, reference = "a", comparison = "b", conf = 0.95, R = 500)
  res90 <- centile_loa(dat, reference = "a", comparison = "b", conf = 0.90, R = 500)

  diff <- a - b
  expect_equal(res90$estimate[2], unname(quantile(diff, 0.05)))
  expect_equal(res90$estimate[3], unname(quantile(diff, 0.95)))

  width95 <- res95$estimate[3] - res95$estimate[2]
  width90 <- res90$estimate[3] - res90$estimate[2]
  expect_true(width95 > width90)
})

test_that("centile_loa supports percentile bootstrap intervals", {
  res <- centile_loa(dat, reference = "a", comparison = "b", R = 500, ci_type = "perc")
  expect_equal(nrow(res), 3L)
  expect_true(all(res$lower_ci < res$upper_ci))
})

test_that("centile_loa drops missing values when na_rm = TRUE", {
  dat_na <- dat
  dat_na$a[1] <- NA
  res <- centile_loa(dat_na, reference = "a", comparison = "b", R = 500)

  diff_na <- dat_na$a - dat_na$b
  expect_equal(res$estimate[1], median(diff_na, na.rm = TRUE))
  expect_equal(res$estimate[2], unname(quantile(diff_na, 0.025, na.rm = TRUE)))
  expect_equal(res$estimate[3], unname(quantile(diff_na, 0.975, na.rm = TRUE)))
})

test_that("centile_loa with na_rm = FALSE matches on complete data", {
  res_default <- centile_loa(dat, reference = "a", comparison = "b", R = 500)
  res_no_rm <- centile_loa(dat, reference = "a", comparison = "b", na_rm = FALSE, R = 500)
  expect_equal(res_no_rm$estimate, res_default$estimate)
})

test_that("centile_loa rejects an invalid ci_type", {
  expect_error(centile_loa(dat, reference = "a", comparison = "b", ci_type = "bogus"))
})
