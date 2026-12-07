---
layout: lecture
section: genomic-relatedness
order: 1
title: How We Measure Differences
description: The three decisions that determine what a genomic dissimilarity means — how the difference is computed, whether samples are compared pairwise or collectively, and which genomic unit is counted.
duration: 35 min
objectives:
  - Describe how Hamming distance, Jaccard distance, containment and average nucleotide identity differ in what they place in the denominator.
  - Explain why containment is asymmetric and when that is useful.
  - Distinguish pairwise from collective comparison and explain why only the latter yields commensurable distances.
  - State which downstream analyses require a per-position matrix.
  - Define the nucleotide-level and gene-level units of difference and explain why they are not interconvertible.
---

Every method in this section ends at the same place: a number expressing how dissimilar two isolates are. What that number means depends on three decisions made before it is produced.

1. **How the difference is computed** — what is placed in the numerator and, more importantly, what is placed in the denominator.
2. **Whether samples are compared pairwise or collectively** — which determines whether two numbers from the same analysis can be compared with one another.
3. **Which genomic unit is counted** — nucleotides, genes, or alleles.

Each is treated in turn below. None of them is a detail of implementation; each changes the number.

## Computing a difference

Every measure of dissimilarity has the same shape: a count of what differs, divided by a count of what was compared. Measures differ mainly in the second quantity, and that is usually what makes two reported values incomparable.

### Hamming distance

The Hamming distance is the number of positions at which two sequences of equal length differ.

![Two twelve-position sequences aligned one above the other, with three differing positions marked, over a denominator of twelve positions compared]({{ '/assets/images/hamming-distance.svg' | relative_url }})

The requirement is strict: the two inputs must be the same length and must correspond position by position, which in practice means they must be aligned. Given that, the measure is simple and its denominator is explicit.

This is the measure underlying most of the methods in this section. A core-SNV distance is a Hamming distance over an alignment. An allele profile comparison is a Hamming distance over loci [1]. A gene presence and absence comparison is a Hamming distance over a binary vector. What changes between them is the unit occupying each column, not the arithmetic.

### Jaccard distance

Where no alignment exists, samples can be represented as **sets** of features — k-mers, genes, loci — and compared by set operations. The Jaccard index is the size of the intersection divided by the size of the union, and the Jaccard distance is one minus that value.

![Two overlapping sets of genomic features, with the Jaccard distance computed over the union and containment computed over one set only]({{ '/assets/images/jaccard-containment.svg' | relative_url }})

No alignment and no positional correspondence are required, which is what makes set-based comparison fast and applicable to genomes that cannot be aligned to one another.

The denominator is the union, which has a consequence worth stating: features present in only one sample inflate the denominator and reduce the similarity. Two genomes that share a great deal of sequence will still appear dissimilar if one of them is much larger, or much more completely assembled, than the other.

### Containment

Containment divides the same intersection by the size of **one** of the two sets: the proportion of sample 1's features that are also found in sample 2.

This makes the measure **asymmetric**. As the figure above shows, the same overlap yields 0.75 in one direction and 0.50 in the other, so the direction of the comparison must always be stated.

The asymmetry is the point. Because the denominator is one sample rather than the union, containment is appropriate where the two sets differ greatly in size, a case in which Jaccard-based estimation degrades considerably [2]. This arises whenever one sample is a subset of, or much smaller than, the other:

- Detecting whether a reference genome is present in a metagenome [2]
- Detecting a plasmid or a gene cluster within a complete genome
- Comparing a fragmented draft assembly against a closed genome, where the draft is incomplete through sequencing rather than through biology

### Identity over shared regions

Average nucleotide identity takes a third approach: the query is fragmented, fragments are mapped to the reference, and identity is averaged over those that map [3]. Fragments with no homologue are excluded from the average rather than counted as differences.

The denominator is therefore the **alignable fraction**, not the genome. Two isolates can differ by a substantial quantity of accessory sequence and retain very high ANI, because that sequence never entered the calculation. This is why the alignment fraction must be reported alongside the identity value; it is addressed again in [Methods for Measuring Relatedness](../methods-for-relatedness/).

### Derived measures

