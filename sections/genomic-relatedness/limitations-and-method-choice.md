---
layout: lecture
section: genomic-relatedness
order: 5
title: Confounders and Choosing a Method
description: The technical factors that move a distance without any change in biology, and how to pick a method for the question in front of you.
duration: 25 min
objectives:
  - List the cross-cutting confounders that affect every relatedness method.
  - Explain why a sample is a population rather than a single genome.
  - Explain why SNP and allele thresholds do not transfer between studies.
  - Select an appropriate method for a given question and state its caveat.
---

## Confounders that affect every method

### Sequence and assembly quality

Depth, coverage uniformity, callable fraction, and contiguity vary between runs and act directly on every method in the previous lecture. In practice this is the **largest single driver of apparent differences** between isolates. Two isolates sequenced in different runs can differ by more positions than two isolates sequenced together, with no biological difference between them.

### Masking decisions

Repeats, prophage, MGEs, recombinant tracts: each masking choice changes the distance. There is no neutral default, so the masking has to be reported as part of the result.

### Homoplasy

Convergent substitution and repeated gain or loss of the same element put identical states in unrelated lineages. Phylogenetic methods will interpret those as shared ancestry unless something stops them.

### Missing data policy

Whether uncalled positions or loci are dropped pairwise or scored as differences changes every number in the matrix. Pairwise deletion means different pairs are compared over different denominators, which is defensible but has to be stated.

### Within-host diversity

A sample is a population, not a genome. Mixed infections, co-infections, and within-host variants break the assumption that one sequence represents one isolate.

- With read data, these appear as intermediate allele fractions and can be detected.
- With assemblies, the consensus silently belongs to neither component.

This matters most for chronic infections and for organisms where mixed carriage is common.

### Thresholds

SNV and allele cutoffs are organism-specific, scheme-specific, and context-specific. They are calibrated empirically against known epidemiology and **do not transfer between studies**, between organisms, or between pipelines.

> A threshold borrowed from a published study, applied to a different pipeline, reference, and core size, is not the same threshold.
{: .warning}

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
- A sample is a population; assemblies hide that and reads reveal it.
- Thresholds are local calibrations, not constants.
- Pick the method from the question, run more than one when the question has more than one part, and never read a content-based dendrogram as a phylogeny.
