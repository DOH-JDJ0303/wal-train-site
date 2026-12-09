---
layout: lecture
section: genomic-relatedness
order: 2
title: Why We Focus on the Core Genome
description: Why high-resolution comparison concentrates on the shared fraction of the genome, what that choice assumes about vertical inheritance, and what it costs.
duration: 30 min
objectives:
  - Explain why the core genome is used for high-resolution comparison, in terms of vertical inheritance and recombination.
  - Explain why restricting analysis to the core reduces but does not remove the effects of recombination.
  - Explain why a pairwise distance is a property of the sample set rather than of the isolate pair.
  - Distinguish the reference-mapped sense of core genome from the pangenome sense.
  - Explain why bacterial and fungal analyses compare a partition of the genome rather than all of it.
---

The pangenome, core genome and accessory genome are defined in [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/), together with the threshold conventions used to separate them. The question here is why methods that measure relatedness at high resolution operate almost exclusively on the core, and what follows from that choice.

## The core is where vertically inherited signal is concentrated

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) distinguished two routes by which genomes come to differ. Substitutions accumulate **vertically**, passed from parent to daughter cell, at a rate that is approximately regular. Sequence also arrives **horizontally**, through homologous recombination and gene transfer, in events that introduce many differences at once and whose ancestry differs from that of the rest of the genome.

Only the first of these accumulates in a manner that a tree models and that carries information about elapsed time. The methods described in this section assume vertical accumulation, and [How We Measure Differences](../measuring-differences/) set out what distinguishes methods that model that process from methods that only summarise similarity.

The accessory genome is largely the product of the second route. It consists predominantly of mobile genetic elements, which are acquired and lost in discrete events, recur independently in unrelated lineages, and contribute many correlated differences per event. Restricting comparison to the core therefore does two things at once: it excludes the fraction of the genome most likely to have arrived horizontally, and it retains the fraction most likely to have been inherited vertically.

## The core also yields a complete character matrix

The second reason is structural. Because every genome in the set carries every core position, the comparison produces a state for every sample at every position. This is the matrix that substitution models require, and therefore the precondition for maximum-likelihood inference, ancestral state reconstruction, dating and resampling-based support.

The accessory genome cannot supply it, since a position present in only some genomes has no base to call in the others, and that absence is not comparable to a nucleotide difference.

## The core is not free of recombination

The reasoning above justifies a preference, not an assumption of safety. Homologous recombination acts on core genes as readily as on accessory loci: a recombinant tract replacing a segment of a core gene is still a single event contributing many differences, and it remains within the alignment.

> Restricting analysis to the core reduces the contribution of horizontally acquired sequence. It does not remove it. Recombinant tracts within the core must still be detected and masked, which is why that step appears in every core-SNV pipeline.
{: .important}

Detection and masking are addressed in [Methods for Measuring Relatedness](../methods-for-relatedness/), and their effect on an inferred tree in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/). Recombination rates vary widely among bacteria [1], so how much the core-only restriction achieves depends on the organism.

## What the choice costs

### A distance becomes a property of the sample set

The core genome is an intersection. A position contributes to a comparison only if every genome in the set carries it and a call can be made there. Adding a divergent genome removes positions from that intersection, for all pairs in the analysis, including pairs that were already closely related.

> Two isolates compared within a narrow collection and then within a broader one are compared over different amounts of sequence. Their distance can change although neither assembly changed.
{: .important}

The effect is measurable. Across ten clinically common bacterial species, the accuracy of single-nucleotide variant calling declines as intra-species diversity increases, and sensitivity and precision both fall as the distance between the reads and the reference genome grows [2]. The effect is more pronounced in diverse, recombinogenic species such as *Escherichia coli* than in clonal species such as *Mycobacterium tuberculosis* [2].

Two consequences follow:

- **Counts from different analyses are not directly comparable.** Two studies reporting SNV distances for the same isolates may have computed them over cores of different sizes.
- **Thresholds do not transfer.** A cutoff calibrated against known epidemiology within one collection was calibrated over that collection's core. Applied to an analysis containing more background diversity, the same cutoff is applied to distances computed over less sequence.

