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
  - Distinguish a pair-defined basis from a group-defined basis, and explain why only the latter gives distances that share a scale.
  - State which downstream analyses require a per-position matrix.
---

In this lecture, we will explore multiple ways to measure the genetic relatedness of two or more microbial samples. In each case, we will be exploring methods to calculate a genetic **distance** which can be used to differentiate closely and disparately related organisms. While there are many distance-based methods that can be employed, their usage is often highly dependent on the question we are trying to answer.

Critical questions that we must ask:

1. **How is the distance computed?**
2. **What is the genomic unit being compared?**
3. **How was the basis for comparison defined?**

The importance of these questions and how we can answer them will be covered in more detail throughout this section.

## Common Distance Metrics

As we will see below, genetic distance methods generally follow the same formula:

**what is different divided by what was compared**

![A distance is what is different divided by what was compared, with the denominator named for each measure: positions compared for Hamming, the union of features for Jaccard]({{ '/assets/images/distance-formula.svg' | relative_url }})

> Every measure in this section shares this shape. What changes between them is the denominator — what was compared — and that is what decides whether two distances can be read against one another.
{: .important}

Even more, we will see that the distinction between many of these measures of relatedness is simply what is being compared. The examples below represent some of the most common measures of genomic relatedness that may be used directly or may be used as input for more complicated models, as we will explore in the phylogenetic tree building sections.

### Hamming distance

The Hamming distance is the number of positions at which two sequences of equal length differ.

![Two twelve-position sequences aligned one above the other, with three differing positions marked, over a denominator of twelve positions compared]({{ '/assets/images/hamming-distance.svg' | relative_url }})

This is the measure underlying most of the methods we will cover. For example, a core-SNV distance is a Hamming distance over an alignment, an allele profile comparison is a Hamming distance over loci [1], and a gene presence and absence comparison is a Hamming distance over a binary vector. What changes between them is the unit occupying each column, not the arithmetic.

### Jaccard distance

Where no alignment exists, samples can be represented as **sets** of features — k-mers, genes, loci — and compared by set operations. The **Jaccard index** is the size of the intersection of features divided by the size of the union of features. The **Jaccard distance** is one minus the Jaccard index.

![Two overlapping sets of genomic features, eight in one isolate and twelve in the other with six shared, giving a Jaccard index of 0.43 over a union of fourteen]({{ '/assets/images/jaccard-distance.svg' | relative_url }})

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

### Nucleotide-level units

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences. This term is often used interchangeably with **single-nucleotide polymorphism (SNP)** in microbial genomics, whereas human genetics requires a SNV to be present in at least 1% of a population before it is called a SNP.
- **Indels** are insertions or deletions relative to a comparator (e.g., reference genome or per sample).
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

### The same pair under different units

![One pair of isolates counted four ways, giving nine, five, three and one difference]({{ '/assets/images/genomic-units.svg' | relative_url }})

The figure shows one isolate pair scored under four unit choices, giving four different figures. None is incorrect. They answer different questions, and they cannot be converted into one another: nine nucleotide differences do not imply three allele differences in any general way, because the relationship depends on how the changes are distributed across loci.

## How the basis for comparison is defined

When comparing two isolates, we are often only concerned with identifying what is different between the pair being examined. However, as we introduce more samples, we must consider if the distance method used is being applied uniformly across all comparisons. This ultimately comes down to understanding how the "what was compared" portion of the distance calculation was defined.

![Three isolates compared over a pair-defined basis and over a group-defined basis]({{ '/assets/images/pair-vs-group-defined.svg' | relative_url }})

With a **pair-defined** basis, each pair is evaluated independently. There is no guarantee that what is being compared between any two samples will remain the same.

With a **group-defined** basis, the content being compared is standardized for each sample. This means that all comparisons performed for sample A and B were also performed for sample A and sample C. A core genome alignment is the common example: the core is established across every sample in the run before any pair is counted [3].

> Note that the comparison itself is pairwise either way. Counting SNVs between two isolates in a core genome alignment is a pairwise comparison, and so is a Jaccard distance between two k-mer sketches. What differs is whether the basis was settled for that pair alone or for the whole group in advance.
{: .note}

A scheme fixes the basis earlier still. In a gene-by-gene scheme the loci are defined before any sample is sequenced [1], so the basis is group-defined not by the run but by the scheme — which is why allele profiles remain comparable between laboratories.

### Consequence: whether values can be compared with one another

Under a pair-defined basis, the statement that isolates 1 and 2 differ by 40 and isolates 1 and 3 differ by 60 does not necessarily establish that the second pair is more divergent, because the two figures were computed over different amounts of sequence. Under a group-defined basis it does, because the denominator is shared.

This is the cost of a group-defined basis reappearing as its benefit. Restricting every pair to the common basis discards sequence that individual pairs share, which is why the common core shrinks as diversity is added — the subject of [Why We Focus on the Core Genome](../why-the-core-genome/). What is bought is a shared scale.

### Consequence: which methods can be applied

A group-defined basis also produces something a pair-defined basis cannot: a state for every sample at every position. That matrix is the input required by any method that models how differences arose.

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

Two qualifications matter. A group-defined basis is **necessary but not sufficient** for these methods, since its output can still be reduced to a distance matrix, and frequently is. And a pair-defined basis is not inferior, merely differently scoped — set-based methods require no reference, no annotation and no alignment, which makes them the appropriate tool for organizing and searching large collections. They are not an appropriate basis for a claim about transmission, which is a claim about process.

The consequences for tree inference specifically are developed in [Trees from Distances and Trees from Characters](../../phylogenetic-methods/trees-from-distances/).

## Two constraints carried forward

The following are established in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) and assumed throughout this section.

**Horizontal transfer violates the assumptions of these methods.** Recombination and gene transfer introduce multiple differences in a single event, so a count treating them as independent is inflated [2]. Methods that model evolution assume variation accumulated vertically.

**A distance is not an interval.** Converting differences to elapsed time requires a substitution rate, and rates vary among organisms, lineages and loci. Tree-based dating is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Summary

- Every distance is a count of what differs over a count of what was compared; measures differ chiefly in the denominator, and values computed over different denominators are not comparable.
- Hamming distance requires alignment and a position-by-position correspondence; the Jaccard distance requires neither, which is what makes set-based comparison fast.
- Nucleotide, allele and gene-content units give different figures for the same isolate pair, and the figures do not convert between one another.
- A pair-defined basis gives each pair its own denominator; a group-defined basis imposes one, which costs sequence and buys a shared scale.
- The comparison is pairwise either way; what differs is how the basis was defined.
- Only a group-defined basis yields a per-position matrix, and only that matrix supports substitution models, dating, ancestral reconstruction and resampling-based support.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
</details>