Some values in common use are transformations of the above rather than independent measures. The Mash distance converts a Jaccard index estimated from k-mer sketches into an estimated rate of sequence mutation, under an evolutionary model [4]. That conversion assumes the two genomes have comparable content, so differences in gene content inflate the estimate and are then read as sequence divergence.

### Summary of measures

| Measure | Input | Denominator | Symmetric | Typical use |
|---------|-------|-------------|:---------:|-------------|
| Hamming distance | Aligned sequences or equal-length profiles | Positions compared | Yes | Core-SNV distance, allele and gene profiles |
| Jaccard distance | Feature sets | The union | Yes | Sketch comparison, gene content |
| Containment | Feature sets | One set | **No** | Detecting a smaller sample within a larger one |
| ANI | Genome fragments | Alignable fraction | Approximately | Species-level assignment |
| Mash distance | k-mer sketches | The union, then transformed | Yes | Rapid screening of large collections |

> Two dissimilarity values computed with different denominators are not comparable, even when both are expressed on a scale from zero to one.
{: .important}

## Pairwise or collective comparison

The second decision concerns how a set of more than two samples is handled, and it is the decision most often left implicit.

![Three isolates compared pairwise over three different denominators, and collectively over one common core]({{ '/assets/images/pairwise-vs-collective.svg' | relative_url }})

In a **pairwise** comparison, each pair is evaluated independently, over whatever sequence or features that particular pair happens to share. This is how sketch distances, ANI and pairwise alignment operate. Each value is internally valid, and each has its own denominator.

In a **collective** comparison, one common frame is established across all samples first — a multiple alignment, a shared core, or a fixed locus scheme [5] — and every pair is then evaluated over that same frame. The common frame is necessarily smaller than any pairwise overlap, because it is the intersection of all of them.

### Consequence: whether values can be compared with one another

Under pairwise comparison, the statement that isolates 1 and 2 differ by 40 and isolates 1 and 3 differ by 60 does not establish that the second pair is more divergent, because the two figures were computed over different amounts of sequence. Under collective comparison it does, because the denominator is shared.

This is the cost of the collective approach reappearing as its benefit. Restricting every pair to the common frame discards sequence that individual pairs share, which is why the common core shrinks as diversity is added — the subject of [Why We Focus on the Core Genome](../why-the-core-genome/). What is bought is commensurability.

### Consequence: which methods can be applied

Collective comparison also produces something pairwise comparison cannot: a state for every sample at every position. That matrix is the input required by any method that models how differences arose.

| Analysis | Needs a per-position matrix |
|----------|:---------------------------:|
| Ranking samples by similarity | No |
| Clustering or dereplicating a collection | No |
| Tree by agglomeration, such as neighbor-joining [6] | No |
| Explicit substitution model | **Yes** |
| Maximum-likelihood or Bayesian inference | **Yes** |
| Ancestral state reconstruction | **Yes** |
| Molecular dating | **Yes** |
| Bootstrap and related support measures | **Yes** |

The analyses in the lower half evaluate a hypothesis against the observed pattern at individual positions. A distance has already summarised that pattern away, and the summary cannot be reversed: a matrix can always be reduced to distances, but distances cannot be expanded back into a matrix.

Two qualifications matter. A collective comparison is **necessary but not sufficient** for these methods: its output can still be reduced to a distance matrix, and frequently is. And a pairwise method is not inferior, merely differently scoped — sketch methods require no reference, no annotation and no alignment, and are the appropriate tool for organising and searching large collections. They are not an appropriate basis for a claim about transmission, which is a claim about process.

The consequences for tree inference specifically are developed in [Trees from Distances and Trees from Characters](../../phylogenetic-methods/trees-from-distances/).

## Genomic units

The third decision is what occupies each position being compared.

### Nucleotide-level units

- A **single-nucleotide variant (SNV)** is any single-nucleotide difference observed between sequences. A **single-nucleotide polymorphism (SNP)** is, strictly, a variant segregating within a population above some frequency, conventionally 1%. Most microbial pipelines report "SNPs" where the quantity measured is an SNV; a single convention should be adopted within a document and applied consistently.
- **Indels** are insertions or deletions relative to a comparator. Reliability depends on length and context: short indels are generally well resolved, whereas indels in homopolymers and tandem repeats are frequently platform-dependent artefacts. Indel calling also requires different algorithms from substitution calling and is often evaluated separately or not at all [7], which is one reason many bacterial pipelines exclude indels entirely.
- **Complex variants** are clustered substitutions and indels more parsimoniously explained as one event than as several independent ones. In bacteria a dense local cluster is more often the footprint of recombination or of alignment error than of coincident point mutation [8].

