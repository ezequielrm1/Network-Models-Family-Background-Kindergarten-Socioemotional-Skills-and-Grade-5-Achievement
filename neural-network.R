# Packages to install once: install.packages(c("qgraph", "huge"))

library(qgraph)
library(huge)


#### Step 2: Variables ####
dat <- read.csv("epsy905_final.csv")
dat$income <- as.numeric(sub(":.*", "", dat$income))

# Ten nodes in three communities: family, kindergarten socioemotional, grade 5 achievement
net_data <- dat[, c("parented", "income", "logbooks", "selfcontrol", "interpersonal",
                    "approach", "externalizing", "internalizing", "reading", "math")]
colnames(net_data) <- c("ParEd", "Inc", "Books", "SC", "IP", "AtL", "Ext", "Int", "Read", "Math")
groups <- list(Family = 1:3, Socioemotional = 4:8, Achievement = 9:10)
community <- rep(names(groups), lengths(groups))

dim(net_data)
sum(is.na(net_data))


#### Steps 3-4: Model specification and analysis ####
# Nonparanormal transformation for the skewed and bounded variables
npn_data <- huge.npn(as.matrix(net_data), verbose = FALSE)
cor_mat <- cor(npn_data)
round(cor_mat, 2)

# Gaussian graphical model: regularized partial correlations, tuning chosen by EBIC
ebic <- EBICglasso(cor_mat, n = nrow(npn_data), gamma = 0.5, returnAllResults = TRUE)
net <- ebic$optnet
round(net, 3)
sum(net[upper.tri(net)] != 0)

# Unregularized model search for comparison (checks the small edges)
net_sel <- ggmModSelect(cor_mat, n = nrow(npn_data))$graph
sum(net_sel[upper.tri(net_sel)] != 0)
round(cor(net[upper.tri(net)], net_sel[upper.tri(net_sel)]), 3)

# Same network from Pearson correlations of the raw data
net_pearson <- EBICglasso(cor(net_data), n = nrow(net_data), gamma = 0.5)
round(cor(net[upper.tri(net)], net_pearson[upper.tri(net_pearson)]), 3)

# Edge accuracy: 500 bootstrap samples
set.seed(123)
boot_edges <- replicate(500, {
  i <- sample(nrow(npn_data), replace = TRUE)
  b <- EBICglasso(cor(npn_data[i, ]), n = nrow(npn_data), gamma = 0.5)
  b[upper.tri(b)]
})
edges <- data.frame(from = colnames(net)[row(net)[upper.tri(net)]],
                    to   = colnames(net)[col(net)[upper.tri(net)]],
                    weight = net[upper.tri(net)],
                    lower = apply(boot_edges, 1, quantile, 0.025),
                    upper = apply(boot_edges, 1, quantile, 0.975))
edges <- edges[order(-abs(edges$weight)), ]
edges[, 3:5] <- round(edges[, 3:5], 3)
edges


#### Step 5: Findings ####
# Network plot
qgraph(net, layout = "spring", groups = groups, theme = "colorblind",
       legend = TRUE, title = "Partial correlation network")

# Strength, expected influence and bridge strength (edges to other communities)
strength <- colSums(abs(net))
expected_influence <- colSums(net)
bridge <- sapply(1:10, function(j) sum(abs(net[j, community != community[j]])))

# Predictability: share of each node's variance explained by all the others
predictability <- 1 - 1 / diag(ebic$optwi)

centrality_table <- data.frame(community, strength, expected_influence, bridge, predictability)
round(centrality_table[order(-bridge), -1], 2)

# Stability: drop 10% to 70% of the children and correlate strength with the full sample
set.seed(123)
for (p in c(0.1, 0.3, 0.5, 0.7)) {
  r <- replicate(100, {
    keep <- sample(nrow(npn_data), round(nrow(npn_data) * (1 - p)))
    d <- EBICglasso(cor(npn_data[keep, ]), n = length(keep), gamma = 0.5)
    c(strength = cor(colSums(abs(d)), strength),
      bridge = cor(sapply(1:10, function(j) sum(abs(d[j, community != community[j]]))), bridge))
  })
  cat("drop", p, ": share of samples with r >= .70:", rowMeans(r >= 0.70), "\n")
}

# Boys and girls: permutation test of global strength and the largest edge difference
girl <- dat$female == "Female"
net_g <- EBICglasso(cor(npn_data[girl, ]), n = sum(girl), gamma = 0.5)
net_b <- EBICglasso(cor(npn_data[!girl, ]), n = sum(!girl), gamma = 0.5)
c(girls = sum(abs(net_g[upper.tri(net_g)])), boys = sum(abs(net_b[upper.tri(net_b)])))
obs_global <- abs(sum(abs(net_g[upper.tri(net_g)])) - sum(abs(net_b[upper.tri(net_b)])))
obs_edge <- max(abs(net_g - net_b))
which(abs(net_g - net_b) == obs_edge, arr.ind = TRUE)

set.seed(123)
perm <- replicate(500, {
  s <- sample(girl)
  a <- EBICglasso(cor(npn_data[s, ]), n = sum(s), gamma = 0.5)
  b <- EBICglasso(cor(npn_data[!s, ]), n = sum(!s), gamma = 0.5)
  c(global = abs(sum(abs(a[upper.tri(a)])) - sum(abs(b[upper.tri(b)]))),
    edge = max(abs(a - b)))
})
mean(perm["global", ] >= obs_global)
mean(perm["edge", ] >= obs_edge)
