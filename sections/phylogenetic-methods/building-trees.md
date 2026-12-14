---
layout: lecture
section: phylogenetic-methods
order: 4
title: Methods for Building Trees
description: A flowchart of the tree-building methods, showing what each one takes as input and what it assumes, with the details of each method and where it is used in public health surveillance.
duration: 35 min
objectives:
  - Trace each tree-building method back to the input it takes and the assumption it makes.
  - Explain why UPGMA constrains every tip to be equidistant from the root, and when that constraint distorts a tree.
  - Explain what a substitution model contributes that a distance method cannot.
  - Identify which methods produce a dendrogram and which produce a phylogeny.
  - Select a tree-building method appropriate to a given input and question.
---

> This lecture is being written. It will follow the same format as [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/): a flowchart, a side-by-side table, then one card per method. The material below is the draft content for those cards.
{: .note}

So far in this section, we've looked at how a distance matrix becomes a tree in [From a Matrix to a Tree](../trees-from-distances/), and at what a tree is claiming and what can distort it in [Factors That Impact Tree Interpretation](../interpreting-trees/). Use the flowchart and table below to explore the methods with those concepts in mind. For each method, think about what it takes as input, what it assumes about the data, and whether what it returns is a dendrogram or a phylogeny.

## How each method is built

<!-- TODO: a method-flow include, reading left to right:
     input (distance matrix or character matrix) -> assumption (clock, additivity,
     substitution model) -> method. Requires _data/tree-flow.yml and
     _data/tree-methods.yml, and the shared includes parameterised to take a data
     set name rather than site.data.methods and site.data.flow. -->

## Methods side by side

<!-- TODO: a method-table include, one row per method with the
     same icons as the cards: input, assumption, output, measure of fit, cost. -->

## Methods

<!-- TODO: the three sections below become the method cards, one per method,
     generated from _data/tree-methods.yml. -->

### UPGMA assumes a constant rate

**UPGMA** assumes a constant rate of change across lineages, which constrains all tips to be equidistant from the root. Where rates vary among lineages, this distorts topology as well as branch lengths.

UPGMA dendrograms remain common in clustering software, including software applied to outbreak detection, so the method that produced a given dendrogram will often determine how its shape should be read.

### Neighbor-joining assumes additivity

**Neighbor-joining** does not assume rate constancy [1] and is, of the two distance methods, the more defensible default. It is statistically consistent given sufficient data, and it performs local optimisation to select pairs for agglomeration rather than optimising a global criterion [2].

<!-- TODO: what additivity requires of the distances, and what happens when saturation
     or uneven missing data breaks it. -->

### The character matrix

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

### Maximum likelihood assumes a model of substitution

<!-- TODO: likelihood of the alignment given a topology, branch lengths and a model;
     why this uses the per-position states directly; why it supports a measure of fit
     that neither distance method provides. -->

#### Substitution models

<!-- TODO: what a model specifies (rate matrix, base frequencies, among-site rate
     variation), the common models in bacterial work, and model selection. This is the
     material that Branch Lengths, Invariant Sites, and Time depends on. -->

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
