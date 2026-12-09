---
layout: lecture
section: genomic-relatedness
order: 4
title: "Choosing a Substrate and a Reference"
description: "Two selection decisions that determine the error profile of a distance and how much genome is compared: whether to call variants from reads or from assemblies, and which reference to call against."
duration: 35 min
objectives:
  - Select a substrate for a given analysis and state the artefacts that choice admits.
  - Describe the per-site evidence that read alignment retains and assembly discards.
  - Explain why substrate choice and reference dependence are coupled in practice.
  - Apply the criteria governing reference selection and weigh the trade-offs between them.
  - State the minimum information required to interpret a reported genomic distance.
---

[Methods for Measuring Relatedness](../methods-for-relatedness/) set out what each method counts. Selecting a method is not sufficient on its own: two further decisions determine what the resulting figure means, and both are made before any method produces a number.

The first is the **substrate**: whether variants are called from aligned sequencing reads or from assembled contigs. The two have different error profiles. The second, for any method that requires a reference, is **which reference** to call against, which determines how much genome enters the comparison at all.

Neither decision is a detail of implementation. Reference selection in particular is often a principal determinant of whether a variant call is reliable, independently of which pipeline performs it [4], and both decisions should therefore be stated explicitly in any analysis.

## What assembly optimises for

An assembler must output a single contiguous consensus sequence. At each ambiguous position (e.g., a repeat boundary, a region of low coverage, a heterozygous or mixed site), it resolves the ambiguity in favour of one base.

The consequence is that the output retains no record of that uncertainty. A base supported by high, consistent coverage and a base selected between two equally supported alternatives are represented identically in the resulting FASTA file.

The characteristic artefacts are:

- Collapsed or expanded repeat copies
- Consensus errors in regions of low coverage
- Mis-assembly at repeat boundaries
- Chimeric joins
- Indel errors in homopolymers and tandem repeats

The specific profile depends on sequencing platform, assembler and polishing strategy, so it differs between laboratories and changes as chemistries and software are updated.

## What read alignment retains

Aligning reads to a reference preserves the per-site evidence: depth, allele fraction, base quality, mapping quality and strand balance.

This allows a variant caller to apply explicit thresholds and to emit a no-call rather than an incorrect call. The output comprises a set of variants together with a mask specifying where a call could be made.

> Read-based calling makes the denominator explicit: the proportion of the core actually assessed can be reported. An assembly presents every position as called, irrespective of the supporting evidence.
{: .note}

## Consequences for a reported distance

- Assembly-derived SNV counts include a component of assembly artefact that does not represent evolutionary divergence.
- This error is not randomly distributed. It is concentrated in repeats, mobile elements and low-coverage regions, which are frequently the same regions across samples. Artefacts can therefore appear as shared variants and generate apparent structure.
- Assemblies discard within-sample allele fraction, so mixed infections, within-host variants and contamination are not detectable from the assembly alone. Read data represents them as intermediate allele fractions.
- Combining substrates within a dataset (e.g., locally generated reads alongside publicly available assemblies) introduces differing error profiles that may present as batch structure.

## Substrate and reference dependence are coupled

These appear to be independent choices and in practice are not.

Short reads are individually too small to be positioned by mutual comparison, so read-based variant calling requires a reference to provide a coordinate system. Assembled contigs are long enough to be aligned against one another, and reference-free comparison is possible for that reason: all-against-all whole-genome alignment, pangenome graph construction, core-gene clustering and allele calling all operate on assemblies. Aligning to a single reference also cannot incorporate sequence absent from that reference, whereas de novo assembly permits non-reference sequence to be analysed [1].

In most pipelines, therefore, read-level calling confidence and reference independence are alternatives rather than simultaneously available.

Partial exceptions exist, each with an associated cost:

- **Sketch and k-mer methods** operate directly on reads but reduce each pair to a single distance.
- **Reference-free core alignment**, as implemented in Parsnp, constructs the core by multiple sequence alignment rather than pairwise alignment and so avoids reference bias [2,3], but operates on assemblies.
- **Graph-based mapping** against a pangenome graph reduces reference bias while retaining read-level evidence, but requires a graph to be constructed first and has less established tooling.
- **De novo assembly of locally generated reads** is reference-free but inherits the assembly error profile described above.

