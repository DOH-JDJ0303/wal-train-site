---
layout: lecture
section: genomic-relatedness
order: 3
title: Methods for Measuring Relatedness
description: The principal relatedness methods grouped by what they compare, each answered against the four questions, together with the organisms each is used for in public health surveillance.
duration: 45 min
objectives:
  - Group the principal relatedness methods by what each one places in the denominator.
  - Answer the four critical questions for each group of methods.
  - State whether a given method is sensitive to diversity and to recombination, and why.
  - Identify which methods are used for which organisms in surveillance, and the reasons a method is avoided for others.
  - Explain why allele identifiers are nominal rather than ordinal, and why that compression confers robustness to recombination.
---

The methods below are grouped by what they compare rather than listed individually. Methods within a group share a principle of comparison and differ mainly in scope, so a reader who understands the principle can usually work out the variations. Each group is then answered against the four questions raised in [How We Measure Differences](../measuring-differences/), rated against the considerations set out in [Common Considerations](../common-considerations/), and closed with the organisms it is commonly applied to in public health surveillance. The behaviour of these outputs once they are used to infer trees is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Alignment-based comparison

![Whole genome and whole gene alignment compared position by position]({{ '/assets/images/alignment-comparison.svg' | relative_url }})

Alignment-based methods line sequences up and compare them position by position. Because the alignment itself carries the correspondence between samples, every class of variant is available to count: substitutions, insertions, deletions and complex variants alike.

Whole genome alignment is used primarily for viral comparisons, where genomes are small, largely colinear, and effectively all core, so there is no accessory content to exclude before comparing. The practical constraint is rarely alignment and almost always missing data, since consensus genomes assembled from amplicon schemes frequently carry long runs of ambiguity where amplicons failed.

> An ambiguous base is a statement about the data, not about the genome, and should not be counted as a difference. This is the distinction drawn in [How We Measure Differences](../measuring-differences/), and viral consensus sequences are where it most often decides the answer.
{: .important}

{% include method-tabs.html group="alignment" label="Alignment variations" %}

## SNV analysis

![Core genome, core gene and pangenome SNV differ only in the denominator]({{ '/assets/images/snv-variations.svg' | relative_url }})

SNV analysis counts nucleotide differences, conventionally substitutions alone. The three variations below share the arithmetic entirely and differ in which part of the genome forms the denominator, which is why their counts are not interchangeable.

Core-SNV analysis is generally reference-mapped, so the core is the jointly callable fraction of the reference and depends on reference selection and coverage [1]. Reference-free alignment tools such as Parsnp [4,5] and PanGraph [6] instead retain a per-position matrix without one, so reference independence does not by itself imply reduced resolution.

**Recombinant tracts inflate the count.** A single recombination event may replace a segment with a divergent homologue carrying many differences, which an uncorrected count records as many independent events [2]. Pipelines therefore detect and mask recombinant regions using Gubbins [2] or ClonalFrameML [3] before counting. These methods identify regions of elevated SNV density and exclude them; they do not remove the effects of recombination from the organism, and they have limited power where donor and recipient sequences are similar.

> Masking alters both the distances and any tree inferred from them. The effect on topology is addressed in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).
{: .note}

{% include method-tabs.html group="snv" label="SNV variations" %}

## Allele-based typing

![Allele typing compresses any within-locus difference to a single count]({{ '/assets/images/allele-typing.svg' | relative_url }})

Allele-based methods divide the genome into defined loci, assign each distinct sequence at a locus its own identifier, and compare the resulting profiles. An allele is a distinct sequence variant, so a single nucleotide difference anywhere within a locus defines a new allele [9].

> Allele identifiers are nominal rather than ordinal. Identifiers 7 and 412 convey no information about the divergence between them; numbering reflects order of discovery.
{: .important}

**Compression is both the limitation and the advantage.** One difference and fifty differences within a locus are both recorded as a single allele difference, so the measure is non-linear in divergence and saturates. A recombination event replacing an entire locus is likewise recorded as one difference, which is the basis of the method's relative robustness to recombination.

{% include method-tabs.html group="allele" label="Allele scheme variations" %}

