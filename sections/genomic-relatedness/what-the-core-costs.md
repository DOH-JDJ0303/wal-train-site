---
layout: lecture
section: genomic-relatedness
order: 2
title: What the Core Genome Costs
description: Why a pairwise distance depends on which other isolates are in the analysis, why "core genome" denotes two different objects, and why bacterial and fungal analyses compare a partition of the genome rather than all of it.
duration: 25 min
objectives:
  - Explain why a pairwise distance is a property of the sample set rather than of the isolate pair.
  - Distinguish the reference-mapped sense of core genome from the pangenome sense.
  - Explain why a threshold calibrated on one collection does not transfer to another.
  - Explain why whole-genome alignment is tractable for most viral genomes but not for bacterial and fungal genomes.
---

The pangenome, the core genome, and the accessory genome are defined in [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/), along with the threshold conventions used to separate them. This lecture addresses what those definitions cost when the objective is to measure how closely two isolates are related.

## A distance is a property of the sample set

The core genome is an intersection. A position contributes to a comparison only if every genome in the set carries it and a call can be made there. Adding a divergent genome removes positions from that intersection, and the positions are removed for all pairs in the analysis, including pairs that were already closely related.

> Two isolates compared within a narrow collection and then within a broader one are compared over different amounts of sequence. Their distance can change although neither assembly changed.
{: .important}

The effect is measurable rather than theoretical. Across ten clinically common bacterial species, the accuracy of single-nucleotide variant calling declines as intra-species diversity increases, and sensitivity and precision both fall as the distance between the reads and the reference genome grows [1]. The effect is more pronounced in diverse, recombinogenic species such as *Escherichia coli* than in clonal species such as *Mycobacterium tuberculosis* [1].

Two consequences follow:

- **Counts from different analyses are not directly comparable.** Two studies reporting SNV distances for the same isolates may have computed them over cores of different sizes.
- **Thresholds do not transfer.** A cutoff calibrated against known epidemiology within one collection was calibrated over that collection's core. Applied to an analysis containing more background diversity, the same cutoff is applied to distances computed over less sequence.

The activity [How Much Genome Are You Actually Comparing?](../core-genome-diversity/) measures this directly, holding one isolate pair fixed across four sample sets of increasing diversity.

## "Core genome" denotes two different objects

Published analyses use the term in two senses, and the two are not interchangeable.

| Paradigm | Referent | Determined by |
|----------|----------|---------------|
| Reference-mapped | The jointly callable fraction of one reference genome | Reference selection, coverage, mapping quality |
| Pangenome | The set of loci shared across assemblies above a threshold | Annotation, clustering identity, assembly completeness |

The first is a length of sequence; the second is a set of loci. The first includes intergenic regions; the second does not. The first is bounded by what the chosen reference contains, so sequence absent from the reference is absent from every sample [2]; the second is bounded by gene calling, so annotation error propagates into the partition [3].

A comparison between a core-SNV analysis and a core-gene analysis is therefore not a comparison of like quantities, and papers frequently do not state which sense is intended.

## Why a partition rather than the whole genome

Comparing all of the genome would avoid the blind spots a partition creates. Whether that is tractable depends on genome architecture.

### Non-segmented viral genomes

Viral genomes are small and substantially collinear: gene order is conserved across isolates. A single multiple sequence alignment is therefore a valid coordinate system for the entire genome, and most variation consists of substitution within that fixed architecture, with reassortment operating at the segment level in segmented viruses. Because alignment columns are stable, insertions, deletions and complex variants can be called and included alongside substitutions.

### Bacterial and fungal genomes

Several properties act together:

- **Gene order is not conserved.** Rearrangement, inversion and segmental gain and loss mean no single column structure is valid across all genomes simultaneously.
- **Repetitive sequence creates alignment ambiguity.** Insertion sequences and other mobile elements are frequently multi-copy.
- **Loci do not share one history.** Homologous recombination rates vary widely among bacteria [4], and where recombination is frequent, different regions of the genome support different phylogenies.
- **Assemblies are often fragmented.** Short-read drafts do not provide complete genomes to align.
- **Fungal genomes may not be haploid or uniform in copy number.** Aneuploidy, heterozygosity and copy-number variation break the assumption of one sequence per sample.
- **Scale.** All-against-all alignment is computationally expensive. Whole-genome aligners and pangenome graph builders exist and are applied at scales of tens to hundreds of bacterial genomes: progressiveMauve [5], PanGraph [6] and Progressive Cactus [7] among them.

### Consequence

Viral analyses can treat the whole genome as the unit of comparison. Bacterial and fungal analyses substitute a defined partition — core sequence, core genes, or a fixed locus scheme — and accept the resulting blind spots. Structural and gene-content variation is then analysed separately rather than as columns in a single alignment.

## Summary

- The core genome is an intersection, so a pairwise distance depends on which other isolates were included.
- Variant-calling accuracy declines as the diversity of the collection and the distance to the reference increase.
- SNV counts are comparable only within a fixed sample set and core definition, which is why thresholds require local calibration.
- "Core genome" denotes either the callable fraction of a reference or a set of shared loci; the two differ in size, content and failure modes.
- Collinear viral genomes support whole-genome alignment; rearranging bacterial and fungal genomes generally do not, which is why a partition is used instead.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
3. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
4. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
5. Darling AE, Mau B, Perna NT (2010). progressiveMauve: multiple genome alignment with gene gain, loss and rearrangement. *PLoS ONE* 5:e11147. [doi:10.1371/journal.pone.0011147](https://doi.org/10.1371/journal.pone.0011147)
6. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
7. Armstrong J, Hickey G, Diekhans M, *et al.* (2020). Progressive Cactus is a multiple-genome aligner for the thousand-genome era. *Nature* 587:246–251. [doi:10.1038/s41586-020-2871-y](https://doi.org/10.1038/s41586-020-2871-y)
</details>
