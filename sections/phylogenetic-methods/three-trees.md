---
layout: activity
section: phylogenetic-methods
order: 5
title: "Three Methods, One Alignment"
difficulty: intermediate
nav_title: "Optional: Comparing Tree-Building Methods"
description: Build UPGMA, neighbor-joining and maximum likelihood trees from the same alignment, then compare what each one says about the same isolates.
duration: 30 min
objectives:
  - Build a tree from one alignment by three different methods
  - Compare topologies and branch lengths between the three results
  - Explain which differences follow from the assumptions each method makes
prerequisites:
  - Completed the lecture [Building the Tree](../building-trees/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
---

> This activity is being written. The outline below shows what it will cover.
{: .note}

<!-- TODO (instructor): decide the dataset and the toolchain before writing this out.
     Candidates: iqtree2 for maximum likelihood, rapidnj or quicktree for
     neighbor-joining, UPGMA from the same distance matrix. A WAPHL collection with
     one lineage of uneven branch length would make the UPGMA distortion visible.
     Write and verify scripts/test-three-trees.sh the way the measles activity does,
     then paste real output into the blocks below. -->

## Set up the software

## Get the alignment

## Build the three trees

## Compare the topologies

## Why the trees differ

<!-- TODO: questions for _data/questions.yml - which pair moved between the UPGMA and
     the neighbor-joining tree, and which assumption accounts for it. -->
