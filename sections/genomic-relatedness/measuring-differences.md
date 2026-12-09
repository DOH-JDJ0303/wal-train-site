---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: "The common model behind every genetic distance, and the four decisions that determine what a given distance means: the unit counted, how the compared set was defined, how missing data is handled, and what is finally reported."
duration: 35 min
objectives:
  - Explain how Hamming distance and Jaccard distance differ in what they place in the denominator.
  - Define the nucleotide-level, allele-level and gene-level units of difference and explain why they are not interconvertible.
  - Distinguish an unstandardized comparison from a standardized comparison, and explain why only the latter gives distances that share a scale.
  - Differentiate a genuinely absent feature from one that could not be called, and explain how conflating the two alters a distance.
  - State which downstream analyses require a per-position matrix.
  - Distinguish a raw count from a proportion and from a model-corrected distance, and explain why the three are not interchangeable.
---

In this lecture, we will explore multiple ways to measure the genetic relatedness of two or more microbial samples. In each case, we will be calculating a genetic **distance** using some feature of the microbial genome (e.g., nucleotides, genes, alleles). While the underlying model is largely the same across these methods, there are important differences in how each one is implemented, and these differences will often determine how the results can be used and interpreted.

Critical questions that we must ask:

1. **What is the genomic unit being compared?**
2. **How was the set of compared features defined?**
3. **How is missing data handled?**
4. **What is reported, and has it been corrected?**

Each of these is a decision about how the common model below is filled in, which is why asking how a distance was computed will generally reduce to asking these four questions rather than being a separate question of its own. The importance of each, and how we can answer them, will be covered in more detail throughout this section.

## Common Distance Metrics

As we will see, genetic distance methods generally follow the same formula:

![Basic Distance Formula]({{ '/assets/images/distance-formula.svg' | relative_url }})

Even more, we will see that the distinction between many of these measures of relatedness is simply what is being compared. The examples below represent some of the most common measures of genomic relatedness that may be used directly or may be used as input for more complicated models - as we will explore in the phylogenetic tree building sections.

### Hamming distance

The Hamming distance is the number of positions at which two equal-length series of values differ (e.g., two aligned sequences).

![Hamming distance]({{ '/assets/images/hamming-distance.svg' | relative_url }})

This is the measure underlying most of the methods we will cover. For example, a core-SNV distance is a Hamming distance over a core alignment, an MLST allele profile comparison is a Hamming distance over loci [1], and a gene presence-absence comparison is a Hamming distance over a binary vector. What changes between them is the unit occupying each position, not the arithmetic.

### Jaccard distance

Where no alignment exists, samples can be represented as **sets** of features - k-mers, genes, loci - and compared by set operations. The **Jaccard index** is the size of the intersection of features divided by the size of the union of features. The **Jaccard distance** is one minus the Jaccard index.

![Jaccard index and distance]({{ '/assets/images/jaccard-distance.svg' | relative_url }})

This method is often more efficient than the Hamming distance and is therefore preferred when speed is more important than accuracy.

### Summary of measures

| Measure | Input | Denominator | Symmetric | Typical use |
| --- | --- | --- | --- | --- |
| Hamming distance | Aligned sequences or equal-length profiles | Positions compared | Yes | Core-SNV distance, allele and gene profiles |
| Jaccard distance | Feature sets | The union | Yes | Sketch comparison, gene content |

> Two dissimilarity values computed with different denominators are not comparable, even when both are expressed on a scale from zero to one.
{: .important}

## Genomic units

The distance metrics we just learned can be applied using multiple genomic units. As you would imagine, the genomic unit selected will greatly impact how the relationships are interpreted.

![The same pair of isolates seen at three genomic units: individual positions at the nucleotide level, whole loci at the allele level, and only the missing gene at the gene-content level]({{ '/assets/images/genomic-units.svg' | relative_url }})

### Nucleotide-level units

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences. This term is often used interchangeably with **single-nucleotide polymorphism (SNP)** in microbial genomics, whereas human genomics requires a SNV to be present in at least 1% of a population before it is called a SNP.
- **Indels** are insertions or deletions relative to a comparator (e.g., reference genome or between samples).
- **Complex variants** are clustered substitutions and indels more parsimoniously explained as one event than as several independent ones. In bacteria a dense local cluster is more often the footprint of recombination or of alignment error than of coincident point mutation [2].

### Allele-level units

Gene-by-gene schemes assign each locus a categorical allele identifier, so that any sequence difference within the locus registers as a single difference [1]. This is an intermediate unit: finer than gene content, coarser than nucleotides. We return to it in [Methods for Measuring Relatedness](../methods-for-relatedness/).

### Gene-level units

| Unit | Quantity described |
| --- | --- |
| **Presence or absence** | Whether a locus is present at all |
| **Synteny** | Order and genomic context, independent of presence |
| **Copy number** | Multiplicity of a locus that is present |

Because gene-level differences arise predominantly through horizontal processes, they behave differently from nucleotide differences in any distance calculation.

## Standardized and unstandardized comparisons

When comparing two isolates, we are often only concerned with identifying what is different between the pair being examined. However, as we introduce more samples, we must consider if the distance method used is being applied uniformly across all comparisons. This ultimately comes down to understanding how the "compared features" portion of the distance calculation was defined.

![Three isolates compared as unstandardized comparisons and as a standardized comparison]({{ '/assets/images/unstandardized-vs-standardized.svg' | relative_url }})

