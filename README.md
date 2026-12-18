# agreeR: Agreement analyses for method comparison studies

[![R-CMD-check](https://github.com/sguppy-91/agreeR/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/sguppy-91/agreeR/actions/workflows/R-CMD-check.yaml)
[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24749645.svg)](https://doi.org/10.5281/zenodo.24749645)

`agreeR` is a personal R package that automates statistical workflows I commonly use during my research investigating measurement validity in sport and exercise science.

The package was developed to reduce the need to repeatedly write custom code for common agreement analyses across projects. As such, development is guided by the practical requirements of my own research. 

## Current Functionality
agreeR provides a reproducible workflow for:
- Limits of agreement (parametric and non-parametric centile)
- Ordinary least products regression
- Equivalence tests
- Mean absolute percentage error
- Bootstrap confidence intervals (both percentile & bias corrected and accelerated)

Additional functionality will be added as future research needs arise.

## Installation
```r
# Development version
pak::pak("sguppy-91/agreeR")
```
## Example
```r
library(agreeR)

# Simulated paired measurements from a reference device and comparison methods
set.seed(123)
n <- 40
sim <- rnorm(n, mean = 100, sd = 10)
data <- data.frame(
  force_plate = sim + rnorm(n, 2, 1),
  smartphone  = sim + rnorm(n, 5, 3),
  jump_mat    = sim + rnorm(n, -1, 2),
  mocap       = sim + rnorm(n, 0, 0.5),
  LPT         = sim + rnorm(n, 0.1, 0.4)
)

# Limits of agreement with bias corrected and accelerated 95% confidence intervals 
set.seed(123)
results <- ba_loa(
  data = data,
  reference = "force_plate",
  comparison = "smartphone",
  R = 2000
)

results

# Non-parametric centile limits of agreement (median bias with 2.5th/97.5th percentile LOAs) with bias corrected and accelerated 95% confidence intervals.

set.seed(123)
results <- centile_loa(
data = data,
reference = "force_plate",
comparison = "smartphone",
R = 2000
)

results

# Ordinary least products regression with bias corrected and accelerated 95% confidence intervals
set.seed(123)
results <- olp(
  data = data,
  reference = "force_plate",
  comparison = "jump_mat",
  R = 2000
)

results

# Equivalence test for paired mean difference with bias corrected and accelerated 90% confidence intervals
set.seed(123)
results <- equiv_test(
  data = data,
  reference = "mocap",
  comparison = "LPT",
  lower = -0.05,
  upper = 0.05,
  R = 2000
)

results

# Mean absolute percentage error with bias corrected and accelerated 95% confidence intervals
set.seed(111)
results <- mape(
  data = data,
  reference = "met_cart",
  comparison = "smart_watch",
  R = 2000
)

results
```

## Development Status
`agreeR` is under development and should be considered experimental software as a result. Although the methods included in the package have been checked against the source literature outlined below, the package has been developed for my own research workflows and may contain implementation errors. Any use of the package should include independently verifying that the methods and results are appropriate for their application and consistent with the relevant source literature.

## AI Disclosure
Generative AI (Mistral Large 4 and Mistral 5 Flash, Mistral AI) is used as an agentic coding assistant during the development and maintenance of `agreeR`.

I develop the underlying statistical approaches and initial implementations independently, guided by the methodological literature cited below. Generative AI is then used to assist with code refinement, debugging, and documentation. AI-generated suggestions are critically reviewed, tested, and revised before being incorporated. 

I retain responsibility for the statistical methods, their implementation, and the correctness of the package.

## References
### Limits of agreement
- Bland, J. M., & Altman, D. G. (1986). Statistical methods for assessing agreement between two methods of clinical measurement. _Lancet_, _327_(8476), 307-310
- Bland, J. M., & Altman, D. G. (1999). Measuring agreement in method comparison studies. _Statistical Methods in Medical Research_, _8_(2), 135-160.

### Ordinary least products regression
- Ludbrook, J. (1997). Comparing methods of measurement. _Clinical and Experimental Pharmacology and Physiology_, _24_(2), 193-203.
- Ludbrook, J. (2002). Statistical techniques for comparing measurers and methods of measurement: a critical review. _Clinical and Experimental Pharmacology and Physiology_, _29_(7), 527-536.
- Ludbrook, J. (2012). A primer for biomedical scientists on how to execute Model II linear regression analysis. _Clinical and Experimental Pharmacology and Physiology_, _39_(4), 329-335.

### Equivalence tests
- Schuirmann, D. J. (1987). A comparison of the two one-sided tests procedure and the power approach for assessing equivalence of average bioavailability. _Journal of Pharmacokinetics and Biopharmaceutics_, _15_(6), 657-680.
- Dixon, P. M., Saint-Maurice, P. F., Kim, Y., Hibbing, P., Bai, Y., & Welk, G. J. (2018). A primer on the use of equivalence testing for evaluating measurement agreement. _Medicine and Science in Sports and Exercise_, _50_(4), 837-845.
- Lakens, D. (2017). Equivalence tests: A practical primer for t tests, correlations, and meta-analyses. _Social Psychological and Personality Science_, _8_(4), 355-362.

### Mean absolute percentage error
- Kim, S., & Kim, H. (2016). A new metric of absolute percentage error for intermittent demands forecasts. _International Journal of Forecasting_, _32_, 669-679
- Warneke, K., Siegel, S. D., Afonso, J., & Wallot, S. (2025). What the mean absolute percentage error (MAPE) should adopt from Bland-Altman analysis. _German Journal of Exercise and Sport Research_, _Epub ahead of print_.

### Bootstrap resampling
- Davison, A. C., & Hinkley, D. (1997). _Bootstrap methods and their application_. Cambridge University Press
- Efron, B., & Hastie, T. (2016). Bootstrap confidence intervals. In _Computer Age Statistical Inference: Algorithms, evidence, and data science_ (1st ed., pp. 181-207). Cambridge University Press
