# Bayesian network structure learning: comparison of algorithms

Code for the bachelor thesis *Analýza a srovnání algoritmů pro učení struktury
bayesovských sítí* (Analysis and Comparison of Algorithms for Learning the
Structure of Bayesian Networks), CTU in Prague.

**Status: early sketch.** One pilot experiment on the ASIA network works end to
end. The full set of networks and metrics is not implemented yet.

## Run

Needs R and the [bnlearn](https://www.bnlearn.com/) package
(tested with R 4.6.2 and bnlearn 5.2.1).

```r
install.packages("bnlearn")
```

```sh
Rscript run_asia.R
```

It takes a few seconds and writes to `results/`:

- `asia_runs.csv`: every run (SHD, test log-likelihood, BIC for five values of alpha)
- `asia_summary.csv`: means over 10 repetitions
- `asia_shd.png`: SHD against sample size

## Files

- `run_asia.R`: the pilot experiment
- `R/networks.R`: ASIA with its published parameters
- `R/algorithms.R`: the seven algorithms (PC-stable, GS, IAMB, HC, Tabu, MMHC, H2PC)
- `R/metrics.R`: SHD, test log-likelihood, BIC with penalty weight alpha

## Pilot result

![SHD against sample size on ASIA](results/asia_shd.png)

This is one small network, so it says nothing general about the algorithms yet.

## To do

- [x] Pipeline on ASIA: sample, learn, evaluate, save
- [ ] SACHS, ALARM and INSURANCE networks
- [ ] Synthetic networks (`random.graph()` with Dirichlet CPTs)
- [ ] Bootstrap stability (`boot.strength()`)
- [ ] Alpha as a learning penalty for HC and Tabu
- [ ] Decide about GES, which bnlearn does not implement
