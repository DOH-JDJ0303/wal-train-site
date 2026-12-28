---
layout: activity
section: genomic-relatedness
order: 5
title: "How Much Genome Are You Actually Comparing?"
difficulty: intermediate
nav_title: "Optional: Core Genome and Diversity"
description: Build the core genome for progressively more diverse sets of isolates, then see how the SNP distance between the same two isolates changes along with it.
duration: 30 min
objectives:
  - Compute a reference-free core genome alignment with Parsnp
  - Measure how core genome size responds to added diversity
  - Show that a pairwise SNP distance depends on which other isolates are in the analysis
  - Explain why a SNP threshold does not transfer between sample sets
prerequisites:
  - Completed the lecture [Factors That Impact Genetic Distance](../common-considerations/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
---

<!-- TODO (instructor): two things to finish before running this with a class.
     1. Choose the tier 2, 3, and 4 accessions (criteria are in the hint in step 2)
        and paste them into the accession files.
     2. Run scripts/test-core-genome-diversity.sh and paste the real numbers into
        the blocks marked TODO. The teaching point does not depend on the exact
        values, but learners should see the same numbers you do. -->

The core genome is the sequence present in every isolate being compared. Because it is an **intersection**, it depends on which isolates are included and is not a fixed property of the organism.

In this activity, you'll build the core genome four times, starting with the same isolates and adding more divergent genomes at each step. You'll also follow two isolates that stay in the analysis the whole time. Their assemblies never change, but the SNP distance reported between them often will.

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

Each tier adds diversity on top of the one before it. Tier 1 is three closely related *Escherichia coli* isolates, 10 to 18 SNPs apart, which are the same isolates used in the [MLST and Floc activity](../../classification-subtyping/ecoli-mlst-floc/).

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

Parsnp [3] aligns the genomes to one another and reports the **core genome**: the positions present in every genome in the set. The `-r !` flag lets Parsnp pick a reference from the set itself, and `-c` forces it to keep every genome rather than discarding divergent ones.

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
set1    ...
set2    ...
set3    ...
set4    ...
```
{: .output}

</details>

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
set     genomes core_bp
1       3       ...
2       8       ...
3       13      ...
4       14      ...
```
{: .output}

</details>

{% include question.html id="core-diversity-shrink" %}

## Track one pair across all four sets

Two isolates (`GCA_032856485.1` and `GCA_058079015.1`) are in every set, and neither of them changes. Extract the core SNP alignment from each run and compute their distance:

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

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
set     snps_between_the_fixed_pair
set1    ...
set2    ...
set3    ...
set4    ...
```
{: .output}

</details>

{% include question.html id="core-diversity-pair" %}

<details class="solution" markdown="1">
<summary>Why the distance moved</summary>

Neither isolate changed, but the set of positions used to compare them did. When a genome is
added, any position it does not share is removed from the core. Those positions are removed for
every pair in the analysis, including pairs that were already closely related.

This means the pair is compared over less sequence. Some of the positions where the two isolates
differed were removed along the way, so the SNP count goes down.

The isolates did not become more similar. We are simply comparing less of their genomes.
</details>

{% include question.html id="core-diversity-threshold" %}

## Optional: the other kind of core genome

The core you just measured is a **nucleotide** core: alignable positions. A core can also be defined using **genes**, but the two are not directly comparable. If time allows, annotate the assemblies with Prokka [4] and build a gene-level pangenome:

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

`summary_statistics.txt` reports the number of core genes. Compare it with the nucleotide core in base pairs. Although the two numbers describe the same isolates, they are not interchangeable: one is a count of loci shared across annotations, and the other is a length of alignable sequence.

{% include question.html id="core-diversity-two-cores" %}

## What this shows
{: .no-step}

**The core genome depends on which samples are included.** It contains only the sequence shared
by every genome in the analysis. Adding one divergent genome removes sequence from the
comparison for every pair, including pairs that were already closely related.

**A pairwise SNP distance depends on which other isolates are in the analysis.** The distance
between two isolates is measured over the core produced by the full set. Repeating the analysis
with a different set of isolates can therefore give a different value.

**A SNP threshold does not necessarily transfer between analyses.** A threshold developed using
a narrow set of outbreak isolates is based on a large core. If we apply it to an analysis that
includes more background diversity, the core will be smaller and the SNP counts will be lower,
so isolates can appear more closely related than they would have in the original analysis.
Variant calling also becomes less accurate as diversity increases [1], which adds to the
problem.

**Report the denominator.** Whenever you report a SNP distance, also report the core size in
base pairs and which isolates were in the analysis. Without this information, others cannot
meaningfully compare your count with their own.

How to choose a threshold in the first place, and how to weigh it against background
diversity and epidemiological evidence, is covered in
[Interpreting Phylogenomic Evidence in Outbreak Investigations](../../phylogenomic-evidence/).

**The term "core genome" can mean two different things.** The nucleotide core is a length of
alignable sequence, whereas the gene core is a count of shared loci. Published analyses use both
and do not always say which, so check which definition was used before comparing results.

| | Nucleotide core (Parsnp, snippy-core) | Gene core (Panaroo) |
|---|---|---|
| Unit | Base pairs of alignable sequence | Count of shared loci |
| Depends on | Alignment, reference, coverage | Annotation, clustering threshold |
| Includes intergenic regions | Yes | No |
| Decreases with added diversity | Yes | Yes, and also with annotation quality [2] |

<details class="hint" markdown="1">
<summary>References for this activity</summary>

1. Bush SJ, Foster D, Eyre DW, *et al.* (2020). Genomic diversity affects the accuracy of bacterial single-nucleotide polymorphism-calling pipelines. *GigaScience* 9:giaa007. [doi:10.1093/gigascience/giaa007](https://doi.org/10.1093/gigascience/giaa007)
2. Tonkin-Hill G, MacAlasdair N, Ruis C, *et al.* (2020). Producing polished prokaryotic pangenomes with the Panaroo pipeline. *Genome Biology* 21:180. [doi:10.1186/s13059-020-02090-4](https://doi.org/10.1186/s13059-020-02090-4)
3. Treangen TJ, Ondov BD, Koren S, Phillippy AM (2014). The Harvest suite for rapid core-genome alignment and visualization of thousands of intraspecific microbial genomes. *Genome Biology* 15:524. [doi:10.1186/s13059-014-0524-x](https://doi.org/10.1186/s13059-014-0524-x)
4. Seemann T (2014). Prokka: rapid prokaryotic genome annotation. *Bioinformatics* 30:2068–2069. [doi:10.1093/bioinformatics/btu153](https://doi.org/10.1093/bioinformatics/btu153)
</details>
