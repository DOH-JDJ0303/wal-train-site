---
layout: lecture
section: phylogenetic-methods
order: 2
title: Factors That Impact Tree Interpretation
description: "Two things that break the model behind a tree without changing how the tree looks: the constant sites left out of a SNP alignment, and recombination delivering many differences in a single event."
duration: 30 min
objectives:
  - Explain why a SNP alignment produces branch lengths that are too long.
  - State what a tree-building program needs in order to correct for it.
  - Convert a branch length in substitutions per site into an estimated number of substitutions.
  - Explain why recombination causes different regions of a genome to support different trees.
  - Explain why recombination breaks an assumption that evolutionary models rely on.
  - Name the tools used to detect and mask recombination, and state what their output does not tell you.
---

A tree-building method returns a tree from whatever it is given. It does not report that the alignment was missing the positions its model needed, and it does not report that one region of that alignment has a different history from the rest. Both produce a tree that looks entirely ordinary.

## Ascertainment bias

[How We Build Trees](../trees-from-distances/) described what an evolutionary model does: it estimates how much change occurred from the differences we can see. To do that, the model needs to know how often change happened, which it works out from the proportion of positions that differ.

That is where the trouble starts, because bacterial pipelines rarely hand the model a whole genome. They hand it a **SNP alignment**: only the positions found to vary, concatenated. A 4.6 Mb genome may arrive as a few thousand columns.

![A full core alignment in which four positions differ, reduced to a SNP alignment in which every position differs]({{ '/assets/images/ascertainment-bias.svg' | relative_url }})

Every constant position has been removed, so the proportion that differ is now 100%. The model has no way to know that millions of unchanged positions were dropped, so it estimates a far higher rate of change than really occurred, and the branch lengths come out too long. This is **ascertainment bias** [1].

The fix is to tell the program how many constant positions were left out. That is the useful part: it needs the **counts** of constant A, C, G and T, not the alignment they came from. In IQ-TREE [2]:

```bash
# counts of constant A, C, G, T in the core outside the SNP alignment
iqtree2 -s core.aln -m GTR+G -fconst 1046000,1256000,1259000,1043000
```

Four numbers are enough, and that matters. Running the tree search on the full core alignment would give the model the same information, but it would also mean scoring every candidate tree over millions of positions instead of a few thousand, which is slow enough to be impractical for a routine analysis. Most variant-calling pipelines can report these counts alongside the SNP alignment.

> Once the branch lengths are scaled properly, they convert back into whole substitutions. A branch length is substitutions **per site**, so multiplying it by the number of sites gives an estimated count: a branch of 0.0002 across a 4.6 Mb core genome is about 920 substitutions. This is often the more intuitive number to report, and it is only meaningful once the correction has been applied.
{: .important}

An uncorrected tree can usually still support a statement about which isolates group together. It does not support a rate estimate, a root-to-tip regression, or a divergence time.

Converting branch lengths to time is the business of **time-scaled trees**, which are outside the scope of this course. They need more than a corrected tree: dating software returns an estimate whether or not the data contain clock-like signal, so temporal signal has to be established first [3]. A collection sampled over a short interval, or one in which isolates differ by few variants, will frequently carry none.

## Recombination

[Factors That Impact Genetic Distance](../../genomic-relatedness/common-considerations/) described how recombination moves a stretch of sequence between lineages in a single event. That breaks the assumption an evolutionary model is built on.

A model estimates change from the differences we observe, and to do that it assumes those differences accumulated gradually, position by position, along the branches of the tree. A recombined block does not work that way. Hundreds of differences arrive at once, from a donor outside the tree, and the model has no way to recognise them as a single event. It reads them as change that built up slowly along one branch.

![Two trees of the same four samples: the true relationships, where C is a close relative of B and has recently recombined, and the tree inferred from the alignment, where C sits on a long branch away from its relatives]({{ '/assets/images/recombination-bias.svg' | relative_url }})

The result is a biased tree. A sample that recently acquired divergent sequence looks far more different from everything else than it is, so its branch stretches and it can be pulled away from the relatives it actually belongs with. Nothing in the output reports this: the tree looks ordinary and its support values may look unremarkable.

This is what masking corrects. **Gubbins** [4] and **ClonalFrameML** [5] are the tools generally used to find recombinant regions and remove them before the tree is built, leaving the model with the part of the genome that did accumulate gradually.

> Both identify recombination as an unusual density of differences, which is also their limit. Where a donor and recipient differ little, the imported stretch carries few differences and nothing stands out. Within a closely related collection that is the common case, so finding no recombination is weak evidence that none occurred.
{: .warning}

Recombination rates vary widely among bacteria [6]. In comparatively clonal organisms, masking changes little and a tree is an adequate model. In frequently recombining species no single tree represents the history well, and a network or a set of per-locus trees is the more appropriate representation. These are far less common in routine public health work, so the practical compromise is to mask, build the tree, and describe it as a summary of the non-recombinant part of the genome.

## Summary

- A SNP alignment has had every constant position removed, so a model fitted to it estimates too high a rate of change and returns branch lengths that are too long.
- The correction needs only the counts of constant A, C, G and T, which is why it is practical: scoring every candidate tree over the full core alignment would be far too slow.
- A corrected branch length multiplied by the number of sites gives an estimated number of substitutions.
- Topology is comparatively robust to this error; rates, regressions and dates derived from the lengths are not.
- Evolutionary models assume differences accumulated gradually along branches, and a recombined block breaks that assumption by delivering many at once.
- A recently recombined sample is therefore drawn on a branch that is too long, and can be pulled away from its true relatives.
- Gubbins and ClonalFrameML detect and mask recombinant regions, but they find recombination by its density of differences, so finding none is weak evidence that none occurred.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Leaché AD, Banbury BL, Felsenstein J, Nieto-Montes de Oca A, Stamatakis A (2015). Short tree, long tree, right tree, wrong tree: new acquisition bias corrections for inferring SNP phylogenies. *Systematic Biology* 64:1032–1047. [doi:10.1093/sysbio/syv053](https://doi.org/10.1093/sysbio/syv053)
2. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
3. Duchêne S, Duchêne DA, Geoghegan JL, Dyson ZA, Hawkey J, Holt KE (2018). Inferring demographic parameters in bacterial genomic data using Bayesian and hybrid phylogenetic methods. *BMC Evolutionary Biology* 18:95. [doi:10.1186/s12862-018-1210-5](https://doi.org/10.1186/s12862-018-1210-5)
4. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
5. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
6. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
</details>
