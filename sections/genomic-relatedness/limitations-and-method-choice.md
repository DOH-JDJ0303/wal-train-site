---
layout: lecture
section: genomic-relatedness
order: 5
title: Confounders and Choosing a Method
description: The technical factors that move a distance without any change in biology, and how to pick a method for the question in front of you.
duration: 20 min
objectives:
  - List the technical confounders that affect every relatedness method.
  - Explain why a SNP or allele threshold is tied to the analysis that produced it.
  - Select an appropriate method for a given question and state its caveat.
  - State the minimum that should be reported alongside a genomic distance.
---

## Confounders that affect every method

### Sequence and assembly quality

Depth, coverage uniformity, callable fraction, and contiguity vary between runs and act directly on every method in the previous lecture. In practice this is the **largest single driver of apparent differences** between isolates. Two isolates sequenced in different runs can differ by more positions than two isolates sequenced together, with no biological difference between them.

### Masking decisions

Repeats, prophage, MGEs, recombinant tracts: each masking choice changes the distance. There is no neutral default, so the masking has to be reported as part of the result.

### Missing data policy

Whether uncalled positions or loci are dropped pairwise or scored as differences changes every number in the matrix. Pairwise deletion means different pairs are compared over different denominators, which is defensible but has to be stated.

### Repeated gain and loss

Mobile elements are acquired and lost independently in different lineages, so identical gene content does not imply shared ancestry. For distance purposes this means accessory-based similarity can be convergent rather than inherited. The consequences for tree inference are covered in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).

### Mixed and within-host populations

A sample is a population rather than a single genome, a point developed in [Genetic Diversity and Population Structure](../../population-genomics/diversity-population-structure/). What is specific to the methods in this section is how the substrate handles it:

- With **read data**, mixed populations appear as intermediate allele fractions and can be detected and flagged.
- With **assemblies**, the consensus silently belongs to neither component and nothing in the output records that a choice was made.

So the same mixed sample produces a visible warning on one route and a clean, confident, wrong answer on the other.

### Thresholds

SNV and allele cutoffs are organism-specific, scheme-specific, and context-specific. They are empirical calibrations against known epidemiology, and they are tied to the analysis that produced them: the pipeline, the reference, the masking, and the core size.

> A threshold borrowed from a published study, applied to a different pipeline, reference, and core size, is not the same threshold. Because added diversity shrinks the core, the same cutoff applied to a broader sample set makes isolates look closer than the original calibration intended.
{: .warning}

How to choose a threshold for an investigation, and how to weigh it against background diversity and epidemiological evidence, belongs to [Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

## Choosing a method

| Question | Method | Caveat to state |
|----------|--------|-----------------|
| Transmission or outbreak linkage | Core-genome SNV from reads, recombination masked | Reference-dependent; threshold needs local calibration |
| Cross-laboratory surveillance | cgMLST | Resolution capped by the scheme |
| Population structure within a species | Core-gene alignment | Core threshold must be reported |
| Species identification, dereplication | ANI or sketch distance | Report alignment fraction; this is a clustering, not a phylogeny |
| MGE, plasmid, or gene-flux biology | Presence/absence matrix, or a pangenome graph | Analyze as content, not as a tree |

In practice these are complementary rather than competing. Many analyses run a core-based method for the vertical signal and a pangenome analysis alongside it for content. The common error is reading an accessory-based or k-mer-based dendrogram as an evolutionary tree when it is largely tracking mobile element content.

## What to report

Alongside any distance:

- The method and the unit it counts
- The substrate: reads or assemblies
- The reference, where one was used, and why it was chosen
- What was masked
- The core definition and the callable fraction in base pairs
- For thresholds, how they were calibrated and on what data

A bare SNV count is uninterpretable without these. It is also, unfortunately, the number most likely to be quoted back in a meeting.

## Summary

- Technical variation, not biology, is usually the largest source of apparent differences.
- Every masking and missing-data decision changes the result and belongs in the methods.
- Reads reveal mixed populations; assemblies hide them behind a confident consensus.
- Thresholds are local calibrations tied to a core size and a pipeline, not constants.
- Pick the method from the question, run more than one when the question has more than one part, and never read a content-based dendrogram as a phylogeny.
