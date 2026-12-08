---
layout: lecture
section: genomic-relatedness
order: 5
title: Confounders and Method Selection
description: The technical factors that alter a genomic distance in the absence of biological difference, and the basis for selecting a method.
duration: 20 min
objectives:
  - Identify the technical confounders affecting all relatedness methods.
  - Explain why a SNV or allele threshold is specific to the analysis that produced it.
  - Select an appropriate method for a stated question and identify its principal limitation.
  - State the minimum information required to report a genomic distance.
---

## Confounders affecting all methods

### Sequencing and assembly quality

Depth, coverage uniformity, callable fraction and contiguity vary between runs and affect every method described in the preceding lecture. This is frequently the largest single source of apparent difference between isolates: two isolates sequenced in separate runs may differ at more positions than two isolates sequenced together, in the absence of any biological difference. Variant-calling accuracy also varies substantially between pipelines applied to the same data [1].

### Masking

Repeats, prophage, mobile elements and recombinant tracts are all candidates for exclusion, and each masking decision alters the resulting distance. No default is neutral, so the masking applied forms part of the result.

### Missing data

Whether uncalled positions or loci are excluded pairwise or scored as differences affects every value in a distance matrix. Pairwise exclusion means different pairs are compared over different denominators, which is defensible but requires statement. The distinction between an absent feature and an uncalled one is covered in [How We Measure Differences](../measuring-differences/).

### Recurrent gain and loss

Mobile elements are acquired and lost independently in separate lineages, so shared gene content does not establish shared ancestry. For distance calculation this means accessory similarity may be convergent rather than inherited. The implications for tree inference are addressed in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).

### Mixed and within-host populations

An isolate is sampled from a population rather than representing a single genotype, as developed in [Genetic Diversity and Population Structure](../../population-genomics/diversity-population-structure/). What is specific to the methods in this section is the dependence on substrate:

- In **read data**, mixed populations are represented as intermediate allele fractions and can be detected.
- In **assemblies**, the consensus corresponds to neither component and the output records no indication that a choice was made.

The same mixed sample therefore produces a detectable signal on one route and an apparently unambiguous result on the other.

### Thresholds

SNV and allele cutoffs are specific to an organism, a scheme and a context. They are calibrated empirically against known epidemiology, and the calibration is specific to the pipeline, reference, masking and core size used to produce it.

> A threshold taken from a published study and applied to a different pipeline, reference and core size is not the same threshold. Because added diversity reduces the core, a cutoff applied to a broader collection is applied to distances computed over less sequence than the calibration assumed.
{: .warning}

Threshold selection for an investigation, and the weighting of genomic against epidemiological evidence, are addressed in [Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

## Method selection

Method selection also entails the substrate and reference decisions covered in [Choosing a Substrate and a Reference](../substrate-and-reference/); the table below states the method only.

| Question | Method | Limitation to state |
|----------|--------|---------------------|
| Transmission or outbreak linkage | Core-genome SNV from reads, recombination masked | Reference-dependent; threshold requires local calibration |
| Cross-laboratory surveillance | cgMLST | Resolution capped by the scheme |
| Population structure within a species | Core-gene alignment | Core threshold must be reported |
| Species assignment, dereplication | ANI or sketch distance | Report alignment fraction; the output is a clustering rather than a phylogeny |
| Mobile element, plasmid or gene-flux analysis | Presence and absence matrix, or a pangenome graph | Analyse as content rather than as a tree |

These methods are complementary rather than mutually exclusive. Many analyses apply a core-based method to recover the vertical signal and a pangenome analysis alongside it to characterise content. The principal interpretive error is treating an accessory-based or k-mer-based dendrogram as an evolutionary tree when it principally reflects mobile element distribution.

## Reporting

The following should accompany any reported distance:

- The method and the unit counted
- The substrate: reads or assemblies
- The reference, where applicable, and the basis for its selection
- The regions masked
- The core definition and the callable fraction in base pairs
- For thresholds, the calibration data and procedure

A SNV count reported without this information cannot be interpreted or compared with any other.

## Summary

- Technical variation, rather than biological difference, is frequently the largest source of apparent divergence.
- Masking and missing-data decisions alter the result and belong in any methods description.
- An isolate represents a population; read data retains evidence of this and assemblies do not.
- Thresholds are local calibrations tied to a core size and a pipeline rather than constants.
- Method selection follows from the question, more than one method is often required, and content-based dendrograms should not be interpreted as phylogenies.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
</details>
