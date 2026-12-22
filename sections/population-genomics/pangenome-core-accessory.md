---
layout: lecture
section: population-genomics
order: 3
title: "Pangenome, Core, and Accessory"
description: How gene content varies within a species, how a pangenome is divided into core and accessory genomes, and why the accessory genome is made up largely of mobile elements.
duration: 25 min
objectives:
  - Define the pangenome, core genome, and accessory genome.
  - Explain why none of the three is a fixed property of a species.
  - Describe the thresholds used to divide a pangenome and why they are set below 100%.
  - Describe the major classes of mobile genetic elements and how they affect genomic comparisons.
---

## Gene content varies within a species

Isolates of the same bacterial species can differ in which genes they carry as well as in their sequence. The **pangenome** is the full set of genes found across a sampled set of isolates [1]. It is usually divided into a **core genome**, which contains the genes present in all or nearly all isolates, and an **accessory genome**, which contains the genes present in only some. Genes found in a single isolate are sometimes described as isolate-specific.

None of these is a fixed property of a species. Each one describes the particular collection of genomes being compared:

- **Open and closed pangenomes.** In an open pangenome, each newly sequenced genome continues to add genes we have not seen before. In a closed pangenome, additional genomes add few or no new genes.
- **Gene content changes over time** as genes are gained and lost, often through mobile genetic elements.
- **The division depends on sampling.** Adding isolates, especially more divergent ones, changes which genes qualify as core. A core genome defined from a narrow collection does not necessarily represent the core genome of the species.

## Threshold conventions

In practice, the core genome is rarely defined as the genes present in every isolate. Instead, pangenome tools apply a threshold, which can differ between tools and studies:

| Fraction | Conventional label |
|----------|--------------------|
| 100% of genomes | Strict core |
| ~95–99% or more | Soft core |
| Intermediate fraction | Shell |
| A small number of genomes | Cloud |

Thresholds are often set below 100% on purpose. For example, Roary defines its core as genes present in at least 99% of samples to tolerate assembly errors in large datasets [2]. Without this tolerance, a strict core calculated from hundreds of draft assemblies would exclude genes that are truly present but were missed in a few fragmented assemblies.

The same idea applies to gene-by-gene typing schemes, where core loci are defined as those present in all analyzed strains or, more commonly, in a defined majority such as 95% [3].

Because the threshold determines which genes are compared, it can affect every result that follows. We should therefore always report the threshold when describing our methods.

## Annotation determines the partition

A pangenome is built from gene calls rather than directly from sequence, so the quality of the annotation affects which genes are labeled core or accessory. Errors from fragmented assemblies, contamination, misannotation, and misassembly accumulate across a collection and reduce the estimated size of the core genome [4]. Graph-based clustering approaches, such as Panaroo, were developed in part to correct for these errors [4].

This affects how we interpret a pangenome in two ways:

- A locus that is missing from an assembly because of a coverage gap or contig break looks the same as a locus that was truly deleted.
- Gene family clustering depends on an identity threshold, so the same genomes can produce different core sizes when different settings are used.

## What the core genome offers

High-resolution comparisons generally use the core genome rather than the full pangenome. Because every genome in the set has a value at every core position, the comparison produces a complete matrix with no missing values. This is the type of input required by substitution models and the phylogenetic methods built on them.

The tradeoff is that the core excludes sequence that was recently acquired or is found only in certain lineages. For example, a plasmid that distinguishes an outbreak strain from its background is, by definition, not part of the core.

Reference-based and assembly-based approaches also differ in what they can detect. When isolates are aligned to a single reference genome, any sequence missing from that reference is left out, whereas _de novo_ assemblies allow us to analyze non-reference sequence [2]. We will explore how this affects our comparisons in [High-Resolution Genomic Relatedness](../../genomic-relatedness/).

## The accessory genome and mobile genetic elements

A **mobile genetic element (MGE)** is a segment of DNA that can move within a genome or between genomes, rather than only being passed from parent to offspring. The ways that DNA moves between lineages are described in [Mutation, Recombination, and Horizontal Gene Transfer](../mutation-recombination/). The major classes are:

| Element | Description |
|---------|-------------|
| **Plasmids** | Independently replicating elements that can often transfer by conjugation and often carry antimicrobial resistance or virulence genes |
| **Prophage** | Integrated bacteriophage genomes |
| **Insertion sequences (IS)** | The smallest transposable elements, made up of a transposase and flanking inverted repeats |
| **Transposons** | Insertion sequences that carry additional cargo genes |
| **Integrons** | Elements that capture genes at a specific site and express them |
| **Integrative and conjugative elements (ICEs)** | Elements that integrate into the chromosome and can transfer themselves between cells |
| **Genomic islands** | Larger acquired regions, often recognizable by their GC content and codon usage |

MGEs make up much of the accessory genome, which affects genomic comparisons in four ways:

1. **A single event can affect many loci.** Acquiring one plasmid can introduce tens to hundreds of genes at once, so these differences are correlated rather than independent.
2. **Many MGEs are repetitive and present in multiple copies.** They create ambiguity in sequence alignment and are a common cause of contig breaks in short-read assemblies.
3. **The same element can be gained or lost more than once.** It can be present in lineages that do not share recent ancestry, so identical gene content does not necessarily mean common descent.
4. **Accessory content often reflects where elements have spread rather than lineage.** It can be useful for separating groups of isolates, but it is generally a poor basis for inferring evolutionary relationships.

## Summary

- The pangenome, core genome, and accessory genome describe a sampled collection rather than a species, and they can change as isolates are added.
- Core thresholds are often set below 100% to tolerate assembly and annotation errors, and the threshold used determines which genes are compared.
- Annotation and assembly quality directly affect the size and content of the core.
- The core genome is used for high-resolution comparisons because every isolate has a value at every position, but it excludes recently acquired sequence.
- The accessory genome is made up largely of mobile genetic elements, so gene content often tells us more about where those elements have spread than about ancestry.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Tettelin H, Masignani V, Cieslewicz MJ, *et al.* (2005). Genome analysis of multiple pathogenic isolates of *Streptococcus agalactiae*: implications for the microbial "pan-genome". *PNAS* 102:13950–13955. [doi:10.1073/pnas.0506758102](https://doi.org/10.1073/pnas.0506758102)
2. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
3. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
</details>
