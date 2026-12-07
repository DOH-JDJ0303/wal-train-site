---
layout: lecture
section: phylogenetic-methods
order: 2
title: Branch Lengths, Invariant Sites, and Time
description: Why a tree built from a SNP alignment has the wrong branch lengths unless you tell the model what was removed, and what it takes to put dates on a tree.
duration: 30 min
objectives:
  - Explain why a SNP-only alignment produces overestimated branch lengths.
  - Apply an ascertainment-bias correction or supply constant-site counts.
  - Distinguish genetic distance, branch length, and elapsed time.
  - State what a dataset needs before dating is justified.
---

## What a branch length is

In a model-based tree, a branch length is the expected number of substitutions per site along that branch. It is not a count of observed differences, and it is not a duration. Converting it into either requires extra information, and both conversions are routinely done without the information.

## The missing invariant sites

Bacterial pipelines rarely hand a tree builder the whole genome. They hand it a **SNP alignment**: only the positions that varied across the collection, concatenated. A 4.6 Mb genome might reduce to a few thousand columns.

The problem is that substitution models estimate rates from the proportion of sites that changed. Remove every unchanged site and that proportion goes to one. The model concludes that change is happening everywhere, all the time, and stretches every branch to account for it.

> A tree built from a SNP-only alignment without correction has branch lengths that are too long, often by an order of magnitude or more. Topology is frequently about right; every quantity derived from the lengths is wrong.
{: .important}

### Two ways to fix it

**Ascertainment-bias correction.** Tell the model that only variable sites were retained, and it conditions on that:

```bash
iqtree2 -s core.aln -m GTR+G+ASC
```

**Supply the constant-site counts.** More accurate when you know the base composition of the invariant part of the genome, because it tells the model not only how many unchanged sites there were but which bases they were:

```bash
# counts of constant A, C, G, T in the genome outside the SNP alignment
iqtree2 -s core.aln -m GTR+G -fconst 1046000,1256000,1259000,1043000
```

Those counts come from the core alignment the variant caller produced, not from the SNP alignment. Most pipelines can emit the full core alignment alongside the SNP alignment, and that is what to take them from.

> If `+ASC` fails with an error about uninformative sites, the alignment still contains constant or near-constant columns. Those must be removed before the correction can be applied, and some pipelines leave them in.
{: .warning}

### Why it matters in practice

Branch lengths are the input to anything quantitative:

- Substitutions per site per year, and therefore any rate estimate
- Root-to-tip regressions used to check for temporal signal
- Divergence times, and so any claim about when two lineages separated
- Comparisons of evolutionary rate between lineages

An uncorrected tree can be used to show which isolates group together. It cannot be used for any of the above, and it is frequently used for them anyway.

## From branch length to time

Three quantities are commonly conflated.

| Quantity | What it is | What it needs |
|----------|-----------|---------------|
| **Genetic distance** | Observed differences between two sequences | The alignment and the masking |
| **Branch length** | Inferred substitutions per site on a branch | A substitution model, correctly specified |
| **Time** | Elapsed interval | A rate, or dated tips and a clock model |

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) covered why rates differ between organisms and lineages. The consequence for tree building is that a rate borrowed from the literature carries all of that variation as error, and a rate estimated from the data requires that the data support estimating one.

### Before dating, check for temporal signal

Dating methods will return an answer whether or not the data can support it. The usual checks:

- **Root-to-tip regression** against sampling date, which should show a positive slope with scatter you can live with.
- **A date-randomization test**: shuffle the sampling dates, re-estimate, and confirm the real estimate falls outside the distribution of randomized ones.

A collection sampled over a few weeks, or one whose isolates differ by a handful of SNVs, usually has no temporal signal. A molecular clock analysis on such a set produces confident intervals that mean nothing.

## Summary

- A branch length is expected substitutions per site, not a difference count and not a duration.
- SNP-only alignments remove the invariant sites that substitution models need, which inflates branch lengths.
- Correct with `+ASC`, or better, supply constant-site counts taken from the full core alignment.
- Topology survives the error; every rate, regression, and date derived from the lengths does not.
- Test for temporal signal before dating, because dating software will not refuse.