### Gene-level units

| Unit | Quantity described |
|------|--------------------|
| **Presence or absence** | Whether a locus is present at all |
| **Synteny** | Order and genomic context, independent of presence |
| **Copy number** | Multiplicity of a locus that is present |

Because gene-level differences arise predominantly through horizontal processes, they behave differently from nucleotide differences in any distance calculation.

### Allele-level units

An intermediate unit, used by gene-by-gene schemes, assigns each locus a categorical allele identifier, so that any sequence difference within the locus registers as a single difference [1]. This is treated in [Methods for Measuring Relatedness](../methods-for-relatedness/).

### The same pair under different units

![One pair of isolates counted four ways, giving nine, five, three and one difference]({{ '/assets/images/genomic-units.svg' | relative_url }})

The figure shows one isolate pair scored under four unit choices, giving four different figures. None is incorrect. They answer different questions, and they cannot be converted into one another: nine nucleotide differences do not imply three allele differences in any general way, because the relationship depends on how the changes are distributed across loci.

## Two constraints carried forward

The following are established in [Mutation, Recombination, and Horizontal Gene Transfer](../../population-genomics/mutation-recombination/) and assumed throughout this section.

**Horizontal transfer violates the assumptions of these methods.** Recombination and gene transfer introduce multiple differences in a single event, so a count treating them as independent is inflated [8]. Methods that model evolution assume variation accumulated vertically.

**A distance is not an interval.** Converting differences to elapsed time requires a substitution rate, and rates vary among organisms, lineages and loci. Tree-based dating is addressed in [Phylogenetic Methods and Tree Building](../../phylogenetic-methods/).

## Summary

- Every dissimilarity is a count of what differs over a count of what was compared; measures differ chiefly in the denominator, and values computed over different denominators are not comparable.
- Hamming distance requires alignment; Jaccard and containment do not, and containment is asymmetric and suited to samples of very different size.
- ANI averages identity over the alignable fraction only, so it describes divergence within shared regions rather than overall similarity.
- Pairwise comparison gives each pair its own denominator; collective comparison imposes one frame, which costs sequence and buys commensurability.
- Only a collective comparison yields a per-position matrix, and only that matrix supports substitution models, dating, ancestral reconstruction and resampling-based support.
- Nucleotide, allele and gene-content units give different figures for the same isolate pair, and the figures do not convert between one another.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Silva M, Machado MP, Silva DN, *et al.* (2018). chewBBACA: A complete suite for gene-by-gene schema creation and strain identification. *Microbial Genomics* 4:e000166. [doi:10.1099/mgen.0.000166](https://doi.org/10.1099/mgen.0.000166)
2. Koslicki D, Zabeti H (2019). Improving MinHash via the containment index with applications to metagenomic analysis. *Applied Mathematics and Computation* 354:206–215. [doi:10.1016/j.amc.2019.02.018](https://doi.org/10.1016/j.amc.2019.02.018)
3. Jain C, Rodriguez-R LM, Phillippy AM, Konstantinidis KT, Aluru S (2018). High throughput ANI analysis of 90K prokaryotic genomes reveals clear species boundaries. *Nature Communications* 9:5114. [doi:10.1038/s41467-018-07641-9](https://doi.org/10.1038/s41467-018-07641-9)
4. Ondov BD, Treangen TJ, Melsted P, *et al.* (2016). Mash: fast genome and metagenome distance estimation using MinHash. *Genome Biology* 17:132. [doi:10.1186/s13059-016-0997-x](https://doi.org/10.1186/s13059-016-0997-x)
5. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
6. Saitou N, Nei M (1987). The neighbor-joining method: a new method for reconstructing phylogenetic trees. *Molecular Biology and Evolution* 4:406–425. [doi:10.1093/oxfordjournals.molbev.a040454](https://doi.org/10.1093/oxfordjournals.molbev.a040454)
7. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
8. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
</details>
