---
layout: lecture
section: phylogenetic-methods
order: 3
title: Recombination and Tree Inference
description: Why one tree is the wrong model for a recombining population, what masking does to topology, and how to tell whether masking changed your conclusion.
duration: 30 min
objectives:
  - Explain why recombination means different genome regions support different trees.
  - Describe what Gubbins and ClonalFrameML detect and what they cannot detect.
  - Compare a masked and an unmasked tree and quantify the difference.
  - Recognize when a network is a better model than a tree.
---

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) established that recombination breaks the assumption of a single genome-wide tree, and [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/) covered what it does to a SNV count. This lecture is about what it does to the tree.

## One tree, several histories

A phylogeny claims that one branching pattern generated the data. Homologous recombination violates that directly: a recombined segment has a different ancestry from the rest of the genome, so different regions support different trees.

What a tree builder does with contradictory signal is not to report the contradiction. It returns a single tree, usually the one favored by whichever signal is strongest, with support values that may look perfectly healthy. The conflict is invisible in the output.

Two distinct effects follow:

- **Branch lengths inflate.** A recombined tract contributes many differences from a single event, and the model attributes them to substitution along the branch.
- **Topology shifts.** Two isolates that each received the same divergent tract from a shared donor look like relatives, because the imported sequence is genuinely shared — just not inherited from a common ancestor within the tree.

The second is the serious one. An inflated branch length is a wrong number; a shifted topology is a wrong relationship.

## What the masking tools do

**Gubbins** iterates: build a tree, find regions of unusually high SNV density on each branch, mark them as recombinant, remove them, rebuild the tree, repeat until stable. Output includes the masked alignment, the final tree, and a per-branch record of the detected recombination blocks.

**ClonalFrameML** fits an explicit model of recombination along the branches of a starting tree, estimating the rate, length, and divergence of imported tracts.

Both detect recombination as **elevated local SNV density**, which bounds what they can find:

- **Recombination between near-identical sequences is invisible.** If the donor and recipient barely differ, the imported tract carries almost no differences, so there is no density anomaly to detect. In a tight outbreak set this is the common case, which means a clean Gubbins run does not prove the absence of recombination.
- **Very short tracts** fall below the detection window.
- **Recombination on terminal branches** is harder to distinguish from accumulated substitution.
- **Dense, genome-wide recombination** can leave no clear baseline to call anomalies against, and the method degrades.

> Masking removes regions of elevated SNV density from the alignment. It does not remove recombination from the organism, and a clean result is weak evidence of a clonal history.
{: .warning}

## Comparing the masked and unmasked trees

Run both and compare them deliberately, rather than keeping only the masked tree.

**Pairwise distances.** Recompute with `snp-dists` before and after. Pay attention to pairs that cross a decision threshold in one and not the other — those are the cases where masking changed an answer, not just a number.

**Topology.** The Robinson-Foulds distance counts the splits present in one tree and absent in the other:

```bash
# ete3, or TreeDist / phangorn in R
ete3 compare -t unmasked.treefile -r masked.treefile --unrooted
```

A small RF distance with large distance changes means masking corrected the branch lengths but not the relationships, which is the benign case. A large RF distance means the recombination was structuring the tree, and the unmasked tree was telling you a different story about who is related to whom.

**The block plot.** Gubbins' recombination predictions, plotted against the tree, show where the imported tracts sit and which branches carry them. Several isolates sharing one large block is a single event, not independent evolution — and it is the clearest way to see why the unmasked distances were wrong.

## When a tree is the wrong model

Recombination rates vary widely among bacteria. At one extreme, organisms like *Salmonella* and *Listeria* are clonal enough that masking changes little and a tree is a good model. At the other, species such as *Streptococcus pneumoniae*, *Campylobacter jejuni*, and *Neisseria* recombine frequently enough that no single tree represents the history well.

When recombination is pervasive, the honest representations are:

- A **network** or **ancestral recombination graph**, which represents multiple histories explicitly
- A **pangenome graph**, which represents structural and content variation alongside sequence
- **Per-locus trees** compared against each other, rather than one concatenated tree

These are less convenient and far less common in routine public health work. The practical compromise is to mask, build the tree, and state plainly that the tree is a summary of the non-recombinant fraction of the genome.

## Summary

- Recombination means different regions have different ancestries; a tree builder resolves the conflict silently rather than reporting it.
- Inflated branch lengths are a wrong number; shifted topology is a wrong relationship.
- Gubbins and ClonalFrameML detect elevated SNV density, so they miss recombination between similar sequences — common in outbreak sets.
- Compare masked and unmasked trees by Robinson-Foulds distance and by which pairs cross a threshold.
- In heavily recombining species a network or per-locus trees are the correct model, and a masked tree should be described as what it is.