In an **unstandardized** comparison, each pair is evaluated independently. There is no guarantee that what is being compared between any two samples will remain the same but the content being compared is often maximized.

In a **standardized** comparison, the content being compared is fixed in advance and applied to every sample uniformly. This means that all comparisons performed for sample A and B were also performed for sample A and sample C. A core genome alignment is the common example: the core is established across every sample in the run before any pair is counted [3]. Because the content must be present in every sample, it is often considerably less than any individual pair shares, but the distances that result can be interpreted in reference to each other.

> Note that the comparison itself is pairwise either way. Counting SNVs between two isolates in a core genome alignment is a pairwise comparison, and so is a Jaccard distance between two k-mer sketches. What differs is whether the comparison was defined for that pair alone or standardized across every sample in advance.
{: .note}

## How missing data is handled

Each of the preceding sections assumed that every feature could be classified as either the same or different between two samples. In practice, some features cannot be classified at all, and how a method defines and treats these cases may impact interpretation.

It is important to differentiate between a feature that is truly absent and a feature for which there was not enough data to make a call. These are different observations carrying different meanings, and they are frequently recorded in the same way.

![Two causes of a feature having no value, and how each should be treated]({{ '/assets/images/missing-data-causes.svg' | relative_url }})

> A region of low coverage is not a deletion, and a gene that is not found in an assembly is not necessarily absent from the genome. Automated annotation of prokaryotic genomes is imperfect. Fragmented assemblies, misassembly, contamination and large gene families all generate false negative gene calls, and these errors accumulate as more genomes are added to a collection [4].
{: .important}

Where a method does not differentiate these cases well, positions or loci that should be treated as unknown are instead counted as differences, which artificially inflates the distance. Note that this inflation is generally a property of the sample rather than of the pair, so a sample with lower coverage or a more fragmented assembly will often appear more distant from every other sample in the comparison, in the absence of any biological difference.

A related problem arises when differences attributable to missing data are treated as equivalent to differences between observed values. Counting the variants within a missing gene as differences, for example, assigns a value to every position in a region over which no comparison was actually performed. The contribution of that region to the total then scales with its length and its variability rather than with the number of events that produced it.

![Ignoring missing data against counting it as differences, and the effect on grouping]({{ '/assets/images/missing-data-bias.svg' | relative_url }})

This is particularly relevant given the different ways in which the core and accessory genome typically evolve, as covered in [Pangenome, Core, and Accessory](../../population-genomics/pangenome-core-accessory/). Differences within the core genome arise predominantly through substitution along a vertical line of descent, whereas differences in accessory content arise predominantly through gain and loss. A single distance that sums both is combining signals that carry different information about relatedness, and the result is often not informative in the way that a substitution count is assumed to be.

Whether uncalled positions or loci are excluded pairwise or scored as differences affects every value in a distance matrix. Pairwise exclusion means that different pairs are compared over different denominators, which returns us to the question above: a standardized set of features does not by itself guarantee a standardized denominator.

## What is reported

The questions above determine the ratio. A further decision determines what is published, and the same comparison can be reported in three forms that are not interchangeable.

A **raw count** is the numerator alone, such as 12 SNVs. It is the most common form in outbreak reporting and the least portable, because it carries no record of the denominator it was computed over, so a count can only be interpreted alongside the size of the compared set.

A **proportion** divides by the denominator and gives a value between zero and one. Proportions computed over different denominators are comparable in expectation but not in precision, since a proportion derived from a thousand compared features carries considerably wider uncertainty than one derived from a hundred thousand.

A **model-corrected distance** applies a substitution model to the proportion before reporting it. The correction accounts for positions that have changed more than once, which may now appear identical or appear to differ by a single event when several occurred, so a corrected value is generally larger than the observed proportion and is no longer a count of anything observed. The models involved, and the conditions under which the correction matters, are covered in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

Transformations are also applied outside substitution models. Mash converts a Jaccard index into an estimated mutation rate under a model that assumes comparable content between the genomes [5], so the figure reported is an estimate derived from the ratio rather than the ratio itself.

> A count, a proportion and a corrected distance for the same isolate pair are three different numbers, and which one is being reported is often not stated. The difference between them is generally largest between the most divergent samples, which is where it is most likely to change an interpretation.
{: .important}

## Summary

- Every distance is a count of different features over a count of compared features; measures differ chiefly in the denominator, and values computed over different denominators are not comparable.
- Hamming distance requires alignment and a position-by-position correspondence; the Jaccard distance requires neither, and set-based comparison is generally faster for that reason.
- Nucleotide, allele and gene-content units give different figures for the same isolate pair, and the figures do not convert between one another.
- An unstandardized comparison gives each pair its own denominator; a standardized comparison imposes one, which costs features and buys a shared scale.
- The comparison is pairwise either way; what differs is whether it was defined for one pair or for every sample.
- An absent feature and an uncalled feature are not equivalent, and a method that does not distinguish them records as differences what should be recorded as unknown.
- Only a standardized comparison yields a per-position matrix, and only that matrix supports substitution models, dating, ancestral reconstruction and resampling-based support.
- The same comparison may be reported as a raw count, as a proportion, or as a model-corrected distance, and the three are not interchangeable.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
5. Ondov BD, Treangen TJ, Melsted P, *et al.* (2016). Mash: fast genome and metagenome distance estimation using MinHash. *Genome Biology* 17:132. [doi:10.1186/s13059-016-0997-x](https://doi.org/10.1186/s13059-016-0997-x)
</details>
