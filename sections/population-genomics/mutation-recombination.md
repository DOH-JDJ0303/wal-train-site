---
layout: lecture
section: population-genomics
order: 2
title: Mutation, Recombination, and Horizontal Gene Transfer
description: Where new genetic variation comes from, how quickly it accumulates, and why genetic exchange means different parts of a genome can have different histories.
objectives:
  - Differentiate mutation, recombination, and horizontal gene transfer.
  - Explain the difference between mutation rates and substitution rates.
  - Explain why the same SNP distance means different things for different organisms.
  - Describe how recombination distorts genetic distances and phylogenetic trees.
---

## Mutation: the origin of new variation

Mutation is the ultimate source of new genetic variation. The main types are:

- **Single-nucleotide variants (SNVs)**: a change at one position. The term **SNP** (single-nucleotide polymorphism) is often used for the same thing when it is observed as a difference between genomes.
- **Insertions and deletions (indels)**: bases gained or lost.
- **Structural variants and rearrangements**: larger inversions, translocations, and duplications of genome segments.
- **Gene duplication and gene loss**: whole genes copied or deleted.

Most genomic epidemiology methods focus on SNPs because they are frequent, relatively easy to call accurately, and accumulate in a roughly regular way. Larger changes are real evolutionary events too, but they are harder to detect reliably with short-read data and are often excluded from distance calculations [1].

### Functional consequences

Within a protein-coding gene, mutations are described by their effect:

| Type | Effect |
|------|--------|
| **Synonymous** | Changes the codon but not the amino acid. |
| **Nonsynonymous** (missense) | Changes the amino acid. |
| **Nonsense** | Creates a premature stop codon. |
| **Frameshift** | An indel that is not a multiple of three bases, shifting the reading frame. |
| **Regulatory** | Falls outside the coding sequence but changes when or how much a gene is expressed. |

Many mutations have little effect on fitness. Others, such as a single amino acid change in a drug target, can produce an important phenotype like antimicrobial resistance.

## Mutation rate versus substitution rate

Two rates are easily confused:

| Mutation rate | Substitution rate |
|---------------|-------------------|
| How often new mutations arise | How quickly changes accumulate along evolutionary lineages |
| Usually measured per generation | Usually measured per unit of time (e.g. per site per year) |
| Includes mutations that are later lost | Reflects only changes retained in the lineages we sampled |
| Shaped by DNA replication and repair | Shaped by mutation, selection, drift, and population dynamics |

What we observe when we compare genomes is the result of **substitution**: the mutations that arose *and* survived long enough to be sampled. For outbreak work this is the more useful rate, because it describes how many differences we expect to see between isolates separated by a given amount of time.

## Molecular clocks

If substitutions accumulate at a roughly constant rate, genetic distance between two samples grows with the time since they shared a common ancestor. This is the idea of a **molecular clock**. It is what allows us to ask whether an observed number of SNPs is consistent with the time between two samples.

The clock is a simplification, and several factors complicate it:

- **Rates differ among organisms.** Some pathogens accumulate changes far more slowly than others.
- **Rates differ among lineages** of the same organism.
- **Hypermutators** are strains with defects in DNA repair that mutate much faster than usual, a well-known occurrence in chronic infections such as *Pseudomonas aeruginosa* in cystic fibrosis.
- **Dormancy and generation time** matter. A pathogen that is latent or slowly replicating accumulates fewer changes per unit of time.
- **Selection and recombination** add or remove differences in ways that a simple clock does not capture.

*Mycobacterium tuberculosis* is a classic example of a slowly evolving bacterial pathogen: isolates separated by years can still differ by only a few SNPs. RNA viruses such as influenza evolve far faster, accumulating detectable differences within a single season.

> **A given SNP distance does not have the same epidemiological meaning across organisms.** Five SNPs may be consistent with recent transmission for one pathogen and rule it out for another. Thresholds always need to be set for the specific organism and data.
{: .important}

## Vertical and horizontal inheritance

**Vertical inheritance** is the passing of genetic material from parent to offspring cell. If it were the only process, every gene in a genome would share the same history, and that history would be a branching tree.

**Horizontal gene transfer** moves genetic material between lineages, outside of descent. Imagine a branching tree with an arrow running across from one branch to another: the receiving lineage now carries DNA whose history follows a different path through the tree.

### How genes move between lineages

