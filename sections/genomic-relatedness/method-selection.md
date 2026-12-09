---
layout: lecture
section: genomic-relatedness
order: 3
title: Method Selection
description: How the amount of diversity in an analysis, the behaviour of recombination, and the choice between reads and assemblies together determine which method is appropriate and what its output means.
duration: 45 min
objectives:
  - Explain why the amount of diversity included in an analysis constrains which methods will work.
  - Describe how alignment-based methods degrade as sequences become more divergent, and why reference selection follows from that.
  - Explain why gene and locus-based methods tolerate more diversity, and what is given up in exchange.
  - Describe how recombination makes differences accumulate in steps rather than linearly, and what that implies for comparison.
  - Select a substrate for an analysis and explain why reads generally support more accurate calling than assemblies.
---

[Methods for Measuring Relatedness](../methods-for-relatedness/) set out what each method counts. Selecting among them is a separate question, and it generally turns on three considerations rather than on resolution alone: how much diversity the analysis contains, how much of the difference between samples arrived by recombination rather than by descent, and whether the starting input is sequencing reads or assembled contigs.

## How much diversity is in the analysis

The amount of diversity included is often the most consequential decision made in an analysis, and it is frequently made implicitly, by deciding which isolates to include rather than by deciding anything about method.

Methods differ in how gracefully they degrade as that diversity increases. The pattern is consistent: approaches that require one coordinate system across every sample degrade first, and approaches that break the genome into independently compared components degrade later.

### Alignment-based methods degrade first

Alignment-based methods, whether they start from reads or from assemblies, require that positions correspond across samples. That correspondence becomes progressively harder to establish as sequences diverge, and the methods tend to fail relatively abruptly rather than gradually.

For **read-based** analysis, reads from a sample distant from the reference map less efficiently, so a smaller proportion of that sample is callable. Across ten clinically common bacterial species, the accuracy of single-nucleotide variant calling declines as intra-species diversity increases, and both sensitivity and precision fall as the distance between the reads and the reference genome grows [1]. The effect is more pronounced in diverse, recombinogenic species such as *Escherichia coli* than in clonal species such as *Mycobacterium tuberculosis* [1].

For **assembly-based** whole-genome alignment, the difficulty is architectural rather than one of mapping efficiency. Several properties of bacterial and fungal genomes act together:

- **Gene order is not conserved.** Rearrangement, inversion and segmental gain and loss mean that no single arrangement of positions is valid across all genomes at once.
- **Repetitive sequence creates alignment ambiguity.** Insertion sequences and other mobile elements are frequently present in multiple copies.
- **Loci do not share one history.** Where recombination is frequent, different regions of the genome support different phylogenies.
- **Assemblies are often fragmented.** Short-read drafts do not provide complete genomes to align.
- **Fungal genomes may not be haploid or uniform in copy number.** Aneuploidy, heterozygosity and copy-number variation break the assumption of one sequence per sample.

Whole-genome and pangenome graph aligners exist and are applied at scales of tens to hundreds of bacterial genomes, including progressiveMauve [10], PanGraph [9] and Progressive Cactus [11], but they do not remove the underlying constraint.

Viral genomes are the contrasting case, because they are small and substantially collinear, so a single alignment is generally a valid coordinate system for the whole genome. This is why whole-genome alignment is routine for viral comparison and uncommon for bacterial comparison.

### Added diversity shrinks the comparison for every pair

The sequence actually compared is an intersection. A position contributes only if every genome in the set carries it and a call can be made there, so adding a divergent genome removes positions from that intersection for all pairs in the analysis, including pairs that were already closely related.

> Two isolates compared within a narrow collection and then within a broader one are compared over different amounts of sequence. The distance between them can change although neither assembly changed.
{: .important}

Two consequences follow, and both are frequently overlooked:

- **Counts from different analyses are not directly comparable.** Two studies reporting SNV distances for the same isolates may have computed them over cores of very different sizes.
- **Thresholds do not transfer.** A cutoff calibrated against known epidemiology within one collection was calibrated over that collection's core. Applied to an analysis containing more background diversity, the same cutoff is applied to distances computed over less sequence.

The activity [How Much Genome Are You Actually Comparing?](../core-genome-diversity/) measures this directly, holding one isolate pair fixed across four sample sets of increasing diversity.

### Reference selection follows from this

Because mapping efficiency declines with distance from the reference, the objective for read-based methods is to maximise the proportion of each sample's genome that both maps and is callable. In practice this means selecting a reference that is closely related to the samples being compared. The evaluation cited above examined 209 variant-calling pipelines across ten species and found reference genome selection to be a principal determinant of reliable calling in every one of them [1].

