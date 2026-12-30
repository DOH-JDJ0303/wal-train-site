---
layout: lecture
section: phylogenetic-methods
order: 4
title: Methods for Building Trees
description: A flowchart of the tree-building methods, showing the genomic unit, the form of the input, and whether a model was applied, along with what each combination can support.
duration: 15 min read
objectives:
  - Trace each tree-building method back through the genomic unit, the form of the input, and whether a model was applied.
  - Explain why the same method can support different conclusions depending on the route used.
  - Explain why UPGMA places every tip the same distance from the root, and when this distorts a tree.
  - Explain what a substitution model adds that an uncorrected distance or parsimony cannot.
  - Select an appropriate tree-building method for a given input and question.
---

So far in this section, we've looked at how a distance matrix becomes a tree in [How We Build Trees](../trees-from-distances/), and at the factors that can bias a tree in [Factors That Impact Tree Interpretation](../interpreting-trees/). Use the flowchart and table below to explore the methods with those concepts in mind. The same method can be reached by more than one route, so for each one, think about how it was reached and what conclusions the result can support.

## How each method is built

Read the chart from left to right, following the three decisions from [How We Build Trees](../trees-from-distances/): the genomic unit, the form of the input, and whether an evolutionary model was applied. The same method can be reached by several routes, and what the tree can support depends on the route. Hover over a box, or tap it, to trace every route through it. Select a method to jump to its details below, and use **Clear selection** to start over.
{: .section-subtext}

{% include tag-legend.html categories="compute" %}

{% include tree-flow.html %}

## Methods side by side

One row per route, so a method with several routes has several rows. Select a method's name to jump to its card, where each route has a tab of its own.
{: .section-subtext}

{% include tree-table.html %}

> The five methods below are ordered by their assumptions and computational cost, not by quality. The best choice depends on your question. For example, a quick overview of a large collection and a dated tree for a single introduction call for different methods.
{: .note}

## Methods

{% include tree-cards.html %}

## Tools

Every tool named on the cards above, with the methods it can be used for.
{: .section-subtext}

{% include tool-table.html methods="tree_methods" %}

## Summary

- What a tree can support depends on the genomic unit, the form of the input, and whether a model was applied, as well as the method itself.
- Evolutionary models cannot be applied to alleles or gene content, so these routes produce a dendrogram regardless of the method.
- UPGMA assumes a constant rate of change and places every tip the same distance from the root. If rates differ between lineages, the relationships can be distorted even when the distances are accurate.
- Neighbor-joining does not make that assumption, so it is generally preferred over UPGMA. However, it does not report how well the tree fits the data.
- Jukes-Cantor is the only common correction that can be applied directly to a distance matrix. More complex models need the alignment.
- Maximum parsimony selects the tree that needs the fewest changes. It is fast, but it does not account for repeated changes at the same position and is prone to long-branch attraction.
- Maximum likelihood scores candidate trees against the alignment using a substitution model, which allows it to report how well the tree fits the data.
- Maximum likelihood searches often start from a tree built with a faster method, such as neighbor-joining or parsimony, although a random tree can also be used.
- Bayesian inference returns a distribution of trees along with their uncertainty, but its computational cost makes it uncommon in routine surveillance.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
2. Gascuel O, Steel M (2006). Neighbor-joining revealed. *Molecular Biology and Evolution* 23:1997–2000. [doi:10.1093/molbev/msl072](https://doi.org/10.1093/molbev/msl072)
3. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
4. Kozlov AM, Darriba D, Flouri T, Morel B, Stamatakis A (2019). RAxML-NG: a fast, scalable and user-friendly tool for maximum likelihood phylogenetic inference. *Bioinformatics* 35:4453–4455. [doi:10.1093/bioinformatics/btz305](https://doi.org/10.1093/bioinformatics/btz305)
5. Bouckaert R, Vaughan TG, Barido-Sottani J, *et al.* (2019). BEAST 2.5: an advanced software platform for Bayesian evolutionary analysis. *PLoS Computational Biology* 15:e1006650. [doi:10.1371/journal.pcbi.1006650](https://doi.org/10.1371/journal.pcbi.1006650)
6. Ronquist F, Teslenko M, van der Mark P, *et al.* (2012). MrBayes 3.2: efficient Bayesian phylogenetic inference and model choice across a large model space. *Systematic Biology* 61:539–542. [doi:10.1093/sysbio/sys029](https://doi.org/10.1093/sysbio/sys029)
</details>
