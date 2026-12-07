---
layout: lecture
section: genomic-relatedness
order: 2
title: "Pangenome, Core, and Accessory"
description: Which part of the genome gets compared, why the core shrinks as diversity grows, and why "core genome" means two different things.
duration: 30 min
objectives:
  - Explain why the core genome yields a complete character matrix and what that costs.
  - Quantify how adding diversity to a sample set changes the comparison for every pair in it.
  - Distinguish the reference-mapped sense of "core" from the pangenome sense.
  - Explain why accessory content discriminates well for clustering and poorly for phylogeny.
  - Explain why whole-genome alignment is practical for most viruses but not for bacteria and fungi.
---

The pangenome, core genome, and accessory genome were introduced in [Genetic Diversity and Population Structure](../../population-genomics/diversity-population-structure/), along with the point that the core depends on sampling. This lecture takes that further: which partition a method actually compares, and what the choice costs.

## Core thresholds in practice

"Present in all genomes" is rarely what a tool means. Thresholds are conventions, and they vary:

| Partition | Typical definition |
|-----------|--------------------|
| Strict core | Present in 100% of genomes |
| Soft core | Present in ~95% or more |
| Shell | Present in an intermediate fraction |
| Cloud | Present in only a few genomes |

A soft core trades completeness for genome length: accepting some missing data keeps more sequence in the comparison. Which threshold was used belongs in any methods description, because it changes every distance that follows.

## Why the core is used, and what it costs

The core's advantage is structural rather than biological. Because every genome has a value at every core site, the comparison produces a site-by-site character matrix: each position has a state in each sample. That is exactly the data structure that substitution models, maximum-likelihood tree inference, ancestral state reconstruction, and molecular dating all require.

The cost is that the core is blind to recently acquired and lineage-restricted sequence, which is often where the epidemiologically interesting signal sits. A plasmid that distinguishes the outbreak strain from its background is, by definition, not core.

## What shrinkage does to a pairwise distance

That the core depends on sampling is a familiar point. Its consequence for a specific pair of isolates is less often stated.

> Adding one divergent genome removes sequence from the comparison for **every** pair in the set, including pairs that were already closely related. Those pairs are now compared over a shorter stretch of genome, so their distance can fall without either isolate changing.
{: .important}

Two practical consequences:

- **SNV counts from two studies are not comparable** unless the core sizes are comparable. The denominator differs.
- **A threshold calibrated on a tight set does not transfer** to an analysis that included background diversity, because the same cutoff is now being applied to distances computed over less sequence.

The activity [How Much Genome Are You Actually Comparing?](../core-genome-diversity/) measures this directly: the same pair of isolates, four sample sets, four different distances.

## "Core genome" means two different things

This is a common source of confusion when comparing published analyses.

| Paradigm | What "core" refers to | Size driven by |
|----------|----------------------|----------------|
| Reference-mapped (core-SNV) | The jointly callable fraction of one reference genome | Reference choice, coverage, mapping quality |
| Pangenome (core-gene, cgMLST) | The set of loci shared across assemblies | Annotation, clustering threshold, assembly completeness |

These are different objects with different sizes. A reader comparing a core-SNV paper with a core-gene paper is comparing cores that were never the same thing, and the counts are not on a common scale. Neither paradigm is wrong; they are simply not interchangeable, and papers rarely say which they mean.

## The accessory genome and mobile genetic elements

Accessory content has higher apparent discriminatory power, because it is often specific to a lineage or population. The difficulty is what it is made of.

A **mobile genetic element (MGE)** is any stretch of DNA that can move within a genome or between genomes rather than being inherited only vertically. The mechanisms are covered in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/); the categories matter here because they determine how accessory-based distances behave.

| Element | Description |
|---------|-------------|
| **Plasmids** | Independently replicating, often conjugative, frequently carrying AMR or virulence cargo |
| **Prophage** | Integrated bacteriophage genomes |
| **Insertion sequences (IS)** | The smallest transposable elements: a transposase and its inverted repeats |
| **Transposons** | IS plus cargo genes |
| **Integrons** | Site-specific gene capture platforms |
| **Integrative and conjugative elements (ICEs)** | Self-transmissible, integrate into the chromosome |
| **Genomic islands** | Larger acquired regions, often with distinct GC content and codon usage |

MGEs matter throughout this section for four separate reasons:

1. They move **horizontally**, so one acquisition produces many correlated differences at once.
2. They are **repetitive** and often multi-copy, so they break both alignment columns and assembly contiguity. IS elements are the most common cause of contig breaks in short-read bacterial assemblies.
3. They are gained and lost **repeatedly and independently**, so the same element appears in unrelated lineages.
4. They **dominate the accessory genome**, so accessory-based discrimination is largely measuring MGE content rather than lineage.

The conclusion is that accessory content discriminates well for *clustering* and poorly for *phylogeny*. It is useful for grouping isolates and misleading when read as a tree.

## Why not just align the whole genome?

A reasonable question: if partitioning the genome loses information, why not compare all of it? The answer differs by organism group, and it is mostly about genome architecture rather than file size.

### Non-segmented viral genomes

Viral genomes are small and essentially **collinear**: gene order is fixed across isolates. A single multiple alignment therefore serves as a valid global coordinate system for the entire genome. Most variation is substitution within that fixed architecture, with segmented viruses adding reassortment at the segment level. Because the alignment columns are stable and unambiguous, indels and complex variants can be called and included alongside substitutions.

### Bacterial and fungal genomes

Several properties interact here:

- **Rearrangement, inversion, and segmental gain and loss** mean gene order is not conserved, so no single column structure is valid across all genomes at once.
- **Repeats, IS elements, and other MGEs** make alignment genuinely ambiguous in the regions where they occur.
- **Homologous recombination** gives different loci different histories, so one global alignment does not represent one history even when it can be built.
- **Short-read assemblies are fragmented**, so complete genomes are frequently not available to align.
- **Fungal aneuploidy, heterozygosity, and copy-number variation** break the assumption of one haploid sequence per sample.
- **Genome size and sample count** make all-against-all alignment costly. Whole-genome aligners and pangenome graph builders do exist and are used — progressiveMauve, PanGraph, PGGB, Minigraph-Cactus — typically at scales of tens to hundreds of genomes.

### What follows from this

Viral analyses can treat the whole genome as the unit of comparison. Bacterial and fungal analyses substitute a defined **partition** of the genome — core sequence, core genes, or a fixed locus scheme — and accept the blind spots that partition creates. Structural and gene-content variation is then analyzed separately rather than as columns in a single alignment.

## Summary

- Core thresholds are conventions; which one was used changes every distance that follows.
- The core's value is that it yields a complete character matrix; its cost is blindness to recent and lineage-specific sequence.
- Adding diversity shortens the comparison for every pair, so a distance depends on which other isolates were in the analysis.
- "Core genome" means the callable fraction of a reference in one paradigm and shared loci across assemblies in the other.
- Accessory content is mostly MGE content: good for grouping, misleading as a phylogeny.
- Whole-genome alignment is viable for collinear viral genomes and impractical for rearranging bacterial and fungal ones, which is why we partition.