**Reference quality matters separately from relatedness.** Errors in the reference propagate into the variant calls of every sample, and because all samples differ from the reference at the same position, such errors generally present as shared variation rather than as random noise. A closed, complete, long-read assembled genome is preferable to a fragmented draft, and a draft reference also omits sequence absent from its own assembly, which is then undetectable in every sample [5]. Repeats, mobile elements and prophage regions should be masked before calling.

The placement of the reference involves a trade-off that has no general answer:

- A reference **within the lineage of interest** maximises resolution but makes results incomparable with analyses that used a different reference.
- A **designated species or scheme reference** provides cross-study comparability at the cost of a smaller callable fraction.
- A **de novo assembly of one isolate from the set** is common in outbreak investigation, since it maximises overlap within the set, but it provides no external comparability.

Samples more divergent from the reference have lower callable fractions and more missing data, which can generate apparent structure corresponding to distance from the reference rather than to relatedness among the samples.

### Gene and locus-based methods tolerate more diversity

Gene-by-gene and locus-based methods break the genome into smaller components that are compared individually, so no single coordinate system has to hold across the whole genome. A locus that cannot be aligned or called in one sample simply drops out of that sample's profile without affecting the rest, which is why these methods continue to work across diversity that would defeat a whole-genome alignment.

That tolerance is paid for:

- **Synteny is lost.** Because loci are compared independently, the arrangement of the genome is no longer part of the comparison, and rearrangement, inversion and mobile element context become invisible.
- **Intergenic sequence is usually excluded.** Schemes are generally built from coding sequence, so regulatory regions and other non-coding signal do not contribute.
- **Results depend on annotation.** The gene set is only as stable as the gene caller and the clustering identity threshold that produced it, and annotation error propagates into the partition [6].

A further consequence is terminological. "Core genome" denotes two different objects in published work, and they are not interchangeable:

| Paradigm | Referent | Determined by |
|----------|----------|---------------|
| Reference-mapped | The jointly callable fraction of one reference genome | Reference selection, coverage, mapping quality |
| Pangenome or scheme | The set of loci shared across assemblies above a threshold | Annotation, clustering identity, assembly completeness |

The first is a length of sequence and includes intergenic regions; the second is a set of loci and generally does not. A comparison between a core-SNV analysis and a core-gene analysis is therefore not a comparison of like quantities, and published work frequently does not state which sense is intended.

## Recombination and non-linear evolution

[Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) distinguished two routes by which genomes come to differ, and the distinction governs what a distance can be taken to mean.

Substitutions accumulate **vertically**, passed from parent to daughter cell, at a rate that is approximately regular, so differences of this kind accumulate roughly in proportion to elapsed time. Sequence also arrives **horizontally**, through homologous recombination and gene transfer, in events that introduce many differences at once and whose ancestry differs from that of the rest of the genome.

Only the first accumulates in a manner that a tree models and that carries information about time. This is the reason high-resolution comparison concentrates on the core genome, which excludes the fraction most likely to have arrived horizontally and retains the fraction most likely to have been inherited vertically.

> Restricting analysis to the core reduces the contribution of horizontally acquired sequence. It does not remove it, because homologous recombination acts on core genes as readily as on accessory loci, and a recombinant tract replacing part of a core gene remains within the alignment.
{: .important}

Recombinant tracts must therefore still be detected and masked, using Gubbins [3] or ClonalFrameML [4], before differences are counted. These tools identify regions of elevated variant density and exclude them, but they do not remove the effects of recombination from the organism and they have limited power where donor and recipient sequences are similar. Recombination rates vary widely among bacteria [2], so how much the core-only restriction achieves depends on the organism.

Allele-based schemes answer the same problem differently rather than by masking. Because any difference within a locus counts once regardless of how many nucleotides differ, a recombination event replacing an entire locus is recorded as a single difference, which is the basis of their relative robustness. The same compression removes linearity, so the measure saturates and cannot be read as proportional to divergence.

## Reads or assemblies

The remaining decision is what the analysis starts from. The two substrates have different error profiles, and reads generally support more accurate calling.

### What assembly optimises for

An assembler must output a single contiguous consensus sequence. At each ambiguous position (e.g., a repeat boundary, a region of low coverage, a heterozygous or mixed site), it resolves the ambiguity in favour of one base, and the output retains no record of having done so. A base supported by high, consistent coverage and a base selected between two equally supported alternatives are represented identically in the resulting FASTA file.

The characteristic artefacts are collapsed or expanded repeat copies, consensus errors in regions of low coverage, mis-assembly at repeat boundaries, chimeric joins, and indel errors in homopolymers and tandem repeats. The specific profile depends on sequencing platform, assembler and polishing strategy, so it differs between laboratories and changes as chemistries and software are updated.

### What read alignment retains

Aligning reads to a reference preserves the per-site evidence: depth, allele fraction, base quality, mapping quality and strand balance. This allows a variant caller to apply explicit thresholds and to emit a no-call rather than an incorrect call, so the output comprises a set of variants together with a mask specifying where a call could be made.

