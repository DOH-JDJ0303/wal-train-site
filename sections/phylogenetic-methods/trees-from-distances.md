---
layout: lecture
section: phylogenetic-methods
order: 1
title: How We Build Trees
description: How pairwise distances are collected into a matrix, how that matrix becomes a tree, and what separates a tree that represents evolution from one that does not.
duration: 30 min
objectives:
  - Describe how pairwise distances are arranged into a distance matrix and state what a single cell represents.
  - Explain why distances from independent comparisons cannot be read against each other, even when they sit in the same matrix.
  - Identify the tips, internal nodes and branches of a tree and state what each represents.
  - Read the distance between two tips off a tree.
  - State the difference between a dendrogram and a phylogeny.
  - Explain what an evolutionary model such as Jukes-Cantor or GTR contributes to a distance.
  - State what the branch lengths of a phylogeny are measured in, and how that differs from a dendrogram.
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


## Dendrograms and phylogenies

Not every tree is making the same claim. The distinction is a simple one, and it runs through the rest of this section.

- A **phylogeny** is meant to represent evolution. Its shape is a hypothesis about how the samples descend from shared ancestors.
- A **dendrogram** is not. It groups samples by how similar they are, and makes no claim about ancestry at all.

Both can be drawn from the same distance matrix, and they can look identical on the page.

## Evolutionary models

What usually separates the two is whether an **evolutionary model** has been applied. A distance counts the differences we can see. A model estimates the changes that actually happened, which is not the same number: at any one position a base can change more than once, and change back to what it was, and we only ever see the end result. The more divergent two samples are, the more change we are failing to see.

A model is a set of rules for that estimate. Two you will meet constantly:

- **Jukes-Cantor** is the simplest. Every base is assumed equally common, and every change from one base to another is assumed equally likely.
- **GTR**, the general time reversible model, is the most general of the common ones. Each kind of change gets its own rate, and the bases are allowed to differ in how common they are.

![The Jukes-Cantor and GTR substitution models, drawn as the four bases joined by arrows for every possible change]({{ '/assets/images/substitution-models.svg' | relative_url }})

Apply a model and the differences become an estimate of evolutionary change, which is what a phylogeny needs. Skip it and you have the measured distances, which is a dendrogram.

## What the branch lengths mean

This difference shows up in the branch lengths, and it is the reason the distinction matters in practice.

![The same four samples drawn as a dendrogram with branch lengths in SNVs and as a phylogeny with branch lengths in substitutions per site]({{ '/assets/images/branch-length-meaning.svg' | relative_url }})

On a dendrogram, a branch length is the distance that was measured, in whatever units the comparison produced. On a phylogeny, it is **substitutions per site**: an estimate of how much change accumulated along that branch, per position compared. Because the model adds back the changes we could not see, a long branch on a phylogeny is longer than the raw distance it came from.

Only the second quantity supports the reasoning an investigation needs, such as whether two isolates are separated by more change than a single transmission chain would plausibly explain.

## Summary

- A distance matrix holds one value for every pair of samples, is symmetric, and has a diagonal of zeros.
- Cells of the same matrix are only comparable when the compared features were defined jointly, whatever the matrix looks like.
- The relationships in a matrix stop being readable as soon as a collection is more than a few samples, so we summarise the matrix with a model.
- Every such model is a simplification built for particular data and particular questions, and it will return a shape whether or not its assumptions hold.
- A tree is made of tips, internal nodes and branches, and its topology is a separate claim from its branch lengths.
- The distance between two tips is the total length of the path joining them, and the vertical spacing between branches carries no information.
- A phylogeny is meant to represent evolution and a dendrogram is not, even though both can be drawn from the same matrix.
- What usually separates them is whether an evolutionary model, such as Jukes-Cantor or GTR, has been applied to the distances.
- A model estimates the change we cannot see, because a position can change more than once and we only observe the result.
- A dendrogram's branch lengths are measured distances; a phylogeny's are substitutions per site.
