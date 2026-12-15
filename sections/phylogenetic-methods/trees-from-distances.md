---
layout: lecture
section: phylogenetic-methods
order: 1
title: How We Build Trees
description: A surface-level view of the three things that go into a tree, the input, the evolutionary model and the tree building method, and how each one shapes what the finished tree is able to tell you.
duration: 30 min
objectives:
  - Name the two forms of input a tree can be built from and state what each one holds.
  - Explain why distances from independent comparisons cannot be read against each other, even when they sit in the same matrix.
  - Describe what an evolutionary model contributes, and which models need the alignment rather than a distance matrix.
  - State the difference between a dendrogram and a phylogeny.
  - Identify the tips, internal nodes and branches of a tree and read the distance between two tips.
  - List the factors that determine whether a branch length means anything.
---

Tree building is a complicated subject, and a great deal of work has gone into it. We will only be looking at the surface. The goal here is not to make you a phylogeneticist, but to let you read a tree someone hands you and know what it can and cannot support.

It helps to break the problem into three parts, because each one is a decision that shapes the finished tree:

1. **The input**, which is what we start from.
2. **The evolutionary model**, which is how we account for change we cannot see.
3. **The tree building method**, which is how the input becomes a shape.

## The input

A tree is built from one of two things:

- A **distance matrix**, which holds one value for every pair of samples.
- A **multiple sequence alignment**, which holds the sequences themselves lined up position by position. This may be a whole genome alignment, a core SNV alignment, or any of the other forms covered in [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/).

Both are representations of the relationships between multiple samples. The difference is how much detail they keep. An alignment can always be reduced to a distance matrix; a distance matrix cannot be turned back into an alignment.

![Six pairwise distances between four samples, arranged into a four by four distance matrix]({{ '/assets/images/distance-matrix.svg' | relative_url }})

The matrices we will be discussing are complete and symmetric, meaning that they hold a value for every pairwise comparison, including the comparison of a sample against itself, which is always zero, and that the values for reciprocal pairs are identical (A x B == B x A).

> Recall that distances can be calculated in a joint or independent manner. While both distance types can be represented in a matrix, only the joint distances can be truly compared. This is because distance values determined independently for each pair are not necessarily scaled, therefore increasing the likelihood of bias. This is particularly relevant for pangenome-based SNV calculations, which are derived using independent comparisons between samples.
{: .important}

## The evolutionary model

A distance counts the differences we can see. An **evolutionary model** estimates the changes that actually happened, which is not the same number. At any one position a base can change more than once, or change back to what it was, and we only ever see the end result. The more divergent two samples are, the more change we are failing to see.

A model is a set of rules for making that estimate. The common nucleotide models form a ladder, each one relaxing an assumption of the one before it:

- **JC69** (Jukes-Cantor). Every base equally common, every change equally likely.
- **F81**. Bases allowed to differ in how common they are.
- **K2P**. Transitions and transversions given separate rates.
- **HKY85**. Both of the above at once.
- **GTR** (general time reversible). Each of the six kinds of change gets its own rate, and the base frequencies are free as well.

Any of these can be extended to allow some positions to change faster than others, written as suffixes such as **+G** or **+I**. GTR+G is probably the combination you will see most often in bacterial work.

![The Jukes-Cantor and GTR substitution models, drawn as the four bases joined by arrows for every possible change]({{ '/assets/images/substitution-models.svg' | relative_url }})

This is where the choice of input starts to matter. **Jukes-Cantor is the only one of these that can be applied directly to a distance value.** Because it assumes every change happens at the same rate, the proportion of positions that differ is all it needs, and that single number is already sitting in the matrix. Every other model draws a distinction the matrix cannot answer: which base changed into which, or which positions changed. That information only exists in the sequence data, so **everything beyond Jukes-Cantor needs the alignment**.

Choosing among them is its own complicated problem, and the right answer depends on the data in hand rather than on a rule of thumb. It is enough of a problem that tools automate it: IQ-TREE's ModelFinder [1] fits a large set of candidate models to your alignment and picks the best-supported one before building the tree, which is why so many pipelines simply let it decide.

Models of this kind also work on nucleotides, and there is no equivalent for the units further up. Nothing converts a changed allele number, or a gene present in one sample and absent in another, into an estimate of how much evolution it represents. An allele comparison has already discarded what a model would need, since a locus differing by one nucleotide and a locus differing by twenty both count as one allele difference. Trees built from allele distances or gene content are still useful for grouping samples, but the evolutionary context they can support is limited.