> Read-based calling makes the denominator explicit, since the proportion of the core actually assessed can be reported. An assembly presents every position as called, irrespective of the supporting evidence.
{: .note}

The practical consequences for a reported distance are:

- Assembly-derived counts include a component of assembly artefact that does not represent evolutionary divergence.
- That error is not randomly distributed. It is concentrated in repeats, mobile elements and low-coverage regions, which are frequently the same regions across samples, so artefacts can appear as shared variants and generate apparent structure.
- Assemblies discard within-sample allele fraction, so mixed infections, within-host variants and contamination are generally not detectable from the assembly alone. Read data represents them as intermediate allele fractions.
- Combining substrates within a dataset (e.g., locally generated reads alongside publicly available assemblies) introduces differing error profiles that may present as batch structure.

### Substrate and reference dependence are coupled

These appear to be independent choices and in practice are not. Short reads are individually too small to be positioned by mutual comparison, so read-based variant calling requires a reference to provide a coordinate system. Assembled contigs are long enough to be aligned against one another, and reference-free comparison is possible for that reason, since all-against-all alignment, pangenome graph construction, core-gene clustering and allele calling all operate on assemblies.

In most pipelines, therefore, read-level calling confidence and reference independence are alternatives rather than simultaneously available. Partial exceptions exist, each with an associated cost:

- **Sketch and k-mer methods** operate directly on reads but reduce each pair to a single distance.
- **Reference-free core alignment**, as implemented in Parsnp, constructs the core by multiple sequence alignment rather than pairwise alignment and so avoids reference bias [7,8], but operates on assemblies.
- **Graph-based mapping** against a pangenome graph reduces reference bias while retaining read-level evidence, but requires a graph to be built first and has less established tooling.

### Where assemblies are required

- Locus-based methods such as cgMLST and gene presence or absence operate on gene sequences and are conventionally assembly-based.
- Analyses requiring contiguity, including synteny, structural variation, mobile element context and plasmid reconstruction.
- Datasets for which only assemblies are available, which includes most public data.

> A single consensus error in an assembly produces a novel allele, which a gene-by-gene scheme records as a locus difference indistinguishable from genuine divergence. This originates in the substrate rather than in the scheme, and widening the allele threshold to accommodate it would compromise the scheme's resolution. Confirming novel alleles against read data is preferable.
{: .warning}

## Choosing a method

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

## Minimum reporting

The following should accompany any reported distance:

- The method and the unit counted
- The substrate used, and the reference against which calls were made
- The reference accession or provenance, and the basis for its selection
- The regions masked
- The final core or callable fraction, in base pairs rather than as a percentage alone
- For assembly-based analyses, assembly quality metrics: N50, contig count, completeness and contamination
- For thresholds, the calibration data and procedure

Where a conclusion depends on a threshold, repeating the analysis with an alternative reference establishes whether the result is robust to that choice.

## Summary

- The amount of diversity included in an analysis constrains which methods will work, and it is usually decided by which isolates are included rather than deliberately.
- Alignment-based methods, from reads or from assemblies, require one coordinate system across all samples and degrade relatively abruptly as sequences diverge.
- Reference selection follows from this, since a closely related, high-quality reference maximises the callable fraction and limits the false shared variants inherited from the reference itself.
- Gene and locus-based methods tolerate more diversity by comparing components independently, at the cost of synteny, intergenic signal and a dependence on annotation.
- Recombination introduces many differences in a single step rather than accumulating linearly, so recombinant tracts are masked before counting, or compressed by an allele scheme.
- Reads retain the per-site evidence that assemblies discard, so read-based calling is generally more accurate and can decline to call where an assembly would report a base regardless.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
3. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
4. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
5. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
6. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
7. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
8. Kille B, Nute MG, Huang V, *et al.* (2024). Parsnp 2.0: scalable core-genome alignment for massive microbial datasets. *Bioinformatics* 40:btae311. [doi:10.1093/bioinformatics/btae311](https://doi.org/10.1093/bioinformatics/btae311)
9. Noll N, Molari M, Shaw LP, Neher RA (2023). PanGraph: scalable bacterial pan-genome graph construction. *Microbial Genomics* 9:mgen001034. [doi:10.1099/mgen.0.001034](https://doi.org/10.1099/mgen.0.001034)
10. Darling AE, Mau B, Perna NT (2010). progressiveMauve: multiple genome alignment with gene gain, loss and rearrangement. *PLoS ONE* 5:e11147. [doi:10.1371/journal.pone.0011147](https://doi.org/10.1371/journal.pone.0011147)
11. Armstrong J, Hickey G, Diekhans M, *et al.* (2020). Progressive Cactus is a multiple-genome aligner for the thousand-genome era. *Nature* 587:246–251. [doi:10.1038/s41586-020-2871-y](https://doi.org/10.1038/s41586-020-2871-y)
</details>
