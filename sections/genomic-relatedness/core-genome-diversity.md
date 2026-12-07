---
layout: activity
section: genomic-relatedness
order: 6
title: "How Much Genome Are You Actually Comparing?"
nav_title: "Activity: Core Genome and Diversity"
description: Build the core genome for progressively more diverse sets of isolates and watch it shrink, then watch a fixed pair of closely related isolates change its SNP distance without either isolate changing.
duration: 30 min
objectives:
  - Compute a reference-free core genome alignment with Parsnp
  - Measure how core genome size responds to added diversity
  - Show that a pairwise SNP distance depends on which other isolates are in the analysis
  - Explain why a SNP threshold does not transfer between sample sets
prerequisites:
  - Completed the lecture [Pangenome, Core, and Accessory](../core-and-accessory/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
---

<!-- TODO (instructor): two things to finish before running this with a class.
     1. Choose the tier 2, 3, and 4 accessions (criteria are in the hint in step 2)
        and paste them into the accession files.
     2. Run scripts/test-core-genome-diversity.sh and paste the real numbers into
        the blocks marked TODO. The teaching point does not depend on the exact
        values, but learners should see the same numbers you do. -->

The core genome is the sequence present in every isolate being compared. That sounds like a property of the organism, and it is not: it is an **intersection**, so it depends entirely on which isolates are in the set.

In this activity you will build the core genome four times for the same starting isolates, adding more diverse genomes each time. Two isolates stay in the analysis from beginning to end and never change. You will watch their SNP distance change anyway.

## Set up the software

Create an environment with the NCBI `datasets` tool, Parsnp, and `snp-dists`:

```bash
micromamba create -y -n relatedness -c conda-forge -c bioconda \
  python=3.11 ncbi-datasets-cli parsnp harvesttools snp-dists

micromamba activate relatedness
mkdir -p ~/course/core-diversity && cd ~/course/core-diversity
```

Check that each tool runs:

```bash
datasets --version
parsnp --version
snp-dists -v
```

## Build the four accession lists

Each tier adds diversity on top of the one before it. Tier 1 is three closely related *Escherichia coli* isolates, 10 to 18 SNPs apart — the same isolates used in the [MLST and Floc activity](../../classification-subtyping/ecoli-mlst-floc/).

```bash
cat > tier1.txt << 'EOF'
GCA_032856485.1
GCA_040936765.1
GCA_058079015.1
EOF
```

<details class="hint" markdown="1">
<summary>Instructor: how to choose the remaining tiers</summary>

Each tier should add a clear step up in divergence. Five genomes per tier is plenty.

| Tier | What to add | Rough divergence from tier 1 |
|------|-------------|------------------------------|
| 2 | Same sequence type, unrelated epidemiologically | Hundreds to a few thousand SNPs |
| 3 | Same species, different phylogroup | Tens of thousands of SNPs |
| 4 | One genome from a closely related species (*Shigella* works well, and ties back to the species-concept lecture) | Below the species boundary |

Pick closed or high-quality assemblies so that assembly fragmentation is not a second
variable. Verify each accession downloads before the class.
</details>

```bash
# TODO: paste five accessions per tier
cat > tier2.txt << 'EOF'
EOF

cat > tier3.txt << 'EOF'
EOF

cat > tier4.txt << 'EOF'
EOF

# Each tier is cumulative
cat tier1.txt               > set1.txt
cat tier1.txt tier2.txt     > set2.txt
cat set2.txt tier3.txt      > set3.txt
cat set3.txt tier4.txt      > set4.txt
wc -l set*.txt
```

> You should have four files of increasing length, each containing the one before it.
{: .checkpoint}

## Download the assemblies

```bash
datasets download genome accession --inputfile set4.txt \
  --include genome --filename all.zip
unzip -o -q all.zip

mkdir -p assemblies
for d in ncbi_dataset/data/GC*/; do
  acc=$(basename "$d")
  cp "$d"/*_genomic.fna assemblies/"$acc".fna
done
ls assemblies | wc -l
```

Now make one folder per set, using symbolic links so the assemblies are stored only once:

```bash
for n in 1 2 3 4; do
  mkdir -p set"$n"
  while read -r acc; do
    [ -n "$acc" ] && ln -sf "$PWD/assemblies/$acc.fna" set"$n"/
  done < set"$n".txt
done
ls set1 set4
```

{% include question.html id="core-diversity-predict" %}

## Build the core genome for each set

Parsnp aligns the genomes to one another and reports the **core genome**: the positions present in every genome in the set. The `-r !` flag lets Parsnp pick a reference from the set itself, and `-c` forces it to keep every genome rather than discarding divergent ones.

```bash
for n in 1 2 3 4; do
  parsnp -d set"$n" -r ! -c -p 4 -o out"$n"
done
```

> Parsnp takes a few minutes per set. The last set is the slowest.
{: .note}

Pull the core genome size out of each run:

```bash
for n in 1 2 3 4; do
  size=$(grep -i "core genome" out"$n"/parsnpAligner.log | head -1)
  printf "set%s\t%s\n" "$n" "$size"
done
```

<!-- TODO: paste the expected output here -->
```text
set1    ...
set2    ...
set3    ...
set4    ...
```
{: .output}

Put the numbers in one table so the trend is visible:

```bash
printf "set\tgenomes\tcore_bp\n"
for n in 1 2 3 4; do
  g=$(grep -c . set"$n".txt)
  bp=$(grep -oiP 'core genome\D*\K[0-9]+' out"$n"/parsnpAligner.log | head -1)
  printf "%s\t%s\t%s\n" "$n" "$g" "$bp"
done
```

<!-- TODO: paste the expected output here -->
```text
set     genomes core_bp
1       3       ...
2       8       ...
3       13      ...
4       14      ...
```
{: .output}

{% include question.html id="core-diversity-shrink" %}

## Track one pair across all four sets

This is the part that matters. Two isolates — `GCA_032856485.1` and `GCA_058079015.1` — are in every set, and neither of them changes. Extract the core SNP alignment from each run and compute their distance:

```bash
for n in 1 2 3 4; do
  harvesttools -i out"$n"/parsnp.ggr -S out"$n"/core_snps.fa
done

printf "set\tsnps_between_the_fixed_pair\n"
for n in 1 2 3 4; do
  d=$(snp-dists -q out"$n"/core_snps.fa \
      | awk -F'\t' 'NR==1{for(i=2;i<=NF;i++) if($i ~ /032856485/) c=i} \
                    $1 ~ /058079015/ {print $c}')
  printf "set%s\t%s\n" "$n" "$d"
done
```

<!-- TODO: paste the expected output here -->
```text
set     snps_between_the_fixed_pair
set1    ...
set2    ...
set3    ...
set4    ...
```
{: .output}

{% include question.html id="core-diversity-pair" %}

<details class="solution" markdown="1">
<summary>Why the distance moved</summary>

Neither isolate changed. What changed is the set of positions both of them are *compared
at*. Each new genome removes from the core any position it does not share, and those
positions are removed for every pair in the analysis — including the two isolates that
were already closely related.

So the pair is now being compared over a smaller stretch of genome. Some of the positions
where they differed have been dropped along with everything else the new genomes do not
share, and their SNP count falls.

The pair did not become more similar. The measurement got smaller.
</details>

{% include question.html id="core-diversity-threshold" %}

## Optional: the other kind of core genome

The core you just measured is a **nucleotide** core: alignable positions. A core defined over **genes** is a different object, and the lecture noted that the two are not comparable. If you have time, annotate the assemblies and build a gene-level pangenome:

```bash
micromamba create -y -n pangenome -c conda-forge -c bioconda prokka panaroo
micromamba activate pangenome

mkdir -p gff
for f in set4/*.fna; do
  acc=$(basename "$f" .fna)
  prokka --outdir "prokka/$acc" --prefix "$acc" --cpus 4 --quiet "$f"
  cp "prokka/$acc/$acc.gff" gff/
done

panaroo -i gff/*.gff -o panaroo_out --clean-mode strict -t 4
grep -c "" panaroo_out/core_gene_alignment.aln 2>/dev/null
head -3 panaroo_out/summary_statistics.txt
```

> Prokka takes a few minutes per genome, so this step is much slower than the rest of the activity. Run it as a demonstration rather than a timed exercise.
{: .warning}

`summary_statistics.txt` reports the number of core genes. Compare it with the nucleotide core in base pairs. The two numbers describe the same isolates and are not interchangeable: one is a count of loci shared across annotations, the other a length of alignable sequence.

{% include question.html id="core-diversity-two-cores" %}

## What this shows
{: .no-step}

**The core genome is a property of your sample set, not of the organism.** It is the
intersection of everything in the analysis. Adding one divergent genome removes sequence
from the comparison for every pair, including pairs that were already close together.

**A pairwise SNP distance depends on which other isolates are in the run.** This is the
uncomfortable consequence. The number you report for two isolates is not a measurement of
those two isolates alone — it is a measurement made over whatever core the whole set
happened to produce. Re-run the analysis with different isolates included and the number
changes.

**So a SNP threshold does not transfer.** A threshold calibrated on a tight set of
outbreak isolates was calibrated over a large core. Applied to an analysis that included
background diversity, the same threshold is now being used on distances computed over a
smaller core, which systematically produces smaller numbers. Isolates will appear closer
than the calibration intended.

**Report the denominator.** Whenever you report a SNP distance, report the core size in
base pairs alongside it, and which isolates were in the analysis. A count without its
denominator cannot be compared with anything.

How to choose a threshold in the first place, and how to weigh it against background
diversity and epidemiological evidence, is covered in
[Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

**Two things are both called the core genome.** The nucleotide core is a length of
alignable sequence; the gene core is a count of shared loci. Published analyses use both
and rarely say which, so a core-SNP paper and a core-gene paper are not reporting on the
same object.

| | Nucleotide core (Parsnp, snippy-core) | Gene core (Panaroo, cgMLST) |
|---|---|---|
| Unit | Base pairs of alignable sequence | Count of shared loci |
| Depends on | Alignment, reference, coverage | Annotation, clustering threshold |
| Includes intergenic regions | Yes | No |
| Shrinks with diversity | Yes | Yes, and also with annotation quality |
