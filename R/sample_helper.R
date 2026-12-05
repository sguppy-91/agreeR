# Sample helper added to verify the automated PR review webhook.
add_one <- function(x) {
  if (!is.numeric(x)) {
    stop("x must be numeric")
  }
  x + 1
}