## Reference selection

For read-based methods, the objective is to maximise the proportion of each sample's genome that both maps and is callable, since only positions present and callable in all samples, or in a defined majority of them, enter the comparison.

The evaluation cited above examined 209 SNP-calling pipelines across ten clinically common bacterial species, and found reference genome selection to be a principal determinant of reliable calling in every one of them [4].

### The comparable genome is an intersection

Sensitivity and precision both decline as the genetic distance between the reads and the reference increases, and the effect is more pronounced in diverse, recombinogenic species than in clonal ones [4]. Two consequences follow:

- SNV counts computed over different sample sets are not directly comparable, having been computed over cores of different sizes.
- Some pipelines apply a soft core for mapping, requiring a position to be callable in 95% of samples rather than in all of them, accepting missing data in order to retain sequence length.

### Reference quality

Errors in the reference propagate into the variant calls of every sample. Because all samples differ from the reference at the same position, such errors present as shared variation rather than as random noise.

- A closed, complete, long-read assembled and curated genome is preferable to a fragmented draft.
- A draft reference also omits sequence absent from its own assembly, which is then undetectable in every sample.
- Repeats, mobile elements and prophage regions in the reference should be masked before calling.

### Phylogenetic placement involves a trade-off

- Mapping efficiency declines with genetic distance from the reference, so samples more divergent from it have lower callable fractions and more missing data. This can generate apparent structure corresponding to distance from the reference rather than to relatedness among samples.
- A reference within the lineage of interest maximises resolution but renders results incomparable with analyses using a different reference.
- A designated species or scheme reference provides cross-study comparability at the cost of a smaller core.
- In outbreak investigation, a de novo assembly of one isolate from the set is a common choice. It maximises overlap within the set and provides no external comparability.

## Where assemblies are required

- Locus-based methods such as cgMLST and gene presence or absence operate on gene sequences and are conventionally assembly-based.
- Analyses requiring contiguity: synteny, structural variation, mobile element context and plasmid reconstruction.
- Datasets for which only assemblies are available, which includes most public data.

> A single consensus error in an assembly produces a novel allele, which a gene-by-gene scheme records as a locus difference indistinguishable from genuine divergence. This originates in the substrate rather than in the scheme, and widening the allele threshold to accommodate it would compromise the scheme's resolution. Confirming novel alleles against read data is preferable.
{: .warning}

## Minimum reporting

The following should accompany any reported distance:

- The substrate used, and the reference against which calls were made
- The reference accession or provenance, and the basis for its selection
- The proportion of reads or of the genome mapped, per sample
- The final core or callable fraction, in base pairs rather than as a percentage alone
- For assembly-based analyses, assembly quality metrics: N50, contig count, completeness and contamination

Where a conclusion depends on a threshold, repeating the analysis with an alternative reference establishes whether the result is robust to that choice.

## Summary

- Assemblers must resolve ambiguity and retain no record of having done so; read alignment preserves the evidence and can decline to call.
- Assembly-based distances carry a non-random component of artefact that can resemble shared variation.
- Read-level confidence and reference independence are, in most pipelines, alternatives.
- Reference selection is a principal determinant of variant-calling accuracy, and reference quality determines how many false shared variants are inherited.
- A distance cannot be interpreted without its substrate, reference, masking and callable fraction.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Page AJ, Cummins CA, Hunt M, *et al.* (2015). Roary: rapid large-scale prokaryote pan genome analysis. *Bioinformatics* 31:3691–3693. [doi:10.1093/bioinformatics/btv421](https://doi.org/10.1093/bioinformatics/btv421)
2. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
3. Kille B, Nute MG, Huang V, *et al.* (2024). Parsnp 2.0: scalable core-genome alignment for massive microbial datasets. *Bioinformatics* 40:btae311. [doi:10.1093/bioinformatics/btae311](https://doi.org/10.1093/bioinformatics/btae311)
4. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
</details>
