---
layout: lecture
section: phylogenetic-methods
order: 3
title: Recombination and Tree Inference
description: Why a single tree is an inadequate model for a recombining population, what masking does to topology, and how to establish whether masking altered a conclusion.
duration: 30 min
objectives:
  - Explain why recombination causes different genomic regions to support different trees.
  - State what Gubbins and ClonalFrameML detect and the limits of that detection.
  - Compare a masked and an unmasked tree and quantify the difference between them.
  - Identify the conditions under which a network is a more appropriate model than a tree.
---

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) established that recombination violates the assumption of a single genome-wide tree, and [Methods for Measuring Relatedness](../../genomic-relatedness/methods-for-relatedness/) addressed its effect on variant counts. This lecture concerns its effect on the inferred tree.

## One tree, multiple histories

A phylogeny asserts that a single branching pattern generated the data. Homologous recombination violates that assertion directly: a recombinant segment has a different ancestry from the remainder of the genome, so different regions support different trees.

A tree-inference program does not report such a conflict. It returns a single tree, generally the one favoured by the predominant signal, and support values may appear unremarkable. The conflict is not visible in the output.

Two distinct effects follow:

- **Branch lengths are inflated.** A recombinant tract contributes many differences from one event, which the model attributes to substitution along the branch [1].
- **Topology shifts.** Isolates that have each received the same divergent tract from a common donor resemble close relatives, because the imported sequence is genuinely shared, though not inherited from a common ancestor within the tree.

The second is often the more consequential, because an inflated branch length reports an incorrect quantity whereas a shifted topology reports an incorrect relationship between isolates.

## What the masking tools detect

**Gubbins** proceeds iteratively: a tree is inferred, regions of elevated SNV density are identified on each branch, those regions are marked as recombinant and removed, and the tree is re-inferred until the result is stable [1]. The outputs comprise the masked alignment, the final tree, and a per-branch record of detected recombination blocks.

**ClonalFrameML** fits an explicit model of recombination along the branches of a starting tree, estimating the rate, mean length and divergence of imported tracts [2].

Both identify recombination as **elevated local density of difference**, which bounds what they can detect:

- **Recombination between similar sequences is not detectable.** Where donor and recipient differ little, the imported tract carries few differences and produces no density anomaly. Within a closely related collection this is the common case, so a result showing little recombination is weak evidence of a clonal history.
- **Short tracts** fall below the detection window.
- **Recombination on terminal branches** is harder to distinguish from accumulated substitution.
- **Dense, genome-wide recombination** leaves no clear baseline against which anomalies can be called, and detection performance degrades.

> Masking removes regions of elevated difference density from the alignment. It does not remove the effects of recombination from the organism, and the absence of detected recombination is not evidence of its absence.
{: .warning}

## Comparing the masked and unmasked trees

Both trees should be inferred and compared, rather than retaining only the masked tree.

**Pairwise distances.** Recompute before and after masking. The informative cases are pairs that fall on opposite sides of a decision threshold in the two analyses, since those are the instances in which masking altered a conclusion rather than only a value.

**Topology.** The Robinson-Foulds distance counts the splits present in one tree and absent from the other [3]:

```bash
# ete3, or TreeDist / phangorn in R
ete3 compare -t unmasked.treefile -r masked.treefile --unrooted
```

A small Robinson-Foulds distance accompanied by large changes in pairwise distance indicates that masking corrected branch lengths without altering relationships. A large Robinson-Foulds distance indicates that recombination was structuring the tree, and that the unmasked tree supported different relationships. The measure saturates readily, since relocating a single tip can produce a large value, so it indicates the magnitude of disagreement rather than its nature; inspecting which splits differ is also necessary.

**The recombination block plot.** Gubbins' predictions, plotted against the tree, show the locations of imported tracts and the branches carrying them. Several isolates sharing one large block indicates a single event rather than independent accumulation.

## When a tree is an inadequate model

Recombination rates vary widely among bacteria [4]. In comparatively clonal organisms, masking changes little and a tree is an adequate model. In frequently recombining species, no single tree represents the history well.

Where recombination is pervasive, the more appropriate representations are:

- A **network** or ancestral recombination graph, which represents multiple histories explicitly
- A **pangenome graph**, which represents structural and content variation alongside sequence [5]
- **Per-locus trees**, compared against one another rather than concatenated into one tree

These are less convenient and less common in routine public health analysis. The practical compromise is to mask, infer the tree, and describe it as a summary of the non-recombinant fraction of the genome.

## Summary

- Recombination gives different regions different ancestries; tree inference resolves the conflict silently rather than reporting it.
- Inflated branch lengths are an incorrect quantity; shifted topology is an incorrect relationship.
- Gubbins and ClonalFrameML detect elevated density of difference and therefore cannot detect recombination between similar sequences, which is the common case within closely related collections.
- Masked and unmasked trees should be compared by Robinson-Foulds distance and by which pairs cross a decision threshold.
- In frequently recombining species a network or per-locus trees are the more appropriate model, and a masked tree should be described as such.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
2. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
3. Robinson DF, Foulds LR (1981). Comparison of phylogenetic trees. *Mathematical Biosciences* 53:131–147. [doi:10.1016/0025-5564(81)90043-2](https://doi.org/10.1016/0025-5564%2881%2990043-2)
4. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
5. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
</details>
