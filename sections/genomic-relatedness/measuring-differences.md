---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: How a genetic distance is calculated, which genomic unit is counted, and why the basis for a comparison determines whether two distances share a scale.
duration: 35 min
objectives:
  - Explain how Hamming distance and Jaccard distance differ in what they place in the denominator.
  - Define the nucleotide-level, allele-level and gene-level units of difference and explain why they are not interconvertible.
  - Distinguish an unstandardized basis from a standardized basis, and explain why only the latter gives distances that share a scale.
  - State which downstream analyses require a per-position matrix.
---

In this lecture, we will explore multiple ways to measure the genetic relatedness of two or more microbial samples. In each case, we will be calculating a genetic **distance** using some feature of the microbial genome (e.g., nucleotides, genes, alleles). While the underlying model is largely the same across these methods, there are important differences in how each one is implemented, and these differences will often determine how the results can be used and interpreted.

Critical questions that we must ask:

1. **How is the distance computed?**
2. **What is the genomic unit being compared?**
3. **How was the basis for comparison defined?**

The importance of these questions and how we can answer them will be covered in more detail throughout this section.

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

## How the basis for comparison is defined

When comparing two isolates, we are often only concerned with identifying what is different between the pair being examined. However, as we introduce more samples, we must consider if the distance method used is being applied uniformly across all comparisons. This ultimately comes down to understanding how the "compared features" portion of the distance calculation was defined.

![Three isolates compared over an unstandardized basis and over a standardized basis]({{ '/assets/images/unstandardized-vs-standardized.svg' | relative_url }})

With an **unstandardized** basis, each pair is evaluated independently. There is no guarantee that what is being compared between any two samples will remain the same but the content being compared is often maximized.

With a **standardized** basis, the content being compared is fixed in advance and applied to every sample alike. This means that all comparisons performed for sample A and B were also performed for sample A and sample C. A core genome alignment is the common example: the core is established across every sample in the run before any pair is counted [3].

> Note that the comparison itself is pairwise either way. Counting SNVs between two isolates in a core genome alignment is a pairwise comparison, and so is a Jaccard distance between two k-mer sketches. What differs is whether the basis was settled for that pair alone or standardized across every sample in advance.
{: .note}

### Consequence: whether values can be compared with one another

Under an unstandardized basis, the statement that isolates 1 and 2 differ by 40 and isolates 1 and 3 differ by 60 does not necessarily establish that the second pair is more divergent, because the two figures were computed over different amounts of sequence. Under a standardized basis it does, because the denominator is shared.

> A standardized basis only covers content present in every sample. Anything missing from one sample is dropped for all of them, so the comparison is limited to what every sample shares. The more samples included, and the more divergent they are, the less that is — which is the subject of [Why We Focus on the Core Genome](../why-the-core-genome/).
{: .note}

### Consequence: which methods can be applied

A standardized basis also produces something an unstandardized basis cannot: a state for every sample at every position. That matrix is the input required by any method that models how differences arose.

| Analysis | Needs a per-position matrix |
| --- | --- |
| Ranking samples by similarity | No |
| Clustering or dereplicating a collection | No |
| Tree by agglomeration, such as neighbor-joining [4] | No |
| Explicit substitution model | **Yes** |
| Maximum-likelihood or Bayesian inference | **Yes** |
| Ancestral state reconstruction | **Yes** |
| Molecular dating | **Yes** |
| Bootstrap and related support measures | **Yes** |

The analyses in the lower half evaluate a hypothesis against the observed pattern at individual positions. A distance has already summarized that pattern away, and the summary cannot be reversed: a matrix can always be reduced to distances, but distances cannot be expanded back into a matrix.

A standardized basis is also not always available. Where samples differ enough in content that little is shared by all of them, or where the signal of interest sits in sequence that only some samples carry, there may be no common basis worth comparing over. Pangenome-based SNV analyses are the usual example: variants are called in regions that only a subset of samples carry, so each pair is effectively compared over different material. We will meet these cases again in [Why We Focus on the Core Genome](../why-the-core-genome/) and [Methods for Measuring Relatedness](../methods-for-relatedness/).

The consequences for tree inference specifically are developed in [Trees from Distances and Trees from Characters](../../phylogenetic-methods/trees-from-distances/).

## Summary

- Every distance is a count of different features over a count of compared features; measures differ chiefly in the denominator, and values computed over different denominators are not comparable.
- Hamming distance requires alignment and a position-by-position correspondence; the Jaccard distance requires neither, which is what makes set-based comparison fast.
- Nucleotide, allele and gene-content units give different figures for the same isolate pair, and the figures do not convert between one another.
- An unstandardized basis gives each pair its own denominator; a standardized basis imposes one, which costs sequence and buys a shared scale.
- The comparison is pairwise either way; what differs is how the basis was defined.
- Only a standardized basis yields a per-position matrix, and only that matrix supports substitution models, dating, ancestral reconstruction and resampling-based support.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
</details>
