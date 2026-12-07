---
layout: lecture
section: genomic-relatedness
order: 1
title: What Genomic Relatedness Measures
description: Why relatedness is not one quantity, what counts as a difference, and why the unit you choose determines the answer you get.
duration: 20 min
objectives:
  - State the question a relatedness measure is being asked to answer before choosing a method.
  - Explain why nucleotide, allele, and gene-content differences are not interconvertible.
  - Define SNV, SNP, indel, complex variant, and the gene-level classes of variation.
---

## Relatedness is not one quantity

"How related are these isolates?" is really several different questions, and they do not all need the same method or tolerate the same amount of error.

| Question | What it needs |
|----------|---------------|
| Is isolate A the source of isolate B? | The highest resolution available, and a defensible threshold |
| What lineages exist in this population? | Breadth across diversity, robustness to recombination |
| What species is this? | Low resolution, wide applicability, no reference required |

Start with the question. A method that is excellent for species identification can be useless for transmission, and the reverse.

## The unit of comparison decides the answer

Relatedness is almost always expressed as **dissimilarity**: a count or a distance. The unit of that count can be a nucleotide, an allele, a gene, or a structural feature, and **the unit determines what counts as a difference**.

These units are not interconvertible. "Twelve differences" means something completely different depending on what was being counted, which is why a bare number is uninterpretable without its method. Much of this section is about what each unit counts and what it ignores.

Two constraints carry over from [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) and are assumed from here on:

- **Horizontal change breaks the methods below.** Recombination and gene transfer introduce many differences in a single event, so a count that treats them as independent is inflated. Nearly every method in this section assumes change accumulated vertically, and much of the practical work is detecting horizontal change and setting it aside.
- **A distance is not an interval.** Converting differences into elapsed time needs a clock rate, and rates vary by organism, lineage, and locus. A distance is evidence about relatedness, not a measurement of time. Tree-based dating is covered in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Classes of variation

### SNV and SNP

These terms are used interchangeably in practice, and it is worth knowing that they are not the same thing.

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences.
- A **single-nucleotide polymorphism (SNP)** is, strictly, a variant *segregating in a population* above some frequency, classically 1%.

Microbial genomics generally ignores the distinction and most pipelines say "SNP" for what is really an SNV. SNV is the defensible term for a single observed difference between two genomes; SNP is the defensible term for a site that varies across a collection. Pick one convention for a document and keep it.

### Indels

Insertions and deletions relative to a comparator. Their reliability depends strongly on length and context: 1–3 bp calls are usually sound, while longer indels and those in homopolymers or tandem repeats are platform-dependent artifacts about as often as they are biology. This is why many bacterial pipelines exclude indels from distance calculations entirely.

### Complex variants

Clustered substitutions and indels that are better explained as one event than as several independent ones. Counting them as independent differences inflates a distance, sometimes severely. In bacteria a tight cluster of SNVs is usually the footprint of recombination, or of alignment error, rather than several coincident point mutations.

### Gene-level differences

| Class | What it describes |
|-------|-------------------|
| **Presence / absence** | Whether a locus is there at all |
| **Synteny** | Order and genomic context, independent of presence |
| **Copy number** | Multiplicity of a locus that is present |

These carry real biological signal, especially for antimicrobial resistance and virulence, but they are produced by horizontal processes and so behave very differently from nucleotide differences in any distance calculation.

## Summary

- Decide which question you are answering before choosing a unit of comparison.
- Nucleotide, allele, and gene-content differences are different units and cannot be converted into one another.
- SNV and SNP are not synonyms, though they are used as such.
- Indels and complex variants are frequently excluded from bacterial distances, for reasons of calling reliability rather than biology.
- A distance without its method, and without what was masked, cannot be interpreted.
