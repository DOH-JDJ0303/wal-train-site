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
  - Identify which methods are used for which organisms in surveillance, and the reasons a method is avoided for others.
  - Explain why allele identifiers are nominal rather than ordinal, and why that compression confers robustness to recombination.
---

The methods below are grouped by what they compare rather than listed individually. Methods within a group share a principle of comparison and differ mainly in scope, so a reader who understands the principle can usually work out the variations. Each group is then answered against the four questions raised in [How We Measure Differences](../measuring-differences/), and closes with the organisms it is commonly applied to in public health surveillance. The behaviour of these outputs once they are used to infer trees is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Alignment-based comparison

![Whole genome and whole gene alignment compared position by position]({{ '/assets/images/alignment-comparison.svg' | relative_url }})

Alignment-based methods line sequences up and compare them position by position. Because the alignment itself carries the correspondence between samples, every class of variant is available to count: substitutions, insertions, deletions and complex variants alike.

### Whole genome alignment

Genomes are aligned end to end, so every sample has a base called at every position.

- **How the distance is computed.** Count of positions at which two sequences differ, over the positions aligned in both. Whether an indel is counted once as an event or once per position it spans will change the value substantially, and the choice is often made by the tool rather than stated in the methods.
- **Genomic unit.** Nucleotide position, with no restriction to substitutions.
- **Standardized.** Yes, and this is the strongest case among the methods described here. The alignment is built across all samples at once, and where genomes are colinear and fully alignable the result is complete as well as standardized.
- **Missing data.** The dominant form is the ambiguity code arising from low or absent coverage rather than true absence. Positions above an ambiguity threshold are commonly masked, or samples above a genome-wide threshold excluded. Alignment gaps are separately ambiguous between a real deletion, an alignment artefact and missing data.

### Whole gene alignment

Each locus is aligned separately, across the samples that carry it.

- **How the distance is computed.** Count of differing positions over positions aligned in both, within each locus. Values are then reported per locus or summed across loci, and summing reintroduces the question of what to do about loci that only some samples carry.
- **Genomic unit.** Nucleotide position within a defined locus.
- **Standardized.** Within a locus, yes. Across loci, only partly, because the set of loci a given pair shares is a property of that pair. A comparison standardized at the locus level can still be unstandardized at the genome level.
- **Missing data.** A sample lacking the locus is absent from that alignment, which is a structural loss and visible as a smaller alignment. A sample carrying the locus but with ambiguous positions inside it behaves as in whole genome alignment.

### Where these are used

Whole genome alignment is used primarily for viral comparisons, where genomes are small, largely colinear, and effectively all core, so there is no accessory content to exclude before comparing. The practical constraint is rarely alignment and almost always missing data, since consensus genomes assembled from amplicon schemes frequently carry long runs of ambiguity where amplicons failed.

> An ambiguous base is a statement about the data, not about the genome, and should not be counted as a difference. This is the distinction drawn in [How We Measure Differences](../measuring-differences/), and viral consensus sequences are where it most often decides the answer.
{: .important}

Two situations limit the approach within viruses. Where diversity is high enough that positional homology becomes uncertain, alignment stops being trustworthy and analysis moves to a gene or region. Where the genome is segmented, as in influenza, segments have separate histories because reassortment exchanges whole segments between co-infecting viruses [14], and a concatenated whole-genome comparison can therefore combine segments whose relationships genuinely differ.

## SNV analysis

![Core genome, core gene and pangenome SNV differ only in the denominator]({{ '/assets/images/snv-variations.svg' | relative_url }})

SNV analysis counts nucleotide differences, conventionally substitutions alone. The three variations below share the arithmetic entirely and differ in which part of the genome forms the denominator, which is why their counts are not interchangeable.

### Core genome SNV

The denominator is the sequence callable in every sample, or in a stated majority.

- **How the distance is computed.** Count of positions at which two samples carry different bases, over the positions retained in the core. Usually reported as a raw count rather than a rate, which is why the size of the core has to be reported alongside it.
- **Genomic unit.** Nucleotide position, restricted in practice to substitutions.
- **Standardized.** Yes. The core is established across every sample in the run before any pair is counted. The core is therefore a property of the collection, so adding a divergent sample shrinks it and moves every value in the matrix.
- **Missing data.** Largely handled by the core definition itself. What remains is the threshold: a strict core demands every sample, a soft core tolerates a stated fraction, and relaxing the threshold typically returns substantially more variant sites.

Core-SNV analysis is generally reference-mapped, so the core is the jointly callable fraction of the reference and depends on reference selection and coverage [1].

