---
layout: lecture
section: genomic-relatedness
order: 4
title: Methods for Measuring Relatedness
description: Core-genome SNV, core-gene alignment, cgMLST, gene presence/absence, and distance-based methods, with the unit each one counts and the way each one fails.
duration: 40 min
objectives:
  - Describe the unit of comparison for each of the main relatedness methods.
  - Explain why a SNV-only alignment needs an ascertainment-bias correction.
  - Separate reference-based versus reference-free from character-based versus distance-based.
  - Explain why allele identifiers are nominal rather than ordinal, and why that compression is also a benefit.
  - Explain why gene presence/absence should not be folded into a distance and read as a tree.
---

Each method below is described the same way: the unit it counts, what it captures, what it misses, and how it fails.

## Core-genome SNV

**Unit:** nucleotide site.

**Captures:** vertical substitution at the highest resolution available. This is the method for transmission and outbreak questions.

Core-SNV analysis is typically reference-mapped, so the "core" is really the jointly callable fraction of the reference. Reference choice and coverage both define it.

**Recombinant tracts must be masked**, using Gubbins or ClonalFrameML. The word "masked" is deliberate: these tools identify regions of elevated SNV density and remove them from the alignment. They do not remove recombination from the organism, and they cannot detect recombination between near-identical sequences.

> A SNV-only alignment contains no invariant sites. Tree inference on it needs an ascertainment-bias correction — `+ASC` in IQ-TREE, or an explicit count of constant sites — or branch lengths will be badly overestimated.
{: .important}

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

**Reference-free alignment** — parSNP, PanGraph, PGGB — keeps a multi-sample site matrix and therefore supports model-based inference. Reference-free does not imply low resolution.

**Reference-free sketching** — Mash, sourmash — and **ANI** reduce to pairwise distances. That reduction is what costs you:

- No record of which sites agree or disagree across samples
- Restricted to distance-based trees such as neighbor-joining or UPGMA
- No substitution models, no ancestral state reconstruction, no molecular dating

### A note on ANI

ANI is computed only over the **alignable fraction**. Fragments of the query with no homolog in the reference are dropped from the average, not scored as differences. Two genomes can therefore differ by hundreds of kilobases of accessory content and still sit at 99.9% ANI.

ANI measures sequence divergence in shared regions. The gene-content signal is in a different number, the **alignment fraction**, which is reported separately and routinely ignored. Report both or neither.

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
| **Homoplasy** | Repeated independent gain and loss of the same element |

The non-independence problem is the one most often overlooked. Counting loci rather than events systematically overstates divergence: one horizontal event can add 80 "differences," and a distance built from those 80 treats them as 80 pieces of evidence.

Analyze presence/absence as a matrix in its own right. Do not fold it into a distance and read the result as a tree.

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
- SNV-only alignments need a constant-site correction before tree inference.
- Reference-free is not the same as distance-based; only the latter costs you the character matrix.
- ANI measures divergence in shared regions and says nothing about content unless alignment fraction is reported too.
- Allele identifiers are categorical labels; their compression dampens recombination and destroys linearity at the same time.
- Gene presence/absence is content, not evolution, and should be analyzed as content.
