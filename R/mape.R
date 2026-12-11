#' Mean Absolute Percentage Error
#'
#' Computes the mean absolute percentage error between two measurements
#' along with bootstrap confidence intervals
#'
#' @details
#' MAPE divides by the reference value, so it is undefined when any reference
#' measurement is zero; `mape()` stops with an error in that case. Pairs with
#' missing values are dropped when `na_rm = TRUE`; with `na_rm = FALSE`,
#' missing values raise an error because the estimate would otherwise be `NA`.
#' If no complete pairs remain after missing-value handling, `mape()` stops
#' with an error.
#'
#' @param data A data frame containing the paired measurements from both methods.
#' @param reference Character string naming the column with the reference method measurements.
#' @param comparison Character string naming the column with the comparison method measurements
#' @param conf Confidence level of the bootstrap confidence intervals.
#' @param R Number of bootstrap replicates passed to [boot::boot()].
#' @param na_rm Logical. If `TRUE`, rows with missing values are dropped before analysis.
#' @param ci_type Type of bootstrap confidence interval: `"perc"` (percentile) or `"bca"` (bias corrected and accelerated; the default), passed to [boot::boot.ci()].
#'
#' @return A tibble with one row of estimates (MAPE, lower CI, upper CI) giving the point estimate and its confidence interval.
#'
#' @references
#' Kim, S., & Kim, H. (2016). A new metric of absolute percentage error for intermittent demand forecasts. _International Journal of Forecasting_, _32_, 669-679
#'
#' Warneke, K., Siegel, S. D., Afonso, J., & Wallot, S. (2025). What the mean absolute percentage error (MAPE) should adopt from Bland-Altman analyses. _German Journal of Exercise and Sport Research_, _Epub ahead of print_
#'
#' @export

mape <- function(
  data,
  reference,
  comparison,
  conf = 0.95,
  R = 2000,
  na_rm = TRUE,
  ci_type = c("bca", "perc")
) {
  df <- tidyr::tibble(
    reference = data[[reference]],
    comparison = data[[comparison]]
  )

  if (na_rm) {
    df <- tidyr::drop_na(df)
  }

  if (nrow(df) == 0) {
    stop("No complete pairs of measurements available.")
  }

  if (!na_rm && anyNA(df)) {
    stop(
      "Missing values are present with `na_rm = FALSE`. ",
      "Set `na_rm = TRUE` to drop incomplete pairs before analysis."
    )
  }

  if (any(df$reference == 0)) {
    stop("MAPE is undefined when a reference value is zero.")
  }

  ci_type <- match.arg(ci_type)
  # boot.ci names its result component "percent" for type = "perc"
  ci_component <- switch(ci_type, perc = "percent", bca = "bca")

  stat <- function(d, i) {
    c(
      "MAPE" = mean(abs((d$reference[i] - d$comparison[i]) / d$reference[i])) *
        100
    )
  }

  boot_out <- boot::boot(df, statistic = stat, R = R)

  purrr::map(seq_along(boot_out$t0), \(i) {
    b <- boot::boot.ci(boot_out, type = ci_type, conf = conf, index = i)[[
      ci_component
    ]][4:5]
    tidyr::tibble(
      parameter = names(boot_out$t0)[[i]],
      estimate = unname(boot_out$t0)[[i]],
      lower_ci = b[1],
      upper_ci = b[2]
    )
  }) |>
    purrr::list_rbind()
}
