---
layout: lecture
section: genomic-relatedness
order: 3
title: Methods for Measuring Relatedness
description: Core-genome SNV, core-gene alignment, cgMLST, gene presence and absence, and sketch distances, with the unit each counts and the conditions under which each fails.
duration: 35 min
objectives:
  - State the unit of comparison for each of the principal relatedness methods.
  - Identify which methods retain per-position states and which reduce to a distance.
  - Explain why allele identifiers are nominal rather than ordinal, and why that compression confers robustness to recombination.
  - Explain why gene presence and absence should be analysed as content rather than reduced to a distance.
---

Each method below is described in the same terms: the unit it counts, what it captures, what it omits, and the conditions under which it fails. The behaviour of these outputs once they are used to infer trees is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Core-genome SNV

**Unit:** nucleotide position.

**Captures:** vertically accumulated substitution at the highest available resolution. This is the method used for transmission and outbreak questions.

Core-SNV analysis is generally reference-mapped, so the core is the jointly callable fraction of the reference, determined by reference selection and coverage [1].

**Recombinant tracts inflate the count.** A single recombination event may replace a segment with a divergent homologue carrying many differences, which an uncorrected count records as many independent events [2]. Pipelines therefore detect and mask recombinant regions using Gubbins [2] or ClonalFrameML [3] before counting differences. These methods identify regions of elevated SNV density and exclude them from the alignment; they do not remove the effects of recombination from the organism, and they have limited power where donor and recipient sequences are similar.

> Masking alters both the distances and any tree inferred from them. The effect on topology is addressed in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).
{: .note}

**Omits:** accessory content, and any sequence absent from the reference.

## Core gene

**Unit:** nucleotide position within coding sequence.

This resembles core-genome SNV but excludes intergenic regions, which lowers total resolution and removes regulatory-region signal.

It has one advantage over reference-mapped core SNV. Because each gene is aligned independently, insertions, deletions and complex variants can be included: per-gene alignment, preferably codon-aware, produces alignment columns in which such variants can be called with reasonable confidence. The aligned genes are then concatenated to form a character matrix.

The approach is reference-free and therefore applicable across genomes more divergent than a single reference can accommodate.

## Reference-free methods

[How We Measure Differences](../measuring-differences/) distinguished character-based from distance-based measurement. That distinction is independent of whether a method uses a reference, and conflating the two is a common source of confusion.

| Property | Alternatives |
|----------|-------------|
| Coordinate system | Reference-based or reference-free |
| Information retained | Per-position states, or one distance per pair |

The two combine freely. **Reference-free alignment** — Parsnp [4,5], PanGraph [6] — retains a multi-sample matrix of per-position states, so reference independence does not imply reduced resolution or a loss of the ability to model evolution. **Sketch methods** such as Mash [7] and **average nucleotide identity** are reference-free and also distance-based, and it is the second property rather than the first that limits what they support.

### Average nucleotide identity

ANI is used primarily for species-level assignment, addressed in [Genome-Based Species Identification](../../classification-subtyping/species-identification/). One property is relevant to relatedness work.

ANI is computed over the alignable fraction only. Query fragments with no homologue in the reference are excluded from the average rather than scored as differences. Two genomes may therefore differ by a substantial quantity of accessory sequence while retaining very high ANI.

> ANI measures sequence divergence within shared regions and does not describe gene content. Content is reflected in the alignment fraction, which is reported separately and frequently omitted. Both values should be reported together.
{: .important}

Jaccard-based sketch distances behave differently: unshared k-mers enter the denominator, so gene content does affect the distance. Mash converts the Jaccard index to an estimated mutation rate under an evolutionary model that assumes comparable content [7], so accessory variation inflates the estimate and may be interpreted as divergence.

## Gene presence and absence

**Unit:** locus, generally scored as binary.

This is not a measure of evolutionary divergence. There is no time dimension and no substitution process.

| Failure mode | Effect |
|--------------|--------|
| **Paralogy** | Gene families merge or split according to clustering parameters |
| **Assembly completeness** | A locus missed through a coverage gap or contig break is scored identically to a deletion |
| **Annotation dependence** | Results shift with the gene caller and the clustering identity threshold [8] |
| **Non-independence** | A single acquisition event introduces many correlated locus differences |
| **Recurrent gain and loss** | The same element is present in lineages not sharing recent ancestry |

Non-independence is the most consequential and the most often overlooked. Counting loci rather than events overstates divergence: a single plasmid acquisition may contribute on the order of a hundred locus differences, which a distance treats as a hundred independent observations.

Presence and absence should be analysed as a matrix in its own right rather than reduced to a distance and interpreted as a phylogeny; a dendrogram derived from gene content describes the distribution of that content rather than ancestry.

## Allele differences: MLST and cgMLST

**Unit:** locus, carrying a categorical allele identifier.

An allele is a distinct sequence variant of a locus, so a single nucleotide difference anywhere within the locus defines a new allele [9].

> Allele identifiers are nominal rather than ordinal. Identifiers 7 and 412 convey no information about the divergence between them; numbering reflects order of discovery.
{: .important}

### Compression is both the limitation and the advantage

- **Limitation:** one difference and fifty differences within a locus are both recorded as a single allele difference. The measure is non-linear in divergence and saturates.
- **Advantage:** a recombination event replacing an entire locus is likewise recorded as one difference, which is the basis of the method's relative robustness to recombination.

### Practical considerations

- **Missing data affects every value.** Whether uncalled loci are excluded pairwise or scored as differences should be stated, together with callable locus counts.
- Novel alleles arising from assembly consensus errors originate in the substrate rather than in the scheme, as described in [Choosing a Substrate and a Reference](../substrate-and-reference/).
- The principal advantage is operational. A predefined scheme provides nomenclature that is stable across laboratories and over time, which is why surveillance networks adopt it; sharing schemes and allele definitions between laboratories is itself a standardisation problem requiring dedicated infrastructure [10].
- A scheme requires substantial effort to define and curate, is considered stable only once sufficient diversity has been analysed [9], and caps resolution at the loci it contains.

Where a measure that scales with divergence is required, the underlying allele sequences rather than the identifiers provide it.

## Comparison

| | Core SNV | Core gene | cgMLST | Presence/absence | Sketch / ANI |
|---|---|---|---|---|---|
| Unit | Position | Position (coding) | Locus allele | Locus | Whole genome |
| Reference required | Generally | No | No; requires a scheme | No | No |
| Per-position states retained | Yes | Yes | Allele profile | Binary matrix | No |
| Resolution | Highest | High | High, saturating | Low | Low |
| Robust to recombination | No; masking required | Partly | By compression | No | No |
| Cross-laboratory comparability | Low | Moderate | High | Low | Moderate |
| Supports molecular dating | Yes | Yes | No | No | No |

## Summary

- Each method counts a different unit, and the units do not convert between one another.
- Recombinant tracts inflate SNV counts and are masked before counting; masking does not remove recombination from the organism.
- Reference independence and distance reduction are separate properties, and a reference-free method may retain per-position states.
- ANI measures divergence within shared regions and describes content only when alignment fraction is reported alongside it.
- Allele identifiers are categorical; their compression confers robustness to recombination and removes linearity.
- Gene presence and absence describes content rather than divergence and should be analysed as such.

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
</details>
