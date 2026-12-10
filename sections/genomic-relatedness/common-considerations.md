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

How closely related samples in your analysis are to each other can greatly impact your ability to compare these samples using high-resolution genomic methods. This is the rationale behind "pre-clustering" samples into subtypes, using approaches like those covered in [Subtyping Below the Species Level](../../classification-subtyping/subtyping/), prior to performing high-resolution comparisons. In this way, we decrease the likelihood that important genomic differences will be missed due to too much diversity being present in the samples being compared.

### A toy example

![Four words added one at a time, the arrangement widening while the part every word occupies does not]({{ '/assets/images/diversity-alignment.svg' | relative_url }})

The challenges that diversity presents when performing genomic comparisons can be observed even when comparing small words. In the example above, you can see that it is easy to align the words _cat_ and _rat_ because they follow a similar structure and character composition. However, as we add more disparate words, these comparisons become more challenging, in some cases creating the need to introduce breaks (gaps) in the alignment to account for structural changes, along with uncertainty due to multiple possible choices sharing equal likelihood. The same general ideas translate to genomic comparisons, where the inclusion of more diverse sequences can lead to greater uncertainty.

### Applying these concepts at the genome scale

![A short insertion covered by one gap, then a large acquired region and a moved region that gaps cannot represent]({{ '/assets/images/diversity-rearrangement.svg' | relative_url }})

As shown in the toy example, structural differences often create the largest challenges when comparing across samples. In genomic comparisons, these structural differences are often the result of recombination via horizontal gene transfer or transposition, which were introduced in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/#vertical-and-horizontal-inheritance) and [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/#the-accessory-genome-and-mobile-genetic-elements). Given that these changes can span tens to millions of bases, it is often not possible to represent them with a simple gap like the one used for _crab_.

### Impact on independent vs. joint comparisons

![The same four words compared pairwise, first independently and then jointly]({{ '/assets/images/diversity-impact.svg' | relative_url }})

It is also important to consider that including too much diversity in your analysis will have a much greater impact on genomic methods that use a joint comparison approach (see [Independent and joint comparisons](../measuring-differences/#independent-and-joint-comparisons)), as the inclusion of even a single disparate sample will impact how comparisons are performed across all samples. This effect is lessened with independent comparisons because the impact of the disparate sample is isolated to only its own pairwise comparisons.

### Impact on reference selection

The same concepts about diversity apply to the reference used in a reference-based comparison. The reference is just another sequence that every sample has to be aligned to, so a reference that is too different from your samples will reduce how much of each sample can be compared [1]. For this reason, the reference should be closely related to the samples in your analysis. This is also why a correct species call matters, as noted in [Species Delineation and Bringing It Together](../../population-genomics/species-bringing-together/).

When reads are aligned to a reference, differences between the sample and the reference tend to show up in a few predictable ways.

![Reads from content missing from the reference left unaligned, reads from two paralogous copies piling onto one, and reads from moved content clipped at its new boundaries]({{ '/assets/images/diversity-read-alignment.svg' | relative_url }})

Content that is missing from the reference, such as genes carried on a plasmid or genomic island, has nowhere for its reads to align. That content is treated as missing, with the same consequences described in [How missing data is handled](../measuring-differences/#how-missing-data-is-handled). Paralogs, which are common among the repetitive, multi-copy mobile elements described in [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/#the-accessory-genome-and-mobile-genetic-elements), pile onto a single copy in the reference and can look like mixed positions. Content that has moved, like the moved region in the genome-scale example above, can still be found at its original location, but reads that cross its new boundaries are clipped or dropped. A closely related reference keeps all three of these to a minimum.

References should also be selected based on their completeness and accuracy. Errors in the reference are passed on to every sample compared against it, and any sequence missing from the reference can't be compared at all [3].

## Reads or assemblies

The final consideration is what the analysis begins from. Sequencing reads and assembled contigs have different error profiles, and reads generally support more accurate calling.

![Six positions seen first as stacked reads carrying depth and allele counts, then as a single assembled contig where every position looks equally called]({{ '/assets/images/reads-vs-assembly.svg' | relative_url }})

### What an assembler must do

An assembler must output a single contiguous consensus sequence. At each ambiguous position (e.g., a repeat boundary, a region of low coverage, a heterozygous or mixed site), it resolves the ambiguity in favour of one base, and the output retains no record of having done so. A base supported by high, consistent coverage and a base selected between two equally supported alternatives are represented identically in the resulting file.

The characteristic artefacts are collapsed or expanded repeat copies, consensus errors in regions of low coverage, mis-assembly at repeat boundaries, chimeric joins, and indel errors in homopolymers and tandem repeats. The specific profile depends on the sequencing platform, the assembler and the polishing strategy, so it differs between laboratories and changes as chemistries and software are updated.

### What read alignment retains

Aligning reads preserves the per-site evidence: depth, allele fraction, base quality, mapping quality and strand balance. This allows a caller to apply explicit thresholds and to emit a no-call rather than an incorrect call, so the output comprises a set of differences together with a record of where a call could be made at all.

> Read-based calling makes the denominator explicit, since the proportion of the genome actually assessed can be reported. An assembly presents every position as called, irrespective of the supporting evidence.
{: .note}

### Consequences for a reported distance

- Assembly-derived counts include a component of assembly artefact that does not represent evolutionary divergence.
- That error is not randomly distributed. It is concentrated in repeats, mobile elements and low-coverage regions, which are frequently the same regions across samples, so artefacts can appear as shared differences and generate apparent structure.
- Assemblies discard within-sample allele fraction, so mixed infections, within-host variation and contamination are generally not detectable from an assembly alone. Read data represents them as intermediate allele fractions.
- Combining substrates within one dataset (e.g., locally generated reads alongside publicly available assemblies) introduces differing error profiles that may present as batch structure.

### Substrate and reference dependence are coupled

These appear to be independent choices and in practice are not. Short reads are individually too small to be positioned by mutual comparison, so calling differences from reads requires a reference to supply a coordinate system. Assembled contigs are long enough to be aligned against one another, so comparison without a reference generally operates on assemblies.

Read-level calling confidence and independence from a reference are therefore usually alternatives rather than simultaneously available. Which substrate a given approach requires, and what that implies for it, is recorded with that approach rather than here.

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
