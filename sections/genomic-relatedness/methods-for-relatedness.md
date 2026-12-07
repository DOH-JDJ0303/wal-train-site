---
layout: lecture
section: genomic-relatedness
order: 4
title: Methods for Measuring Relatedness
description: Core-genome SNV, core-gene alignment, cgMLST, gene presence/absence, and sketch distances, with the unit each one counts and the way each one fails.
duration: 35 min
objectives:
  - Describe the unit of comparison for each of the main relatedness methods.
  - Separate reference-based versus reference-free from character-based versus distance-based.
  - Explain why allele identifiers are nominal rather than ordinal, and why that compression is also a benefit.
  - Explain why gene presence/absence should be analyzed as content rather than folded into a distance.
---

Each method below is described the same way: the unit it counts, what it captures, what it misses, and how it fails. How these outputs behave once they become trees is covered in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Core-genome SNV

**Unit:** nucleotide site.

**Captures:** vertical substitution at the highest resolution available. This is the method for transmission and outbreak questions.

Core-SNV analysis is typically reference-mapped, so the "core" is really the jointly callable fraction of the reference. Reference choice and coverage both define it.

**Recombinant tracts inflate the count.** A single recombination event can replace a segment with a divergent version carrying dozens of differences, and a naive SNV count treats those as dozens of independent events. Pipelines therefore detect and mask recombinant regions — with Gubbins or ClonalFrameML — before counting differences. The word "mask" is deliberate: these tools remove regions of elevated SNV density from the alignment, they do not remove recombination from the organism, and they cannot detect recombination between near-identical sequences.

> Masking changes both the distances and the tree built from them. The effect on topology, and how to compare a masked tree with an unmasked one, are covered in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).
{: .note}

**Misses:** accessory content, and anything absent from the reference.

## Core gene

**Unit:** nucleotide site, within genes only.

This behaves like core-genome SNV but excludes intergenic regions, so total resolution is lower and there is no regulatory-region signal.

It has one real advantage over reference-mapped core SNV: because each gene is aligned independently, indels and complex variants can legitimately be included. Per-gene alignment, ideally codon-aware, is what makes those columns trustworthy. Concatenating the aligned genes then gives a character matrix.

It is reference-free, so it works across more divergent genomes than a single reference can support.

## Reference-free and distance-based methods

Two axes are commonly conflated here, and keeping them apart resolves most of the confusion:

| Axis | Options |
|------|---------|
| Coordinate system | Reference-based vs reference-free |
| What is retained | Character-based (per-site states) vs distance-based (one number per pair) |

**Reference-free alignment** — parSNP, PanGraph, PGGB — keeps a multi-sample site matrix. Reference-free does not imply low resolution.

**Reference-free sketching** — Mash, sourmash — and **ANI** reduce each pair to a single number. Once that reduction happens there is no record of which sites agree or disagree across samples, which rules out every analysis that needs per-site states. What exactly is foreclosed, and why a distance tree is weaker than a character-based one, is covered in [Trees from Distances and Trees from Characters](../../phylogenetic-methods/trees-from-distances/).

### A note on ANI

ANI is used for species-level questions, covered in [Genome-Based Species Identification](../../classification-subtyping/species-identification/). One property of it matters for relatedness work.

ANI is computed only over the **alignable fraction**. Fragments of the query with no homolog in the reference are dropped from the average, not scored as differences. Two genomes can therefore differ by hundreds of kilobases of accessory content and still sit at 99.9% ANI.

> ANI measures sequence divergence in shared regions and says nothing about content. The content signal is in a different number, the **alignment fraction**, which is reported separately and routinely ignored. Report both or neither.
{: .important}

By contrast, Mash and other Jaccard-based sketch distances *do* respond to gene content, because unshared k-mers enter the denominator. That is arguably a defect rather than a feature: Mash converts Jaccard to an estimated substitution distance under the assumption of equal content, so accessory variation inflates the distance and is then read as divergence.

## Gene presence / absence

**Unit:** locus, usually binary.

This is **not a measure of evolution**. There is no time dimension and no substitution process.

Failure modes:

| Failure mode | Effect |
|--------------|--------|
| **Paralogy** | Gene families collapse or split depending on clustering parameters |
| **Assembly completeness** | A locus missed because of a coverage gap or contig break scores identically to a true deletion |
| **Annotation dependence** | Results shift with the gene caller and the clustering identity threshold |
| **Non-independence** | A single plasmid acquisition produces tens to hundreds of correlated differences |
| **Repeated gain and loss** | The same element appears in unrelated lineages |

The non-independence problem is the one most often overlooked. Counting loci rather than events systematically overstates divergence: one horizontal event can add 80 "differences," and a distance built from those 80 treats them as 80 pieces of evidence.

Analyze presence/absence as a matrix in its own right. Do not fold it into a distance and read the result as a tree — a dendrogram built from gene content is a clustering of content, not a phylogeny, for reasons set out in the tree-building section.

## Allele differences (MLST and cgMLST)

**Unit:** locus, carrying a categorical allele identifier.

An allele is a distinct sequence variant of a locus. A single nucleotide difference anywhere in the locus defines a new allele.

> Allele identifiers are **nominal, not ordinal**. Identifier 7 and identifier 412 carry no information about how far apart they are; the numbering reflects discovery order, not divergence.
{: .important}

### Compression is both the cost and the benefit

- **Cost:** one SNV and fifty SNVs both score as one allele difference. The measure is non-linear in true divergence and saturates.
- **Benefit:** one recombination event that replaces a whole locus also scores as one difference. This is precisely what makes allele counting robust to recombination, and it is why surveillance schemes tolerate the loss of resolution.

### Practical considerations

- **Missing data drives results.** Decide explicitly whether uncalled loci are dropped pairwise or scored as differences, and report callable locus counts.
- Spurious novel alleles from assembly consensus errors are a substrate problem, covered in [the previous lecture](../reads-assemblies-references/).
- The principal advantage is operational: a fixed, predefined scheme gives stable nomenclature comparable across laboratories and over years. This is why surveillance networks use it.
- The scheme requires substantial upfront work to define and curate, and **resolution is capped by the scheme, not by the data**.

If you need a measure that behaves like evolution, go back to the underlying allele sequences rather than the identifiers.

## Side by side

| | Core SNV | Core gene | cgMLST | Presence/absence | Sketch / ANI |
|---|---|---|---|---|---|
| Unit | Site | Site (coding) | Locus allele | Locus | Whole genome |
| Reference needed | Usually | No | No (needs a scheme) | No | No |
| Character matrix | Yes | Yes | Allele profile | Binary matrix | No, distance only |
| Resolution | Highest | High | High, saturating | Low | Low |
| Robust to recombination | No, mask it | Partly | Yes, by compression | No | No |
| Cross-laboratory comparability | Poor | Moderate | Excellent | Poor | Moderate |
| Supports dating | Yes | Yes | No | No | No |

## Summary

- Each method counts a different unit, and the units do not convert.
- Recombinant tracts inflate SNV counts and are masked before counting, not removed from the organism.
- Reference-free is not the same as distance-based; only the latter costs you the character matrix.
- ANI measures divergence in shared regions and says nothing about content unless alignment fraction is reported too.
- Allele identifiers are categorical labels; their compression dampens recombination and destroys linearity at the same time.
- Gene presence/absence is content, not evolution, and should be analyzed as content.
