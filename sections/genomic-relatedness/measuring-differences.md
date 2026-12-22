---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: "Basic concepts of measuring genomic differences, including common distance calculations, genomic units of comparison, joint vs independent comparisons, and how we handle missing data."
duration: 20 min
objectives:
  - Distinguish between a measure of similarity and dissimilarity
  - Describe the Hamming distance
  - Define common genomic units used to measure differences.
  - Distinguish between independent and joint comparisons
  - Describe approaches for handling missing data
---

In this lecture, we will explore multiple ways to measure the genetic relatedness of two or more microbial samples. In each case, we will be calculating a genetic **distance** using some feature of the microbial genome (e.g., nucleotides, genes, alleles). While these models share many underlying similarities, there are important differences in how each one is implemented, and these differences will often determine how the results can be used and interpreted.

## Distances: Similarity vs dissimilarity, an important difference

The relationship between two or more samples can be expressed as both a **similarity** and a **dissimilarity**. A similarity gets larger as samples become more alike, and a dissimilarity gets larger as they become more different.

Average nucleotide identity (ANI) is a familiar similarity, which measures the percent of nucleotides that are identical between two samples in overlapping regions. As we discussed previously, most bacteria are considered to be within the same species if they share at least 95% ANI. This could also be expressed as a dissimilarity, by switching the focus to the differences. In this case, we could state that two members of the same bacterial species generally differ at no more than 5% of the nucleotides they share.

While this difference in expression seems trivial, it becomes critical for downstream analyses. As we will see in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/), many phylogenetic methods use a dissimilarity as input. Differences also tend to account for only a small fraction of the regions being compared, so focusing on them improves our resolution between closely related organisms.

### Hamming distance

The Hamming distance is a common method for measuring dissimilarity between genomes. It is the number of positions at which two equal-length series of values differ (e.g., two aligned sequences).

![Hamming distance]({{ '/assets/images/hamming-distance.svg' | relative_url }})

This is the measure underlying most of the methods we will cover. For example, a core-SNV distance is calculated over a core alignment, an MLST allele profile over loci [1], and a gene presence-absence comparison over a list of genes, where each sample either carries a gene or it does not. What changes between them is the unit occupying each position.

> Two values computed over different compared sets are not comparable.
{: .important}

## Defining the series

There are many ways to define the series of values used to calculate a Hamming distance. The questions below are a good place to start when trying to understand how a given series was defined:

- **What occupies each position?** A nucleotide, an allele, or a gene.
- **Which features make up the series?** Only what a pair happens to share, or a set fixed across every sample.
- **What happens when a sample has no value at a position?** The series still has to be the same length for both samples.

## Genomic units

The first question is what occupies each position in the series. The same distance can be calculated using several different genomic units.

Throughout this section, the units each method counts are shown as tags, colored by level: {% include tags.html category="unit" ids="substitution,indel,complex,allele,gene" %}

The figure below demonstrates how the choice of genomic unit can impact how similar or disimilar two samples appear.
![The same pair of isolates seen at three genomic units: individual positions at the nucleotide level, whole loci at the allele level, and only the missing gene at the gene-content level]({{ '/assets/images/genomic-units.svg' | relative_url }})

### Nucleotide-level units

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences. This term is often used interchangeably with **single-nucleotide polymorphism (SNP)** in microbial genomics, whereas human genomics requires a SNV to be present in at least 1% of a population before it is called a SNP.
- **Indels** are <u>in</u>sertions or <u>del</u>etions of nucleotides relative to a comparator (e.g., a reference genome or between samples).
- **Complex variants** are a collection of nucleotide differences, including substitutions, insertions, and / or deletions.

### Gene-level units

At the gene level, the unit is simply whether a gene is present or absent in a sample. It is important to note that gene differences and nucleotide differences arise through very different biological mechanisms, which greatly affects how we can interpret them. We will cover this in greater detail in later sections.

### Allele-level units

Allele differences are determined by comparing a predefined set of genes (a scheme) across samples. For each gene, every unique nucleotide sequence is assigned its own allele type, so even a single nucleotide difference results in a different allele type. The combination of allele types across all genes in the scheme defines a sample's sequence type. Samples are then compared by counting the genes at which their allele types differ.


## Independent and joint comparisons

The second question is how the series of features being compared were defined. When comparing two isolates, we are often only concerned with identifying what is different between the pair being examined. However, as we introduce more samples, we must consider if the distance method used is being applied uniformly across all comparisons.

![Independent and joint comparison of three isolates]({{ '/assets/images/independent-vs-joint.svg' | relative_url }})

In an **independent** comparison, the features that are compared is determined independently for each sample pair.

In a **joint** comparison, the features compared are established across every sample before any pair is evaluated. 

Independent comparisons often maximize the number of features compared between two samples, whereas joint comparisons ensure that all comparisons are uniform. This distinction can be critical when interpreting differences using _genomic thresholds_.

## How missing data is handled

So far we have assumed that every feature can be called as either the same or different between two samples. In practice, some features cannot be called at all.

It is important to differentiate between a feature that is truly absent and a feature that we simply could not call. These mean very different things, but are frequently recorded in the same way.

![Two causes of a feature having no value, and how each should be treated]({{ '/assets/images/missing-data-causes.svg' | relative_url }})

> A region of low coverage is not a deletion, and a gene that is not found in an assembly is not necessarily absent from the genome. Automated annotation of prokaryotic genomes is imperfect. Fragmented assemblies, misassembly, contamination and large gene families all generate false negative gene calls, and these errors accumulate as more genomes are added to a collection [4].
{: .important}

### Keeping the series the same length

Whatever the cause, the series still has to be the same length for both samples, so a feature that cannot be called in one of them leaves only three options:

- **Drop the sample.** The series is unchanged for every other sample, but you lose this sample.
- **Drop the feature.** No pair is compared at that position, but the sample is retained.
- **Keep the feature and give the sample a value.** Everything is retained but the values change meaning.

Dropping samples from an analysis can obfuscate important epidemiological relationships and should therefore be avoided, if possible.

Dropping the feature is how a _core_ is built. While this approach ensures we only count true differences, it can also exclude large portions of the genome if low quality samples are included (missing large poritons of the genome) or if sample diversity is too great (too many uncomparable regions). We will learn more about this in [Factors That Impact Genetic Distance](../common-considerations/#sample-diversity).

Assigning missing features a value seems like a reasonable compromise that allows you to keep all samples and all features; however, this approach comes with a risk. It is often difficult to differentiate between regions that are truly missing in a sample veruses ambigous regions that could not be properly defined due to inadequate data. Even samples that are identical can appear very different if consider regions of uncertainty as differences. The figure below demonstrates this futher.

![Ignoring missing data against counting it as differences, and the effect on grouping]({{ '/assets/images/missing-data-bias.svg' | relative_url }})

## Summary

- A similarity increases as samples become more alike and a dissimilarity increases as they differ. Dissimilarity is often more useful when performing high-resolution comparisons.
- How we interpret a genomic distance depends on how we define the features being compared, including the genomic unit (nucleotides, genes, alleles), the comparison method (independent vs joint), and how missing data is handled.
- The biological mechanisms that lead to genomic differences may vary depending on which unit is compared.
- Only joint comparisons can be reliable evaluated across multiple samples.
- Properly handing missing data is critical to avoid missing important epidemiological relationships.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
</details>