The practical costs are the mirror image of the benefits. A scheme requires substantial effort to define and curate, is considered stable only once sufficient diversity has been analysed [9], caps resolution at the loci it contains, and requires shared infrastructure so that allele definitions mean the same thing in every laboratory [10].

## Gene content

![Gene presence and absence, and the two denominators available]({{ '/assets/images/gene-content.svg' | relative_url }})

Gene content methods record which genes a sample carries and compare those records directly.

- **What is counted.** Genes present in one sample and absent in the other, over either every gene in the set or the union of genes the pair carries. Dividing by the whole set and dividing by the union are the two relative forms available, and the choice matters more here than elsewhere, because most genes are absent from most genomes. Dividing by the whole set makes the value depend on how many samples are in the collection; dividing by the union does not.
- **Genomic unit.** The gene cluster, recorded as present or absent. Cluster boundaries are set by the clustering identity threshold, so the unit itself is a parameter.
- **Independent or joint.** Joint, since every sample is scored against the same gene set, but the set is derived from the collection rather than fixed in advance, so values are not portable between runs.
- **Missing data.** Invisible, because absence is recorded as a value rather than as a gap. A gene genuinely not present and a gene missed through a contig break are both a zero, and nothing downstream can separate them.
- **Expressed as.** An absolute count of differing genes, or relatively over either denominator. Which denominator was used should be stated, since the two give different values for the same pair.
- **Sensitivity to diversity.** Tolerant of sequence divergence, since only presence is recorded rather than sequence, but the gene set itself grows as diversity increases, which changes the denominator between runs.
- **Sensitivity to recombination.** Records its product rather than being confounded by it. Gain and loss is what the method measures, so the result reflects horizontal transfer directly and should be read as content rather than as ancestry.

This is not a measure of evolutionary divergence. There is no time dimension and no substitution process.

| Failure mode | Effect |
|--------------|--------|
| **Paralogy** | Gene families merge or split according to clustering parameters |
| **Assembly completeness** | A locus missed through a coverage gap or contig break is scored identically to a deletion |
| **Annotation dependence** | Results shift with the gene caller and the clustering identity threshold [8] |
| **Non-independence** | A single acquisition event introduces many correlated locus differences |
| **Recurrent gain and loss** | The same element is present in lineages not sharing recent ancestry |

Non-independence is the most consequential and the most often overlooked. Counting loci rather than events overstates divergence, since a single plasmid acquisition may contribute on the order of a hundred locus differences, which a distance treats as a hundred independent observations.

### Where this is used

Gene content is used to characterise what an isolate carries rather than who it is related to: antimicrobial resistance determinants, virulence factors, plasmid and mobile element content. It is informative across essentially all bacterial species, and it is the appropriate method whenever the question is about capability rather than ancestry.

It should be analysed as a matrix in its own right rather than reduced to a distance and read as a phylogeny. A dendrogram derived from gene content describes the distribution of that content, which in species with substantial mobile element traffic may group isolates that share an element rather than an ancestor.

## Whole-genome distance estimates

Average nucleotide identity and sketch distances reduce a comparison to a single number without retaining per-position information. They are reference-free, fast, and suited to assignment and dereplication rather than to relatedness within an outbreak.

ANI is used primarily for species-level assignment, addressed in [Genome-Based Species Identification](../../classification-subtyping/species-identification/). It is computed over the alignable fraction only, so query fragments with no homologue in the reference are excluded from the average rather than scored as differences. Two genomes may therefore differ by a substantial quantity of accessory sequence while retaining very high ANI.

> ANI measures sequence divergence within shared regions and does not describe gene content. Content is reflected in the alignment fraction, which is reported separately and frequently omitted. Both values should be reported together.
{: .important}

Both are sensitive to diversity in a way that is easy to miss, since ANI is averaged over the alignable fraction and that fraction contracts as divergence increases, so the average is taken over progressively less sequence. Neither separates recombined sequence from vertically inherited sequence, and neither offers a correction for it.

Jaccard-based sketch distances behave differently from ANI, because unshared k-mers enter the denominator and gene content therefore affects the distance. Mash converts the Jaccard index to an estimated mutation rate under a model that assumes comparable content [7], so accessory variation inflates the estimate and may be read as divergence.

