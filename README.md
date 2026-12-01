# Network Models: Family Background, Kindergarten Socioemotional Skills, and Grade 5 Achievement

This represent my final class project for **EPSY 905: Multivariate Modeling** at The University of Kansas

This project estimates a **partial correlation network** (Gaussian graphical model) for 6,066 children. The network links family background, teacher-rated kindergarten socioemotional skills, and grade 5 reading and math. Each edge is the association between two variables after controlling for all the others. That shows which skills connect *directly* to later achievement and which connect only *through* another skill.

**Main finding:** once everything else is held constant, **approaches to learning** is the only socioemotional skill with clear direct edges to reading and math. The other four skills reach achievement mostly through it.

![Partial correlation network](figures/network-plot.png)

---

## Research question

When every association is conditioned on all the other variables, how are family background, kindergarten socioemotional skills and grade 5 reading and math connected? Which socioemotional skills link directly to later achievement, and which links disappear once the others are held constant?

The analysis is exploratory: no edges were specified in advance. Four expectations guided it:

| | Expectation | Result |
|---|---|---|
| **E1** | Three clusters (family, socioemotional, achievement), with strong edges inside each and weak edges between them | ✅ Supported |
| **E2** | Approaches to learning is the main bridge from the socioemotional cluster to achievement | ✅ Supported |
| **E3** | Parent education and books at home are the main bridges from family background to achievement | ◐ Partly supported |
| **E4** | The network has the same structure for boys and girls | ✅ Supported |

## Data

Ten nodes in three communities. All 6,066 children have complete data on the 10 nodes.

| Community | Nodes (label in figure) |
|---|---|
| Family background | Parent education (ParEd), income category (Inc), log books at home (Books) |
| Kindergarten socioemotional | Self-control (SC), interpersonal skills (IP), approaches to learning (AtL), externalizing (Ext), internalizing (Int) |
| Grade 5 achievement | Reading (Read), math (Math) |

What was left out, and why:

- **SES**: it is built from parent education and income (r = .87 and .78). As a node it would absorb their edges and hide which part of family background links to achievement.
- **Raw books count**: the same measure as log books, but extremely skewed.
- **Gender**: a binary variable does not fit a Gaussian graphical model, so it is used to compare separate networks for boys and girls.

> The course dataset (`epsy905_final.csv`) is not included in this repository.

## Method

