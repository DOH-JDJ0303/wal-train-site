---
layout: lecture
section: phylogenetic-methods
order: 2
title: Branch Lengths, Invariant Sites, and Time
description: Why a tree inferred from a SNP alignment has overestimated branch lengths unless the model accounts for the omitted positions, and what a dataset requires before molecular dating is justified.
duration: 30 min
objectives:
  - Explain why a SNP-only alignment produces overestimated branch lengths.
  - Apply an ascertainment-bias correction or supply constant-site counts.
  - Distinguish genetic distance, branch length, and elapsed time.
  - State what a dataset requires before molecular dating is justified.
---

## What a branch length represents

In a model-based tree, a branch length is the expected number of substitutions per site along that branch. It is neither a count of observed differences nor a duration, and converting it to either generally requires additional information.

## The omitted invariant sites

Bacterial pipelines generally do not submit whole genomes to tree inference. They submit a **SNP alignment**: the positions found to vary across the collection, concatenated. A 4.6 Mb genome may reduce to a few thousand columns.

Substitution models estimate rates from the proportion of positions that have changed. Removing every unchanged position drives that proportion to unity, and the model compensates by extending branch lengths.

This is **ascertainment bias**, also termed acquisition bias: the consequence of non-random character sampling, specifically the omission of invariant sites from the matrix. Analysing only variable characters without correction leads to overestimation of branch lengths and to bias in phylogenetic inference [1].

> A tree inferred from an uncorrected SNP alignment has branch lengths that are too long. Topology is often approximately correct; quantities derived from the lengths are not.
{: .important}

### Two corrections

**Ascertainment-bias correction.** The model is conditioned on the fact that only variable positions were retained. In IQ-TREE [3] this is the `+ASC` model suffix:

```bash
iqtree2 -s core.aln -m GTR+G+ASC
```

**Supplying the constant-site counts.** This is preferable where the base composition of the invariant fraction is known, because it specifies both how many unchanged positions were omitted and which bases they comprised:

```bash
# counts of constant A, C, G, T in the core outside the SNP alignment
iqtree2 -s core.aln -m GTR+G -fconst 1046000,1256000,1259000,1043000
```

These counts derive from the full core alignment produced by the variant-calling pipeline rather than from the SNP alignment. Most pipelines can emit the full core alignment alongside the reduced one.

Branch-length accuracy differs between correction methods, and under simulation the bias in both increases with the proportion of missing data [1], so neither correction removes the problem entirely where callable fractions are low.

> Where `+ASC` fails with an error regarding uninformative sites, the alignment still contains constant or near-constant columns. These must be removed before the correction can be applied. Some pipelines retain them.
{: .warning}

### Why this matters in practice

Branch lengths are the input to every quantitative downstream analysis:

- Substitutions per site per year, and therefore any rate estimate
- Root-to-tip regression used to assess temporal signal
- Divergence time estimates, and therefore any claim about when lineages separated
- Comparison of evolutionary rate between lineages

An uncorrected tree can generally support a statement about which isolates group together, but it does not support any of the uses listed above.

## From branch length to elapsed time

Three quantities are commonly conflated.

| Quantity | Definition | Requires |
|----------|-----------|----------|
| **Genetic distance** | Observed differences between two sequences | The alignment and the masking applied |
| **Branch length** | Inferred substitutions per site on a branch | A correctly specified substitution model |
| **Time** | Elapsed interval | A rate, or dated tips and a clock model |

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) addressed the variation in substitution rate among organisms and lineages. The consequence for tree building is that a rate taken from the literature carries that variation as error, while a rate estimated from the data requires that the data be capable of supporting the estimate.

### Temporal signal should be assessed before dating

Dating methods return an estimate irrespective of whether the data support one. Congruence between methods is contingent on the presence of clock-like behaviour, which is conventionally verified using a date-randomisation test [2]. The usual assessments are:

- **Root-to-tip regression** against sampling date, which should show a positive slope with acceptable scatter.
- **A date-randomisation test**: sampling dates are permuted, the analysis is repeated, and the estimate from the real data is required to fall outside the distribution obtained from the randomised replicates. Maximum-likelihood implementations make this tractable for collections of many isolates [2].

A collection sampled over a short interval, or one in which isolates differ by few variants, will frequently carry no detectable temporal signal. A molecular clock analysis applied to such a collection returns credible intervals that are not interpretable.

## Summary

- A branch length is expected substitutions per site, not a difference count and not a duration.
- SNP-only alignments omit the invariant sites that substitution models require, which overestimates branch lengths.
- Correction is applied with `+ASC`, or preferably by supplying constant-site counts taken from the full core alignment.
- Topology is comparatively robust to the error; rates, regressions and dates derived from the lengths are not.
- Temporal signal should be assessed before dating, since dating software does not require it.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Leaché AD, Banbury BL, Felsenstein J, Nieto-Montes de Oca A, Stamatakis A (2015). Short tree, long tree, right tree, wrong tree: new acquisition bias corrections for inferring SNP phylogenies. *Systematic Biology* 64:1032–1047. [doi:10.1093/sysbio/syv053](https://doi.org/10.1093/sysbio/syv053)
2. Duchêne S, Duchêne DA, Geoghegan JL, Dyson ZA, Hawkey J, Holt KE (2018). Inferring demographic parameters in bacterial genomic data using Bayesian and hybrid phylogenetic methods. *BMC Evolutionary Biology* 18:95. [doi:10.1186/s12862-018-1210-5](https://doi.org/10.1186/s12862-018-1210-5)
3. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
</details>
