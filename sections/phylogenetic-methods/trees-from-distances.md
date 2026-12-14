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
  - Read the distance between two tips off a tree.
---

In [How We Measure Differences](../../genomic-relatedness/measuring-differences/), we calculated a distance between two samples. An investigation rarely involves only two. This lecture is about what we do once we have a distance for every pair and want to see the relationships across the whole collection.

## The distance matrix

A collection of pairwise distances can be arranged into a **distance matrix**: a square table with one row and one column for every sample, where each cell holds the distance between the sample in that row and the sample in that column.

![Six pairwise distances between four samples, arranged into a four by four distance matrix]({{ '/assets/images/distance-matrix.svg' | relative_url }})

The matrices we will be discussing are complete and symmetric, meaning that they hold a value for every pairwise comparison, including the comparison of a sample against itself, which is always zero, and that the values for reciprocal pairs are identical (A x B == B x A).

> Recall that distances can be calculated in a joint or independent manner. While both distance types can be represented in a matrix, only the joint distances can be truly compared. This is because distance values determined independently for each pair are not necessarily scaled, therefore increasing the likelihood of bias. This is particularly relevant for pangenome-based SNV calculations, which are derived using independent comparisons between samples.
{: .important}

## The tree

Interpreting distance matrices is a common source of confusion and frustration because they are often large and difficult to navigate. This can make it nearly impossible to see meaningful trends or patterns between samples. Applying a tree building model to the matrix allows us to interpret these complex relationships more readily. As we will see throughout this section, there are several ways to build a tree, each with its own applications and limitations.

![A rooted tree drawn left to right, with the root, an internal node, a branch and the four tips labelled, and the path between two tips highlighted]({{ '/assets/images/tree-anatomy.svg' | relative_url }})

The diagram above shows the key features of a tree. Each is described below:

- **Tips (leaves)** are the individual samples.
- **Nodes** are the points where branches meet. Depending on the method, a node is either an inferred common ancestor or simply the point at which a grouping decision was made.
- **Branches** connect all points, tips and nodes alike, and their lengths tell us how the samples are related.
- The **topology** is the branching pattern on its own: who groups with whom, ignoring the lengths entirely.

Reading a distance off a tree means walking the path between two tips and adding the branch lengths along the way. Only the horizontal direction carries this information. The vertical spacing exists to keep the branches apart so that the tips can be read, and tips that sit next to each other on the page are not necessarily close relatives.


## Summary

- A distance matrix holds one value for every pair of samples, is symmetric, and has a diagonal of zeros.
- Cells of the same matrix are only comparable when the compared features were defined jointly, whatever the matrix looks like.
- The relationships in a matrix stop being readable as soon as a collection is more than a few samples, so we summarise the matrix with a model.
- Every such model is a simplification built for particular data and particular questions, and it will return a shape whether or not its assumptions hold.
- A tree is made of tips, internal nodes and branches, and its topology is a separate claim from its branch lengths.
- The distance between two tips is the total length of the path joining them, and the vertical spacing between branches carries no information.
