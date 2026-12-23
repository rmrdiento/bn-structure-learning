# Pilot experiment on ASIA: sample data, learn, evaluate, save.
# Usage: Rscript run_asia.R

library(bnlearn)
source("R/networks.R")
source("R/algorithms.R")
source("R/metrics.R")

sizes  <- c(100, 500, 1000, 5000)
reps   <- 10
alphas <- c(0.25, 0.5, 1, 2, 4)

model <- asia_network()
truth <- bn.net(model)

set.seed(1)
test <- rbn(model, 10000)

runs <- list()
for (n in sizes) for (r in seq_len(reps)) {
  set.seed(1000 * r + n)
  train <- rbn(model, n)
  for (a in names(algorithms)) {
    # small samples may miss the rare "yes" of asia and tub, bnlearn warns about it
    net <- suppressWarnings(algorithms[[a]](train))
    runs[[length(runs) + 1]] <- cbind(
      data.frame(network = "asia", algorithm = a, n = n, rep = r),
      evaluate(net, truth, train, test, alphas)
    )
  }
}
runs <- do.call(rbind, runs)
write.csv(runs, "results/asia_runs.csv", row.names = FALSE)

# Mean over repetitions. n_dag = runs whose result could be turned into a DAG.
groups <- split(runs, list(runs$algorithm, runs$n), drop = TRUE)
summary_table <- do.call(rbind, lapply(groups, function(g) data.frame(
  algorithm = g$algorithm[1], n = g$n[1],
  shd_mean = mean(g$shd), shd_sd = sd(g$shd),
  test_loglik = mean(g$test_loglik, na.rm = TRUE),
  n_dag = sum(!is.na(g$test_loglik))
)))
summary_table <- summary_table[order(summary_table$n, summary_table$shd_mean), ]
write.csv(summary_table, "results/asia_summary.csv", row.names = FALSE)
print(summary_table, row.names = FALSE, digits = 3)

# SHD against sample size
shd_mean <- tapply(runs$shd, list(runs$n, runs$algorithm), mean)[, names(algorithms)]
png("results/asia_shd.png", width = 1600, height = 1000, res = 200)
matplot(sizes, shd_mean, type = "b", log = "x", lty = 1, lwd = 2,
        pch = seq_along(algorithms), col = hcl.colors(length(algorithms), "Dark 3"),
        xaxt = "n", ylim = c(0, max(shd_mean)),
        xlab = "Sample size N (log scale)", ylab = "Mean SHD to the true CPDAG",
        main = sprintf("ASIA, %d repetitions", reps))
axis(1, at = sizes)
legend("bottomleft", names(algorithms), ncol = 2, bty = "n", lwd = 2,
       pch = seq_along(algorithms), col = hcl.colors(length(algorithms), "Dark 3"))
invisible(dev.off())

# TODO: bootstrap stability (boot.strength, averaged.network)
# TODO: other networks and sample sizes, run time
