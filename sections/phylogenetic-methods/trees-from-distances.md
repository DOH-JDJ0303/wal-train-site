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

## Collecting the distances

A distance describes one pair, so a collection of samples produces a collection of distances. Four samples give six pairs. Forty samples give 780.

These values are arranged into a **distance matrix**: a square table with one row and one column for every sample, where each cell holds the distance between the sample in that row and the sample in that column.

![Six pairwise distances between four samples, arranged into a four by four distance matrix]({{ '/assets/images/distance-matrix.svg' | relative_url }})

Two features follow from the way it is built. The diagonal is zero, because a sample compared against itself has no differences. The matrix is also symmetric, because the distance from A to B is the distance from B to A, so the lower half simply repeats the upper half.

> **A matrix invites comparison between its cells, and that is only valid for a joint comparison.** Every cell of an independently defined matrix was measured over whatever that particular pair happened to share, so one cell was not produced the same way as the next. Pangenome SNV distances are the clearest example: each pair is compared over the content it shares with its partner, yet the values are still assembled into a matrix and read against one another. The matrix does not record that the compared sets differed.
{: .important}

## The relationships are in the matrix, but not visible

With four samples, you can read a matrix and see which pair is closest. With forty, you are looking at 780 numbers, and the structure of the collection is in there but no longer visible to you.

To see it, we summarise the matrix into something we can look at. That summary is a **model**: a set of rules for turning many pairwise values into one overall shape. A tree is by far the most common choice, and the rest of this section is about trees.

It is worth being clear about what that means. A model is a simplification, and the shape it produces is the shape its rules can produce, not necessarily the one that generated the data. Different models applied to the same matrix can return different answers, each is built for particular kinds of data and particular questions, and none of them reports that you have asked it the wrong question. [Building the Tree](../building-trees/) takes up the three models used most often and what each one assumes.

## The parts of a tree

A tree is drawn from a small number of components, and the terms are worth fixing before we compare methods.

- **Tips** are the samples themselves, the things we actually observed and measured.
- **Internal nodes** are the points where branches meet. Depending on the method, a node is either an inferred common ancestor or simply the point at which a grouping decision was made.
- **Branches** connect tips and nodes, and a **branch length** is the value attached to that connection.
- The **topology** is the branching pattern on its own: who groups with whom, ignoring the lengths entirely.

Topology and branch length are separate claims, and they can be right or wrong independently of each other.

## Branch lengths may or may not mean something

A branch length is only as meaningful as the quantity it was drawn from.

In some trees it carries no information at all, and the branches are drawn to a uniform length so that only the topology is being shown. In others it is a distance in the chosen measure, which tells you how far apart the method placed two samples but nothing about how they came to be that far apart.

When a branch length represents inferred **evolutionary change**, we can start to reason about the process that produced the samples rather than about the measurement. The length becomes an estimate of how much change accumulated along that lineage, and differences in length between branches become differences in how much change separates one group from another. This is what makes a tree useful in an outbreak investigation. A tree whose lengths are meaningful can indicate that two isolates are separated by more change than a single transmission chain would plausibly explain, or that an apparent cluster contains far more internal diversity than a recent common source would produce.

## A dendrogram is not necessarily a phylogeny

Both are trees in the graph-theoretic sense. They constitute different claims.

| | Clustering dendrogram | Phylogeny |
|---|---|---|
| Claim | These samples are similar under the chosen measure | These samples share common ancestors in this pattern |
| Branch lengths denote | Distance in the chosen measure | Inferred evolutionary change |
| Internal nodes denote | A grouping decision | A hypothetical ancestor |
| Valid when | By construction | Only if the data were generated by a single tree |

A dendrogram cannot be incorrect about ancestry, since it makes no claim about it. A phylogeny can be incorrect, and the most common cause is that the data were not generated by a single tree.

## Trees constructed from gene content

Gene presence and absence can be converted to a distance and clustered, and the result resembles a phylogeny. It should not be interpreted as one.

Mobile genetic elements are gained and lost independently in separate lineages, so identical content may be convergent rather than inherited: an element acquired twice in unrelated lineages groups those lineages together. The differences are also not independent, since one acquisition contributes many correlated loci, so the apparent support for such a grouping is inflated by the same process that makes it spurious.

Gene content should be analysed as a matrix. Where a visual representation on a tree is wanted, content should be **mapped onto a tree inferred from core sequence** rather than used to construct the tree. This is also the clearest means of demonstrating recurrent gain and loss, which appears as the same element distributed across unrelated clades.

## Summary

- A distance matrix holds one value for every pair of samples, is symmetric, and has a diagonal of zeros.
- Cells of the same matrix are only comparable when the compared features were defined jointly, whatever the matrix looks like.
- The relationships in a matrix stop being readable as soon as a collection is more than a few samples, so we summarise the matrix with a model.
- Every such model is a simplification built for particular data and particular questions, and it will return a shape whether or not its assumptions hold.
- A tree is made of tips, internal nodes and branches, and its topology is a separate claim from its branch lengths.
- A branch length may be arbitrary, a distance in the chosen measure, or an estimate of evolutionary change, and only the last supports reasoning about the process that produced the samples.
- A clustering dendrogram and a phylogeny constitute different claims, and only the latter can be incorrect about ancestry.
- Trees should be inferred from core sequence, with gene content mapped onto them.