- **Model:** a Gaussian graphical model. Edges are partial correlations taken from the precision matrix *K* = Σ⁻¹, and an edge of zero means two variables are conditionally independent.
- **Estimation:** the graphical lasso (`EBICglasso`), which shrinks small edges to exactly zero, with the tuning parameter chosen by EBIC (γ = 0.5).
- **Nonparanormal transformation** (`huge.npn`): several nodes are skewed or bounded, so each variable is converted to normal scores before computing correlations.
- **Checks:** an unregularized model search (`ggmModSelect`), because the glasso can keep small false edges in dense networks, and the same network estimated from Pearson correlations of the raw data.
- **Edge accuracy:** 500 bootstrap samples give a 95% interval for each edge.
- **Centrality stability:** 10% to 70% of children dropped (100 samples each).
- **Centrality:** strength (sum of absolute edges), expected influence (signed sum), bridge strength (edges to other communities only) and predictability (share of a node's variance explained by the others).
- **Boys vs. girls:** separate networks compared with a 500-sample permutation test on global strength and on the largest single edge difference.

## Key findings

**Three clusters (E1).** The strongest edges are inside each community: reading–math (.61), interpersonal–approaches to learning (.49) and parent education–income (.47). Externalizing has strong negative edges with self-control (−.27), interpersonal skills (−.24) and approaches to learning (−.22).

**Approaches to learning is the bridge (E2).** Its edges to math (.13) and reading (.09) are about three to four times larger than any other socioemotional–achievement edge (all |weight| ≤ .033). Interpersonal skills are just as central (strength 1.07 vs. 1.20) but have almost no bridge strength (0.04 vs. 0.25). They matter for achievement through their strong tie to approaches to learning.

**Family background has its own path (E3).** Parent education has the largest family edges (.09 to reading, .10 to math), followed by books at home (.05, .09) and income (.03, .08). The family and socioemotional clusters barely touch: every edge between them is below .04.

**Boys and girls (E4).** The boys' network is slightly more connected overall (global strength 4.27 vs. 3.96), but the difference is not significant (permutation p = .07), and no single edge differs (largest difference: books–reading, p = .90).

### Centrality and predictability (sorted by bridge strength)

| Node | Community | Strength | Expected influence | Bridge strength | Predictability (R²) |
|---|---|---:|---:|---:|---:|
| Math | Achievement | 1.07 | 0.97 | 0.46 | .55 |
| Read | Achievement | 0.90 | 0.86 | 0.29 | .53 |
| AtL | Socioemotional | 1.20 | 0.49 | 0.25 | .61 |
| ParEd | Family | 0.92 | 0.88 | 0.21 | .45 |
| Inc | Family | 0.84 | 0.72 | 0.21 | .41 |
| Books | Family | 0.57 | 0.57 | 0.18 | .25 |
| Int | Socioemotional | 0.34 | −0.15 | 0.09 | .12 |
| Ext | Socioemotional | 0.86 | −0.66 | 0.07 | .47 |
| SC | Socioemotional | 0.66 | 0.11 | 0.04 | .40 |
| IP | Socioemotional | 1.07 | 0.36 | 0.04 | .60 |

### Correlations vs. network edges with grade 5 achievement

The network removes most of the socioemotional skills' raw correlations with achievement:

| Node | Reading *r* | Reading edge | Math *r* | Math edge |
|---|---:|---:|---:|---:|
| Approaches to learning | .33 | .09 | .35 | .13 |
| Interpersonal skills | .20 | −.02 | .21 | −.02 |
| Self-control | .18 | 0 | .17 | 0 |
| Externalizing | −.17 | < .01 | −.18 | .02 |
| Internalizing | −.13 | 0 | −.15 | −.03 |
| Parent education | .40 | .09 | .42 | .10 |
| Income | .35 | .03 | .38 | .08 |
| Books at home | .31 | .05 | .34 | .09 |

## Robustness

- **Density:** 36 of 45 possible edges are non-zero, as expected with 6,066 children.
- **Small edges:** the unregularized search keeps 27 edges. The 9 it drops are the smallest glasso edges (all |weight| ≤ .033), and the two networks' weights correlate .998.
- **Pearson vs. nonparanormal:** almost identical networks (r = .999).
- **Edge accuracy:** 24 edges have bootstrap 95% intervals that exclude zero. Every edge of .04 or more has a narrow interval (about ±.02).
- **Centrality stability:** even with 70% of the children dropped, strength and bridge strength correlate at least .70 with the full-sample values in every sample.

## Limitations

- **No direction or causation.** The network shows which variables stay associated after conditioning on the others. It cannot show the direction of a link, or that changing a central node would change the others. Kindergarten and grade 5 variables sit in one undirected network, and conditioning on a later outcome can create small artifacts between its causes (e.g., the −.02 parent education–approaches to learning edge).
- **Assumptions.** The nonparanormal transformation fixes skew but not the floor and ceiling effects of the teacher scales; parent education and income are ordinal.
- **Omitted nodes.** Each edge is conditional only on the nodes included. Leaving out a common cause, especially kindergarten achievement, can create edges.
- **Power and generalization.** The boy–girl comparison has little power to detect single-edge differences. The analysis is unweighted, uses one teacher's ratings, and ignores clustering within classrooms, so it does not give national estimates.

## Repository contents

```
.
├── README.md
├── neural-network.R              # Full analysis script
├── neural-network-analysis.pdf   # Written report (6 pages)
└── figures/
    └── network-plot.png          # Figure 1 from the report
```

## How to reproduce

1. Install R and the two packages (once):
   ```r
   install.packages(c("qgraph", "huge"))
   ```
2. Put `epsy905_final.csv` in your working directory.
3. Run the script:
   ```r
   source("neural-network.R")
   ```

The script follows the report's sections:

| Script section | What it does |
|---|---|
| Step 2: Variables | Loads the data, selects and labels the 10 nodes, assigns communities |
| Steps 3–4: Model specification and analysis | Nonparanormal transformation, EBICglasso network, `ggmModSelect` and Pearson checks, 500-sample edge bootstrap |
| Step 5: Findings | Network plot, centrality and predictability table, case-drop stability, boys vs. girls permutation test |

Random seeds are set (`set.seed(123)`) before every resampling step, so the bootstrap, stability and permutation results are reproducible. These resampling steps take the longest to run.

## Why a network model?

- **Direct vs. indirect links.** Interpersonal skills correlate .20 with reading but have essentially no direct edge. The network shows the route instead: through approaches to learning (.49), which links to achievement.
- **Bridges between domains.** Interpersonal skills and approaches to learning would load on the same factor in an EFA, but only approaches to learning is a bridge to achievement.
- **No outcome has to be chosen.** Family, skills and achievement are all nodes, so the model shows that the family and socioemotional clusters barely touch directly.
- **Comparing whole structures.** The permutation test asks whether the *pattern of connections* differs between boys and girls, not just their means.

Network models do not model latent constructs or measurement error (EFA/PCA), find subgroups of children (mixture models), or estimate directed effects (regression).
