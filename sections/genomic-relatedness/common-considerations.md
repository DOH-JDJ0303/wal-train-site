---
layout: lecture
section: genomic-relatedness
order: 2
title: Common Considerations
description: "Two factors that act on any genomic comparison: how much diversity it contains, including the part contributed by recombination, and whether it begins from reads or from assemblies."
duration: 40 min
objectives:
  - Explain how increasing diversity reduces the sequence available for comparison, and why a reported distance can change without any biological change.
  - Describe how diversity affects an independent comparison differently from a joint one.
  - Explain why a closely related, high-quality reference maximises the proportion of each sample that can be compared.
  - Explain why recombination contributes diversity that can make even closely related sequences difficult to line up.
  - Describe what an assembler discards and what read alignment retains, and explain why reads generally support more accurate calling.
---

[How We Measure Differences](../measuring-differences/) set out four questions that determine what a distance means. The answers to those questions are not settled by arithmetic alone. Two further factors act on any comparison, and because they apply regardless of how the comparison is performed, they are considered here before the individual approaches are described.

## Sample Diversity

The more closely related your samples are, the easier they are to compare with high-resolution genomic methods. This is the rationale behind "pre-clustering" samples into subtypes, using approaches like those covered in [Subtyping Below the Species Level](../../classification-subtyping/subtyping/). In this way, we decrease the likelihood that important genomic differences are missed due to too much diversity being present in the samples being compared.

### A toy example

![Four words added one at a time, the arrangement widening while the part every word occupies does not]({{ '/assets/images/diversity-alignment.svg' | relative_url }})

The challenges that diversity presents when performing genomic comparisons can be observed even when comparing small words. In the example above, you can see that it is easy to align the words _cat_ and _rat_ because they follow a similar structure and character composition. However, as we introduce more complex differences, these comparisons become more challenging, in some cases creating the need to introduce breaks (gaps) in the alignment to account for structural changes, along with uncertainty due to multiple possible choices sharing equal likelihood. The same general ideas translate to genomic comparisons, where the inclusion of more diverse sequences can lead to greater uncertainty.

### Applying these concepts at the genome scale

![A short insertion covered by one gap, then a large acquired region and a moved region that gaps cannot represent]({{ '/assets/images/diversity-rearrangement.svg' | relative_url }})

As shown in the toy example, structural differences often create the largest challenges when comparing across samples. In genomic comparisons, these structural differences are often the result of recombination via horizontal gene transfer or transposition, which were introduced in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/#vertical-and-horizontal-inheritance) and [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/#the-accessory-genome-and-mobile-genetic-elements). Given that these changes can span tens to millions of bases, it is often not possible to represent them with a simple gap like the one used for _crab_.

### Impact on independent vs. joint comparisons

![The same four words compared pairwise, first independently and then jointly]({{ '/assets/images/diversity-impact.svg' | relative_url }})

How much diversity affects your results depends on whether your method uses an independent or joint comparison. As shown in the example above, adding a single divergent sample to a joint comparison changes how every pair of samples is compared, whereas in an independent comparison, the impact is limited to the comparisons that include the divergent sample.

### Impact on reference selection

These concepts also apply to reference genomes used in reference-based comparisons. Reference genomes that are too different from the samples will reduce how much of each sample can be compared [1] and may lead to the introduction of uncertainty and errors. The figure below shows common sources of error when comparing samples by aligning reads to a reference.

![Reads from content missing from the reference left unaligned, reads from two paralogous copies piling onto one, and reads from moved content clipped at its new boundaries]({{ '/assets/images/diversity-read-alignment.svg' | relative_url }})