## Comparison

Methods are rows so that the table extends as methods are added. The columns follow the questions from [How We Measure Differences](../measuring-differences/), with the compared-features question split into what is compared and whether that set was defined independently or jointly.

| Method | Unit | Compared over | Independent or joint | Missing data | Expressed as |
|---|---|---|---|---|---|
| Whole genome alignment | Nucleotide, any variant | Aligned positions | Joint, usually complete | Ambiguity codes, masked or thresholded | Absolute count, or relative |
| Whole gene alignment | Nucleotide in a locus | Aligned positions per locus | Joint within a locus | Non-carriers absent from the alignment | Absolute, per locus or summed |
| Core genome SNV | Nucleotide, substitutions | Core positions | Joint, core set by the run | Excluded by the core definition | Absolute count |
| Core gene SNV | Nucleotide, coding | Concatenated core genes | Joint, set by the run | Soft-core threshold sets tolerance | Absolute count, total or per gene |
| Pangenome SNV | Nucleotide | Sites compared | Joint site set, incomplete matrix | The decisive choice | Absolute count, threshold-dependent |
| cgMLST | Locus allele | Loci compared | Joint, by external scheme | Untyped loci, per-sample threshold | Absolute count of loci |
| wgMLST | Locus allele | Loci compared | Scheme fixed, occupancy varies | Untyped and absent conflated | Absolute count of loci |
| Gene presence and absence | Gene, present or absent | All genes, or the union | Joint, set derived from the run | Invisible | Absolute count, or relative |
| ANI or sketch | Whole genome | Alignable fraction, or k-mer sets | Independent | Excluded from the average | Relative only |

## Two senses of "core genome"

The term denotes two different objects in published work, and they are not interchangeable.

| Paradigm | Referent | Determined by |
|----------|----------|---------------|
| Reference-mapped | The jointly callable fraction of one reference genome | Reference selection, coverage, mapping quality |
| Pangenome or scheme | The set of loci shared across assemblies above a threshold | Annotation, clustering identity, assembly completeness |

The first is a length of sequence and includes intergenic regions; the second is a set of loci and generally does not. A comparison between a core-SNV analysis and a core-gene analysis is therefore not a comparison of like quantities, and published work frequently does not state which sense is intended.

## Choosing among them

| Question | Method | Limitation to state |
|----------|--------|---------------------|
| Transmission or outbreak linkage | Core-genome SNV from reads, recombination masked | Reference-dependent; threshold requires local calibration |
| Cross-laboratory surveillance | cgMLST | Resolution capped by the scheme |
| Population structure within a species | Core-gene alignment | Core threshold must be reported |
| Comparison across substantial diversity | Locus-based methods, or sketch distances for assignment | Synteny and intergenic signal are not represented |
| Viral comparison | Whole-genome alignment | Ambiguous positions must be treated as missing rather than as differences |
| Mobile element, plasmid or gene-flux analysis | Presence and absence matrix, or a pangenome graph | Analyse as content rather than as a tree |

These methods are complementary rather than mutually exclusive, and many analyses apply a core-based method to recover the vertical signal alongside a pangenome analysis to characterise content. The principal interpretive error is treating an accessory-based or k-mer-based dendrogram as an evolutionary tree when it principally reflects the distribution of mobile elements.

Threshold selection for an investigation, and the weighting of genomic against epidemiological evidence, are addressed in [Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

## Summary

- Methods group by what they place in the denominator, and within a group the variations differ in scope rather than in principle.
- Alignment-based comparison counts every class of variant and suits viral genomes, where the limiting factor is ambiguity from incomplete coverage rather than alignment.
- The three SNV variations share their arithmetic entirely and differ only in the denominator, so their counts do not convert between one another.
- Recombinant tracts inflate SNV counts and are masked before counting; masking does not remove recombination from the organism.
- Allele identifiers are categorical, and the compression that removes linearity is the same property that confers robustness to recombination.
- Surveillance networks adopt allele-based schemes because a fixed scheme makes values portable between laboratories, which resolution alone does not.
- Gene content describes what an isolate carries rather than its ancestry, and should be analysed as content rather than reduced to a distance.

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
