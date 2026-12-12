---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: "The common model behind every genetic distance, and the four decisions that determine what a given distance means: the unit counted, how the compared set was defined, how missing data is handled, and whether the difference is expressed as an absolute count or a relative value."
duration: 35 min
objectives:
  - Distinguish a measure of similarity from a measure of dissimilarity, and explain why downstream methods need a distance.
  - Explain how Hamming distance and Jaccard distance differ in what they place in the denominator.
  - Define the nucleotide-level, allele-level and gene-level units of difference and explain why they are not interconvertible.
  - Distinguish an independent comparison from a joint comparison, and explain why only the latter gives distances that share a scale.
  - Differentiate a genuinely absent feature from one that could not be called, and explain how conflating the two alters a distance.
  - State which downstream analyses require a per-position matrix.
  - Distinguish an absolute difference count from a relative value, and explain why neither can be interpreted without the size of the compared set.
---

In this lecture, we will explore multiple ways to measure the genetic relatedness of two or more microbial samples. In each case, we will be calculating a genetic **distance** using some feature of the microbial genome (e.g., nucleotides, genes, alleles). While the underlying model is largely the same across these methods, there are important differences in how each one is implemented, and these differences will often determine how the results can be used and interpreted.

Critical questions that we must ask:

1. **What is the genomic unit being compared?**
2. **How was the set of compared features defined?**
3. **How is missing data handled?**
4. **Is the difference expressed as an absolute or a relative value?**

Each of these is a decision about how a distance is calculated, which is why asking how a distance was computed will generally reduce to asking these four questions rather than being a separate question of its own. The importance of each, and how we can answer them, will be covered in more detail throughout this section.

## Similarity and distance

There are two ways to describe how alike two samples are. A **similarity** gets larger as samples become more alike, and a **dissimilarity** gets larger as they become more different.

Average nucleotide identity (ANI) is a familiar similarity. Two identical genomes have an ANI of 100%, and the value falls as they diverge.

Most of what we do with these values afterwards, such as clustering samples, building trees, or applying a threshold, needs a **distance**, and a distance is a dissimilarity: zero when two samples are identical, never negative, and the same in either direction. A similarity can usually be turned into one by subtracting it from its maximum, which is why most similarity measures have a distance counterpart. Converting the number is easy. What it does not fix is whether every pair was measured over the same thing, which is the subject of the rest of this lecture.

### Jaccard index and Jaccard distance

Where no alignment exists, samples can be represented as **sets** of features - k-mers, genes, loci - and compared by set operations. The **Jaccard index** is the size of the intersection of features divided by the size of the union of features. It is a similarity: two identical sets give an index of one.

The **Jaccard distance** is one minus the Jaccard index.

![Jaccard index and distance]({{ '/assets/images/jaccard-distance.svg' | relative_url }})

Because the union is part of the calculation, a Jaccard distance always lies between zero and one. This method is often more efficient than the Hamming distance and is therefore preferred when speed is more important than accuracy.

### Hamming distance

The Hamming distance is the number of positions at which two equal-length series of values differ (e.g., two aligned sequences). It is a dissimilarity to begin with, so there is nothing to convert, and it is the main distance we will use.

![Hamming distance]({{ '/assets/images/hamming-distance.svg' | relative_url }})

This is the measure underlying most of the methods we will cover. For example, a core-SNV distance is a Hamming distance over a core alignment, and an MLST allele profile comparison is a Hamming distance over loci [1]. What changes between them is the unit occupying each position, not the arithmetic.

### Gene presence and absence

A gene presence-absence comparison is a Hamming distance over a binary vector: for each gene, a sample either carries it or it does not, and the distance is the number of genes where two samples disagree.

What changes is what a position means. In an alignment, positions are ordered along the genome, and that order is part of the comparison. In a presence-absence vector each position is a named gene, so the genes can be listed in any order as long as both samples use the same one. This is why gene content can be compared between samples that are too different to align.

### Absolute and relative values

An **absolute** value is the count on its own. A **relative** value divides that count by what was compared.

The Hamming distance and a gene presence-absence count are absolute: three differing positions, or twelve differing genes. Nothing is divided.

The Jaccard index, the Jaccard distance and ANI are relative. Each divides by something, the union in the first two and the shared regions in the third, which is what keeps them between zero and one.

A Hamming distance can also be expressed relatively, by dividing the differing positions by the positions compared. That value is called the **p-distance** [5], and in the example above three differences over twelve positions gives 0.25. It is uncommon in public health comparisons: at outbreak-level diversity the differences are a tiny fraction of the genome, so the counts are easier to read.

