---
layout: lecture
section: phylogenetic-methods
order: 1
title: How We Build Trees
description: An introduction to the three things that go into a tree (the input, the evolutionary model, and the tree building method) and how each one affects what the finished tree can tell you.
duration: 30 min
objectives:
  - Name the two forms of input a tree can be built from and state what each one holds.
  - Explain why distances from independent comparisons cannot be compared with each other, even when they sit in the same matrix.
  - Describe what an evolutionary model contributes, and which models need the alignment rather than a distance matrix.
  - State the difference between a dendrogram and a phylogeny.
  - Identify the tips, internal nodes and branches of a tree and read the distance between two tips.
  - List the factors that determine whether a branch length is meaningful.
---

Tree building is a complicated subject, and we will only cover the basics here. The goal is for you to be able to read a tree and judge what conclusions it can support.

It helps to break tree building into three parts, because each one is a decision that affects the finished tree:

1. **The input**, which is what we start from.
2. **The evolutionary model**, which is how we account for change we cannot see.
3. **The tree building method**, which is how the input is turned into a tree.

## The input

A tree is built from one of two things:

- A **distance matrix**, which holds one value for every pair of samples.
- A **multiple sequence alignment**, which holds the sequences themselves lined up position by position. This may be a whole genome alignment, a core SNV alignment, or any of the other forms covered in [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/).

Both are representations of the relationships between multiple samples. The difference is how much detail they keep. An alignment can always be reduced to a distance matrix, but a distance matrix cannot be turned back into an alignment.

![Six pairwise distances between four samples, arranged into a four by four distance matrix]({{ '/assets/images/distance-matrix.svg' | relative_url }})

The matrices we will be discussing are complete and symmetric, meaning that they hold a value for every pairwise comparison, including the comparison of a sample against itself, which is always zero, and that the values for reciprocal pairs are identical (A x B == B x A).

> Recall that distances can be calculated in a joint or independent manner. While both types of distance can be represented in a matrix, only joint distances can be truly compared with one another. Distances determined independently for each pair are not necessarily on the same scale, which increases the likelihood of bias. This is particularly relevant for pangenome SNV and wgMLST distances, because each pair is usually only compared at the sites or loci both samples have.
{: .important}

## The evolutionary model

A distance counts the differences we can see, whereas an **evolutionary model** estimates the changes that actually happened. These numbers can be different because a base can change more than once, or change back to what it was, and we only see the end result. The more divergent two samples are, the more of these hidden changes there are likely to be.

A model is a set of rules for making that estimate. The common nucleotide models differ in how many simplifying assumptions they make, from the simplest (JC69) to the most flexible (GTR):

- **JC69** (Jukes-Cantor). Every base is equally common, and every change is equally likely.
- **F81**. Bases can differ in how common they are.
- **K2P**. Transitions and transversions have separate rates.
- **HKY85**. Combines F81 and K2P, so bases can differ in how common they are, and transitions and transversions have separate rates.
- **GTR** (general time reversible). Each of the six kinds of change has its own rate, and bases can differ in how common they are.

Any of these can be extended to allow some positions to change faster than others, written as suffixes such as **+G** or **+I**. GTR+G is probably the combination you will see most often in bacterial work.

![The Jukes-Cantor and GTR substitution models, drawn as the four bases joined by arrows for every possible change]({{ '/assets/images/substitution-models.svg' | relative_url }})

This is where the choice of input starts to matter. **Jukes-Cantor is the only one of these that can be applied directly to a distance value.** Because it assumes every change happens at the same rate, it only needs the proportion of positions that differ, which can be calculated from the distance. The other models also need to know which bases changed or how common each base is. That information only exists in the sequence data, so **everything beyond Jukes-Cantor needs the alignment**.

Choosing a model can be complicated, and the best choice depends on your data. Fortunately, some tools can do this for you. For example, IQ-TREE's ModelFinder [1] fits a large set of candidate models to your alignment and picks the best-supported one before building the tree.

These models are designed for nucleotides and cannot be applied to alleles or gene content. For example, a locus that differs by one nucleotide and a locus that differs by twenty both count as one allele difference, so the information a model would need has already been lost. Trees built from allele distances or gene content are still useful for grouping samples, but they provide limited evolutionary context.

