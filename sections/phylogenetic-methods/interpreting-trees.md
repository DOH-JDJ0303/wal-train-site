---
layout: lecture
section: phylogenetic-methods
order: 4
title: Factors That Affect Tree Interpretation
description: "Two things that change what a tree is saying without changing how it looks: the invariant sites left out of a SNP alignment, and recombination giving different parts of the genome different histories."
duration: 45 min
objectives:
  - Explain why a SNP-only alignment produces overestimated branch lengths.
  - Apply an ascertainment-bias correction or supply constant-site counts.
  - Distinguish genetic distance, branch length, and elapsed time.
  - Explain why recombination causes different genomic regions to support different trees.
  - State what Gubbins and ClonalFrameML detect and the limits of that detection.
  - Compare a masked and an unmasked tree and quantify the difference between them.
  - Identify the conditions under which a network is a more appropriate model than a tree.
---

A tree-building method returns a tree from whatever it is given. It does not report that the alignment was missing the positions its model needed, and it does not report that different parts of that alignment have different histories. Both problems produce a tree that looks entirely ordinary, which is why they have to be considered separately from the choice of method.

## Branch lengths and the sites that were left out

In a model-based tree, a branch length is the expected number of substitutions per site along that branch. It is neither a count of observed differences nor a duration, and converting it to either generally requires additional information.

### The omitted invariant sites

Bacterial pipelines generally do not submit whole genomes to tree inference. They submit a **SNP alignment**: the positions found to vary across the collection, concatenated. A 4.6 Mb genome may reduce to a few thousand columns.

Substitution models estimate rates from the proportion of positions that have changed. Removing every unchanged position drives that proportion to unity, and the model compensates by extending branch lengths.

This is **ascertainment bias**, also termed acquisition bias: the consequence of non-random character sampling, specifically the omission of invariant sites from the matrix. Analysing only variable characters without correction leads to overestimation of branch lengths and to bias in phylogenetic inference [1].

> A tree inferred from an uncorrected SNP alignment has branch lengths that are too long. Topology is often approximately correct; quantities derived from the lengths are not.
{: .important}

### Two corrections

**Ascertainment-bias correction.** The model is conditioned on the fact that only variable positions were retained. In IQ-TREE [2] this is the `+ASC` model suffix:

```bash
iqtree2 -s core.aln -m GTR+G+ASC
```

**Supplying the constant-site counts.** This is preferable where the base composition of the invariant fraction is known, because it specifies both how many unchanged positions were omitted and which bases they comprised:

```bash
# counts of constant A, C, G, T in the core outside the SNP alignment
iqtree2 -s core.aln -m GTR+G -fconst 1046000,1256000,1259000,1043000
```

These counts derive from the full core alignment produced by the variant-calling pipeline rather than from the SNP alignment. Most pipelines can emit the full core alignment alongside the reduced one.

Branch-length accuracy differs between correction methods, and under simulation the bias in both increases with the proportion of missing data [1], so neither correction removes the problem entirely where callable fractions are low.

> Where `+ASC` fails with an error regarding uninformative sites, the alignment still contains constant or near-constant columns. These must be removed before the correction can be applied. Some pipelines retain them.
{: .warning}

### Distance, branch length, and time

Three quantities are commonly conflated.

| Quantity | Definition | Requires |
|----------|-----------|----------|
| **Genetic distance** | Observed differences between two sequences | The alignment and the masking applied |
| **Branch length** | Inferred substitutions per site on a branch | A correctly specified substitution model |
| **Time** | Elapsed interval | A rate, or dated tips and a clock model |

An uncorrected tree can generally support a statement about which isolates group together. It does not support a rate estimate, a root-to-tip regression, or a divergence time.

Converting branch lengths to time is the business of **time-scaled trees**, which are outside the scope of this course. It is worth knowing that they require more than a corrected tree: dating software returns an estimate whether or not the data contain clock-like signal, so temporal signal has to be established first, conventionally with a root-to-tip regression and a date-randomisation test [3]. A collection sampled over a short interval, or one in which isolates differ by few variants, will frequently carry none.

## Recombination gives different regions different histories

A phylogeny asserts that a single branching pattern generated the data. Homologous recombination violates that assertion directly: a recombinant segment has a different ancestry from the remainder of the genome, so different regions support different trees.

A tree-inference program does not report such a conflict. It returns a single tree, generally the one favoured by the predominant signal, and support values may appear unremarkable. The conflict is not visible in the output.

Two distinct effects follow:

- **Branch lengths are inflated.** A recombinant tract contributes many differences from one event, which the model attributes to substitution along the branch [4].
- **Topology shifts.** Isolates that have each received the same divergent tract from a common donor resemble close relatives, because the imported sequence is genuinely shared, though not inherited from a common ancestor within the tree.

The second is often the more consequential, because an inflated branch length reports an incorrect quantity whereas a shifted topology reports an incorrect relationship between isolates.

### What the masking tools detect

