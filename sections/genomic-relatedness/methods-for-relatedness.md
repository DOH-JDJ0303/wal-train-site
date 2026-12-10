---
layout: lecture
section: genomic-relatedness
order: 3
title: Methods for Measuring Relatedness
description: The main relatedness methods grouped by what they compare, each described using the four questions and two considerations from earlier lessons, along with the organisms each is used for in public health surveillance.
duration: 45 min
objectives:
  - Group the main relatedness methods by what each one compares.
  - Answer the four critical questions for each group of methods.
  - Describe how sensitive each method is to diversity and recombination, and whether it starts from reads or assemblies.
  - Identify which methods are used for which organisms in surveillance, and why a method is avoided for others.
  - Explain why allele numbers are labels rather than measures of difference, and why that makes allele-based methods robust to recombination.
---

In [How We Measure Differences](../measuring-differences/), we learned four questions that determine what a distance means. In [Common Considerations](../common-considerations/), we saw how diversity and the choice between reads and assemblies affect every comparison. Here we apply both to the methods most commonly used in public health.

The methods are grouped by what they compare. Methods within a group work the same way and mostly differ in how much of the genome they cover, so once you understand the group, the variations are easy to follow. Each variation is summarized in a card that answers the four questions, describes how the two considerations apply, and lists the organisms it is commonly used for. How these results behave when used to build trees is covered in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Alignment-based comparison

![Whole genome and whole gene alignment compared position by position]({{ '/assets/images/alignment-comparison.svg' | relative_url }})

Alignment-based methods line sequences up and compare them position by position. Because the alignment shows exactly which positions correspond, every type of variant can be counted, including substitutions, insertions, deletions and complex variants.

Whole genome alignment is mostly used for viruses, where genomes are small and line up end to end. The main challenge is usually missing data rather than alignment, since consensus genomes built from amplicon sequencing often have long runs of ambiguous bases where amplicons failed.

> An ambiguous base tells you about the data, not the genome, so it should never be counted as a difference. This is the distinction between absent and missing features from [How We Measure Differences](../measuring-differences/#how-missing-data-is-handled), and viral consensus sequences are where it matters most.
{: .important}

{% include method-tabs.html group="alignment" label="Alignment variations" %}

## SNV analysis

![Core genome, core gene and pangenome SNV differ only in the denominator]({{ '/assets/images/snv-variations.svg' | relative_url }})

A **single-nucleotide variant (SNV)** is any position where a single base differs between two sequences. You will often see the term **single-nucleotide polymorphism (SNP)** used for the same thing. In microbial genomics, the two terms are generally used interchangeably. In human genetics, SNP is usually reserved for variants that are common in a population (typically found in at least 1% of people), while SNV refers to any single-base difference, whether common or rare.

SNV analysis counts these single-base differences and usually sets insertions, deletions and complex variants aside. In this way, an SNV analysis can be thought of as a filtered alignment: the other variant types are still there in the underlying alignment, but only substitutions are counted. The three variations below count differences in exactly the same way and differ only in which part of the genome is compared. This is why their counts can't be swapped for one another.

Recombination is a particular problem here. A single recombination event can replace a region with a divergent copy carrying many differences, and an uncorrected count records each of them as a separate event [2]. Tools such as Gubbins [2] and ClonalFrameML [3] look for regions with unusually dense differences and mask them before counting. They can miss recombination between similar sequences, and masking changes the data used for the analysis, not the organism itself.

> Masking changes both the distances and any tree built from them. The effect on trees is covered in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).
{: .note}

{% include method-tabs.html group="snv" label="SNV variations" %}

## Allele-based typing

![Allele typing compresses any within-locus difference to a single count]({{ '/assets/images/allele-typing.svg' | relative_url }})

Allele-based methods divide the genome into defined loci, give each distinct sequence at a locus its own number, and compare the resulting profiles. A single base difference anywhere in a locus creates a new allele [9].

> Allele numbers are labels, not measures. Alleles 7 and 412 are not more different than alleles 7 and 8. The numbers only reflect the order in which alleles were discovered.
{: .important}

Like an assembly, an allele is a compressed version of the underlying sequence, and that compression is both the weakness and the strength of the method. One difference and fifty differences within a locus both count as a single allele difference, so the method loses resolution as samples diverge. For the same reason, a recombination event that replaces a whole locus also counts as just one difference, which is why allele-based methods hold up well against recombination.

{% include method-tabs.html group="allele" label="Allele scheme variations" %}

These benefits come at a cost. A scheme takes a lot of effort to build and maintain, is only stable once enough diversity has been included [9], can never resolve beyond the loci it contains, and depends on shared infrastructure so that allele numbers mean the same thing in every laboratory [10].

## Gene content

![Gene presence and absence, and the two denominators available]({{ '/assets/images/gene-content.svg' | relative_url }})

Gene content methods record which genes each sample carries and compare those records directly. Rather than measuring how sequences have changed, they measure which genes have been gained or lost, so they tell you about horizontal transfer rather than descent.

{% include method-tabs.html group="content" label="Gene content" %}

Several issues can make gene content misleading:

