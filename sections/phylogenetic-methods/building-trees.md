---
layout: lecture
section: phylogenetic-methods
order: 2
title: "Building the Tree: UPGMA, Neighbor-Joining, and Maximum Likelihood"
description: What each tree-building method assumes about the data, why those assumptions determine when a method fails, and what a substitution model contributes that a distance method cannot.
duration: 35 min
objectives:
  - State the assumption each of UPGMA, neighbor-joining and maximum likelihood makes about the data.
  - Explain why UPGMA constrains every tip to be equidistant from the root, and when that constraint distorts a tree.
  - Explain what a substitution model contributes that a distance method cannot.
  - Select a tree-building method appropriate to a given input and question.
---

> This lecture is being written. The outline below shows what it will cover.
{: .note}

[From a Matrix to a Tree](../trees-from-distances/) established what distance input and character input each permit. This lecture concerns the methods themselves, organised by what each one assumes rather than by how its algorithm proceeds, because the assumption is what determines when the method fails.

## What a tree-building method has to decide

<!-- TODO: the two decisions every method makes - which topology, and what the branch
     lengths are - and the distinction between agglomerating a tree and evaluating
     competing topologies against the data. -->

## UPGMA assumes a constant rate

**UPGMA** assumes a constant rate of change across lineages, which constrains all tips to be equidistant from the root. Where rates vary among lineages, this distorts topology as well as branch lengths.

UPGMA dendrograms remain common in clustering software, including software applied to outbreak detection, so the method that produced a given dendrogram will often determine how its shape should be read.

## Neighbor-joining assumes additivity

**Neighbor-joining** does not assume rate constancy [1] and is, of the two distance methods, the more defensible default. It is statistically consistent given sufficient data, and it performs local optimisation to select pairs for agglomeration rather than optimising a global criterion [2].

<!-- TODO: what additivity requires of the distances, and what happens when saturation
     or uneven missing data breaks it. -->

## The character matrix

Both methods so far take a distance matrix. Maximum likelihood does not: it works from the **character matrix** the distances were calculated from, with one row per sample and one column per position or locus, carrying a state in every cell. Core-SNV alignments, core-gene alignments and cgMLST allele profiles are all of this form.

A character matrix can always be reduced to distances. The reduction is not reversible, and several analyses require the per-position states.

| Analysis | Dependence on per-position states |
|----------|-----------------------------------|
| **Substitution models** | They specify the probability of change at a position |
| **Maximum likelihood and Bayesian inference** | A tree is scored by how well it explains the observed pattern at each position |
| **Ancestral state reconstruction** | States at internal nodes are inferred position by position |
| **Molecular dating** | Rate estimation operates on site patterns rather than on summary distances |
| **Bootstrap and related support measures** | Resampling is resampling of positions |

> A distance tree is a summary of a summary. It is appropriate for dereplicating or organising large collections and inappropriate as the basis for an inference about epidemiological linkage.
{: .important}

## Maximum likelihood assumes a model of substitution

<!-- TODO: likelihood of the alignment given a topology, branch lengths and a model;
     why this uses the per-position states directly; why it supports a measure of fit
     that neither distance method provides. -->

### Substitution models

<!-- TODO: what a model specifies (rate matrix, base frequencies, among-site rate
     variation), the common models in bacterial work, and model selection. This is the
     material that Branch Lengths, Invariant Sites, and Time depends on. -->

## Comparing the three

<!-- TODO: table - input required, assumption, output scale, measure of fit, cost,
     typical use. -->

## Choosing a method

<!-- TODO: decision guidance tied to the question being asked, not to the software at
     hand. Cross-reference the activity that follows. -->

## Summary

<!-- TODO -->

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
2. Gascuel O, Steel M (2006). Neighbor-joining revealed. *Molecular Biology and Evolution* 23:1997–2000. [doi:10.1093/molbev/msl072](https://doi.org/10.1093/molbev/msl072)
</details>
