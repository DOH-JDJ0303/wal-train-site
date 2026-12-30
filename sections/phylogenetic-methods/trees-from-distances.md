---
layout: lecture
section: phylogenetic-methods
order: 1
title: How We Build Trees
description: Basic concepts of tree building, including starting inputs, evolutionary models, and tree building methods.
duration: 15 min read
objectives:
  - Describe two common inputs used to build trees
  - Distinguish between a dendrogram and a phylogeny
  - Describe evolutionary models and their use when building trees
  - Describe the key features of a tree
---

Tree building is a complicated subject, and we will only cover the basics here. The goal is for you to be able to read a tree and judge what conclusions it can support.

It helps to break tree building into three parts, because each one is a decision that affects the finished tree:

1. **The input** - what we start from.
2. **The evolutionary model** - how we account for changes that might have occurred in the past.
3. **The tree building method** - how we represent relationships between all samples.

## The input

A tree can be built from two common inputs:

- A **distance matrix**, which holds one distance measure for every pair of samples using one of the methods described in [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/).
- A **multiple sequence alignment**, which holds the sequences themselves lined up position by position. This is often limited to whole genome alignment or core SNV alignment.

Both are representations of the relationships between multiple samples. The difference is how much detail they keep. An alignment can always be reduced to a distance matrix, but a distance matrix cannot be turned back into an alignment.

![An alignment of four short sequences with the five varying positions shaded, and the four by four distance matrix counted from it]({{ '/assets/images/distance-matrix.svg' | relative_url }})

> Recall that distances can be calculated in a joint or independent manner. While both types of distance can be represented in a matrix, only joint distances can be truly compared with one another. Distances determined independently for each pair are not necessarily on the same scale, which increases the likelihood of bias. This is particularly relevant for pangenome SNV and wgMLST distances, because each pair is usually only compared at the sites or loci both samples have.
{: .important}

## The evolutionary model

A distance measures the observed differences between sequences, while an **evolutionary model** accounts for the possibility that the observed differences underestimate the actual number of substitutions that occurred. These numbers can be different because a base can change more than once, or change back to what it was, and we only see the end result. The more divergent two samples are, the more of these hidden changes there are likely to be.

A model is a set of rules for making that estimate. The common nucleotide models differ in how many simplifying assumptions they make, from the simplest (JC69) to the most flexible (GTR):

- **JC69** (Jukes-Cantor) [1]. Every base is equally common, and every change is equally likely.
- **F81** [2]. Bases can differ in how common they are.
- **K2P** [3]. Transitions and transversions have separate rates.
- **HKY85** [4]. Combines F81 and K2P, so bases can differ in how common they are, and transitions and transversions have separate rates.
- **GTR** (general time reversible) [5]. Each of the six kinds of change has its own rate, and bases can differ in how common they are.

Any of these can be extended to allow some positions to change faster than others, written as suffixes such as **+G** or **+I**. GTR+G is probably the combination you will see most often in bacterial work.

![The Jukes-Cantor and GTR substitution models, drawn as the four bases joined by arrows for every possible change]({{ '/assets/images/substitution-models.svg' | relative_url }})

This is where the choice of input starts to matter. **Jukes-Cantor is the only one of these that can be applied directly to a distance value.** Because it assumes every change happens at the same rate, it only needs the proportion of positions that differ, which can be calculated from the distance. The other models also need to know which bases changed or how common each base is. That information only exists in the sequence data, so **everything beyond Jukes-Cantor needs the alignment**.

Choosing a model can be complicated, and the best choice depends on your data. Fortunately, some tools can do this for you. For example, IQ-TREE's ModelFinder [6] fits a large set of candidate models to your alignment and picks the best-supported one before building the tree.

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

1. Jukes TH, Cantor CR (1969). Evolution of protein molecules. In: Munro HN (ed.) *Mammalian Protein Metabolism*, vol. 3. Academic Press, pp. 21–132. [doi:10.1016/B978-1-4832-3211-9.50009-7](https://doi.org/10.1016/B978-1-4832-3211-9.50009-7)
2. Felsenstein J (1981). Evolutionary trees from DNA sequences: a maximum likelihood approach. *Journal of Molecular Evolution* 17:368–376. [doi:10.1007/BF01734359](https://doi.org/10.1007/BF01734359)
3. Kimura M (1980). A simple method for estimating evolutionary rates of base substitutions through comparative studies of nucleotide sequences. *Journal of Molecular Evolution* 16:111–120. [doi:10.1007/BF01731581](https://doi.org/10.1007/BF01731581)
4. Hasegawa M, Kishino H, Yano T (1985). Dating of the human-ape splitting by a molecular clock of mitochondrial DNA. *Journal of Molecular Evolution* 22:160–174. [doi:10.1007/BF02101694](https://doi.org/10.1007/BF02101694)
5. Tavaré S (1986). Some probabilistic and statistical problems in the analysis of DNA sequences. *Lectures on Mathematics in the Life Sciences* 17:57–86.
6. Kalyaanamoorthy S, Minh BQ, Wong TKF, von Haeseler A, Jermiin LS (2017). ModelFinder: fast model selection for accurate phylogenetic estimates. *Nature Methods* 14:587–589. [doi:10.1038/nmeth.4285](https://doi.org/10.1038/nmeth.4285)
</details>