> **Dendrogram or phylogeny?** A **phylogeny** is a tree that attempts to represent evolutionary change, which usually means a model was used. A **dendrogram** groups samples by how similar they are and makes no claim about ancestry. Calling a tree a phylogeny describes what it is meant to represent, but it does not guarantee that the tree is accurate. For example, a phylogeny built using a poorly suited model may not represent evolutionary relationships well.
{: .important}

## The tree building method

The last decision is how the input is turned into a tree. We will cover the individual methods in [Methods for Building Trees](../building-trees/), but there is one point to consider here.

Each method makes its own assumptions, which are separate from those of the model. Even with a good model, the tree can be misleading if your data do not meet the assumptions of the method. For example, UPGMA assumes that change accumulates at the same rate in every lineage, so it draws every tip the same distance from the root. If the rates actually differ between lineages, both the relationships and the branch lengths can be distorted, even when the distances have been corrected with a model.

All three decisions therefore work together. The input determines what information is available, the model determines what is estimated from it, and the method determines how the result is turned into a tree.

### The anatomy of a tree

![A rooted tree drawn left to right, with the root, an internal node, a branch and the four tips labelled, and the path between two tips highlighted]({{ '/assets/images/tree-anatomy.svg' | relative_url }})

The diagram above shows the key features of a tree. Each is described below:

- **Tips (leaves)** are the individual samples.
- **Nodes** are the points where branches meet. Depending on the method, a node is either an inferred common ancestor or simply the point at which a grouping decision was made.
- **Branches** connect the tips and nodes, and their lengths tell us how the samples are related.
- The **topology** is the branching pattern on its own: which samples group together, regardless of the branch lengths.

To find the distance between two samples, follow the path between their tips and add up the branch lengths along the way. Only the horizontal direction carries this information. The vertical spacing only keeps the branches apart so that the tips can be read, so tips that sit next to each other on the page are not necessarily close relatives.

### When branch lengths are meaningful

![The same four samples drawn twice, with branch lengths that are not in an evolutionary context and branch lengths that are]({{ '/assets/images/branch-length-meaning.svg' | relative_url }})

Whether a branch length is meaningful depends on the same three decisions:

- **The input.** The lengths can only describe what was actually compared. A SNV alignment, for example, has had every unchanged position removed, which inflates the lengths unless this is corrected for. We will learn more about this in [Factors That Impact Tree Interpretation](../interpreting-trees/).
- **The model.** Without a model, the lengths only reflect the distance that was measured. With a model, they are an estimate of change, most often expressed as substitutions per site.
- **The method.** The method decides how those values are distributed across the tree, so the lengths can be distorted if the assumptions of the method are not met.

When interpreting branch lengths, consider all three decisions along with the units shown on the scale bar.

## Summary

- Every tree comes from three decisions: the input, the evolutionary model, and the tree building method.
- The input is either a distance matrix or a multiple sequence alignment, and both represent the relationships between multiple samples.
- An alignment can be reduced to a distance matrix, but not the other way around.
- Values in the same matrix are only comparable when the distances were defined jointly.
- An evolutionary model estimates the change we cannot see, because a position can change more than once and we only observe the result.
- Jukes-Cantor is the only common model that can be applied directly to a distance value, because it assumes every change happens at the same rate. More complex models need the alignment.
- Choosing a model can be complicated, but tools such as IQ-TREE can automate the selection.
- The models covered here are designed for nucleotides, so trees built from allele distances or gene content provide limited evolutionary context.
- A phylogeny attempts to represent evolutionary change, whereas a dendrogram only groups samples by similarity.
- A tree is made of tips, internal nodes and branches, and its topology is separate from its branch lengths.
- The distance between two tips is the total length of the path joining them, and the vertical spacing carries no information.
- Whether a branch length is meaningful depends on all three decisions.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Kalyaanamoorthy S, Minh BQ, Wong TKF, von Haeseler A, Jermiin LS (2017). ModelFinder: fast model selection for accurate phylogenetic estimates. *Nature Methods* 14:587–589. [doi:10.1038/nmeth.4285](https://doi.org/10.1038/nmeth.4285)
</details>
