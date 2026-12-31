---
layout: lecture
section: classification-subtyping
order: 4
title: Subtyping Below the Species Level
description: Influenza subtypes and genotypes, bacterial MLST, C. auris clades, and k-mer clustering, and why subtyping comes before genome-wide analysis.
duration: 10 min read
objectives:
  - Define a subtype
  - Describe common subtyping methods
  - Explain when scheme-based or general-purpose subtyping methods apply
---

So far in this section, we've looked at what a species is in [What Is a Species?](../species-concept/) and at how one is identified in [Genome-Based Species Identification](../species-identification/). In this lecture, we will go a level finer, to the named groups a species is divided into and the methods used to assign them.

## Why subtype?

Once the species is known, **subtyping** divides it into smaller, named groups using a defined, shared method. Subtyping serves two main purposes.

**1. A consistent way to talk about organisms.** A subtype label, such as *H5N1 clade 2.3.4.4b*, *E. coli ST131*, or *C. auris clade I*, means the same thing in every laboratory that uses the same scheme. It lets public health partners describe and compare organisms at a finer scale than species without sharing and re-analyzing full genomes, and it connects a sample to what is already known about that group.

**2. An initial grouping before genome-wide analysis.** Genome-wide methods such as cgMLST, core-SNP analysis, and phylogenetics work best when the samples being compared are reasonably closely related. Grouping samples by subtype first keeps the genetic distance *within* each analysis group small:

- A **closer reference genome** can be chosen, so more reads map accurately.
- The **shared (core) genome is larger**, so more of each genome contributes to the comparison.
- Samples that are clearly unrelated, such as those from different subtypes, are **separated early** instead of distorting the analysis of the rest.

> Sharing a subtype does **not** mean samples are part of the same outbreak. Subtypes are often common and long-lived. Subtyping narrows down which samples to compare, but genome-wide analysis is still needed to assess relatedness.
{: .important}

## Influenza: subtype, clade, and genotype

Because influenza A is a single, very diverse species, most of the useful classification happens below the species level, in several layers:

| Level | Based on | Example |
|-------|----------|---------|
| **Subtype** | Hemagglutinin (HA) and neuraminidase (NA) genes | H5N1, H3N2 |
| **Clade** | HA gene sequence, following an agreed nomenclature | H5 clade 2.3.4.4b |
| **Genotype** | The combination of lineages across all eight gene segments | B3.13, D1.1 |

**LABEL** (Lineage Assignment By Extended Learning), from CDC's Influenza Division (the team that also develops the IRMA assembler), assigns HA sequences to clades [1]. It uses statistical models of sequence profiles (profile hidden Markov models) trained on reference sequences. Modules are available for H5 clades following the WHO/WOAH/FAO H5 nomenclature.

**GenoFLU**, developed by the USDA, assigns genotypes to H5N1 clade 2.3.4.4b viruses from North America [2]. It compares each of the eight segments to a set of reference segment types, then matches the full combination of segment types to a table of named genotypes. Because influenza segments can reassort, the genotype captures history that the HA clade alone cannot. For example, genotypes B3.13 and D1.1 were both associated with infections in U.S. dairy cattle but differ in which of their segments came from North American influenza lineages.

## Bacteria: multilocus sequence typing (MLST)

**MLST** characterizes a bacterial isolate by the sequences of a small set of housekeeping genes, usually **seven** [3]. Each distinct sequence of a gene is given an allele number, and the combination of seven allele numbers defines a **sequence type (ST)**.

```text
Gene:     adk  fumC  gyrB  icd  mdh  purA  recA
Allele:    53    40    47   13   36    28    29    →  ST131
```

Schemes and allele definitions are maintained in public databases such as PubMLST [4], and many species have their own scheme.

The **`mlst`** tool [5] scans an assembled genome against the available schemes, detects the right scheme automatically, and reports the allele numbers and sequence type. It flags new or partial alleles, which usually need follow-up.

MLST is fast, widely used, and easy to communicate, but seven genes give limited resolution. Isolates with the same ST can be quite distant across the rest of the genome. Finer resolution comes from core genome MLST (cgMLST) and SNP-based methods, covered in the next course.

## Fungi: *Candida auris* clades