| Issue | Effect |
|-------|--------|
| **Paralogs** | Gene families are merged or split depending on clustering settings |
| **Assembly completeness** | A gene missed because of a coverage gap or contig break looks the same as a real deletion |
| **Annotation** | Results change with the gene caller and clustering threshold [8] |
| **Linked genes** | A single acquisition event adds many genes at once |
| **Repeated gain and loss** | The same element can appear in lineages that aren't closely related |

Linked genes are the easiest to overlook. A single plasmid can add a hundred or more genes in one event, but a distance counts each of them as a separate difference. For this reason, gene content is best analyzed as a table of what each sample carries rather than reduced to a distance and read as a tree. A tree built from gene content often groups isolates that share a mobile element rather than an ancestor.

## Whole-genome distance estimates

Average nucleotide identity (ANI) and sketch distances reduce each comparison to a single number without keeping any position-by-position information. They are fast and don't need a reference, which makes them well suited to species assignment and screening, but not to relatedness within an outbreak.

The two handle content differently. ANI only averages over the regions two genomes share, so two genomes can differ by a lot of accessory content and still have very high ANI. Sketch distances count unshared content against the pair, so accessory differences can be mistaken for sequence divergence.

{% include method-tabs.html group="estimates" label="Distance estimate variations" %}

## Comparison

The table below summarizes each method using the same questions as the cards above.

| Method | Unit | Compared features | Missing data | Expressed as | Starts from |
|---|---|---|---|---|---|
| Whole genome alignment | Nucleotide, any variant | Aligned positions, joint | Ambiguous bases masked or thresholded | Absolute count, or relative | Assemblies or consensus |
| Whole gene alignment | Nucleotide in a gene | Aligned positions per gene, joint within a gene | Samples without the gene left out | Absolute, per gene or summed | Assemblies |
| Core genome SNV | Nucleotide, substitutions | Core positions, joint | Excluded by the core definition | Absolute count | Reads and a reference |
| Core gene SNV | Nucleotide, coding | Shared genes, joint | Set by the core threshold | Absolute count | Assemblies |
| Pangenome SNV | Nucleotide | Pangenome sites, joint but incomplete | The deciding choice | Absolute count | Assemblies |
| cgMLST | Allele | Scheme loci, joint | Untyped loci, limited per sample | Absolute count of loci | Usually assemblies |
| wgMLST | Allele | Scheme loci, partly independent | Untyped and absent look the same | Absolute count of loci | Usually assemblies |
| Gene presence and absence | Gene, present or absent | All genes or the pair's genes, joint | Invisible | Absolute count, or relative | Assemblies |
| ANI | Nucleotide | Shared regions, independent | Left out of the average | Relative | Assemblies |
| Sketch distance | K-mer | Each pair's k-mers, independent | Counted as difference | Relative | Reads or assemblies |

## Two meanings of "core genome"

The term "core genome" is used for two different things, and they can't be compared directly. They line up with the choice between reads and assemblies.

| Meaning | What it is | Depends on |
|---------|-----------|------------|
| Reference-based, from reads | The part of one reference genome that can be called in every sample | Reference selection, coverage, mapping quality |
| Gene-based, from assemblies | The set of genes or loci shared across samples above a threshold | Annotation, clustering, assembly completeness |

The first is a stretch of sequence that includes the regions between genes, and the second is a set of genes that usually doesn't. Published work often doesn't say which one is meant, so check before comparing results.

## Choosing among them

| Question | Method | Limitation to report |
|----------|--------|----------------------|
| Transmission or outbreak linkage | Core genome SNV from reads, with recombination masked | Depends on the reference; thresholds need local calibration |
| Surveillance across laboratories | cgMLST | Resolution capped by the scheme |
| Population structure within a species | Core gene alignment | Core threshold must be reported |
| Comparison across a lot of diversity | Allele- or gene-based methods, or sketch distances for assignment | Gene order and the regions between genes aren't represented |
| Viral comparison | Whole genome alignment | Ambiguous bases must be treated as missing, not as differences |
| Mobile element, plasmid or gene-flow analysis | Gene presence and absence, or a pangenome graph | Analyze as content rather than as a tree |

These methods work best together. Many analyses use a core-based method to trace descent alongside a gene content analysis to describe what each isolate carries. The most common mistake is reading a tree built from accessory content or k-mers as an evolutionary tree, when it mostly reflects which mobile elements isolates share.

Choosing thresholds for an investigation, and weighing genomic against epidemiological evidence, are covered in [Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

## Summary

- Methods are grouped by what they compare, and the variations within a group mostly differ in how much of the genome they cover.
- Alignment counts every type of variant and suits viral genomes, where ambiguous bases are a bigger problem than alignment itself.
- The three SNV variations count differences the same way and differ only in what is compared, so their counts can't be swapped for one another.
- Recombination inflates SNV counts, so recombined regions are usually masked before counting.
- Allele numbers are labels, and the compression that limits resolution is the same thing that makes allele-based methods robust to recombination.
- Surveillance networks use fixed allele schemes because they give results that can be compared between laboratories.
- Gene content describes what an isolate carries rather than its ancestry, and is best analyzed as content rather than as a distance.
- ANI and sketch distances are fast and reference-free, but are suited to assignment rather than outbreak relatedness.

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
</details>