Bacteria exchange DNA in three main ways:

- **Transformation**: uptake of free DNA from the environment.
- **Transduction**: transfer of DNA by bacteriophages.
- **Conjugation**: direct transfer between cells, typically of plasmids.

The DNA moved is often carried by **mobile genetic elements**: plasmids, transposons, integrons, and other elements that can move within and between genomes. Many antimicrobial resistance and virulence genes are carried this way.

## Homologous recombination

In **homologous recombination**, a stretch of incoming DNA replaces the matching (homologous) region of the recipient genome. Picture a recipient sequence with a segment highlighted where the donor's version has been swapped in.

This matters for genomic epidemiology because:

- **One event can introduce many SNPs.** If the donor is even modestly divergent, the replaced segment can carry dozens of differences at once, all from a single evolutionary event.
- **The contribution of recombination can be measured.** The ratio **r/m** compares the number of substitutions introduced by recombination with the number introduced by mutation.
- **Recombination frequency varies widely among species** [2]. Some bacteria are highly recombinogenic; others are largely clonal.

### Effects on phylogenetic inference

Recombination breaks the assumption that the whole genome shares one tree:

- **Different regions of the genome can support different trees.**
- **Homoplasy**, the same change appearing independently in different lineages, can arise through recombination or through **convergent evolution** under shared selection pressure. Both make unrelated isolates look more similar.
- **Genetic distances are distorted**, usually inflated, when a recombined segment is counted as many independent mutations.
- For these reasons, many analyses **detect and mask recombination** before building trees or counting SNPs, using tools such as Gubbins [3] and ClonalFrameML [4]. These are covered later in the course.

When recombination is frequent enough, the history of a population is often better described as a **network** than as a single tree.

<details class="hint" markdown="1">
<summary>References for this section</summary>

1. Didelot X, Bowden R, Wilson DJ, Peto TEA, Crook DW (2012). Transforming clinical microbiology with bacterial genome sequencing. *Nature Reviews Genetics* 13:601–612. [doi:10.1038/nrg3226](https://doi.org/10.1038/nrg3226)
2. Vos M, Didelot X (2009). A comparison of homologous recombination rates in bacteria and archaea. *The ISME Journal* 3:199–208. [doi:10.1038/ismej.2008.93](https://doi.org/10.1038/ismej.2008.93)
3. Croucher NJ, Page AJ, Connor TR, *et al.* (2015). Rapid phylogenetic analysis of large samples of recombinant bacterial whole genome sequences using Gubbins. *Nucleic Acids Research* 43:e15. [doi:10.1093/nar/gku1196](https://doi.org/10.1093/nar/gku1196)
4. Didelot X, Wilson DJ (2015). ClonalFrameML: efficient inference of recombination in whole bacterial genomes. *PLoS Computational Biology* 11:e1004041. [doi:10.1371/journal.pcbi.1004041](https://doi.org/10.1371/journal.pcbi.1004041)
</details>

## Clones, plasmids, and genes: what is spreading?

Horizontal gene transfer means an outbreak may involve the spread of a **bacterial clone**, of a **plasmid** moving between different bacteria, or of a **gene** moving between different plasmids. These call for different analyses and different responses.

- ***Streptococcus pneumoniae*** and ***Neisseria gonorrhoeae*** recombine frequently. Recombination has spread vaccine-escape capsule types in pneumococci and resistance-associated alleles in gonococci.
- **Carbapenemase genes** such as *bla*<sub>KPC</sub> spread among many species of Enterobacterales on plasmids. A hospital can see a resistance "outbreak" in which the isolates are unrelated bacteria sharing the same plasmid.
- **Influenza reassortment** is a contrasting mechanism. Influenza has a segmented genome, and when two viruses infect the same cell, whole segments can be swapped. The result again is a genome whose parts have different histories.

> If only the core genome of the bacteria is analyzed, plasmid-mediated spread can be missed entirely. When resistance is the concern, ask whether the clone, the plasmid, or both are being transmitted.
{: .tip}

## Summary

- Mutation creates new variation; substitution rates describe how quickly it accumulates in sampled lineages.
- Evolutionary rates differ among organisms and lineages, so SNP thresholds don't transfer between them.
- Recombination and horizontal gene transfer move DNA between lineages. A single recombination event can add many SNPs.
- Different regions of the same microbial genome may have different evolutionary histories.
