---
layout: lecture
section: phylogenetic-methods
order: 4
title: Methods for Building Trees
description: A flowchart of the tree-building methods, tracing each one back through the genomic unit, the form of the input and whether a model was applied, with what each combination supports.
duration: 30 min
objectives:
  - Trace each tree-building method back through the genomic unit, the form of the input, and whether a model was applied.
  - Explain why the same method can support different conclusions depending on the route taken to it.
  - Explain why UPGMA constrains every tip to be equidistant from the root, and when that constraint distorts a tree.
  - Explain what a substitution model contributes that a distance or parsimony criterion cannot.
  - Select a tree-building method appropriate to a given input and question.
---

So far in this section, we've looked at how a distance matrix becomes a tree in [How We Build Trees](../trees-from-distances/), and at what a tree is claiming and what can distort it in [Factors That Impact Tree Interpretation](../interpreting-trees/). Use the flowchart and table below to explore the methods with those concepts in mind. Several routes arrive at the same method, so for each one, think about which combination produced it and what you would be able to say with the result.

## How each method is built

Read the chart from left to right, following the three decisions from [How We Build Trees](../trees-from-distances/): the genomic unit, the form of the input, and whether an evolutionary model was applied. Several routes arrive at the same method, and what the tree supports differs between them. Hover over a box, or tap it, to trace every route through it. Select a method to jump to its details below, and use **Clear selection** to start over.
{: .section-subtext}

{% include tag-legend.html categories="compute" %}

{% include tree-flow.html %}

## Methods side by side

One row per route, so a method with several routes has several rows. Select a method's name to jump to its card, where each route has a tab of its own.
{: .section-subtext}

{% include tree-table.html %}

> The five methods below are ordered by what they assume and what they cost, not by how good they are. A fast tree over a large collection and a dated tree for one introduction are different jobs.
{: .note}

## Methods

{% include tree-cards.html %}

## Tools

Every tool named on the cards above, with the methods it can be used for.
{: .section-subtext}

{% include tool-table.html methods="tree_methods" %}

## Summary

- A method does not determine what a tree supports. The genomic unit, the form of the input and the presence of a model all come first, and several routes arrive at the same method.
- Allele and gene-content routes can never carry a model, so they end in a dendrogram whichever method is used.
- UPGMA assumes a constant rate of change and forces every tip the same distance from the root, which distorts the relationships regardless of how good the distances it was given were.
- Neighbor-joining drops that assumption and is the more defensible of the two distance methods, but it still builds the tree in one pass and reports no measure of fit.
- Jukes-Cantor is the only correction a distance matrix can carry on its own; anything richer means going back to the alignment.
- Maximum parsimony prefers the tree needing the fewest changes. It is quick, it does not correct for repeated change at the same position, and it is vulnerable to long-branch attraction.
- Maximum likelihood scores competing topologies against the alignment under a substitution model, which is what allows it to report how well the tree fits the data.
- The tree a likelihood search starts from is often built by one of the faster methods here, such as neighbor-joining or parsimony, though a random tree will also serve.
- Bayesian inference returns a distribution of trees with uncertainty attached, at a cost that keeps it out of routine surveillance.
- The strongest claim a tree can support comes from the whole route, not from the name of the method at the end of it.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
2. Gascuel O, Steel M (2006). Neighbor-joining revealed. *Molecular Biology and Evolution* 23:1997–2000. [doi:10.1093/molbev/msl072](https://doi.org/10.1093/molbev/msl072)
3. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
4. Kozlov AM, Darriba D, Flouri T, Morel B, Stamatakis A (2019). RAxML-NG: a fast, scalable and user-friendly tool for maximum likelihood phylogenetic inference. *Bioinformatics* 35:4453–4455. [doi:10.1093/bioinformatics/btz305](https://doi.org/10.1093/bioinformatics/btz305)
5. Bouckaert R, Vaughan TG, Barido-Sottani J, *et al.* (2019). BEAST 2.5: an advanced software platform for Bayesian evolutionary analysis. *PLoS Computational Biology* 15:e1006650. [doi:10.1371/journal.pcbi.1006650](https://doi.org/10.1371/journal.pcbi.1006650)
6. Ronquist F, Teslenko M, van der Mark P, *et al.* (2012). MrBayes 3.2: efficient Bayesian phylogenetic inference and model choice across a large model space. *Systematic Biology* 61:539–542. [doi:10.1093/sysbio/sys029](https://doi.org/10.1093/sysbio/sys029)
</details>
