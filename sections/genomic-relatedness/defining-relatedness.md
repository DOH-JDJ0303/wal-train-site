---
layout: lecture
section: genomic-relatedness
order: 1
title: What Genomic Relatedness Measures
description: Why relatedness is not a single quantity, what is counted as a difference, and why the unit of comparison determines the result.
duration: 20 min
objectives:
  - Identify the question a relatedness measure is being used to answer.
  - Explain why nucleotide, allele, and gene-content differences are not interconvertible.
  - Define SNV, SNP, indel, complex variant, and the gene-level classes of variation.
---

## Relatedness is not a single quantity

The question "how closely related are these isolates" resolves into several distinct questions, which differ in the resolution they require and the error they tolerate.

| Question | Requirements |
|----------|--------------|
| Is isolate A the source of isolate B? | Maximum available resolution and a locally calibrated threshold |
| Which lineages are present in this population? | Coverage across diversity; robustness to recombination |
| Which species is this isolate? | Low resolution, broad applicability, no reference required |

The question determines the method. An approach that performs well for species assignment may be unsuitable for inferring transmission, and the converse also holds.

## The unit of comparison determines the result

Relatedness is conventionally expressed as dissimilarity: a count or a distance. The unit may be a nucleotide, an allele, a gene, or a structural feature, and the unit defines what is counted as a difference.

These units are not interconvertible. A reported figure of twelve differences denotes a different quantity depending on what was counted, which is why a distance cannot be interpreted without its method. The remainder of this section concerns what each unit captures and what it omits.

Two constraints established in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) are assumed throughout:

- **Horizontal transfer violates the assumptions of these methods.** Recombination and gene transfer introduce multiple differences in a single event, so a count treating them as independent is inflated [1]. Most methods in this section assume variation accumulated vertically, and detecting and excluding horizontally acquired sequence is a substantial part of applying them.
- **A distance is not an interval.** Converting differences to elapsed time requires a substitution rate, and rates vary among organisms, lineages and loci. Tree-based dating is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Classes of variation

### SNV and SNP

The two terms are used interchangeably in practice and are not strictly synonymous.

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences.
- A **single-nucleotide polymorphism (SNP)** is, strictly, a variant segregating within a population above some frequency, conventionally 1%.

Most microbial pipelines report "SNPs" where the quantity measured is an SNV. SNV is the defensible term for an observed difference between two genomes, and SNP for a site that varies across a collection. A single convention should be adopted within a document and applied consistently.

### Insertions and deletions

Indels are insertions or deletions relative to a comparator. Their reliability depends on length and sequence context: short indels are generally well resolved, whereas indels in homopolymers and tandem repeats are frequently platform-dependent artefacts. Indel calling also requires different algorithms from substitution calling and is often evaluated separately or not at all [2], which is one reason many bacterial pipelines exclude indels from distance calculations.

### Complex variants

Clustered substitutions and indels that are more parsimoniously explained as a single event than as multiple independent ones. Counting the constituent differences independently inflates a distance. In bacteria, a dense local cluster of SNVs is more often the footprint of recombination or of alignment error than of coincident point mutation [1].

### Gene-level differences

| Class | Quantity described |
|-------|--------------------|
| **Presence or absence** | Whether a locus is present at all |
| **Synteny** | Order and genomic context, independent of presence |
| **Copy number** | Multiplicity of a locus that is present |

These carry biological signal, particularly for antimicrobial resistance and virulence determinants. Because they arise predominantly through horizontal processes, they behave differently from nucleotide differences in any distance calculation.

## Summary

- The question being asked determines the appropriate unit of comparison.
- Nucleotide, allele, and gene-content differences are distinct units and cannot be converted between one another.
- SNV and SNP are not synonyms, although they are used as such.
- Indels and complex variants are frequently excluded from bacterial distances for reasons of calling reliability rather than biological irrelevance.
- A distance cannot be interpreted without the method that produced it and the regions that were excluded.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
2. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
</details>
