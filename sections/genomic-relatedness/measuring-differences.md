---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: What is counted as a difference between two genomes, and the distinction between approaches that summarise difference as a distance and approaches that model how it arose.
duration: 25 min
objectives:
  - Define SNV, SNP, indel, complex variant, and the gene-level classes of variation.
  - Explain why nucleotide, allele, and gene-content differences are not interconvertible.
  - Distinguish distance-based from evolution-based approaches to measuring relatedness.
  - State which analyses require per-position states and are therefore unavailable from a distance.
---

Relatedness is expressed as dissimilarity: a count, or a distance. Two decisions determine what that figure means. The first is which unit of difference is counted. The second, and the more consequential, is whether the measurement retains information about how the differences arose.

## What is counted as a difference

The unit may be a nucleotide, an allele, a gene, or a structural feature, and the unit defines what qualifies as a difference. These units are not interconvertible: a reported figure of twelve differences denotes a different quantity depending on what was counted.

### SNV and SNP

The two terms are used interchangeably in practice and are not strictly synonymous.

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences.
- A **single-nucleotide polymorphism (SNP)** is, strictly, a variant segregating within a population above some frequency, conventionally 1%.

Most microbial pipelines report "SNPs" where the quantity measured is an SNV. SNV is the defensible term for an observed difference between two genomes, and SNP for a position that varies across a collection. A single convention should be adopted within a document and applied consistently.

### Insertions and deletions

Indels are insertions or deletions relative to a comparator. Their reliability depends on length and sequence context: short indels are generally well resolved, whereas indels in homopolymers and tandem repeats are frequently platform-dependent artefacts. Indel calling also requires different algorithms from substitution calling and is often evaluated separately or not at all [1], which is one reason many bacterial pipelines exclude indels from distance calculations.

### Complex variants

Clustered substitutions and indels more parsimoniously explained as a single event than as multiple independent ones. Counting the constituent differences independently inflates a distance. In bacteria, a dense local cluster of SNVs is more often the footprint of recombination or of alignment error than of coincident point mutation [2].

### Gene-level differences

| Class | Quantity described |
|-------|--------------------|
| **Presence or absence** | Whether a locus is present at all |
| **Synteny** | Order and genomic context, independent of presence |
| **Copy number** | Multiplicity of a locus that is present |

These carry biological signal, particularly for antimicrobial resistance and virulence determinants. Because they arise predominantly through horizontal processes, they behave differently from nucleotide differences in any distance calculation.

## Two kinds of measurement

Beyond the choice of unit, methods divide according to what they retain.

**Character-based measurement** produces a matrix: one row per sample, one column per position or locus, a state in every cell. Core-SNV alignments, core-gene alignments and allele profiles are all of this form. The record of which samples differ, and where, is preserved.

**Distance-based measurement** produces a single value per pair of samples. Sketch distances such as Mash [3], average nucleotide identity, and any count of differences whose positions are then discarded are of this form.

A character matrix can always be reduced to distances. The reduction is not reversible: the positions at which samples disagreed cannot be recovered from the distances.

### What each supports

This distinction, rather than the choice of unit, determines what can subsequently be claimed.

| Analysis | Character-based | Distance-based |
|----------|:---------------:|:--------------:|
| Rank samples by similarity | Yes | Yes |
| Cluster or dereplicate a collection | Yes | Yes |
| Tree by agglomeration (neighbor-joining, UPGMA) [4] | Yes | Yes |
| Explicit substitution model | Yes | No |
| Maximum-likelihood or Bayesian inference | Yes | No |
| Ancestral state reconstruction | Yes | No |
| Molecular dating | Yes | No |
| Bootstrap and related support measures | Yes | No |

The analyses in the lower half of the table all evaluate a hypothesis against the observed pattern at individual positions. A distance has already summarised that pattern away.

> A distance establishes that two isolates are similar. Only a character matrix can support an inference about the process that produced the similarity, which is what a statement about shared ancestry or about timing requires.
{: .important}

Distance-based methods are not therefore inferior. They are computationally inexpensive, require no reference and no annotation, and are appropriate for organising, dereplicating and searching large collections. They are inappropriate as the basis for a claim about transmission, which is a claim about process.

The consequences for tree inference specifically are developed in [Trees from Distances and Trees from Characters](../../phylogenetic-methods/trees-from-distances/).

## Two constraints carried forward

The following are established in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) and assumed throughout this section.

**Horizontal transfer violates the assumptions of these methods.** Recombination and gene transfer introduce multiple differences in a single event, so a count treating them as independent is inflated [2]. Methods that model evolution assume variation accumulated vertically, and identifying and excluding horizontally acquired sequence is a substantial part of applying them.

**A distance is not an interval.** Converting differences to elapsed time requires a substitution rate, and rates vary among organisms, lineages and loci. Tree-based dating, and the conditions under which it is justified, are addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Summary

- The unit of difference counted determines what a reported figure means, and the units do not convert between one another.
- SNV and SNP are not synonyms, although they are used as such; indels and complex variants are frequently excluded from bacterial distances for reasons of calling reliability.
- Character-based measurement retains per-position states; distance-based measurement retains one value per pair, and the reduction is not reversible.
- Both support ranking and clustering; only character-based measurement supports substitution models, dating, ancestral reconstruction and resampling-based support.
- A distance describes similarity; an inference about ancestry or timing is a claim about process and requires the per-position record.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Ondov BD, Treangen TJ, Melsted P, *et al.* (2016). Mash: fast genome and metagenome distance estimation using MinHash. *Genome Biology* 17:132. [doi:10.1186/s13059-016-0997-x](https://doi.org/10.1186/s13059-016-0997-x)
4. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
</details>
