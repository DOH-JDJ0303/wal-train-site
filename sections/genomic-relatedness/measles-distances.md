---
layout: activity
section: genomic-relatedness
order: 2
title: "What Counts as a Difference? Comparing Measles Genomes"
difficulty: introductory
activity_id: measles-distances
nav_title: "Optional: What Counts as a Difference"
description: Align three measles genomes and count the differences between them three ways, then work out why the counts disagree and which one to use.
duration: 20 min
objectives:
  - Download virus genomes from NCBI with the `datasets` command-line tool
  - Align genomes with MAFFT and count pairwise differences with `snp-dists`
  - Explain why relative distances are hard to interpret when differences are small compared to the genome
  - Work out whether the gaps in an alignment are real deletions or sequence that was never determined
  - Show how the choice of what counts as a difference can change a comparison
prerequisites:
  - Completed the lecture [How We Measure Differences](../measuring-differences/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
---

<!-- TODO (instructor): three output blocks below are still marked TODO, in the
     "Why the two counts differ" section: the per-genome counts of ambiguous bases and
     gaps, and the first and last two lines of each aligned sequence. Run
     scripts/test-measles-distances.sh and paste the matching sections of
     expected_outputs.md into them. -->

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
>QB017949.1 Measles virus genotype D8 strain MVs/Washington.USA/34.2026/WAPHL-853557, complete genome
>PZ988141.1 Measles virus genotype D8 strain MVs/Washington.USA/Jun.25/1087, complete genome
>PZ017009.1 Measles virus genotype D8 strain MVs/Washington.USA/05.2026/5[D8], complete genome
```
{: .output}

</details>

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
15865
```
{: .output}

</details>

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      2.389%
PZ017009.1      QB017949.1      1.544%
PZ017009.1      PZ988141.1      1.254%
```
{: .output}

</details>

{% include question.html id="measles-relative" %}

## Look at the differences as counts

Now run the same comparison, but keep the counts as they are:

```bash
snp-dists -a -m measles_aln.fasta | awk '$1 < $2'
```

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      379
PZ017009.1      QB017949.1      245
PZ017009.1      PZ988141.1      199
```
{: .output}

</details>

{% include question.html id="measles-absolute" %}

## Count only A, C, G and T

Finally, run `snp-dists` without `-a`. By default, it only counts a difference where both genomes have one of A, C, G or T, so positions with an ambiguous base or a gap in either genome are skipped:

```bash
snp-dists -m measles_aln.fasta | awk '$1 < $2'
```

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
This is snp-dists 1.2.0
Will use 1 threads.
Read 3 sequences of length 15865
PZ988141.1      QB017949.1      218
PZ017009.1      QB017949.1      219
PZ017009.1      PZ988141.1      12
```
{: .output}

</details>

{% include question.html id="measles-acgt" %}

## Why the two counts differ

Both runs read the same alignment, so every difference that disappeared was at a position where
at least one genome had something other than A, C, G or T. The count dropped for every pair, but
by very different amounts:

| Pair | All differences | A, C, G and T only | Difference between the two counts |
|---|---|---|---|
| PZ017009.1 / PZ988141.1 | 199 | 12 | 187 |
| PZ988141.1 / QB017949.1 | 379 | 218 | 161 |
| PZ017009.1 / QB017949.1 | 245 | 219 | 26 |

Almost all of the 199 differences between PZ017009.1 and PZ988141.1 came from those positions.
Which count is better depends on what they are. An ambiguous base is missing data, but a gap
might be a real deletion, and a deletion is a difference we would want to count.

### Ambiguous bases, or gaps?

The two have different meanings. An **ambiguous base** (`N`) is missing data by definition: the
base could not be determined, usually from low coverage or a failed amplicon. A **gap** (`-`) is
not so clear. It can mean one genome genuinely lacks sequence the others have, which is a real
difference, or that the sequence was simply never determined. Count both in each aligned
sequence:

```bash
awk 'BEGIN {print "sequence\tNs\tgaps"}
     /^>/ {if (name != "") print name "\t" n "\t" g; name = substr($1, 2); n = 0; g = 0; next}
     {seq = toupper($0); n += gsub(/N/, "", seq); g += gsub(/-/, "", seq)}
     END {print name "\t" n "\t" g}' measles_aln.fasta
```

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
sequence        Ns      gaps
QB017949.1      0       161
PZ988141.1      0       0
PZ017009.1      0       187
```
{: .output}

</details>

Gaps account for most of it. A deletion that size would be unusual in a measles genome, but we
cannot rule it out from the count alone. To find out, we need to look at where the gaps are.

### Where the gaps are

Print the first two lines of each aligned sequence, which is the first 120 aligned positions:

```bash
awk '/^>/ {c = 0} ++c <= 4' measles_aln.fasta
```

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
>QB017949.1 Measles virus genotype D8 strain MVs/Washington.USA/34.2026/WAPHL-853557, complete genome
------------------------------------------------------------
-------caggagcaggattagagatatccgagatggccacacttttaaggagcttagca
ttgttcaaaagaaacaaggacaaaccacccattacatcaggatccggtggagccatcaga
>PZ988141.1 Measles virus genotype D8 strain MVs/Washington.USA/Jun.25/1087, complete genome
ggtaaggatagatcaatcaatgatcatattctagtacacttaggattcaagatcctatta
tcagggacaggagcaggattagagatatccgagatggccacacttttaaggagcttagca
ttgttcaaaagaaacaaggacaaaccacccattacatcaggatccggtggagccatcaga
>PZ017009.1 Measles virus genotype D8 strain MVs/Washington.USA/05.2026/5[D8], complete genome
------------------------------------------------------------
---------------------------------atggccacacttttaaggagcttagca
ttgttcaaaagaaacaaggacaaaccacccattacatcaggatccggtggagccatcaga
```
{: .output}

</details>

The gaps are in a block at the very start, in the genomes whose sequence begins later than the
others. Now look at the other end, by printing the last two lines of each sequence:

```bash
awk '/^>/ {if (name != "") print name ORS p2 ORS p1; name = $0; p1 = ""; p2 = ""; next}
     {p2 = p1; p1 = $0}
     END {print name ORS p2 ORS p1}' measles_aln.fasta
```

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
>QB017949.1 Measles virus genotype D8 strain MVs/Washington.USA/34.2026/WAPHL-853557, complete genome
------------------------------------------------------------
-------------------------
>PZ988141.1 Measles virus genotype D8 strain MVs/Washington.USA/Jun.25/1087, complete genome
ctccggaaccctaaccctgctctaggtagttaggcattatttgcaatatattaaagaaaa
ctttgaaaatacgaagtttctattc
>PZ017009.1 Measles virus genotype D8 strain MVs/Washington.USA/05.2026/5[D8], complete genome
------------------------------------------------------------
-------------------------
```
{: .output}

</details>

The same pattern appears at this end.

### What terminal gaps actually are

A block of gaps at the end of an alignment is rarely a real biological difference. It usually
comes from how the sequence was produced and trimmed. For example, reads may have been clipped
at the ends, primer regions may have been removed, or the sequence may cover less of the genome
because it was assembled against a different reference. These bases were most likely never
determined, rather than lost from the genomes.

A gap in the middle of the alignment is more likely to be real. A deletion carried by two
genomes but not a third tells us something about how they are related, and dropping `-a` would
ignore it. Counting everything treats missing data as change, whereas counting only A, C, G and
T treats real indels as missing. For this reason, look at where the gaps are before choosing
which count to use.

Here, the gaps are at the ends and come from trimming, so the A, C, G and T counts are the
better choice. With `-a`, every trimmed position was counted as a difference, which added to the
distances and produced the apparent gradient of 199, 245 and 379. Without it, two genomes differ
at only 12 positions, and the third differs from both by about 218.

## What this shows
{: .no-step}

**Small differences get lost in percentages.** When genomes are closely related, the differences are a tiny fraction of the genome, so every relative distance rounds to nearly the same small number. This relative form of a Hamming distance has a name, the **p-distance**: the differing positions divided by the positions compared (Nei and Kumar, *Molecular Evolution and Phylogenetics*, 2000). The same differences as whole counts are much easier to compare. This is why closely related genomes, like those in an outbreak, are usually compared by counting differences. A count still needs its denominator, though: always report what was compared alongside it.

**What counts as a difference matters.** Ambiguous bases and gaps can come from low coverage or failed amplification as well as from real insertions and deletions. Counting them as differences treats missing data as real change. Skipping them treats real indels as missing. Neither choice is always right, but the choice can change how closely related the genomes appear, so it should always be reported. This is the distinction between absent and missing features from [How We Measure Differences](../measuring-differences/#how-missing-data-is-handled).

**Find out where the missing data is.** Counting ambiguous bases and gaps per genome takes one command, and locating them takes another. Here they were terminal gaps from trimming, and counting them as differences changed which genomes looked related. A sample that was trimmed more than the rest can appear distant from everything else in the run, which can be mistaken for a biological signal.