> **Dendrogram or phylogeny?** This is what separates the two. A **phylogeny** is a tree that is attempting to represent evolutionary change, which usually means a model was involved. A **dendrogram** is not attempting to do so; it groups samples by how similar they are and makes no claim about ancestry. Note the word attempting. Calling a tree a phylogeny says what it is trying to do, not that it is doing it well. A phylogeny built on the wrong model, or from an input that cannot support one, is still a phylogeny. It is simply a bad one.
{: .important}

## The tree building method

The last decision is how the input becomes a shape. The methods are covered in [Methods for Building Trees](../building-trees/), so we will not work through them here, but one point belongs with the other two decisions.

The method carries assumptions of its own, and they are separate from the model. Choosing a good model does not protect you from a method whose assumptions your data break. UPGMA is the clearest example: it assumes change accumulates at the same rate in every lineage, and it enforces that by drawing every tip the same distance from the root. Give it beautifully corrected distances and it will still flatten any real difference in rate between lineages, which distorts the relationships, not just the lengths.

So all three decisions compound. The input sets what is available, the model determines what is estimated from it, and the method determines what is done with the result.

### The anatomy of a tree

![A rooted tree drawn left to right, with the root, an internal node, a branch and the four tips labelled, and the path between two tips highlighted]({{ '/assets/images/tree-anatomy.svg' | relative_url }})

The diagram above shows the key features of a tree. Each is described below:

- **Tips (leaves)** are the individual samples.
- **Nodes** are the points where branches meet. Depending on the method, a node is either an inferred common ancestor or simply the point at which a grouping decision was made.
- **Branches** connect all points, tips and nodes alike, and their lengths tell us how the samples are related.
- The **topology** is the branching pattern on its own: who groups with whom, ignoring the lengths entirely.

Reading a distance off a tree means walking the path between two tips and adding the branch lengths along the way. Only the horizontal direction carries this information. The vertical spacing exists to keep the branches apart so that the tips can be read, and tips that sit next to each other on the page are not necessarily close relatives.

### When branch lengths are meaningful

![The same four samples drawn twice, with branch lengths that are not in an evolutionary context and branch lengths that are]({{ '/assets/images/branch-length-meaning.svg' | relative_url }})

A branch length is only as meaningful as the three decisions behind it, and all three have to hold.

- **The input.** The lengths can only describe what was actually compared. A SNV alignment, for example, has had every unchanged position stripped out of it, which inflates the lengths unless the method is told what was removed. [Factors That Impact Tree Interpretation](../interpreting-trees/) takes this up.
- **The model.** Without one, the lengths are whatever the distance measured and carry no evolutionary meaning. With one, they are an estimate of change, most often expressed as substitutions per site.
- **The method.** The method decides how those values are distributed across the tree, and a method whose assumptions fail will misplace them.

The question to ask of a tree, then, is not what the scale bar is counting. It is whether all three decisions support the reading you want to make of it.

## Summary

- Tree building is a large subject; this section stays at the level needed to read a tree critically.
- Every tree comes from three decisions: the input, the evolutionary model, and the tree building method.
- The input is either a distance matrix or a multiple sequence alignment, and both represent the relationships between multiple samples.
- An alignment can be reduced to a distance matrix, but not the other way round.
- Cells of the same matrix are only comparable when the distances were defined jointly.
- An evolutionary model estimates the change we cannot see, because a position can change more than once and we only observe the result.
- Jukes-Cantor is the only common model that can be applied straight to a distance value, because it assumes every change happens at the same rate; everything beyond it needs the alignment.
- Choosing a model is complicated enough that tools such as IQ-TREE automate the selection.
- Models work on nucleotides, so allele distances and gene content support only a limited evolutionary context.
- A phylogeny is attempting to represent evolutionary change and a dendrogram is not, but attempting is not the same as succeeding.
- A tree is made of tips, internal nodes and branches, and its topology is a separate claim from its branch lengths.
- The distance between two tips is the total length of the path joining them, and the vertical spacing carries no information.
- Whether a branch length means anything depends on all three decisions, not on the units it is drawn in.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Kalyaanamoorthy S, Minh BQ, Wong TKF, von Haeseler A, Jermiin LS (2017). ModelFinder: fast model selection for accurate phylogenetic estimates. *Nature Methods* 14:587–589. [doi:10.1038/nmeth.4285](https://doi.org/10.1038/nmeth.4285)
</details>
