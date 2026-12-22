---
layout: lecture
section: population-genomics
order: 1
title: Why Evolution Matters
description: Why genomic similarity is evidence of shared ancestry but not necessarily of recent transmission, and the evolutionary forces that shape microbial populations.
objectives:
  - Describe the evolutionary forces that shape microbial genomes and populations.
  - Explain why genomic similarity alone does not establish recent transmission.
---

## Five SNPs apart: same outbreak?

Two bacterial isolates from different patients differ by five SNPs. Are the patients part of the same outbreak?

It is tempting to answer with a threshold, but the same number of SNPs can mean very different things depending on the organism and the data. To interpret it, we need to know:

- **How quickly does the organism evolve?** Five SNPs may represent weeks of evolution in one pathogen and decades in another.
- **How often does it recombine?** A single recombination event can introduce many SNPs at once.
- **How much diversity exists in the background population and within a host?** If unrelated isolates in the community are often this similar, five SNPs is not unusual.
- **What portion of the genome was compared?** Five SNPs across the core genome does not mean the same thing as five SNPs across the whole genome.
- **How much time elapsed between the two samples?** More time allows more differences to accumulate.

Each of these is a question about evolution, and we will work through them in the rest of this section.

> **Genomic similarity is evidence of shared ancestry, but not necessarily of recent transmission.** Two isolates can be nearly identical because one infected the other, because both came from a common source, or because they belong to a lineage that has spread widely without much change.
{: .important}

## The forces that shape microbial populations

Several evolutionary processes act together on every microbial population:

- **Mutation** creates new genetic variation.
- **Recombination and horizontal gene transfer** move genetic material between lineages, sometimes between distantly related organisms.
- **Natural selection** changes the frequency of variants according to their effect on survival and reproduction.
- **Genetic drift** changes variant frequencies by chance, especially in small populations.
- **Gene flow** moves variants between populations, for example when a strain spreads to a new region or host.
- **Population bottlenecks and founder effects** occur when a population is reduced to a few individuals, such as during transmission to a new host. Whatever variation those few carry, by chance, becomes the starting point for the new population.

Mutation and recombination generate variation, while selection, drift, gene flow, and bottlenecks determine which variation persists and where it ends up.

## Selection and fitness

| Process | What happens |
|---------|--------------|
| **Positive selection** | Advantageous variants increase in frequency. |
| **Purifying selection** | Harmful variants are removed. |
| **Genetic drift** | Variant frequencies change by chance, regardless of their effect. |

Many mutations have little or no effect on fitness. These are called **neutral**, and their fate is decided mostly by drift. Much of the variation we use to track transmission, such as many synonymous SNPs, is thought to be close to neutral, which is part of why it accumulates in a roughly clock-like way.

Fitness also depends on the environment. A mutation that gives antibiotic resistance is strongly favored in a patient receiving that antibiotic, but may carry a cost in its absence. The same variant can be beneficial, neutral, or harmful in different settings.

## Evolution happens at several scales

Microbial evolution happens over very different time scales and population sizes:

- **Within a host**, a pathogen population diversifies during infection and can adapt to the host, to treatment, and to the immune response.
- **During transmission**, often only a small number of cells pass to the next host, which acts as a bottleneck.
- **In local and regional populations**, lineages circulate, persist, and spread between hosts, facilities, and communities.
- **Over the long term**, lineages diversify and eventually form distinct clades and species.

Outbreak investigations mostly focus on the within-host and local scales, but we interpret them against diversity that built up over much longer periods.

> **Public health example:** antimicrobial-resistant lineages emerge and expand under antibiotic selection pressure. A resistant lineage can become common across hospitals and regions, so finding two closely related resistant isolates may reflect the success of the lineage rather than direct transmission between the two patients.
{: .note}

## Summary

- Evolution is not simply the accumulation of mutations over time. Selection, drift, recombination, gene flow, and bottlenecks all shape the variation we observe.
- Whether a given number of SNPs suggests recent transmission depends on evolutionary rate, recombination, background diversity, the genome region compared, and the time between samples.
- Genomic similarity shows shared ancestry. Recent transmission is one explanation among several.