*Candida auris* (recently renamed *Candidozyma auris*) is divided into **clades** (six have been described) that are strongly associated with geography [6–8]. Isolates from different clades differ by tens of thousands of SNPs, whereas isolates within an outbreak typically differ by only a handful. This makes the clade both a useful epidemiological label and a natural first grouping step: genome-wide comparisons are usually performed within a clade, against a reference from the same clade.

**AuriClass** [9] predicts the *C. auris* clade from either sequencing reads or an assembly by computing Mash distances to a set of reference genomes from each clade. It runs in seconds to minutes and reports the clade prediction, the closest reference, and quality checks.

## General-purpose clustering with k-mers

The methods above all rely on an **organism-specific scheme**: a set of MLST genes, an agreed clade nomenclature, or a curated reference set. Many organisms have no such scheme, and some schemes are too coarse to be useful. A general alternative is to **cluster genomes directly by k-mer distance**, using the same kind of fast genome comparison described for species identification, but applied *within* a species.

The basic approach is:

1. **Sketch** each genome (reduce it to a sample of its k-mers).
2. **Calculate pairwise distances** between genomes from their shared k-mers.
3. **Group genomes** that fall within a chosen distance threshold of one another.

Because these methods need no scheme or curated catalog, they work for any organism with genome sequences, and a new genome can be placed into a group as soon as it is sequenced, without waiting for anyone to assign it a name.

| Tool | How it measures distance | Clustering and naming |
|------|--------------------------|-----------------------|
| **Mash** [10] | MinHash sketches; Mash distance approximates 1 − ANI | Distances only. Clusters are formed by applying a threshold yourself, or visualized as a quick tree (for example with Mashtree [11]) |
| **PopPUNK** [12] | Compares k-mers at several lengths to separate differences in **shared (core) sequence** from differences in **gene content (accessory genome)** | Defines clusters (strains) automatically from the distance distribution; new genomes can be assigned to an existing database without re-running everything |
| **Floc** [13] | Sourmash k-mer sketches and containment | Iterative clustering for routine surveillance: new assemblies join existing clusters or start new ones, using a distance threshold (0.03 by default) |

**PopPUNK** is especially useful for bacteria with a large accessory genome, where two strains may share almost identical core sequence but carry different genes. PopPUNK databases can be shared, so different laboratories can assign genomes to the same named clusters. For example, the Global Pneumococcal Sequence Clusters (GPSCs) are an international PopPUNK-based naming system for *Streptococcus pneumoniae* lineages [14].

**Floc** (from the NW-PaGe group) is built for routine, ongoing surveillance. Each new batch of genomes is compared with the stored k-mer sketches from previous batches and placed into an existing cluster or a new one. It accepts assemblies, reads, or sourmash signatures, and can produce a quick tree or ordination plot of each run.

### Things to watch for

- **Thresholds are choices.** A distance cutoff that separates meaningful groups in one species may lump or split another. Thresholds should be set per organism and checked against known epidemiology or established typing.
- **Cluster stability matters.** When clusters are rebuilt from scratch each time, adding new genomes can merge two clusters or reshuffle cluster numbers. Tools that **assign new genomes to existing clusters** (as PopPUNK and Floc do) keep names stable, which is essential for surveillance.
- **Chaining.** If a cluster grows by linking each new genome to its nearest neighbor, a series of small steps can join genomes that are quite distant from one another. Check the spread of distances within a cluster, not only whether a genome joined it.
- **Clusters are local labels.** A cluster number from one laboratory's database is not meaningful elsewhere unless the database is shared, unlike an MLST sequence type or a published clade name.
- **K-mer clusters are a grouping step, not a relatedness call.** They narrow down which genomes to compare. Methods such as core-SNP analysis, cgMLST, or split k-mer analysis (SKA) [15] are then used to measure relatedness at outbreak resolution.

The table below collects the subtyping levels covered in this lecture, with the tools commonly used for each.

| Organism | Subtyping level | Example tools |
|----------|-----------------|---------------|
| Influenza A | Subtype, HA clade, genotype | LABEL, GenoFLU |
| Bacteria | Sequence type (ST) | `mlst` |
| *C. auris* | Clade | AuriClass |
| Any organism | K-mer distance clusters | Mash, PopPUNK, Floc |

## Summary

