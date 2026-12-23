# Structure learning algorithms compared in the thesis.
# Each entry takes a data frame and returns a bnlearn network.

algorithms <- list(
  pc_stable = function(d) pc.stable(d, test = "mi", alpha = 0.05),
  gs        = function(d) gs(d, test = "mi", alpha = 0.05),
  iamb      = function(d) iamb(d, test = "mi", alpha = 0.05),
  hc        = function(d) hc(d, score = "bic"),
  tabu      = function(d) tabu(d, score = "bic"),
  mmhc      = function(d) mmhc(d),
  h2pc      = function(d) h2pc(d)
)

# TODO: significance level 0.01, random restarts for hc
# TODO: GES is not in bnlearn (pgmpy or Benchpress?)
