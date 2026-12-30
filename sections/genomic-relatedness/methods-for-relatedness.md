---
layout: lecture
section: genomic-relatedness
order: 4
title: Methods for Measuring Relatedness
description: A flowchart of the main relatedness methods, showing the routes that build each one, with the details of each route and the organisms each method is used for in public health surveillance.
duration: 20 min read
objectives:
  - Trace each relatedness method back to its input, comparison, scope, and genomic unit.
  - Recognize when different methods come from the same alignment, and when the same method can be reached by different routes.
  - Identify which methods are usually joint comparisons and which are only possible as independent comparisons.
  - Describe how sensitive each method is to diversity, including diversity introduced by recombination.
  - Identify which methods are used for which organisms in surveillance.
---

So far in this section, we've looked at how differences are measured in [How We Measure Differences](../measuring-differences/), and at how diversity and the choice between reads and assemblies affect every comparison in [Factors That Impact Genetic Distance](../common-considerations/). Now we will explore how these concepts apply to common methods used to perform high-resolution genomic comparisons in public health. 

Use the flowchart and table below to explore the different methods with those concepts in mind. For each method, think about what it counts, whether its comparisons are joint or independent, how it handles missing data, and how well it holds up as samples become more diverse.

## How each method is built

Read the chart from left to right: every method starts from reads or assemblies, compares samples by alignment or by k-mers, looks at either the whole genome or only the coding regions, and counts a particular genomic unit. Hover over each method to see the combination of approaches commonly used. Select a method to jump to its details below, and use **Clear selection** to start over.
{: .section-subtext}

{% include tag-legend.html categories="compared,diversity" %}

{% include method-flow.html %}

> All of these methods can be performed using independent comparisons, but only pangenome SNV and wgMLST require them. These two methods include sites or loci that are only present in some samples, so what is compared differs from pair to pair. The other methods are shown as joint because that is how they are most commonly performed.
{: .note}

## Methods side by side

Each row summarizes one method using the same icons as the method cards, so you can compare methods at a glance. Select a method's name to jump to its card.
{: .section-subtext}

{% include method-table.html %}

> You may also come across average nucleotide identity (ANI) and sketch distances, such as those from Mash [7]. These reduce each comparison to a single number and are useful for species identification and screening, but they don't have enough resolution for population-level investigations, so they aren't covered here. ANI is covered in [Genome-Based Species Identification](../../classification-subtyping/species-identification/).
{: .note}

## Methods by tool

Every tool named on the cards below, with the methods it can be used for.
{: .section-subtext}

{% include tool-table.html methods="methods" %}

## Methods

{% include method-cards.html %}

## Summary

- Every method is a route from an input, through a comparison and a scope, to a genomic unit.
- The same method can often be reached by more than one route, and each route brings its own caveats.
- Core genome SNV, core gene SNV and gene presence and absence can come from the same alignments, keeping different parts of them.
- Comparing the core is usually a joint comparison, whereas pangenome SNV and wgMLST require independent comparisons because each pair is usually only compared at the sites or loci both samples have.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
3. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
4. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
5. Kille B, Nute MG, Huang V, *et al.* (2024). Parsnp 2.0: scalable core-genome alignment for massive microbial datasets. *Bioinformatics* 40:btae311. [doi:10.1093/bioinformatics/btae311](https://doi.org/10.1093/bioinformatics/btae311)
6. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
7. Ondov BD, Treangen TJ, Melsted P, *et al.* (2016). Mash: fast genome and metagenome distance estimation using MinHash. *Genome Biology* 17:132. [doi:10.1186/s13059-016-0997-x](https://doi.org/10.1186/s13059-016-0997-x)
8. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
9. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
10. Mamede R, Vila-Cerqueira P, Silva M, Carriço JA, Ramirez M (2021). Chewie Nomenclature Server (chewie-NS): a deployable nomenclature server for easy sharing of core and whole genome MLST schemas. *Nucleic Acids Research* 49:D660–D666. [doi:10.1093/nar/gkaa889](https://doi.org/10.1093/nar/gkaa889)
11. Nadon C, Van Walle I, Gerner-Smidt P, *et al.* (2017). PulseNet International: Vision for the implementation of whole genome sequencing (WGS) for global food-borne disease surveillance. *Eurosurveillance* 22:30544. [doi:10.2807/1560-7917.ES.2017.22.23.30544](https://doi.org/10.2807/1560-7917.ES.2017.22.23.30544)
12. Kohl TA, Diel R, Harmsen D, *et al.* (2014). Whole-genome-based *Mycobacterium tuberculosis* surveillance: a standardized, portable, and expandable approach. *Journal of Clinical Microbiology* 52:2479–2486. [doi:10.1128/JCM.00567-14](https://doi.org/10.1128/JCM.00567-14)
13. Harrison OB, Cehovin A, Skett J, *et al.* (2020). *Neisseria gonorrhoeae* population genomics: use of the gonococcal core genome to improve surveillance of antimicrobial resistance. *The Journal of Infectious Diseases* 222:1816–1825. [doi:10.1093/infdis/jiaa002](https://doi.org/10.1093/infdis/jiaa002)
14. McDonald SM, Nelson MI, Turner PE, Patton JT (2016). Reassortment in segmented RNA viruses: mechanisms and outcomes. *Nature Reviews Microbiology* 14:448–460. [doi:10.1038/nrmicro.2016.46](https://doi.org/10.1038/nrmicro.2016.46)
15. Derelle R, von Wachsmann J, Mäklin T, *et al.* (2024). Seamless, rapid, and accurate analyses of outbreak genomic data using split k-mer analysis. *Genome Research* 34:1661–1673. [doi:10.1101/gr.279449.124](https://doi.org/10.1101/gr.279449.124)
</details>
