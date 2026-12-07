---
layout: lecture
section: population-genomics
order: 3
title: "Pangenome, Core, and Accessory"
description: How gene content varies within a species, the conventions used to divide a pangenome into core and accessory fractions, and why the accessory genome is largely composed of mobile elements.
duration: 25 min
objectives:
  - Define the pangenome, core genome, and accessory genome.
  - Explain why none of the three is a fixed property of a species.
  - Describe the threshold conventions used to partition a pangenome and why they are set below 100%.
  - Describe the major classes of mobile genetic element and their consequences for comparative analysis.
---

## Gene content varies within a species

Isolates of the same bacterial species differ not only in sequence but in which genes they carry. The **pangenome** is the full set of genes found across a sampled set of isolates [1]. It is conventionally divided into a **core genome**, the genes present in all or nearly all isolates, and an **accessory genome**, the genes present in only some. Genes found in a single isolate are sometimes distinguished as isolate-specific.

None of the three is a fixed property of a species. Each describes a particular collection of genomes:

- **Open and closed pangenomes.** In an open pangenome, each newly sequenced genome continues to add previously unobserved genes. In a closed pangenome, additional genomes add few or none.
- **Gene content changes over time** through acquisition and loss, frequently mediated by mobile genetic elements.
- **The partition depends on sampling.** Adding isolates, or more divergent isolates, changes which genes qualify as core. A core genome defined from a narrow collection is not the core genome of the species.

## Threshold conventions

"Present in all isolates" is rarely the operational definition. Pangenome tools apply a threshold, and the thresholds differ between tools and studies:

| Fraction | Conventional label |
|----------|--------------------|
| 100% of genomes | Strict core |
| ~95–99% or more | Soft core |
| Intermediate fraction | Shell |
| A small number of genomes | Cloud |

These thresholds are set below 100% deliberately. Roary, for example, defines its core as genes present in at least 99% of samples specifically to tolerate assembly error in large datasets [2]. A strict core computed over hundreds of draft assemblies will exclude genes that are genuinely present but were missed in a handful of fragmented assemblies.

The same logic applies to gene-by-gene typing schemes, where core loci are defined as those present in all analysed strains or, more commonly, in a defined majority such as 95% [3].

Because the threshold is a choice rather than a measurement, it belongs in any description of methods: it changes which genes are compared and therefore any result derived from them.

## Annotation determines the partition

A pangenome is assembled from gene calls, not from sequence directly, so annotation quality propagates into the partition. Errors arising from fragmented assemblies, contamination, mis-annotation and mis-assembly accumulate across a collection and reduce the estimated size of the core genome [4]. Graph-based clustering approaches such as Panaroo were developed in part to correct for these sources of error [4].

Two consequences follow for interpretation:

- A locus absent from an assembly because of a coverage gap or a contig break is indistinguishable from a locus genuinely deleted.
- Gene family clustering depends on an identity threshold, so the same genomes can yield different core sizes under different parameters.

## What the core genome offers

Analyses that compare isolates at high resolution generally operate on the core rather than the pangenome, for a structural reason. Because every genome in the set has a value at every core position, the comparison yields a complete matrix: each position has a state in each isolate. This is the data structure required by substitution models and by the phylogenetic methods built on them.

The cost is that the core excludes recently acquired and lineage-restricted sequence. A plasmid distinguishing an outbreak strain from its background is, by definition, not part of the core.

Reference-based and assembly-based approaches also differ in what they can see. Aligning isolates to a single reference genome cannot incorporate sequence absent from that reference, whereas de novo assemblies allow non-reference sequence to be analysed [2]. The analytical consequences of that distinction are developed in [High-Resolution Genomic Relatedness](../../genomic-relatedness/).

## The accessory genome and mobile genetic elements

A **mobile genetic element (MGE)** is a segment of DNA capable of moving within a genome or between genomes rather than being inherited solely vertically. The mechanisms of transfer are described in [Mutation, Recombination, and Horizontal Gene Transfer](../mutation-recombination/). The major classes are:

| Element | Description |
|---------|-------------|
| **Plasmids** | Independently replicating elements, frequently conjugative, often carrying antimicrobial resistance or virulence genes |
| **Prophage** | Integrated bacteriophage genomes |
| **Insertion sequences (IS)** | The smallest transposable elements, comprising a transposase and flanking inverted repeats |
| **Transposons** | Insertion sequences carrying additional cargo genes |
| **Integrons** | Site-specific gene capture and expression platforms |
| **Integrative and conjugative elements (ICEs)** | Self-transmissible elements that integrate into the chromosome |
| **Genomic islands** | Larger acquired regions, often distinguishable by GC content and codon usage |

MGEs dominate the accessory genome, which has four consequences for comparative analysis:

1. **Acquisition is a single event affecting many loci.** One plasmid acquisition introduces tens to hundreds of genes simultaneously, so these differences are correlated rather than independent.
2. **Many MGEs are repetitive and multi-copy.** They create ambiguity in sequence alignment and are a common cause of contig breaks in short-read assemblies.
3. **Gain and loss recur independently.** The same element can be present in lineages that do not share recent ancestry, so identical gene content does not imply common descent.
4. **Accessory content therefore tracks element distribution rather than lineage.** It can separate groups of isolates effectively while being a poor basis for inferring evolutionary relationships.

## Summary

- The pangenome, core genome, and accessory genome describe a sampled collection rather than a species, and shift as isolates are added.
- Core thresholds are conventions set below 100% to tolerate assembly and annotation error, and the threshold used determines which genes are compared.
- Annotation and assembly quality propagate directly into the size and composition of the core.
- The core genome is used for high-resolution comparison because it yields a complete character matrix, at the cost of excluding recently acquired sequence.
- The accessory genome consists largely of mobile genetic elements, whose correlated, recurrent and repetitive nature makes gene content informative about element distribution rather than ancestry.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Tettelin H, Masignani V, Cieslewicz MJ, *et al.* (2005). Genome analysis of multiple pathogenic isolates of *Streptococcus agalactiae*: implications for the microbial "pan-genome". *PNAS* 102:13950–13955. [doi:10.1073/pnas.0506758102](https://doi.org/10.1073/pnas.0506758102)
2. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
3. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
</details>
