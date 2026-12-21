---
layout: activity
section: genomic-relatedness
order: 2
title: "Absolute or Relative? Comparing Measles Genomes"
nav_title: "Activity: Absolute and Relative Distances"
description: Align three measles genomes and compare them as relative and absolute distances, then see how counting only A, C, G and T can change what the differences tell you.
duration: 20 min
objectives:
  - Download virus genomes from NCBI with the `datasets` command-line tool
  - Align genomes with MAFFT and count pairwise differences with `snp-dists`
  - Explain why relative distances are hard to interpret when differences are small compared to the genome
  - Show how the choice of what counts as a difference can change a comparison
prerequisites:
  - Completed the lecture [How We Measure Differences](../measuring-differences/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
---

<!-- TODO (instructor): run scripts/test-measles-distances.sh and paste its output into
     the blocks marked TODO below. Then fill in the pair names in the sample answers for
     the questions measles-absolute and measles-acgt in _data/questions.yml. -->

In [How We Measure Differences](../measuring-differences/), we saw that a distance can be expressed as an **absolute** count of differences or as a **relative** value, such as a percentage of everything compared. In this activity, you'll compare the same three genomes both ways and see which one is easier to interpret.

The genomes are measles viruses sequenced by the Washington State Public Health Laboratories (WAPHL). A measles genome is only about 16,000 bases long, and genomes from closely related cases differ at just a handful of positions.

## Set up the software

Create an environment with the NCBI `datasets` tool, MAFFT and `snp-dists`:

```bash
micromamba create -y -n distances -c conda-forge -c bioconda \
  ncbi-datasets-cli mafft snp-dists

micromamba activate distances
mkdir -p ~/course/measles && cd ~/course/measles
```

Check that each tool runs:

```bash
datasets --version
mafft --version
snp-dists -v
```

## Download the genomes

Download all three genomes from NCBI in one package:

```bash
datasets download virus genome accession PZ988141.1 QB017949.1 PZ017009.1 \
  --filename measles.zip
unzip -o measles.zip
cp ncbi_dataset/data/genomic.fna measles.fna
```

The file should contain three sequences. List their names:

```bash
grep ">" measles.fna
```

```text
>QB017949.1 Measles virus genotype D8 strain MVs/Washington.USA/34.2026/WAPHL-853557, complete genome
>PZ988141.1 Measles virus genotype D8 strain MVs/Washington.USA/Jun.25/1087, complete genome
>PZ017009.1 Measles virus genotype D8 strain MVs/Washington.USA/05.2026/5[D8], complete genome
```
{: .output}

## Align the genomes

Line the three genomes up with MAFFT:

```bash
mafft --auto measles.fna > measles_aln.fasta
```

Every sequence in an alignment has the same length, including any gaps added to line them up. Save that length so you can use it in the next step:

```bash
ALN_LEN=$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' measles_aln.fasta)
echo "$ALN_LEN"
```

```text
15865
```
{: .output}

## Look at the differences as percentages

Count the differences between each pair of genomes with `snp-dists`, then divide each count by the alignment length:

```bash
snp-dists -a -m measles_aln.fasta \
  | awk -v len="$ALN_LEN" '$1 < $2 {printf "%s\t%s\t%.3f%%\n", $1, $2, 100 * $3 / len}'
```

Here's what each part does:

- `-a` counts **every** difference, including ambiguous bases (such as `N`) and gaps, not just changes between A, C, G and T.
- `-m` prints the results in long format, with one row per pair of genomes instead of a matrix.
- `awk` keeps each pair once and turns each count into a percentage of the alignment length.

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      2.389%
PZ017009.1      QB017949.1      1.544%
PZ017009.1      PZ988141.1      1.254%
```
{: .output}

{% include question.html id="measles-relative" %}

## Look at the differences as counts

Now run the same comparison, but keep the counts as they are:

```bash
snp-dists -a -m measles_aln.fasta | awk '$1 < $2'
```

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      379
PZ017009.1      QB017949.1      245
PZ017009.1      PZ988141.1      199
```
{: .output}

{% include question.html id="measles-absolute" %}

## Count only A, C, G and T

Finally, run `snp-dists` without `-a`. By default, it only counts a difference where both genomes have one of A, C, G or T, so positions with an ambiguous base or a gap in either genome are skipped:

```bash
snp-dists -m measles_aln.fasta | awk '$1 < $2'
```

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      218
PZ017009.1      QB017949.1      219
PZ017009.1      PZ988141.1      12
```
{: .output}

{% include question.html id="measles-acgt" %}

## What this shows
{: .no-step}

**Small differences get lost in percentages.** When genomes are closely related, the differences are a tiny fraction of the genome, so every relative distance rounds to nearly the same small number. This relative form of a Hamming distance has a name, the **p-distance**: the differing positions divided by the positions compared (Nei and Kumar, *Molecular Evolution and Phylogenetics*, 2000). The same differences as whole counts are much easier to compare. This is why closely related genomes, like those in an outbreak, are usually compared by counting differences. A count still needs its denominator, though: always report what was compared alongside it.

**What counts as a difference matters.** Ambiguous bases and gaps can come from low coverage or failed amplification as well as from real insertions and deletions. Counting them as differences treats missing data as real change. Skipping them treats real indels as missing. Neither choice is always right, but the choice can change which genomes look most closely related, so it should always be reported. This is the distinction between absent and missing features from [How We Measure Differences](../measuring-differences/#how-missing-data-is-handled).