**Recombinant tracts inflate the count.** A single recombination event may replace a segment with a divergent homologue carrying many differences, which an uncorrected count records as many independent events [2]. Pipelines therefore detect and mask recombinant regions using Gubbins [2] or ClonalFrameML [3] before counting. These methods identify regions of elevated SNV density and exclude them; they do not remove the effects of recombination from the organism, and they have limited power where donor and recipient sequences are similar.

> Masking alters both the distances and any tree inferred from them. The effect on topology is addressed in [Recombination and Tree Inference](../../phylogenetic-methods/recombination-and-trees/).
{: .note}

### Core gene SNV

The denominator is the concatenated alignment of genes present in every sample, or in a stated majority.

- **How the distance is computed.** As above, but the denominator is assembled from annotated genes rather than from a coordinate span.
- **Genomic unit.** Nucleotide position within coding sequence. Intergenic sequence is excluded by construction, which removes regulatory signal along with the regions hardest to align.
- **Standardized.** Yes, with the gene set defined across the collection, and with an added dependence on annotation: the gene set is only as stable as the gene caller and the clustering identity threshold that produced it.
- **Missing data.** Governed by the core threshold. The distinctive risk is that a gene may drop below the threshold for technical reasons rather than biological ones, since a fragmented assembly removes that gene from the core for every sample in the run.

Because each gene is aligned independently, insertions, deletions and complex variants can be included, and the approach is reference-free and so applicable across genomes more divergent than a single reference can accommodate. Reference-free alignment tools such as Parsnp [4,5] and PanGraph [6] retain a per-position matrix, so reference independence does not by itself imply reduced resolution.

### Pangenome SNV

The denominator is a site set defined across the whole pangenome rather than the shared core.

- **How the distance is computed.** Count of differing sites over sites compared, where the site set is enumerated once across the collection, either from a graph built from all samples or from k-mer context.
- **Genomic unit.** Nucleotide, with the point of the method being that sites outside the core are reachable at all.
- **Standardized.** The site set is standardized; the matrix is not. No sample has a call at every site, so this is the clearest case of standardization that does not survive to the denominator.
- **Missing data.** The question that decides what the output means. Pairwise deletion gives each pair its own denominator and so undoes the standardization. Complete-case deletion restores a shared denominator but collapses the comparison back toward the core. Scoring absence as a difference inflates in proportion to the length and variability of the absent region.

### Where these are used

SNV analysis is the highest-resolution option available and is used where the question is transmission or outbreak linkage. In foodborne surveillance it is applied as a second-stage method, used to resolve clusters that an allele-based scheme has already identified [11]. For *Mycobacterium tuberculosis* complex it is the more discriminatory of the two routine options, and is commonly reserved for detailed cluster analysis for that reason [12].

Pangenome SNV remains largely a research method. It is most useful where the signal of interest sits outside the core, and least useful where a stable, portable number is required, because its denominator is the least stable of the three.

The limiting factor is rarely resolution and usually recombination. In species where homologous recombination is frequent, an uncorrected SNV count reflects imported sequence as much as vertical descent, and masking recovers only part of the difference.

## Allele-based typing

![Allele typing compresses any within-locus difference to a single count]({{ '/assets/images/allele-typing.svg' | relative_url }})

Allele-based methods divide the genome into defined loci, assign each distinct sequence at a locus its own identifier, and compare the resulting profiles. An allele is a distinct sequence variant, so a single nucleotide difference anywhere within a locus defines a new allele [9].

> Allele identifiers are nominal rather than ordinal. Identifiers 7 and 412 convey no information about the divergence between them; numbering reflects order of discovery.
{: .important}

### MLST and cgMLST

Seven housekeeping loci in the original scheme, extended to a curated core of hundreds or thousands of loci in cgMLST.

- **How the distance is computed.** Count of loci at which two samples carry different identifiers, over the loci compared. Any difference within a locus counts once, however many nucleotides differ.
- **Genomic unit.** The locus allele, a categorical identifier.
- **Standardized.** The strongest form described here, because the scheme is fixed in advance and independently of the collection. Adding a sample does not change the loci, which is what makes values portable between laboratories and over time. Resolution is capped by the scheme and cannot be raised by better data.
- **Missing data.** Loci that fail to type, from low coverage, a contig break, a novel allele or an ambiguous paralog. Conventionally ignored pairwise, with a maximum-missing-loci threshold applied per sample. Without that threshold, a sample with many untyped loci drifts away from everything it is compared with, and the drift belongs to the sample rather than to any pair.

**Compression is both the limitation and the advantage.** One difference and fifty differences within a locus are both recorded as a single allele difference, so the measure is non-linear in divergence and saturates. A recombination event replacing an entire locus is likewise recorded as one difference, which is the basis of the method's relative robustness to recombination.

