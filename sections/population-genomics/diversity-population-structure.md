---
layout: lecture
section: population-genomics
order: 4
title: Genetic Diversity and Population Structure
description: How genetic diversity is measured, within-host diversity, and why background population structure matters for detecting outbreaks.
objectives:
  - Describe common measures of genetic diversity and what each captures.
  - Explain how population structure influences genomic relatedness.
  - Explain why background diversity is needed to interpret a potential outbreak cluster.
---

## Levels of genetic diversity

Genetic diversity can be described at many levels: individual **nucleotides**, **alleles** of a gene, the **genes** a genome carries, whole **genomes**, **lineages**, and entire **populations**. Different typing and comparison methods look at different levels, which is one reason they can give different answers about the same isolates. Variation in gene content, and the division of a pangenome into core and accessory fractions, is covered in [Pangenome, Core, and Accessory](../pangenome-core-accessory/).

## Measuring genetic diversity

| Metric | What it describes |
|--------|-------------------|
| **SNP distance** | Number of nucleotide differences across comparable genomic positions |
| **Allelic distance** | Number of differing alleles across a defined set of loci (as in MLST and cgMLST) |
| **Nucleotide diversity (π)** | Average number of pairwise nucleotide differences per site in a population |
| **Gene presence/absence** | Variation in which genes are present |
| **Average nucleotide identity (ANI)** | Sequence identity across the regions two genomes share |
| **Haplotype diversity** | How many distinct sequence profiles are present, and how evenly they are distributed |

No single metric is the definitive genetic distance. A SNP distance over the core genome, an allelic distance over a cgMLST scheme, and a difference in gene content can give quite different impressions of the same pair of isolates.

## Within-host diversity

An infection often contains a population of genetically diverse cells rather than a single genotype [1]:

- **Mixed infections** involve more than one distinct strain at once.
- **Within-host diversification** occurs as the pathogen population grows and evolves during infection.
- **Transmission bottlenecks** mean only part of that diversity is passed on to the next host.
- **Consensus sequences** (common for viruses and for sequencing directly from specimens) report the majority base at each position and hide **minority variants**.
- **Sequencing a single colony** captures one genome from a diverse population, which may not represent the strain that was transmitted.

This affects how we read SNP distances. Two isolates from a transmission pair can differ by more SNPs than expected if each was picked from a different part of a diverse population, or by fewer if both came from the same subpopulation.

> **Example:** two isolates can be nearly identical across the core genome but differ substantially in antimicrobial resistance, virulence genes, or plasmid content. Core-genome similarity and accessory-genome similarity are separate questions.
{: .note}

> **Genetic distance depends on which part of the genome is examined and how variation is measured.**
{: .important}

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Didelot X, Walker AS, Peto TE, Crook DW, Wilson DJ (2016). Within-host evolution of bacterial pathogens. *Nature Reviews Microbiology* 14:150–162. [doi:10.1038/nrmicro.2015.13](https://doi.org/10.1038/nrmicro.2015.13)
</details>

## Clonal and recombining populations

Bacterial populations vary in how much recombination shapes them. **Clonality is a continuum, not a yes-or-no category.**

- In **predominantly clonal** populations, variation mostly follows vertical descent. The population is well described by a branching tree, and isolates group into clear lineages.
- In **frequently recombining** populations, genetic exchange blurs those lineages. The history looks more like a network, and different genes can suggest different relationships.

Most species fall somewhere in between, and the balance affects which methods are appropriate.

## How populations are organized

Several terms describe groups within a species:

- **Lineage** and **clade**: groups that share a common ancestor on a phylogeny.
- **Sequence type (ST)**: an MLST allele profile.
- **Clonal complex**: a group of closely related STs.
- **Sublineage**, **ecotype**, and **epidemic clone**: finer or more context-specific groupings.

These represent different biological or operational levels of classification and are **not interchangeable**. An ST is defined by about seven genes, a clade by a phylogeny, and an epidemic clone partly by its epidemiology.

## Forces that shape population structure

- **Geographic separation**, **host specificity**, and **ecological niche** keep populations apart.
- **Selective pressures** such as antibiotic use favor some lineages.
- **Migration and gene flow** mix populations.
- **Founder effects and population expansion** can make a single lineage common in a new place very quickly.

## Linkage disequilibrium and MLST

**Linkage disequilibrium** is the non-random association of alleles at different loci: certain alleles tend to be found together. In a clonal population, alleles are inherited together, so linkage disequilibrium is high. In contrast, recombination shuffles alleles between lineages, which breaks down these associations.

This is the biological basis of **multilocus sequence typing (MLST)** [1]. Because alleles at housekeeping genes tend to travel together in clonal lineages, the combination of alleles at a handful of loci, the sequence type, identifies the lineage an isolate belongs to. MLST is covered in more detail in [Subtyping Below the Species Level](../../classification-subtyping/subtyping/).

## Background diversity and outbreak detection

To judge whether a group of isolates is unusually closely related, you need to know how related isolates *usually* are. Picture three distinct lineages of a species, with a tight cluster of isolates nested inside one of them. Whether that cluster suggests an outbreak depends on how similar other, epidemiologically unrelated isolates in the same lineage are.

Some well-known examples where lineages are widespread:

- ***Acinetobacter baumannii*** international clone 2
- ***Escherichia coli*** ST131
- The global clades of ***Candidozyma* (*Candida*) *auris***
- Persistent and geographically dispersed ***Salmonella*** lineages

Two isolates of *E. coli* ST131 share a successful, globally distributed lineage. That alone says little about whether the patients are epidemiologically linked.

> **Membership in a successful or widespread lineage does not establish recent epidemiological linkage.** Interpreting a cluster requires context: genomes from unrelated cases, from other places, and from other times.
{: .important}

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Maiden MCJ, Bygraves JA, Feil E, *et al.* (1998). Multilocus sequence typing: a portable approach to the identification of clones within populations of pathogenic microorganisms. *PNAS* 95:3140–3145. [doi:10.1073/pnas.95.6.3140](https://doi.org/10.1073/pnas.95.6.3140)
</details>

## Summary

- The pangenome includes a core genome shared by nearly all isolates and an accessory genome that varies; both depend on which isolates were sampled.
- Different diversity measures capture different things, so "genetic distance" always needs a definition.
- Within-host diversity and single-colony sequencing affect the SNP distances we observe.
- Populations range from clonal to highly recombining. Lineage, ST, clonal complex, and clade are not interchangeable.
- Background diversity is essential for deciding whether a cluster is unusual.
