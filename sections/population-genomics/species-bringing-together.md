---
layout: lecture
section: population-genomics
order: 5
title: Species Delineation and Bringing It Together
description: How genomic species boundaries are drawn and where they fail, and how evolutionary context shapes the interpretation of a SNP distance.
objectives:
  - Describe the biological and computational challenges of delineating microbial species.
  - Recognize the evolutionary assumptions and limitations of genomic epidemiology methods.
  - Connect each evolutionary concept in this section to the analytical methods that use it.
---

## What is a microbial species?

The traditional **biological species concept** defines species as groups that interbreed with each other and not with others. This does not fit microorganisms well, because bacteria reproduce asexually but can also exchange genes across species boundaries through horizontal gene transfer.

Instead, several definitions are used, each emphasizing something different:

- **Phenotypic**: shared observable traits such as morphology and biochemistry.
- **Phylogenetic**: membership in a distinct branch of the tree of life.
- **Ecological**: occupation of a distinct niche.
- **Genome-based**: overall genomic similarity above a threshold.

## Evolutionary boundaries

Species boundaries reflect a balance between genetic divergence, ecological differentiation, selection, and gene exchange. Frequent recombination within a group tends to hold it together, while reduced recombination lets groups drift apart [1]. In some groups these boundaries are clear, whereas in others they are poorly defined and closely related groups blend into one another.

## Genomic approaches

| Method | Common interpretive framework |
|--------|-------------------------------|
| **16S rRNA gene similarity** | About 98.65% as a screening guideline [2] |
| **Average nucleotide identity (ANI)** | About 95–96% for many prokaryotic species [3] |
| **Digital DNA–DNA hybridization (dDDH)** | About 70%, matching the traditional wet-lab DDH cutoff [4] |
| **Core genome phylogeny** | Placement on the tree, and whether the group forms a single branch (is monophyletic) |
| **Alignment fraction** | How much of the genomes was actually included in the comparison |

> **These thresholds are empirical conventions, not universal biological laws.** They work well for many species, but not for all of them.
{: .note}

Species definitions, and how they differ for bacteria, viruses, and fungi, are covered in more depth in [What Is a Species?](../../classification-subtyping/species-concept/), and the methods for identifying species from genomes in [Genome-Based Species Identification](../../classification-subtyping/species-identification/).

## Species complexes and taxonomic ambiguity

In several groups, nomenclature, clinical identification, and evolutionary relationships don't line up:

- ***Escherichia coli* and *Shigella***: separate genera by name, but one species by genome-wide similarity.
- **The *Bacillus cereus* group**, including *B. anthracis*: named as separate species based on disease and virulence plasmids, but very similar genome-wide.
- **The *Klebsiella pneumoniae* species complex**: several distinct species that are often reported as *K. pneumoniae*.
- **The *Enterobacter cloacae* complex**: multiple species and lineages that are hard to separate with routine methods.

On a phylogenetic tree, these groups show up as named "species" that either sit inside one another or split into several deep branches.

## Why species matter for genomic epidemiology

- **An incorrect species call leads to the wrong reference genome**, which affects read mapping and SNP calling.
- **MLST and cgMLST schemes are species-specific.** Applying a scheme to the wrong species, or to a complex it wasn't designed for, gives misleading results.
- **Genes cross species boundaries.** Resistance genes and plasmids can move between species, so the epidemiology of a gene may not follow the epidemiology of any one species.
- **Databases change.** Taxonomic databases vary in quality and are updated over time, and clinical nomenclature can differ from evolutionary nomenclature. Record which database version was used.

