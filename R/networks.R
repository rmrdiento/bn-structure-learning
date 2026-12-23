# Reference networks with known structure and parameters.

# ASIA (Lauritzen & Spiegelhalter, 1988), written out by hand so that
# the pilot runs without downloading anything.
asia_network <- function() {
  yn <- c("yes", "no")
  # p: P(node = yes) for each parent configuration, first parent varying fastest
  cpt <- function(node, p, parents = character(0)) {
    states <- setNames(rep(list(yn), 1 + length(parents)), c(node, parents))
    array(rbind(p, 1 - p), dim = lengths(states), dimnames = states)
  }
  dag <- model2network(
    "[asia][smoke][tub|asia][lung|smoke][bronc|smoke][either|tub:lung][xray|either][dysp|bronc:either]"
  )
  custom.fit(dag, dist = list(
    asia   = cpt("asia", 0.01),
    smoke  = cpt("smoke", 0.5),
    tub    = cpt("tub", c(0.05, 0.01), "asia"),
    lung   = cpt("lung", c(0.1, 0.01), "smoke"),
    bronc  = cpt("bronc", c(0.6, 0.3), "smoke"),
    either = cpt("either", c(1, 1, 1, 0), c("tub", "lung")),
    xray   = cpt("xray", c(0.98, 0.05), "either"),
    dysp   = cpt("dysp", c(0.9, 0.7, 0.8, 0.1), c("bronc", "either"))
  ))
}

# TODO: SACHS, ALARM, INSURANCE (.rds files from the bnlearn repository)
# TODO: synthetic networks (random.graph() + Dirichlet CPTs)
