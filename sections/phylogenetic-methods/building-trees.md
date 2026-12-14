---
layout: lecture
section: phylogenetic-methods
order: 4
title: Methods for Building Trees
description: A flowchart of the tree-building methods, showing what each one takes as input and what kind of tree it returns, with the details of each method and the tools commonly used for it.
duration: 30 min
objectives:
  - Trace each tree-building method back to the input it takes and the kind of tree it returns.
  - Explain why UPGMA constrains every tip to be equidistant from the root, and when that constraint distorts a tree.
  - Explain what a substitution model contributes that a distance or parsimony criterion cannot.
  - Identify which methods produce a dendrogram and which produce a phylogeny.
  - Select a tree-building method appropriate to a given input and question.
---

So far in this section, we've looked at how a distance matrix becomes a tree in [From a Matrix to a Tree](../trees-from-distances/), and at what a tree is claiming and what can distort it in [Factors That Impact Tree Interpretation](../interpreting-trees/). Use the flowchart and table below to explore the methods with those concepts in mind. For each method, think about what it takes as input, whether what it returns is a dendrogram or a phylogeny, and what you would be able to say with the result.

## How each method is built

Read the chart from left to right: every method starts from a distance matrix or an alignment, and returns either a dendrogram or a phylogeny. Hover over a box, or tap it, to trace every route through it. Select a method to jump to its details below, and use **Clear selection** to start over.
{: .section-subtext}

{% include tag-legend.html categories="branches,evolution,compute" %}

{% include tree-flow.html %}

## Methods side by side

Each row summarizes one method using the same icons as the method cards, so you can compare methods at a glance. Select a method's name to jump to its card.
{: .section-subtext}

{% include tree-table.html %}

> The five methods below are ordered by what they assume and what they cost, not by how good they are. A fast tree over a large collection and a dated tree for one introduction are different jobs.
{: .note}

## Methods

{% include tree-cards.html %}

## Summary

- Every method starts from a distance matrix or an alignment and returns a dendrogram or a phylogeny.
- UPGMA assumes a constant rate of change and forces every tip the same distance from the root, so its output is a clustering of similar samples rather than a statement about ancestry.
- Neighbor-joining drops that assumption and is the more defensible of the two distance methods, but it still builds the tree in one pass and reports no measure of fit.
- Maximum parsimony prefers the tree needing the fewest changes. It is quick, it does not correct for repeated change at the same position, and it is vulnerable to long-branch attraction.
- Maximum likelihood scores competing topologies against the alignment under a substitution model, which is what allows it to report how well the tree fits the data.
- The tree a likelihood search starts from is often built by one of the faster methods here, such as neighbor-joining or parsimony, though a random tree will also serve.
- Bayesian inference returns a distribution of trees with uncertainty attached, at a cost that keeps it out of routine surveillance.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
2. Gascuel O, Steel M (2006). Neighbor-joining revealed. *Molecular Biology and Evolution* 23:1997–2000. [doi:10.1093/molbev/msl072](https://doi.org/10.1093/molbev/msl072)
3. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
4. Kozlov AM, Darriba D, Flouri T, Morel B, Stamatakis A (2019). RAxML-NG: a fast, scalable and user-friendly tool for maximum likelihood phylogenetic inference. *Bioinformatics* 35:4453–4455. [doi:10.1093/bioinformatics/btz305](https://doi.org/10.1093/bioinformatics/btz305)
5. Bouckaert R, Vaughan TG, Barido-Sottani J, *et al.* (2019). BEAST 2.5: an advanced software platform for Bayesian evolutionary analysis. *PLoS Computational Biology* 15:e1006650. [doi:10.1371/journal.pcbi.1006650](https://doi.org/10.1371/journal.pcbi.1006650)
6. Ronquist F, Teslenko M, van der Mark P, *et al.* (2012). MrBayes 3.2: efficient Bayesian phylogenetic inference and model choice across a large model space. *Systematic Biology* 61:539–542. [doi:10.1093/sysbio/sys029](https://doi.org/10.1093/sysbio/sys029)
</details>
