---
layout: page
title: Resources
permalink: /resources/
description: Tools, databases, and references used throughout the course.
---

## Tools used in the activities

All activities are optional. Each one starts with the commands to install the tools it needs.

| Tool | Used for | Activity |
|------|----------|----------|
| [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) | Installing the tools into self-contained environments | All activities |
| [NCBI Datasets](https://www.ncbi.nlm.nih.gov/datasets/) | Downloading genomes by accession | All activities |
| [FastANI](https://github.com/ParBLiSS/FastANI) | Average nucleotide identity (ANI) between genomes | [E. coli vs. Shigella]({{ '/sections/classification-subtyping/ecoli-shigella/' | relative_url }}), [Influenza A]({{ '/sections/classification-subtyping/influenza-subtypes/' | relative_url }}) |
| [GAMBIT](https://github.com/gambit-suite/gambit) | Species identification against a curated reference database | [E. coli vs. Shigella]({{ '/sections/classification-subtyping/ecoli-shigella/' | relative_url }}) |
| [ShigaPass](https://github.com/imanyass/ShigaPass) | Distinguishing *Shigella*, enteroinvasive *E. coli*, and other *E. coli*, and predicting *Shigella* serotypes | [E. coli vs. Shigella]({{ '/sections/classification-subtyping/ecoli-shigella/' | relative_url }}) |
| [mlst](https://github.com/tseemann/mlst) | Multilocus sequence typing from assemblies | [MLST vs. Floc]({{ '/sections/classification-subtyping/ecoli-mlst-floc/' | relative_url }}) |
| [Floc](https://github.com/DOH-JDJ0303/floc) | Iterative k-mer clustering for genomic surveillance | [MLST vs. Floc]({{ '/sections/classification-subtyping/ecoli-mlst-floc/' | relative_url }}) |
| [LABEL](https://github.com/CDCgov/label) | Influenza segment, subtype, and clade assignment | [Influenza A]({{ '/sections/classification-subtyping/influenza-subtypes/' | relative_url }}) |
| [MAFFT](https://mafft.cbrc.jp/alignment/software/) | Multiple sequence alignment of genomes or genes | [Measles Genomes]({{ '/sections/genomic-relatedness/measles-distances/' | relative_url }}) |
| [snp-dists](https://github.com/tseemann/snp-dists) | Counting pairwise differences in an alignment | [Measles Genomes]({{ '/sections/genomic-relatedness/measles-distances/' | relative_url }}), [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |
| [Snippy](https://github.com/tseemann/snippy) | Calling core genome variants against a reference | [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |
| [Gubbins](https://github.com/nickjcroucher/gubbins) | Detecting and masking recombinant regions | [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |
| [SNP-sites](https://github.com/sanger-pathogens/snp-sites) | Extracting the variable sites from an alignment | [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |
| [IQ-TREE 2](http://www.iqtree.org/) | Building maximum likelihood trees | [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |
| [ape (R)](https://cran.r-project.org/package=ape) | Comparing trees and measuring branch lengths | [Masked and Unmasked]({{ '/sections/phylogenetic-methods/masked-and-unmasked/' | relative_url }}) |

## Tools for relatedness and tree building

The lectures cover many more tools than the activities use. These pages list each tool alongside the methods it can be used for:

- [Methods for Measuring Relatedness]({{ '/sections/genomic-relatedness/methods-for-relatedness/' | relative_url }}#methods-by-tool): SNP, k-mer, cgMLST and wgMLST, and gene content tools
- [Methods for Building Trees]({{ '/sections/phylogenetic-methods/building-trees/' | relative_url }}#tools): distance-based, parsimony, maximum likelihood, and Bayesian tools

## Databases and nomenclature

- [NCBI Pathogen Detection](https://www.ncbi.nlm.nih.gov/pathogens/): genomic surveillance data and SNP clusters for foodborne and healthcare-associated pathogens
- [PubMLST](https://pubmlst.org/): MLST schemes and allele databases for many species
- [EnteroBase](https://enterobase.warwick.ac.uk/): genomes and typing schemes for *Escherichia*, *Salmonella*, and related genera
- [ICTV](https://ictv.global/): official virus taxonomy

## References

Published sources are listed on the lecture pages that cite them, under **References for this section**. Select the heading to expand the list.

## Getting comfortable with the command line

- [The Unix Shell](https://swcarpentry.github.io/shell-novice/) from Software Carpentry
- [Windows Subsystem for Linux](https://learn.microsoft.com/windows/wsl/install) for running Linux tools on Windows