**Gubbins** proceeds iteratively: a tree is inferred, regions of elevated SNV density are identified on each branch, those regions are marked as recombinant and removed, and the tree is re-inferred until the result is stable [4]. The outputs comprise the masked alignment, the final tree, and a per-branch record of detected recombination blocks.

**ClonalFrameML** fits an explicit model of recombination along the branches of a starting tree, estimating the rate, mean length and divergence of imported tracts [5].

Both identify recombination as **elevated local density of difference**, which bounds what they can detect:

- **Recombination between similar sequences is not detectable.** Where donor and recipient differ little, the imported tract carries few differences and produces no density anomaly. Within a closely related collection this is the common case, so a result showing little recombination is weak evidence of a clonal history.
- **Short tracts** fall below the detection window.
- **Recombination on terminal branches** is harder to distinguish from accumulated substitution.
- **Dense, genome-wide recombination** leaves no clear baseline against which anomalies can be called, and detection performance degrades.

> Masking removes regions of elevated difference density from the alignment. It does not remove the effects of recombination from the organism, and the absence of detected recombination is not evidence of its absence.
{: .warning}

### Comparing the masked and unmasked trees

Both trees should be inferred and compared, rather than retaining only the masked tree.

**Pairwise distances.** Recompute before and after masking. The informative cases are pairs that fall on opposite sides of a decision threshold in the two analyses, since those are the instances in which masking altered a conclusion rather than only a value.

**Topology.** The Robinson-Foulds distance counts the splits present in one tree and absent from the other [6]:

```bash
# ete3, or TreeDist / phangorn in R
ete3 compare -t unmasked.treefile -r masked.treefile --unrooted
```

A small Robinson-Foulds distance accompanied by large changes in pairwise distance indicates that masking corrected branch lengths without altering relationships. A large Robinson-Foulds distance indicates that recombination was structuring the tree, and that the unmasked tree supported different relationships. The measure saturates readily, since relocating a single tip can produce a large value, so it indicates the magnitude of disagreement rather than its nature; inspecting which splits differ is also necessary.

**The recombination block plot.** Gubbins' predictions, plotted against the tree, show the locations of imported tracts and the branches carrying them. Several isolates sharing one large block indicates a single event rather than independent accumulation.

### When a tree is an inadequate model

Recombination rates vary widely among bacteria [7]. In comparatively clonal organisms, masking changes little and a tree is an adequate model. In frequently recombining species, no single tree represents the history well.

Where recombination is pervasive, the more appropriate representations are:

- A **network** or ancestral recombination graph, which represents multiple histories explicitly
- A **pangenome graph**, which represents structural and content variation alongside sequence [8]
- **Per-locus trees**, compared against one another rather than concatenated into one tree

These are less convenient and less common in routine public health analysis. The practical compromise is to mask, infer the tree, and describe it as a summary of the non-recombinant fraction of the genome.

## Summary

- A branch length is expected substitutions per site, not a difference count and not a duration.
- SNP-only alignments omit the invariant sites that substitution models require, which overestimates branch lengths.
- Correction is applied with `+ASC`, or preferably by supplying constant-site counts taken from the full core alignment.
- Topology is comparatively robust to that error; rates, regressions and dates derived from the lengths are not.
- Recombination gives different regions different ancestries, and tree inference resolves the conflict silently rather than reporting it.
- Inflated branch lengths are an incorrect quantity; shifted topology is an incorrect relationship.
- Gubbins and ClonalFrameML detect elevated density of difference and therefore cannot detect recombination between similar sequences, which is the common case within closely related collections.
- Masked and unmasked trees should be compared by Robinson-Foulds distance and by which pairs cross a decision threshold.
- In frequently recombining species a network or per-locus trees are the more appropriate model, and a masked tree should be described as such.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Leaché AD, Banbury BL, Felsenstein J, Nieto-Montes de Oca A, Stamatakis A (2015). Short tree, long tree, right tree, wrong tree: new acquisition bias corrections for inferring SNP phylogenies. *Systematic Biology* 64:1032–1047. [doi:10.1093/sysbio/syv053](https://doi.org/10.1093/sysbio/syv053)
2. Minh BQ, Schmidt HA, Chernomor O, *et al.* (2020). IQ-TREE 2: new models and efficient methods for phylogenetic inference in the genomic era. *Molecular Biology and Evolution* 37:1530–1534. [doi:10.1093/molbev/msaa015](https://doi.org/10.1093/molbev/msaa015)
3. Duchêne S, Duchêne DA, Geoghegan JL, Dyson ZA, Hawkey J, Holt KE (2018). Inferring demographic parameters in bacterial genomic data using Bayesian and hybrid phylogenetic methods. *BMC Evolutionary Biology* 18:95. [doi:10.1186/s12862-018-1210-5](https://doi.org/10.1186/s12862-018-1210-5)
4. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
5. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
6. Robinson DF, Foulds LR (1981). Comparison of phylogenetic trees. *Mathematical Biosciences* 53:131–147. [doi:10.1016/0025-5564(81)90043-2](https://doi.org/10.1016/0025-5564%2881%2990043-2)
7. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
8. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
</details>
