---
layout: lecture
section: genomic-relatedness
order: 2
title: "Pangenome, Core, and Accessory"
description: Which part of the genome gets compared, why the core shrinks as diversity grows, and why "core genome" means two different things.
duration: 30 min
objectives:
  - Define pangenome, core genome, and accessory genome, and explain why none of them is a fixed quantity.
  - Explain why the core genome shrinks as diversity is added to a sample set.
  - Distinguish the reference-mapped sense of "core" from the pangenome sense.
  - Explain why accessory content discriminates well for clustering and poorly for phylogeny.
  - Explain why whole-genome alignment is practical for most viruses but not for bacteria and fungi.
---

## The three partitions

The **pangenome** is the union of all sequence observed across a set of genomes. It is not a property of a species: it grows with every genome added, so it describes a sample set, not an organism.

The **core genome** is the sequence present in all, or nearly all, of the genomes being compared. Thresholds are conventions rather than facts, and different tools use different ones:

| Partition | Typical definition |
|-----------|--------------------|
| Strict core | Present in 100% of genomes |
| Soft core | Present in ~95% or more |
| Shell | Present in an intermediate fraction |
| Cloud | Present in only a few genomes |

The **accessory genome** is everything present in only a subset.

## Why the core is useful, and what it costs

The core's advantage is structural rather than biological. Because every genome has a value at every core site, the comparison produces a site-by-site character matrix: each position has a state in each sample. That is exactly the data structure that substitution models, maximum-likelihood tree inference, ancestral state reconstruction, and molecular dating all require.

The cost is that the core is blind to recently acquired and lineage-restricted sequence, which is often where the epidemiologically interesting signal sits. A plasmid that distinguishes the outbreak strain from its background is, by definition, not core.

> **The core shrinks as diversity increases.** A core defined over one lineage is not the core defined over a species. Adding one divergent genome reduces the shared sequence available for *every* pair in the set, including pairs that were already closely related.
{: .important}

This has a direct practical consequence: SNV counts from two different studies are not comparable if they were computed over differently sized cores. A threshold calibrated on a tight set of isolates does not transfer to an analysis that included background diversity.

## "Core genome" means two different things

This is a common source of confusion when comparing published analyses.

| Paradigm | What "core" refers to | Size driven by |
|----------|----------------------|----------------|
| Reference-mapped (core-SNV) | The jointly callable fraction of one reference genome | Reference choice, coverage, mapping quality |
| Pangenome (core-gene, cgMLST) | The set of loci shared across assemblies | Annotation, clustering threshold, assembly completeness |

These are different objects with different sizes. A reader comparing a core-SNV paper with a core-gene paper is comparing cores that were never the same thing, and the SNP counts are not on a common scale.

## The accessory genome and mobile genetic elements

Accessory content has higher apparent discriminatory power, because it is often specific to a lineage or population. The difficulty is what it is made of.

A **mobile genetic element (MGE)** is any stretch of DNA that can move within a genome or between genomes rather than being inherited only vertically. The main categories in bacteria:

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

1. They move **horizontally**, so they generate reticulate rather than tree-like signal.
2. They are **repetitive** and often multi-copy, so they break both alignment columns and assembly contiguity. IS elements are the most common cause of contig breaks in short-read bacterial assemblies.
3. They are gained and lost **repeatedly and independently**, producing homoplasy.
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
- **Homologous recombination** gives different loci different phylogenetic histories, so one global alignment does not represent one history even when it can be built.
- **Short-read assemblies are fragmented**, so complete genomes are frequently not available to align.
- **Fungal aneuploidy, heterozygosity, and copy-number variation** break the assumption of one haploid sequence per sample.
- **Genome size and sample count** make all-against-all alignment costly. Whole-genome aligners and pangenome graph builders do exist and are used — progressiveMauve, PanGraph, PGGB, Minigraph-Cactus — typically at scales of tens to hundreds of genomes.

### What follows from this

Viral analyses can treat the whole genome as the unit of comparison. Bacterial and fungal analyses substitute a defined **partition** of the genome — core sequence, core genes, or a fixed locus scheme — and accept the blind spots that partition creates. Structural and gene-content variation is then analyzed separately rather than as columns in a single alignment.

## Summary

- The pangenome describes a sample set, not a species, and grows with every genome added.
- The core's value is that it yields a complete character matrix; its cost is blindness to recent and lineage-specific sequence.
- The core shrinks as diversity grows, so SNV counts are only comparable within a fixed sample set and core definition.
- "Core genome" means the callable fraction of a reference in one paradigm and shared loci across assemblies in the other.
- Accessory content is mostly MGE content: good for grouping, misleading as a phylogeny.
- Whole-genome alignment is viable for collinear viral genomes and impractical for rearranging bacterial and fungal ones, which is why we partition.
