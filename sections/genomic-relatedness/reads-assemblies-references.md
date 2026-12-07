---
layout: lecture
section: genomic-relatedness
order: 3
title: "Reads, Assemblies, and Reference Choice"
description: Why the same isolates give different distances depending on whether you start from reads or assemblies, and how reference selection decides how much genome you get to compare.
duration: 35 min
objectives:
  - Explain what an assembler optimizes for and which artifacts that produces.
  - Explain what read alignment retains that an assembly discards.
  - Explain why substrate choice and reference-dependence are coupled in practice.
  - List the criteria for selecting a reference, and the trade-offs between them.
  - State the minimum that should be reported alongside any genomic distance.
---

The same variant class can be called from aligned reads or from assembled contigs. The two have different error profiles, and the choice sits upstream of every method in the next lecture. It should be stated explicitly in any analysis.

## What assembly optimizes for

An assembler has to emit a single contiguous consensus path. At every ambiguous point — a repeat boundary, a low-coverage region, a heterozygous or mixed site — it commits to one sequence.

The critical property is that **the output carries no record of that uncertainty**. A base supported by 80 clean reads and a base chosen by coin-flip between two equally supported alternatives are written into the FASTA identically.

Characteristic artifacts:

- Collapsed or expanded repeat copies
- Consensus base errors in low-coverage regions
- Misassembly at repeat boundaries
- Chimeric joins
- Indel errors in homopolymers and tandem repeats

The exact profile depends on platform, assembler, and polishing, so it varies between laboratories and over time as chemistries change.

## What read alignment retains

Mapping reads to a reference keeps the per-site evidence: depth, allele fraction, base quality, mapping quality, strand balance.

This is what allows a variant caller to apply explicit thresholds and emit a **no-call** rather than a wrong call. The output is a set of variants *plus* a callable mask saying where a call could be made at all.

> With read-based calling the denominator is knowable: you can report what fraction of the core was actually assessed. An assembly presents every position as called, whether or not the evidence supported it.
{: .note}

## Consequences for distance

- Assembly-derived SNV counts include a baseline of assembly artifacts that are not evolutionary differences.
- That error is **not randomly distributed**. It concentrates in repeats, MGEs, and low-coverage regions, which are often the same regions across samples. Artifacts can therefore appear as shared variants and generate structure that looks real.
- Assemblies discard within-sample allele fraction entirely, so mixed infections, within-host variants, and contamination are invisible. Read data exposes them as intermediate allele fractions.
- Mixing substrates across a dataset — your own reads plus downloaded assemblies — introduces differing error profiles that can present as batch structure.

## Substrate and reference-dependence are coupled

These look like two independent choices and in practice they are not.

Short reads are individually too small to position by mutual comparison, so read-based variant calling generally needs a reference to supply a coordinate system. Assembled contigs are long enough to be aligned directly against each other, which is what makes reference-free comparison possible: all-against-all whole-genome alignment, pangenome graphs, core-gene clustering, and allele calling all operate on assemblies.

So in most pipelines, read-level calling confidence and reference-freedom are alternatives rather than things you can have together.

There are partial exceptions, each of which trades something away:

- **Sketch and k-mer methods** run directly on reads but reduce to pairwise distances.
- **Reference-free variant callers and graph-based mapping** (for example `vg` against a pangenome graph) reduce reference bias, but require building a graph or assemblies first and have less mature tooling.
- **De novo assembling your own reads** is reference-free, but the moment you do, you inherit the assembly error profile above.

## Reference selection

For read-based methods, the objective is to maximize the fraction of each sample's genome that maps *and* is callable, because only positions present and callable in all — or a defined majority of — samples enter the comparison.

### The comparable genome is an intersection

Adding one divergent sample reduces the shared denominator for every pair in the set. Two consequences:

- SNV counts from different sample sets are not directly comparable, because they were computed over differently sized cores.
- Some pipelines mitigate this with a soft core for mapping, requiring a site to be callable in 95% of samples rather than all of them, accepting missing data in order to retain genome length.

### Reference quality matters as much as reference choice

Errors in the reference propagate into every sample's calls as systematic false variants. Because every sample differs from the reference at the same position, these present as genuine shared variation rather than as noise.

- Prefer a closed, complete, long-read-assembled, curated genome over a fragmented draft.
- A draft reference also *loses* the sequence that fell out of its assembly, which is then invisible in every sample.
- Mask the reference's own repeats, MGEs, and prophage regions before calling.

### Phylogenetic placement is a trade-off, not an optimum

- Mapping efficiency falls with genetic distance from the reference, so samples further from it have lower callable fractions and more missing data. This can produce apparent structure that tracks distance-from-reference rather than true relatedness.
- A reference **inside** the lineage of interest maximizes resolution but makes results incomparable with studies using a different reference.
- A designated species or scheme reference gives cross-study comparability at the cost of a smaller core.
- In outbreak work, a de novo assembly of one study isolate is a common choice. It maximizes overlap within the set at the expense of any external comparability.

## Where assemblies are appropriate or necessary

- Locus-based methods (cgMLST, gene presence/absence) operate on gene sequences and are conventionally assembly-based.
- Anything requiring contiguity: synteny, structural variation, MGE context, plasmid reconstruction.
- When only assemblies are available, as for most public data.

> A single consensus error in an assembly produces a spurious novel allele, which a cgMLST scheme scores as a real locus difference. This is a substrate problem, not a scheme problem — do not widen the allele threshold to absorb an error that belongs upstream. Confirming novel alleles against reads is good practice.
{: .warning}

## Minimum reporting

Alongside any distance, report:

- Which substrate produced the number, and against which reference
- Reference accession or provenance, and why it was chosen
- Percentage of reads or genome mapped per sample
- Final core or callable fraction **in base pairs**, not only as a percentage
- For assembly-based work, assembly quality metrics: N50, contig count, completeness, contamination

Where a conclusion is threshold-dependent, repeat the analysis with an alternative reference to confirm the result is not an artifact of the first.

## Summary

- Assemblers must commit to one sequence and keep no record of uncertainty; read alignment keeps the evidence and can decline to call.
- Assembly-based distances carry a non-random baseline of artifacts that can look like shared variation.
- Read-level confidence and reference-freedom are, in most pipelines, alternatives.
- Reference choice sets how much genome you compare; reference quality sets how many false shared variants you inherit.
- A SNV count without its substrate, reference, masking, and callable fraction cannot be interpreted.
