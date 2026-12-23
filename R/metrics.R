# Evaluation metrics.

# Constraint-based algorithms return a partially directed graph. Parameters
# can only be fitted to a DAG, so extend it. Returns NULL if no consistent
# extension exists, which happens when CI tests contradict each other.
to_dag <- function(net) {
  if (directed(net)) return(net)
  tryCatch(cextend(net), error = function(e) NULL)
}

# BIC with penalty weight alpha: logLik - alpha * log(N) / 2 * d
bic_alpha <- function(dag, data, alpha) {
  # bnlearn warns whenever k differs from log(N) / 2, which is intended here
  suppressWarnings(
    score(dag, data, type = "bic", k = alpha * log(nrow(data)) / 2)
  )
}

# SHD between CPDAGs, log-likelihood per test row, and BIC on training data.
evaluate <- function(net, truth, train, test, alphas) {
  bic <- setNames(rep(NA_real_, length(alphas)), paste0("bic_", alphas))
  loglik <- NA_real_
  dag <- to_dag(net)
  if (!is.null(dag)) {
    # Bayesian estimates avoid zero probabilities on the test set
    fitted <- bn.fit(dag, train, method = "bayes", iss = 1)
    loglik <- as.numeric(logLik(fitted, test)) / nrow(test)
    bic[] <- vapply(alphas, function(a) bic_alpha(dag, train, a), numeric(1))
  }
  data.frame(shd = shd(net, truth), test_loglik = loglik, as.list(bic),
             check.names = FALSE)
}