- Species identification tells you which subtyping scheme applies.
- Subtyping gives a shared language for describing organisms below the species level.
- K-mer clustering offers scheme-free grouping for any organism, but thresholds and cluster names need care.
- Subtyping groups closely related samples so that genome-wide analysis compares like with like.
- The same subtype is not evidence of an outbreak on its own; that requires the higher-resolution methods in the next course.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Shepard SS, Davis CT, Bahl J, *et al.* (2014). LABEL: fast and accurate lineage assignment with assessment of H5N1 and H9N2 influenza A hemagglutinins. *PLoS ONE* 9:e86921. [doi:10.1371/journal.pone.0086921](https://doi.org/10.1371/journal.pone.0086921)
2. GenoFLU. U.S. Department of Agriculture, Animal and Plant Health Inspection Service. [github.com/USDA-VS/GenoFLU](https://github.com/USDA-VS/GenoFLU)
3. Maiden MCJ, Bygraves JA, Feil E, *et al.* (1998). Multilocus sequence typing: a portable approach to the identification of clones within populations of pathogenic microorganisms. *PNAS* 95:3140–3145. [doi:10.1073/pnas.95.6.3140](https://doi.org/10.1073/pnas.95.6.3140)
4. Jolley KA, Bray JE, Maiden MCJ (2018). Open-access bacterial population genomics: BIGSdb software, the PubMLST.org website and their applications. *Wellcome Open Research* 3:124. [doi:10.12688/wellcomeopenres.14826.1](https://doi.org/10.12688/wellcomeopenres.14826.1)
5. Seemann T. mlst. [github.com/tseemann/mlst](https://github.com/tseemann/mlst)
6. Lockhart SR, Etienne KA, Vallabhaneni S, *et al.* (2017). Simultaneous emergence of multidrug-resistant *Candida auris* on 3 continents confirmed by whole-genome sequencing and epidemiological analyses. *Clinical Infectious Diseases* 64:134–140. [doi:10.1093/cid/ciw691](https://doi.org/10.1093/cid/ciw691)
7. Chow NA, de Groot T, Badali H, *et al.* (2019). Potential fifth clade of *Candida auris*, Iran, 2018. *Emerging Infectious Diseases* 25:1780–1781. [doi:10.3201/eid2509.190686](https://doi.org/10.3201/eid2509.190686)
8. Suphavilai C, Ko KKK, Lim KM, *et al.* (2024). Detection and characterisation of a sixth *Candida auris* clade in Singapore: a genomic and phenotypic study. *The Lancet Microbe* 5:100878. [doi:10.1016/S2666-5247(24)00101-0](https://doi.org/10.1016/S2666-5247(24)00101-0)
9. AuriClass. National Institute for Public Health and the Environment (RIVM), the Netherlands. [github.com/RIVM-bioinformatics/auriclass](https://github.com/RIVM-bioinformatics/auriclass)
10. Ondov BD, Treangen TJ, Melsted P, *et al.* (2016). Mash: fast genome and metagenome distance estimation using MinHash. *Genome Biology* 17:132. [doi:10.1186/s13059-016-0997-x](https://doi.org/10.1186/s13059-016-0997-x)
11. Katz LS, Griswold T, Morrison SS, *et al.* (2019). Mashtree: a rapid comparison of whole genome sequence files. *Journal of Open Source Software* 4:1762. [doi:10.21105/joss.01762](https://doi.org/10.21105/joss.01762)
12. Lees JA, Harris SR, Tonkin-Hill G, *et al.* (2019). Fast and flexible bacterial genomic epidemiology with PopPUNK. *Genome Research* 29:304–316. [doi:10.1101/gr.241455.118](https://doi.org/10.1101/gr.241455.118)
13. Floc. Washington State Department of Health. [github.com/DOH-JDJ0303/floc](https://github.com/DOH-JDJ0303/floc)
14. Gladstone RA, Lo SW, Lees JA, *et al.* (2019). International genomic definition of pneumococcal lineages, to contextualise disease, antibiotic resistance and vaccine impact. *EBioMedicine* 43:338–346. [doi:10.1016/j.ebiom.2019.04.021](https://doi.org/10.1016/j.ebiom.2019.04.021)
15. Derelle R, von Wachsmann J, Mäklin T, *et al.* (2024). Seamless, rapid, and accurate analyses of outbreak genomic data using split k-mer analysis. *Genome Research* 34:1661–1673. [doi:10.1101/gr.279449.124](https://doi.org/10.1101/gr.279449.124)
</details>
