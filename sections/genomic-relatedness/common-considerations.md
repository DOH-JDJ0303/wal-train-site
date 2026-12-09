---
layout: lecture
section: genomic-relatedness
order: 2
title: Common Considerations
description: "Three factors that act on any genomic comparison: how much diversity the analysis contains, how much of the difference between samples arrived in a single event, and whether the analysis begins from reads or from assemblies."
duration: 40 min
objectives:
  - Explain how increasing diversity reduces the sequence available for comparison, and why a reported distance can change without any biological change.
  - Describe how diversity affects an independent comparison differently from a joint one.
  - Explain why a closely related, high-quality reference maximises the proportion of each sample that can be compared.
  - Distinguish differences that accumulate approximately with time from those that arrive in a single event, and explain why the distinction constrains interpretation.
  - Describe what an assembler discards and what read alignment retains, and explain why reads generally support more accurate calling.
---

[How We Measure Differences](../measuring-differences/) set out four questions that determine what a distance means. The answers to those questions are not settled by arithmetic alone. Three further factors act on any comparison, and because they apply regardless of how the comparison is performed, they are considered here before the individual approaches are described.

## Diversity

In this context, diversity can be thought of as the relatedness of all of the samples in a comparison. A highly diverse comparison is one that contains one or more samples that are very different from the rest.

Those differences are measured using the same features, and under the same constraints, as the distance calculation itself. The important ones may be observed at the level of individual nucleotides, or at the level of genome structure, where whole segments have been rearranged, gained or lost.

Including too much diversity in a comparison can cause challenges. Comparing the words *cat* and *rat* is straightforward, since every letter but one lines up directly. Adding *ant*, and then *crab*, forces gaps to be opened so that the letters they do share stay together, and it stops being obvious which letters correspond to which. Sequences behave the same way, in that the more two of them differ, the harder it becomes to establish where they should overlap.

![Four words added one at a time, the arrangement widening while the part every word occupies does not]({{ '/assets/images/diversity-alignment.svg' | relative_url }})

What survives that process is also reduced. Each word that joins widens the arrangement without widening the part held in common, so by the time all four are in it only two positions are occupied by every word. Those two are all that a comparison across the whole set has to work with.

### The effect on independent and joint comparisons

This is a problem for both kinds of comparison described in [How We Measure Differences](../measuring-differences/), although it affects them differently.

In an **independent** comparison, the difficulty is contained to the pair involved. Where one sample is too different to line up against another, that particular comparison fails or becomes unreliable, and the remaining pairs are generally unaffected.

In a **joint** comparison, the difficulty spreads. This is particularly true of methods that keep only the features found in every sample, since a single very different sample then reduces what is available to all of them. The result is either a failure to compare all of the samples together, or a comparison that still runs but is biased, because every pair is now being compared over less content than it otherwise would have been.

![The same four words compared pairwise, first independently and then jointly]({{ '/assets/images/diversity-impact.svg' | relative_url }})

Compared independently, every pair of words is evaluated over three positions and the distances separate them. Compared jointly over the two positions every word occupies, *cat*, *rat* and *ant* become indistinguishable.

> Two isolates compared within a narrow collection and then within a broader one are compared over different amounts of sequence. The distance between them can change although neither sample changed.
{: .important}

This is also why a threshold calibrated within one collection will often not transfer to another containing more background diversity, since the same cutoff is then applied to distances computed over less content.

The activity [How Much Genome Are You Actually Comparing?](../core-genome-diversity/) measures this directly, holding one isolate pair fixed across four sample sets of increasing diversity.

### The reference is treated no differently

Where a comparison is made against a reference, the reference is simply another sequence that everything has to be lined up against, so the same difficulty applies to it. A reference too different from the samples makes valid comparisons harder to find, and less of each sample can be assessed. Choosing a reference closely related to the samples is how diversity is controlled in a reference-based comparison [1].

Reference quality matters separately. Errors in a reference are inherited by every sample at the same position, so they present as shared variation rather than as noise, and sequence missing from a draft reference cannot be recovered from any sample compared against it [3].

## Recombination and linear evolution

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) distinguished two routes by which genomes come to differ, and the distinction governs what any difference count can be taken to mean.

Substitutions accumulate **vertically**, passed from parent to daughter cell, at a rate that is approximately regular. Differences of this kind accumulate roughly in proportion to elapsed time, so the count behaves approximately linearly and can be read as a measure of how long two lineages have been separated.

Sequence also arrives **horizontally**, through homologous recombination and gene transfer. These events introduce many differences at once, so the count changes in a step rather than accumulating, and the sequence involved has an ancestry that differs from the rest of the genome. A single event can contribute more differences than years of vertical accumulation.

> Only vertically accumulated difference carries information about elapsed time. A count that mixes the two processes is not proportional to anything, and the error is largest between the samples that have exchanged the most sequence.
{: .important}

Two responses are available, and they are not equivalent.

The first is to **exclude the horizontally acquired sequence**. Restricting a comparison to the fraction of the genome shared across all samples reduces the contribution of recently transferred material, because mobile elements and other recently acquired sequence are generally not shared. This reduces the problem without removing it, since homologous recombination acts on shared sequence as readily as on the rest, and a recombinant tract replacing part of a shared region remains inside the comparison. Such tracts are detected as regions of unusually dense difference and masked before counting, using Gubbins [4] or ClonalFrameML [5]. Masking has limited power where the donor and recipient sequences are similar, and it does not remove the effects of recombination from the organism.

The second is to **limit how much any one event can contribute**. If a difference is recorded once per region rather than once per nucleotide, then an event that replaces a whole region is recorded as a single difference regardless of how much sequence it carried. This bounds the influence of recombination without needing to detect it, at the cost of making the measure non-linear in divergence, since it also records a single substitution as one difference and therefore saturates.

How much either response achieves depends on the organism, because recombination rates vary widely among bacteria [2].

## Reads or assemblies

The final consideration is what the analysis begins from. Sequencing reads and assembled contigs have different error profiles, and reads generally support more accurate calling.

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
- In an independent comparison the difficulty is contained to the pair involved, whereas in a joint comparison one very different sample can reduce what is compared for every pair, so a reported distance can change although no sample changed.
- A reference is treated no differently from a sample, so it too must not be so different that valid comparisons become hard to find, and its own errors are inherited by every sample as shared variation.
- Vertically accumulated difference is approximately proportional to elapsed time; horizontally acquired difference arrives in steps, so a count that mixes the two is proportional to nothing.
- Recombination is handled either by excluding and masking the affected sequence or by limiting how much any one event can contribute, and the two responses have different costs.
- Reads retain the per-site evidence that assemblies discard, so read-based calling is generally more accurate and can decline to call where an assembly reports a base regardless.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
3. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
4. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
5. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
</details>