Content that is missing from the reference, such as genes carried on a plasmid or genomic island, have nowhere to align. That content is treated as missing, with the same consequences described in [How missing data is handled](../measuring-differences/#how-missing-data-is-handled). Paralogs, which are common among the repetitive, multi-copy mobile elements described in [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/#the-accessory-genome-and-mobile-genetic-elements), pile onto a single copy in the reference and can look like mixed positions. Content that has moved, like the moved region in the genome-scale example above, can still be found at its original location, but reads that cross its new boundaries are clipped or dropped. A closely related reference keeps all three of these to a minimum.

## Reads or assemblies

Another important consideration when performing high-resolution genomic comparisons is whether your analysis starts from sequencing reads or assembled contigs. As we will see below, each data source has its own advantages and disadvantages.

![Six positions seen first as stacked reads carrying depth and allele counts, then as a single assembled contig where every position looks equally called]({{ '/assets/images/reads-vs-assembly.svg' | relative_url }})

### Reads

Sequencing reads are short, redundant, and error prone. Each read covers only a small piece of the genome, every position is usually covered by many reads, and any single read can contain errors. However, we can use this redundancy to our advantage. When many reads agree on a base, we can be confident that a difference is real, and when they disagree, we can see that too.

**Advantages**

- **Evidence is kept for every position.** Aligning reads keeps how many reads cover each position (depth), what fraction of reads support each base (allele fraction), how confident the sequencer and aligner were (base quality and mapping quality), and whether the base was seen on both strands (strand balance).
- **Low-quality calls can be identified.** With this evidence, a variant caller can apply clear thresholds and choose not to make a call (a "no-call") instead of making a wrong one. In the example above, position 3 is a G in four reads and an A in two, so we can see that this call is uncertain.
- **Mixed samples can be detected.** Mixed infections, variation within a host, and contamination show up as positions where the reads disagree.

> Because read-based calling records where calls could and couldn't be made, you can report how much of the genome was actually compared. An assembly makes every position look called, regardless of how much evidence supports it.
{: .note}

**Disadvantages**

- **They take up much more disk space.** Because every position is covered many times over, read files are much larger than the genome they came from.
- **They are more computationally intensive.** Reads must first be aligned before any differences can be called, and alignment is often the slowest part of an analysis.
- **They usually require a reference.** Reads are too short to be lined up against each other directly, so calling differences from reads requires a reference to give them positions. This is why the reference concerns described above apply to most read-based methods.

### Assemblies

An assembly is what we get when an assembler combines reads into longer stretches of sequence (contigs). The computationally intensive part has already been done, and the result is much smaller than the reads it came from. However, this compression comes with a loss of data.

**Advantages**

- **They are small and quick to work with.** An assembly is roughly the size of the genome itself, so it takes less disk space and is easier to share.
- **The heavy computing is already done.** There is no alignment step before comparisons can begin.
- **They don't require a reference.** Contigs are long enough to be aligned to one another, so comparisons that don't use a reference usually start from assemblies.

**Disadvantages**

- **Data is lost.** An assembler has to produce a single sequence with one base at every position. Depth, allele fraction, and quality information are all discarded, so mixed infections and contamination usually can't be detected from an assembly alone.
- **Low-quality calls look the same as high-quality calls.** When an assembler reaches a position it isn't sure about, such as a repeat boundary, a region with low coverage, or a site where the reads disagree, it picks one base and moves on without recording that a choice was made. In the example above, position 3 is simply recorded as a G, and positions 5 and 6, which rest on only two reads, look no different from position 1.
- **Continuity is prioritized over accuracy.** This is particularly true for _de novo_ assemblers, which are generally designed to produce the longest contigs possible, even at the expense of accuracy. This leads to a few common types of assembly errors:
  - Repeat copies that are collapsed together or expanded
  - Consensus errors in regions with low coverage
  - Misassemblies at repeat boundaries
  - Chimeric joins, where unrelated pieces of sequence are stitched together
  - Insertion and deletion (indel) errors in runs of a single base (homopolymers) and in tandem repeats
- **Errors vary between laboratories.** Which of these errors you see, and how often, depends on the sequencing platform, the assembler, and how the assembly was polished, and changes as sequencing chemistries and software are updated.

### What this means for a reported distance

- Distances calculated from assemblies include some assembly errors, which don't reflect real evolutionary differences.
- These errors aren't random. They cluster in repeats, mobile elements, and low-coverage regions, which tend to be the same regions in every sample. As a result, errors can look like shared differences and create groupings that aren't real.
- Mixing reads and assemblies in one dataset, such as your own reads alongside public assemblies, combines different error profiles. This can make samples appear to group by where the data came from rather than by biology.

In practice, this means you usually have to choose between the confidence of read-based calls and independence from a reference. Which starting point each method uses, and what that means for it, is covered with each method in [Methods for Measuring Relatedness](../methods-for-relatedness/).

## Minimum reporting

The following should accompany any reported distance:

- The substrate used, and the reference against which calls were made, where one was used
- The reference accession or provenance, and the basis for its selection
- The regions masked
- The size of the final compared set, in base pairs or loci rather than as a percentage alone
- For assembly-based analyses, assembly quality metrics: N50, contig count, completeness and contamination
- For thresholds, the calibration data and procedure

Where a conclusion depends on a threshold, repeating the analysis with an alternative reference establishes whether the result is robust to that choice.

## Summary

- The amount of diversity in an analysis is usually decided by which isolates are included, and it determines how much sequence can be compared at all.
- The more two sequences differ, the harder it becomes to establish where they should overlap, in the same way that two dissimilar words are harder to line up than two similar ones.
- Recombination is a large source of the diversity in a comparison, which is why isolates of one species, or of one closely related population, can still be hard to line up.
- In an independent comparison the difficulty is contained to the pair involved, whereas in a joint comparison one very different sample can reduce what is compared for every pair, so a reported distance can change although no sample changed.
- The same diversity concepts apply to the reference, so it should be closely related to the samples. It should also be complete and accurate, since its errors are inherited by every sample as shared variation.
- Reads retain the per-site evidence that assemblies discard, so read-based calling is generally more accurate and can decline to call where an assembly reports a base regardless.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
3. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
4. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
5. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
</details>