> **Accurate taxonomic assignment is foundational to meaningful genomic comparisons.**
{: .important}

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Fraser C, Hanage WP, Spratt BG (2007). Recombination and the nature of bacterial speciation. *Science* 315:476–480. [doi:10.1126/science.1127573](https://doi.org/10.1126/science.1127573)
2. Kim M, Oh HS, Park SC, Chun J (2014). Towards a taxonomic coherence between average nucleotide identity and 16S rRNA gene sequence similarity for species demarcation of prokaryotes. *International Journal of Systematic and Evolutionary Microbiology* 64:346–351. [doi:10.1099/ijs.0.059774-0](https://doi.org/10.1099/ijs.0.059774-0)
3. Jain C, Rodriguez-R LM, Phillippy AM, Konstantinidis KT, Aluru S (2018). High throughput ANI analysis of 90K prokaryotic genomes reveals clear species boundaries. *Nature Communications* 9:5114. [doi:10.1038/s41467-018-07641-9](https://doi.org/10.1038/s41467-018-07641-9)
4. Meier-Kolthoff JP, Auch AF, Klenk HP, Göker M (2013). Genome sequence-based species delimitation with confidence intervals and improved distance functions. *BMC Bioinformatics* 14:60. [doi:10.1186/1471-2105-14-60](https://doi.org/10.1186/1471-2105-14-60)
</details>

## Back to five SNPs

Let's return to the opening question: two isolates from different patients are separated by five SNPs. Each concept in this section adds a question to ask before drawing a conclusion.

| Evolutionary consideration | What to ask |
|----------------------------|-------------|
| **Mutation rate** | How quickly would five differences be expected to arise in this organism? |
| **Recombination** | Do the differences reflect separate mutations, or a single recombination event? |
| **Selection** | Could similar mutations have arisen independently in unrelated isolates? |
| **Genetic diversity** | How unusual is this level of similarity in the background population? |
| **Population structure** | Do both isolates belong to a widespread lineage? |
| **Species delineation** | Are we comparing biologically appropriate genomes, against an appropriate reference? |
| **Within-host diversity** | Does each sequenced isolate represent the population infecting the patient? |

### Three principles to carry forward

1. **Genetic relatedness is not the same as epidemiological relatedness.**
2. **Genomic distance must be interpreted in the evolutionary and population context of the organism.**
3. **No single analytical method captures every dimension of microbial evolution.**

## Where these concepts come up next

| Concept | Methods later in the course |
|---------|-----------------------------|
| Mutation | Reference-based mapping, variant calling, SNP analysis |
| Recombination | Gubbins, ClonalFrameML, recombination masking |
| Genetic diversity | MLST, cgMLST, wgMLST, pangenome analysis |
| Population structure | Phylogenetics, hierarchical clustering, lineage assignment |
| Species delineation | ANI, k-mer classification, genome-based taxonomy |
| Evolutionary rates | Molecular clocks, temporal phylogenetics |
| Horizontal gene transfer | Plasmid analysis, mobile genetic element characterization |
| Transmission and population dynamics | Genomic cluster detection, outbreak investigation, phylodynamics |

## Recommended reading

| Publication | Relevance |
|-------------|-----------|
| Didelot X, Bowden R, Wilson DJ, Peto TEA, Crook DW (2012). Transforming clinical microbiology with bacterial genome sequencing. *Nature Reviews Genetics* 13:601–612. [doi:10.1038/nrg3226](https://doi.org/10.1038/nrg3226) | Foundations of genomic epidemiology |
| Didelot X, Walker AS, Peto TE, Crook DW, Wilson DJ (2016). Within-host evolution of bacterial pathogens. *Nature Reviews Microbiology* 14:150–162. [doi:10.1038/nrmicro.2015.13](https://doi.org/10.1038/nrmicro.2015.13) | Within-host diversity and transmission |
| Fraser C, Hanage WP, Spratt BG (2007). Recombination and the nature of bacterial speciation. *Science* 315:476–480. [doi:10.1126/science.1127573](https://doi.org/10.1126/science.1127573) | Recombination and species boundaries |
| Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93) | Variation in recombination rates |
| Maiden MCJ, *et al.* (1998). Multilocus sequence typing: a portable approach to the identification of clones within populations of pathogenic microorganisms. *PNAS* 95:3140–3145. [doi:10.1073/pnas.95.6.3140](https://doi.org/10.1073/pnas.95.6.3140) | Population structure and molecular typing |
| Tettelin H, *et al.* (2005). Genome analysis of multiple pathogenic isolates of *Streptococcus agalactiae*: implications for the microbial "pan-genome". *PNAS* 102:13950–13955. [doi:10.1073/pnas.0506758102](https://doi.org/10.1073/pnas.0506758102) | Pangenome theory |
| Jain C, Rodriguez-R LM, Phillippy AM, Konstantinidis KT, Aluru S (2018). High throughput ANI analysis of 90K prokaryotic genomes reveals clear species boundaries. *Nature Communications* 9:5114. [doi:10.1038/s41467-018-07641-9](https://doi.org/10.1038/s41467-018-07641-9) | Genome-based species delineation |
| Croucher NJ, Didelot X (2015). The application of genomics to tracing bacterial pathogen transmission. *Current Opinion in Microbiology* 23:62–67. [doi:10.1016/j.mib.2014.11.004](https://doi.org/10.1016/j.mib.2014.11.004) | Applying evolutionary principles to epidemiology |