### wgMLST

The scheme is extended beyond the core to accessory loci.

- **How the distance is computed.** As for cgMLST, but the denominator is larger and varies between pairs, because accessory loci are present in only some samples.
- **Genomic unit.** The locus allele. A single locus difference may now represent a gain or loss event rather than sequence divergence, and the profile does not distinguish the two.
- **Standardized.** The scheme is fixed but occupancy is not, so standardization is weaker than cgMLST despite the same machinery.
- **Missing data.** An untyped locus and an absent locus are both simply not in the profile, and the scheme has no slot for the difference between them.

### Where these are used

Allele-based typing is the method of choice wherever results must be comparable between laboratories and over time, which is the defining requirement of surveillance as opposed to a single investigation.

PulseNet International adopted whole genome MLST as its standardised subtyping approach for foodborne pathogens, on the basis that it delivers sufficient resolution and epidemiological concordance while providing unambiguous nomenclature for surveillance [11]. The pathogens subtyped in the network include *Salmonella*, Shiga toxin-producing *Escherichia coli*, *Listeria monocytogenes*, *Campylobacter*, *Shigella* and *Vibrio cholerae* [11].

A cgMLST scheme for *Mycobacterium tuberculosis* complex was developed to transfer genome-wide SNP diversity into an allele-numbering system, giving standardized genotyping with resolution comparable to SNP-based analysis [12]. Here the attraction is standardization rather than resolution, since SNV analysis remains the more discriminatory method.

Allele-based schemes are also used deliberately in species where recombination is frequent. In *Neisseria gonorrhoeae*, a cgMLST scheme of 1,668 core loci resolved isolates into discrete and stable core genome groups, some persisting for multiple decades, in a species where strain typing had previously lacked resolution [13]. Spreading the comparison across many loci, each counted once, dilutes the effect of any individual imported tract.

The practical costs are the mirror image of the benefits. A scheme requires substantial effort to define and curate, is considered stable only once sufficient diversity has been analysed [9], caps resolution at the loci it contains, and requires shared infrastructure so that allele definitions mean the same thing in every laboratory [10].

## Gene content

![Gene presence and absence, and the two denominators available]({{ '/assets/images/gene-content.svg' | relative_url }})

Gene content methods record which genes a sample carries and compare those records directly.

- **How the distance is computed.** Count of genes present in one sample and absent in the other, over either every gene in the set or the union of genes the pair carries. That choice is the Hamming and Jaccard distinction, and it matters more here than elsewhere, because most genes are absent from most genomes. Dividing by the whole set makes the value depend on how many samples are in the collection; dividing by the union does not.
- **Genomic unit.** The gene cluster, recorded as present or absent. Cluster boundaries are set by the clustering identity threshold, so the unit itself is a parameter.
- **Standardized.** Formally yes, since every sample is scored against the same gene set, but the set is derived from the collection rather than fixed in advance, so values are not portable between runs.
- **Missing data.** Invisible, because absence is recorded as a value rather than as a gap. A gene genuinely not present and a gene missed through a contig break are both a zero, and nothing downstream can separate them.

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

Jaccard-based sketch distances behave differently, because unshared k-mers enter the denominator and gene content therefore affects the distance. Mash converts the Jaccard index to an estimated mutation rate under a model that assumes comparable content [7], so accessory variation inflates the estimate and may be read as divergence.

## Comparison

Methods are rows so that the table extends as methods are added, and the columns are the four questions.

| Method | Distance computed over | Unit | Standardized | Missing data |
|---|---|---|---|---|
| Whole genome alignment | Aligned positions | Nucleotide, any variant | Yes, usually complete | Ambiguity codes, masked or thresholded |
| Whole gene alignment | Aligned positions per locus | Nucleotide in a locus | Within a locus only | Non-carriers absent from the alignment |
| Core genome SNV | Core positions | Nucleotide, substitutions | Yes, core set by the run | Excluded by the core definition |
| Core gene SNV | Concatenated core genes | Nucleotide, coding | Yes, set by the run | Soft-core threshold sets tolerance |
| Pangenome SNV | Sites compared | Nucleotide | Site set yes, matrix no | The decisive choice |
| cgMLST | Loci compared | Locus allele | Yes, by external scheme | Untyped loci, per-sample threshold |
| wgMLST | Loci compared | Locus allele | Scheme fixed, occupancy varies | Untyped and absent conflated |
| Gene presence and absence | All genes, or the union | Gene, present or absent | Set derived from the run | Invisible |
| ANI or sketch | Alignable fraction, or k-mer sets | Whole genome | No | Excluded from the average |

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