The activity [How Much Genome Are You Actually Comparing?](../core-genome-diversity/) measures this directly, holding one isolate pair fixed across four sample sets of increasing diversity.

### Recent and lineage-specific sequence is excluded

The exclusion that makes the core tractable also removes what may be the most informative sequence for an investigation. A plasmid distinguishing an outbreak strain from its background is, by definition, not part of the core. Gene content therefore requires separate analysis rather than being recoverable from a core comparison.

### "Core genome" denotes two different objects

Published analyses use the term in two senses, and the two are not interchangeable.

| Paradigm | Referent | Determined by |
|----------|----------|---------------|
| Reference-mapped | The jointly callable fraction of one reference genome | Reference selection, coverage, mapping quality |
| Pangenome | The set of loci shared across assemblies above a threshold | Annotation, clustering identity, assembly completeness |

The first is a length of sequence; the second is a set of loci. The first includes intergenic regions; the second does not. The first is bounded by what the chosen reference contains, so sequence absent from the reference is absent from every sample [3]; the second is bounded by gene calling, so annotation error propagates into the partition [4].

A comparison between a core-SNV analysis and a core-gene analysis is therefore not a comparison of like quantities, and published work frequently does not state which sense is intended.

## Why a partition rather than the whole genome

Comparing the entire genome would avoid these exclusions. Whether that is tractable depends on genome architecture.

### Non-segmented viral genomes

Viral genomes are small and substantially collinear: gene order is conserved across isolates. A single multiple sequence alignment is therefore a valid coordinate system for the entire genome, and most variation consists of substitution within that fixed architecture, with reassortment operating at the segment level in segmented viruses. Because alignment columns are stable, insertions, deletions and complex variants can be called and included alongside substitutions.

### Bacterial and fungal genomes

Several properties act together:

- **Gene order is not conserved.** Rearrangement, inversion and segmental gain and loss mean no single column structure is valid across all genomes simultaneously.
- **Repetitive sequence creates alignment ambiguity.** Insertion sequences and other mobile elements are frequently multi-copy.
- **Loci do not share one history.** Where recombination is frequent [1], different regions of the genome support different phylogenies.
- **Assemblies are often fragmented.** Short-read drafts do not provide complete genomes to align.
- **Fungal genomes may not be haploid or uniform in copy number.** Aneuploidy, heterozygosity and copy-number variation break the assumption of one sequence per sample.
- **Scale.** All-against-all alignment is computationally expensive. Whole-genome aligners and pangenome graph builders exist and are applied at scales of tens to hundreds of bacterial genomes: progressiveMauve [5], PanGraph [6] and Progressive Cactus [7] among them.

### Consequence

Viral analyses can treat the whole genome as the unit of comparison. Bacterial and fungal analyses substitute a defined partition (e.g., core sequence, core genes, or a fixed locus scheme) and accept the resulting exclusions. Structural and gene-content variation is then analysed separately rather than as positions in a single alignment.

## Summary

- The core is favoured because it concentrates vertically inherited substitution and excludes the accessory fraction, which is largely horizontally acquired.
- It also supplies a base for every sample at every position, which is the precondition for any method that models evolution.
- Recombination nonetheless acts within the core, so recombinant tracts must still be detected and masked.
- The core is an intersection, so a pairwise distance depends on which other isolates were included, and thresholds require local calibration.
- "Core genome" denotes either the callable fraction of a reference or a set of shared loci; the two differ in size, content and failure modes.
- Collinear viral genomes support whole-genome alignment; rearranging bacterial and fungal genomes generally do not.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
2. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
3. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
5. Darling AE, Mau B, Perna NT (2010). progressiveMauve: multiple genome alignment with gene gain, loss and rearrangement. *PLoS ONE* 5:e11147. [doi:10.1371/journal.pone.0011147](https://doi.org/10.1371/journal.pone.0011147)
6. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
7. Armstrong J, Hickey G, Diekhans M, *et al.* (2020). Progressive Cactus is a multiple-genome aligner for the thousand-genome era. *Nature* 587:246–251. [doi:10.1038/s41586-020-2871-y](https://doi.org/10.1038/s41586-020-2871-y)
</details>
