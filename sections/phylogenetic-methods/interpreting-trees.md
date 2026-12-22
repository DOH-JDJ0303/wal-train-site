---
layout: lecture
section: phylogenetic-methods
order: 2
title: Factors That Impact Tree Interpretation
description: "Two factors that can bias a tree without any obvious sign that something is wrong: the constant sites left out of a SNP alignment, and recombination, which can introduce many differences in a single event."
duration: 30 min
objectives:
  - Explain why a SNP alignment produces branch lengths that are too long.
  - Describe what a tree-building program needs to correct for this.
  - Convert a branch length in substitutions per site into an estimated number of substitutions.
  - Explain why recombination causes different regions of a genome to support different trees.
  - Explain why recombination breaks an assumption that evolutionary models rely on.
  - Name the tools used to detect and mask recombination, and describe their limitations.
---

A tree-building method will generally return a tree from whatever input it is given, even when that input breaks the assumptions of the model. In this lecture, we will look at two common ways this can happen: removing constant positions from an alignment, and recombination. In both cases, the tree can look completely normal, so it is important to know when to check for them.

## Ascertainment bias

[How We Build Trees](../trees-from-distances/) described how an evolutionary model uses the differences we can see to estimate how much change occurred. To do this, the model relies on the proportion of positions that differ.

This can be a problem for bacterial genomes, because many pipelines provide the model with a **SNP alignment**, which contains only the positions that vary. For example, a 4.6 Mb genome may be reduced to a few thousand positions.

![A full core alignment in which four positions differ, reduced to a SNP alignment in which every position differs]({{ '/assets/images/ascertainment-bias.svg' | relative_url }})

Every constant position has been removed, so the proportion that differ is now 100%. The model has no way to know that millions of unchanged positions were dropped, so it estimates a far higher rate of change than really occurred, and the branch lengths come out too long. This is **ascertainment bias** [1].

The fix is to tell the program how many constant positions were left out. It needs only the **counts** of constant A, C, G and T, not the alignment they came from. In IQ-TREE [2]:

```bash
# counts of constant A, C, G, T in the core outside the SNP alignment
iqtree2 -s core.aln -m GTR+G -fconst 1046000,1256000,1259000,1043000
```

We could also give the model this information by using the full core alignment. However, every candidate tree would then be scored over millions of positions instead of a few thousand, which is often too slow for routine analysis. Most variant-calling pipelines can report these counts alongside the SNP alignment.

> Once the branch lengths are scaled properly, we can convert them into an estimated number of substitutions. Branch lengths are given in substitutions **per site**, so we multiply them by the number of sites. For example, a branch of 0.0002 across a 4.6 Mb core genome is about 920 substitutions. This number is often more intuitive to report, but it is only meaningful after the correction has been applied.
{: .important}

An uncorrected tree can usually still tell us which isolates group together. However, it should not be used to estimate rates, perform a root-to-tip regression, or estimate divergence times.

Branch lengths can also be converted to time using **time-scaled trees**, which are outside the scope of this course. These require more than a corrected tree. Dating software will return an estimate even if the data do not contain a clock-like signal, so we must first confirm that a temporal signal is present [3]. Collections that were sampled over a short period, or that contain few variants, often do not have one.

## Recombination

[Factors That Impact Genetic Distance](../../genomic-relatedness/common-considerations/) described how recombination can move a stretch of sequence between lineages in a single event. This breaks a key assumption of the evolutionary models used to build trees.

These models assume that differences accumulate gradually, position by position, along the branches of the tree. In contrast, recombination can introduce hundreds of differences at once from another lineage. The model cannot recognize these differences as a single event, so it treats them as change that built up slowly along one branch.

![Two trees of the same four samples: the true relationships, where C is a close relative of B and has recently recombined, and the tree inferred from the alignment, where C sits on a long branch away from its relatives]({{ '/assets/images/recombination-bias.svg' | relative_url }})

The result is a biased tree. A sample that recently acquired divergent sequence will look more different from the other samples than it really is. Its branch will be too long, and it may be placed away from its true relatives. The tree and its support values can still look normal, so this problem may not be obvious from the output.

We can reduce this bias by **masking** recombinant regions, which excludes them before the final tree is built. **Gubbins** [4] and **ClonalFrameML** [5] are commonly used to find these regions. The model is then left with the part of the genome where differences are more likely to have accumulated gradually.

> Both tools look for regions with an unusually high density of differences. If the donor and recipient are very similar, the recombined region will contain few differences and may be missed. This is common in closely related collections, so finding no recombination does not mean that none occurred.
{: .warning}

Recombination rates vary widely among bacteria [6]. In mostly clonal organisms, masking often changes little and a tree is a reasonable way to represent the relationships. In species that recombine frequently, no single tree represents the history well, and a network or a set of trees for individual loci is more appropriate. However, both are uncommon in routine public health work. A practical compromise is to mask recombinant regions, build the tree, and describe it as a summary of the non-recombinant part of the genome.

## Summary

- A SNP alignment has had every constant position removed, so a model fitted to it estimates too high a rate of change and returns branch lengths that are too long.
- This can be corrected using only the counts of constant A, C, G and T, which is much faster than building the tree from the full core alignment.
- A corrected branch length multiplied by the number of sites gives an estimated number of substitutions.
- The topology is usually less affected by this error than rates, regressions, and dates, which are based on branch lengths.
- Evolutionary models assume differences accumulated gradually along branches, but recombination can introduce many differences at once.
- A recently recombined sample can therefore appear on a branch that is too long and be placed away from its true relatives.
- Gubbins and ClonalFrameML detect and mask recombinant regions, but they can miss recombination between similar samples, so finding none does not mean that none occurred.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Leaché AD, Banbury BL, Felsenstein J, Nieto-Montes de Oca A, Stamatakis A (2015). Short tree, long tree, right tree, wrong tree: new acquisition bias corrections for inferring SNP phylogenies. *Systematic Biology* 64:1032–1047. [doi:10.1093/sysbio/syv053](https://doi.org/10.1093/sysbio/syv053)
2. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
3. Duchêne S, Duchêne DA, Geoghegan JL, Dyson ZA, Hawkey J, Holt KE (2018). Inferring demographic parameters in bacterial genomic data using Bayesian and hybrid phylogenetic methods. *BMC Evolutionary Biology* 18:95. [doi:10.1186/s12862-018-1210-5](https://doi.org/10.1186/s12862-018-1210-5)
4. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
5. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
6. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
</details>
