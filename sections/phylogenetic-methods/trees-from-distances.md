---
layout: lecture
section: phylogenetic-methods
order: 1
title: From a Matrix to a Tree
description: How pairwise distances are collected into a matrix, why the relationships it holds are not visible in it, and what the tree we draw from it is actually claiming.
duration: 30 min
objectives:
  - Describe how pairwise distances are arranged into a distance matrix and state what a single cell represents.
  - Explain why distances from independent comparisons cannot be read against each other, even when they sit in the same matrix.
  - Identify the tips, internal nodes and branches of a tree and state what each represents.
  - Explain when a branch length carries evolutionary meaning and when it does not.
---

In [How We Measure Differences](../../genomic-relatedness/measuring-differences/), we calculated a distance between two samples. An investigation rarely involves only two. This lecture is about what we do once we have a distance for every pair and want to see the relationships across the whole collection.

## The distance matrix

A collection of pairwise distances can be arranged into a **distance matrix**: a square table with one row and one column for every sample, where each cell holds the distance between the sample in that row and the sample in that column.

![Six pairwise distances between four samples, arranged into a four by four distance matrix]({{ '/assets/images/distance-matrix.svg' | relative_url }})

The matricies that we will be discussing will be complete and symmetic, meaning that they have values for every pairwise comparison, including comparisons between the sample and itself, which is always zero, and that values are identifical between reciprocal pairs (A x B == B x A).

> Recall that distances can be calculated in a joint or independent manner. While both distance types can be represented in a matrix, only the joint distances can be truly compared. This is because distance values determined independently for each pair are not necessarily scaled, therefore increasing the likelihood of bias. This is particularly relevant for pangenome-based SNV calculations, which are derived using independent comparisons between samples.
{: .important}

## The tree

Interpreting distance matrcies is a common source of confusion and frustration becuase they are often complex and difficult to navigate. This can make it near impossible to see meaningful trends or patterns between samples. Applying a tree building model to the matrix allows us to more readily interpret these complex relationships. As we will see throughout this section, there are several ways to build a tree, each with their specific applications and limitations.

<!--Insert SVG with parts of tree annotated. Tree should be with branches from left to right. Include that vertical distance is meaningless and that the total distance is the space between two points (walk the tree) -->

The diagram above depicts the key features of a tree. Further information about these features are provided below:

- **Tips (leaves)** are the individual samples
- **Nodes** are the points where branches meet. Depending on the method, a node is either an inferred common ancestor or simply the point at which a grouping decision was made.
- **Branches** connect all points - tips and nodes. The distance between these points tell us how the samples are related.
- The **topology** is the branching pattern on its own: who groups with whom, ignoring the lengths entirely.


## Summary

- A distance matrix holds one value for every pair of samples, is symmetric, and has a diagonal of zeros.
- Cells of the same matrix are only comparable when the compared features were defined jointly, whatever the matrix looks like.
- The relationships in a matrix stop being readable as soon as a collection is more than a few samples, so we summarise the matrix with a model.
- Every such model is a simplification built for particular data and particular questions, and it will return a shape whether or not its assumptions hold.
- A tree is made of tips, internal nodes and branches, and its topology is a separate claim from its branch lengths.
- A branch length may be arbitrary, a distance in the chosen measure, or an estimate of evolutionary change, and only the last supports reasoning about the process that produced the samples.
- A clustering dendrogram and a phylogeny constitute different claims, and only the latter can be incorrect about ancestry.
- Trees should be inferred from core sequence, with gene content mapped onto them.
