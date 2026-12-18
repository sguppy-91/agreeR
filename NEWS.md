# agreeR (development version)

# agreeR 0.3.1 (2026-12-18)
- `equiv_test()` now validates the equivalence bounds: non-numeric, non-finite, or length > 1 `lower`/`upper` values raise an informative error. Previously, character bounds silently coerced the confidence-interval comparison to string comparison (potentially wrong `equivalent` result), and `NA`/`Inf` bounds crashed cryptically
- Added testthat tests covering the new `equiv_test()` bounds validation
- `olp()` documentation now notes that the slope is a ratio of standard deviations and therefore always positive, so results are only meaningful when the two methods are positively associated
- `DESCRIPTION` now requires purrr (>= 1.0.0) for `list_rbind()`
- README AI disclosure updated to include Mistral 5 Flash
- Documentation regenerated with roxygen2 8.1.2; fixed citation italics rendering in the `centile_loa()` reference

# agreeR 0.3.0 (2026-12-11)
- New `mape()` function: calculates mean absolute percentage error with bootstrap confidence intervals
- Added testthat tests for `mape()` covering output structure, point estimate, confidence-level handling, interval types, `na_rm` behaviour, and argument validation
- README updated with the new functionality and a `mape()` example

# agreeR 0.2.0 (2026-12-02)

- New `centile_loa()` function: non-parametric centile limits of agreement, returning the median bias and empirical centile limits of agreement (2.5th/97.5th percentiles of the paired differences at the default `conf = 0.95`) with bootstrap confidence intervals (`R = 2000` replicates by default).
- `centile_loa()` supports bias-corrected and accelerated (`ci_type = "bca"`, the default) and percentile (`ci_type = "perc"`) bootstrap intervals, and drops missing values when `na_rm = TRUE`.
- ci_type is now explicitly defaulted to `"bca"` via `match.arg()` in `ba_loa()`, `olp()`, `equiv_test()`, and `centile_loa()`, making BCa the documented default interval type across the package.
- Added testthat tests for `centile_loa()` covering output structure, point estimates, confidence-level handling, interval types, `na_rm` behaviour, and argument validation.
- README updated with the new functionality and a `centile_loa()` example.


# agreeR 0.1.0 (2026-11-13)

* Initial public release.
* `ba_loa()`: Bland-Altman mean bias and 95% limits of agreement with bootstrap confidence intervals (`boot`).
* `olp()`: ordinary least products regression slope and intercept (Ludbrook, 2012) with bootstrap confidence intervals.
* `equiv_test()`: two one-sided tests (TOST) equivalence test for the mean difference, using a bootstrap confidence interval.
* Bootstrap confidence intervals can be percentile (`ci_type = "perc"`) or bias-corrected and accelerated (`ci_type = "bca"`, the default).