### Summary of measures

| Measure | Type | Compared set | Expressed as | Typical use |
| --- | --- | --- | --- | --- |
| Hamming distance | Dissimilarity | Positions compared | An absolute count | Core-SNV distance, allele profiles |
| Gene presence and absence | Dissimilarity | Genes compared | An absolute count | Gene content |
| Jaccard index | Similarity | The union | A relative value, 0 to 1 | Sketch comparison, gene content |
| Jaccard distance | Dissimilarity | The union | A relative value, 0 to 1 | Sketch comparison, gene content |
| ANI | Similarity | Shared regions | A relative value | Species assignment |

> Two values computed over different compared sets are not comparable. Expressing a difference relatively makes the scale explicit but does not make the values comparable, even though both then lie between zero and one.
{: .important}

## Genomic units

The distance metrics we just learned can be applied using multiple genomic units. As you would imagine, the genomic unit selected will greatly impact how the relationships are interpreted.

Throughout this section, the units each method counts are shown as tags, colored by level: {% include tags.html category="unit" ids="substitution,indel,complex,allele,gene" %}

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

## Independent and joint comparisons

When comparing two isolates, we are often only concerned with identifying what is different between the pair being examined. However, as we introduce more samples, we must consider if the distance method used is being applied uniformly across all comparisons. This ultimately comes down to understanding how the "compared features" portion of the distance calculation was defined.

![Independent and joint comparison of three isolates]({{ '/assets/images/independent-vs-joint.svg' | relative_url }})

In an **independent** comparison, each pair is evaluated on its own, and the compared features are whatever that particular pair happens to share. There is no guarantee that what is being compared between any two samples will remain the same, but the content being compared is often maximized, since nothing is set aside on account of a third sample.

In a **joint** comparison, the compared features are established across every sample before any pair is evaluated. This means that all comparisons performed for sample A and B were also performed for sample A and sample C. A core genome alignment is the common example: the core is established across every sample in the run before any pair is counted [3]. Because the content must be present in every sample, it is often considerably less than any individual pair shares, but the distances that result can be interpreted in reference to each other.

### A joint comparison is still examined pairwise

A joint comparison does not produce one value for the whole collection. It produces the same pairwise distances that an independent comparison would, and those distances are still read one pair at a time. What the term describes is when the compared features were settled, not how many samples each distance involves.

Counting SNVs between two isolates in a core genome alignment involves two samples, and so does a Jaccard distance between two k-mer sketches. The difference is that in the first case the positions being counted were fixed by every sample in the run, and in the second they were fixed by the pair alone.

This is also why only a joint comparison allows values to be placed in reference to one another. Every pair has been measured over the same features, so the resulting values can be compared with each other, clustered, and assembled into a matrix in a way that independently defined values cannot.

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

Whether uncalled positions or loci are excluded pairwise or scored as differences affects every value in a distance matrix. Pairwise exclusion means that different pairs are compared over different denominators, which returns us to the question above, since a jointly defined set of features does not by itself guarantee that every pair ends up compared over the same number of them.

> Whether a difference is absolute or relative, it can only be interpreted alongside the size of the compared set. How the difference is expressed changes what the number looks like, not what it depends on.
{: .important}

## Summary

- A similarity grows as samples become more alike and a dissimilarity grows as they differ. Clustering, tree building and thresholds all need a distance, so a similarity such as ANI has to be converted first.
- Every distance is built from two counts, the features that differ and the features compared. Measures differ in which features are compared, and in whether the two counts are divided at all.
- Hamming distance requires alignment and a position-by-position correspondence; the Jaccard distance requires neither, and set-based comparison is generally faster for that reason.
- Nucleotide, allele and gene-content units give different figures for the same isolate pair, and the figures do not convert between one another.
- An independent comparison gives each pair its own denominator; a joint comparison imposes one, which costs features and buys a shared scale.
- Both are examined one pair at a time; what differs is whether the compared features were settled by that pair or by every sample in the run.
- An absent feature and an uncalled feature are not equivalent, and a method that does not distinguish them records as differences what should be recorded as unknown.
- Only a joint comparison yields a per-position matrix, and only that matrix supports substitution models, dating, ancestral reconstruction and resampling-based support.
- The Hamming distance and a gene presence-absence count are absolute, while the Jaccard index, the Jaccard distance and ANI are relative, and none of them can be interpreted without the size of the compared set.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
5. Nei M, Kumar S (2000). *Molecular Evolution and Phylogenetics*. Oxford University Press, New York, p. 33.
</details>
