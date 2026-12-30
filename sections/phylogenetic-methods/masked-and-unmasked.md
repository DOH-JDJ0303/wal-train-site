---
layout: activity
section: phylogenetic-methods
order: 3
title: "Masked and Unmasked"
difficulty: advanced
activity_id: masked-and-unmasked
nav_title: "Optional: Masking Recombination"
description: Call variants on six E. coli assemblies, mask the recombinant regions, and build a tree before and after, then check which set of branch lengths matches the SNP distances.
duration: 40 min read, 90 min hands-on
objectives:
  - Call core genome variants from assemblies with Snippy
  - Detect and mask candidate recombinant regions with Gubbins
  - Build trees from the masked and unmasked alignments using the same evolutionary model
  - Describe how masking changed the placement of two isolates, and what that changes about the conclusion
  - Convert branch lengths into nucleotide differences and compare them with pairwise SNP distances
  - Show that branch lengths only match the SNP distances once the model is told how many constant sites were removed
prerequisites:
  - Completed the lecture [Factors That Impact Tree Interpretation](../interpreting-trees/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
  - About 8 GB of memory and 10 GB of free disk space
---

<!-- TODO (instructor): every output block below is still marked TODO. Each one
     carries an `output:` marker, so run the pipeline and fill them in with:
         scripts/run-all-activities.sh -c -f masked-and-unmasked
         scripts/fill-expected-outputs.py --results activity-outputs
     The summary table in the last step has no marker and is filled by hand from
     activity-outputs/masked-and-unmasked/expected_outputs.md. The teaching
     points do not depend on the exact values, but learners should see the same
     numbers you do.

     Two things to check while verifying:
     1. Gubbins must predict at least one recombinant region on the branches
        leading to 2021JQ-00471 and 2023JQ-00512, or steps 6 and 7 have nothing
        to show. If it predicts none, add more background isolates from the same
        collection rather than lowering the Gubbins thresholds.
     2. Four of these assemblies have more than one version in GENBANK. The
        accessions below are the latest version of each as of the time of
        writing. Re-check them before a class, because `datasets` resolves an
        unversioned accession to the current version and the alignment length
        will shift if a version changes. -->

A tree is only as good as the alignment it was built from. In [Factors That Impact Tree Interpretation](../interpreting-trees/#recombination), we saw that recombination can import hundreds of differences in a single event, and that the evolutionary model has no way to recognize them as one event. In this activity, you'll watch that happen to a real collection, and then correct it.

You have six *Escherichia coli* isolates sequenced by the Washington State Public Health Laboratories (WAPHL). Two of them, **2021JQ-00471** and **2023JQ-00512**, move a long way when the recombinant regions are masked. The other four stay where they are, which is what makes the change easy to see.

| Sample | GENBANK accession | Role in this activity |
|---|---|---|
| 2020JQ-00052 | GCA_020824495.1 | Reference for variant calling |
| 2020JQ-00056 | GCA_020824755.4 | Background |
| 2021JQ-00003 | GCA_020693885.4 | Outgroup |
| 2021JQ-00471 | GCA_022477255.1 | Moves when masked |
| 2023JQ-00512 | GCA_032848785.2 | Moves when masked |
| 2023JQ-00659 | GCA_035079705.1 | Background |

Six genomes is a small collection for this kind of analysis, chosen so that every step finishes in a few minutes. Gubbins has less information to work with in a set this size, so treat the regions it reports here as a demonstration rather than a finished result.

## Set up the software

Create an environment with the tools for the whole activity:

```bash
micromamba create -y -n masking -c conda-forge -c bioconda \
  ncbi-datasets-cli 'snippy=4.6.0' gubbins snp-sites snp-dists \
  'iqtree=2.4.0' r-ape

micromamba activate masking
mkdir -p ~/course/masking && cd ~/course/masking
```

If you already made a `masking` environment before, remove it first, because `micromamba create` leaves an existing environment alone and the pinned versions below would not take effect:

```bash
micromamba env remove -y -n masking
```

Two of these are pinned on purpose. The `iqtree` package now resolves to IQ-TREE 3, which installs its program as `iqtree3` and provides no `iqtree2`, so the commands later in this activity would not be found. Pinning `iqtree=2.4.0` keeps the program named `iqtree2`, as it is in [Factors That Impact Tree Interpretation](../interpreting-trees/#ascertainment-bias). Pinning `snippy=4.6.0` keeps the newest Snippy, which the solver otherwise drops to an older release.

Check that each one runs:

```bash
datasets --version
snippy --version
run_gubbins.py --version
snp-sites -V
snp-dists -v
iqtree2 --version
```

<!-- output: tool-versions -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
datasets version: 18.44.1
snippy 4.6.0
/home/jdj0303/micromamba/envs/masking/lib/python3.9/site-packages/gubbins/__init__.py:12: UserWarning: pkg_resources is deprecated as an API. See https://setuptools.pypa.io/en/latest/pkg_resources.html. The pkg_resources package is slated for removal as early as 2025-11-30. Refrain from using this package or pin to Setuptools<81.
  import pkg_resources
3.4
snp-sites 2.5.1
snp-dists 0.8.2
IQ-TREE multicore version 2.4.0 for Linux x86 64-bit built Feb 12 2025
```
{: .output}

</details>

> Snippy pins several dependencies, so this environment can take 10 minutes or more to solve. Build it before the session rather than during it.
{: .tip}

> Snippy's pins also hold back the tools installed alongside it, so expect Gubbins 3.4 and `snp-dists` 0.8.2 rather than the current releases. Every option used in this activity works in those versions. If you install the tools in separate environments instead, check the Gubbins output file names, which have changed between releases.
{: .note}

## Download the assemblies

Write the six accessions to a file, then download them in one package:

```bash
cat > accessions.txt << 'EOF'
GCA_020824495.1
GCA_020824755.4
GCA_020693885.4
GCA_022477255.1
GCA_032848785.2
GCA_035079705.1
EOF

datasets download genome accession --inputfile accessions.txt \
  --include genome --filename ecoli.zip
unzip -o -q ecoli.zip
```

The assemblies arrive in one directory per accession, named by accession rather than by isolate. Rename them so the tree is labeled with sample names:

```bash
cat > names.tsv << 'EOF'
GCA_020824495.1	2020JQ-00052
GCA_020824755.4	2020JQ-00056
GCA_020693885.4	2021JQ-00003
GCA_022477255.1	2021JQ-00471
GCA_032848785.2	2023JQ-00512
GCA_035079705.1	2023JQ-00659
EOF

mkdir -p assemblies
while IFS=$'\t' read -r acc name; do
  cat ncbi_dataset/data/"$acc"/*.fna > assemblies/"$name".fna
done < names.tsv

ls -s assemblies
```

<!-- output: ls-s-assemblies -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
total 29236
4952 2020JQ-00052.fna
4820 2020JQ-00056.fna
4868 2021JQ-00003.fna
4748 2021JQ-00471.fna
4820 2023JQ-00512.fna
5028 2023JQ-00659.fna
```
{: .output}

</details>

The reference also needs to be on its own, because Snippy takes it separately from the isolates it is comparing:

```bash
cp assemblies/2020JQ-00052.fna reference.fna
grep -c ">" reference.fna
wc -c < reference.fna
```

<!-- output: reference-contigs-and-file-size -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
108
5068431
```
{: .output}

</details>

> The reference is one of the isolates in the collection. That is common in outbreak work, and it means 2020JQ-00052 has no variants called against itself, so it sits at zero distance from the reference by construction. [Factors That Impact Genetic Distance](../../genomic-relatedness/common-considerations/) covers what else the choice of reference affects.
{: .note}

## Call variants against the reference

Snippy was written for reads, but it can take an assembly instead. With `--ctgs`, it breaks the assembly into simulated reads and maps those to the reference, which lets you run the same pipeline on data you only have as assemblies.

Run it once per isolate:

```bash
for name in 2020JQ-00056 2021JQ-00003 2021JQ-00471 2023JQ-00512 2023JQ-00659; do
  snippy --cpus 4 --outdir "snippy/$name" \
         --ref reference.fna --ctgs "assemblies/$name.fna" \
         --force
done
```

Each run writes a directory holding the variants Snippy called for that isolate. Count them:

```bash
for d in snippy/*/; do
  printf "%s\t%s\n" "$(basename "$d")" "$(grep -vc '^#' "$d/snps.vcf")"
done
```

<!-- output: variants-called-per-isolate -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
2020JQ-00056	32
2021JQ-00003	15529
2021JQ-00471	29
2023JQ-00512	1651
2023JQ-00659	507
```
{: .output}

</details>

Now combine the per-isolate results into one alignment. `snippy-core` writes two files you'll use: `core.aln`, which holds only the variable positions, and `core.full.aln`, which holds every reference position, variable or not.

```bash
snippy-core --ref reference.fna --prefix core snippy/*/
```

<!-- output: snippy-core -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
Processing contig: ABDTZW010000094.1
Processing contig: ABDTZW010000095.1
Processing contig: ABDTZW010000096.1
Processing contig: ABDTZW010000097.1
Processing contig: ABDTZW010000098.1
Processing contig: ABDTZW010000099.1
Processing contig: ABDTZW010000100.1
Processing contig: ABDTZW010000101.1
Processing contig: ABDTZW010000102.1
Processing contig: ABDTZW010000103.1
Processing contig: ABDTZW010000104.1
Processing contig: ABDTZW010000105.1
Processing contig: ABDTZW010000106.1
Processing contig: ABDTZW010000107.1
Processing contig: ABDTZW010000108.1
Generating core.full.aln
Creating TSV file: core.txt
Running: snp-sites -c -o core.aln core.full.aln
You can mask columns using '--mask BEDFILE --mask-char X'
Done.
```
{: .output}

</details>

Gubbins needs the full alignment, not the SNP alignment, because it looks for regions where differences are unusually dense and cannot measure density without the positions in between. Clean it first, which replaces the characters Snippy uses for low-confidence and absent positions with `N`:

```bash
snippy-clean_full_aln core.full.aln > clean.full.aln
```

{% include question.html id="masking-why-full-aln" %}

## Find and mask the recombinant regions

Run Gubbins on the cleaned alignment. It builds a tree, looks for regions of unusually high SNV density on each branch, records them, and repeats until the set of regions stops changing:

```bash
run_gubbins.py --prefix gubbins --threads 4 clean.full.aln
```

<!-- output: run-gubbins-py-tail-of-the-log -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text

Running Gubbins to detect recombinations...
gubbins -r -v clean.full.aln.gaps.vcf -a 100 -b 10000 -f /home/jdj0303/dev/western-region-leads/wal-train-site/activity-outputs/.work/masked-and-unmasked/tmpn84lvp1d/clean.full.aln -t clean.full.iteration_4.tre -m 3 -p 0.05 -i 1.0 -n 4 /home/jdj0303/dev/western-region-leads/wal-train-site/activity-outputs/.work/masked-and-unmasked/tmpn84lvp1d/clean.full.iteration_4.internal.joint.aln
...done. Run time: 76.86 s

Checking for convergence...
Convergence after 4 iterations: Tree observed before.

Exiting the main loop.

Creating the final output...
...finished. Total run time: 76.87 s
```
{: .output}

</details>

The regions it found are in `gubbins.recombination_predictions.gff`, one line per region, with the branch it was assigned to. Summarize them by branch:

```bash
awk -F'\t' '!/^#/ {
    len = $5 - $4 + 1
    match($9, /taxa="[^"]*"/)
    taxa = substr($9, RSTART + 6, RLENGTH - 7)
    gsub(/^ +| +$/, "", taxa)
    n[taxa]++; bp[taxa] += len
  }
  END { for (t in n) printf "%s\t%d\t%d\n", t, n[t], bp[t] }' \
  gubbins.recombination_predictions.gff | sort -k3,3nr
```

<!-- output: predicted-recombinant-regions-by-branch file: gubbins.recombination_predictions.gff -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
2023JQ-00512	5	114247
2023JQ-00659	5	55902
2021JQ-00471 2023JQ-00512  2023JQ-00659  2020JQ-00056 Reference	431	820765
Reference	2	165
```
{: .output}

[gubbins.recombination_predictions.gff]({{ '/assets/files/masked-and-unmasked/gubbins.recombination_predictions.gff' | relative_url }}) (82.3 kB)

</details>

Each row is a set of isolates that share the predicted regions, the number of regions, and the total length. Note how much of the sequence this accounts for, and which isolates it belongs to.

{% include question.html id="masking-which-isolates" %}

Gubbins records the regions but leaves the alignment intact, so mask them yourself. This replaces every base inside a predicted region with `N` in the isolates it was assigned to, which removes it from everything downstream:

```bash
mask_gubbins_aln.py --aln clean.full.aln \
  --gff gubbins.recombination_predictions.gff \
  --out masked.full.aln
```

Count the masked bases per isolate to confirm it did something:

```bash
awk '/^>/ {if (name != "") print name "\t" n; name = substr($1, 2); n = 0; next}
     {seq = toupper($0); n += gsub(/N/, "", seq)}
     END {print name "\t" n}' masked.full.aln
```

<!-- output: masked-bases-per-isolate -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
2020JQ-00056	27108
2021JQ-00003	55669
2021JQ-00471	27541
2023JQ-00512	26384
2023JQ-00659	30643
Reference	0
```
{: .output}

</details>

## Build both trees with the same model

Reduce each alignment to its variable positions. This is what the lecture calls a core SNV alignment, and it is what most pipelines hand to the tree builder:

```bash
snp-sites -o unmasked.snps.aln clean.full.aln
snp-sites -o masked.snps.aln   masked.full.aln

for f in unmasked.snps.aln masked.snps.aln; do
  printf "%s\t%s\n" "$f" "$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' "$f")"
done
```

<!-- output: variable-positions-before-and-after-masking file: unmasked.snps.aln, masked.snps.aln -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
unmasked.snps.aln	20614
masked.snps.aln	1828
```
{: .output}

[unmasked.snps.aln]({{ '/assets/files/masked-and-unmasked/unmasked.snps.aln' | relative_url }}) (120.9 kB)

[masked.snps.aln]({{ '/assets/files/masked-and-unmasked/masked.snps.aln' | relative_url }}) (10.8 kB)

</details>

The second number is how many variable positions survived masking.

Now build a tree from each one. Both runs use `-m GTR+G`, which fixes the evolutionary model instead of letting IQ-TREE choose one. If each tree were allowed its own model, you could not tell whether a difference between them came from the masking or from the model:

```bash
iqtree2 -s unmasked.snps.aln -m GTR+G -B 1000 -seed 12345 -pre unmasked
iqtree2 -s masked.snps.aln   -m GTR+G -B 1000 -seed 12345 -pre masked
```

`-B 1000` adds ultrafast bootstrap support, and `-seed` fixes the random seed so your numbers match these. Each run writes its tree to `<prefix>.treefile`.

> Fixing the model is a deliberate choice for this comparison, not general advice. For a single tree you would normally let IQ-TREE select the model from the data.
{: .note}

## Compare the two trees

Print both trees, rooted on the outgroup, with an R script that also measures how far apart their topologies are:

```bash
cat > compare.R << 'EOF'
library(ape)
unmasked <- root(read.tree("unmasked.treefile"), "2021JQ-00003", resolve.root = TRUE)
masked   <- root(read.tree("masked.treefile"),   "2021JQ-00003", resolve.root = TRUE)

cat("unmasked:", write.tree(unmasked), "\n")
cat("masked:  ", write.tree(masked), "\n")
cat("Robinson-Foulds distance:", dist.topo(unmasked, masked), "\n")
cat("unmasked total tree length:", sum(unmasked$edge.length), "\n")
cat("masked total tree length:  ", sum(masked$edge.length), "\n")

png("tanglegram.png", width = 1400, height = 900, res = 150)
cophyloplot(unmasked, masked,
            assoc = cbind(unmasked$tip.label, unmasked$tip.label),
            length.line = 4, space = 90, gap = 4, show.tip.label = TRUE)
dev.off()
EOF

Rscript compare.R
```

<!-- output: rscript-compare-r file: tanglegram.png, unmasked.treefile, masked.treefile -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
unmasked: ((((2020JQ-00056:0.0005078605,Reference:0.0035476046):0.0002294359,(2021JQ-00471:0.0003042667,2023JQ-00659:0.0251430815)69:0.002540721)69:0.0194809415,2023JQ-00512:0.0955360241)93:0,2021JQ-00003:2.861239107)Root; 
masked:   (((2020JQ-00056:0.0044767442,Reference:0.0061364377):2.0156e-06,((2021JQ-00471:0.0035457579,2023JQ-00512:0.0073956646)64:0.0005619065,2023JQ-00659:0.0063808565)51:0.0005847905)32:0,2021JQ-00003:3.811521952)Root; 
Robinson-Foulds distance: 4 
Warning message:
In dist.topo(unmasked, masked) :
  Some trees were rooted: topological distances may be spurious.
unmasked total tree length: 3.008529 
masked total tree length:   3.840606 
          1 
```
{: .output}

[tanglegram.png]({{ '/assets/files/masked-and-unmasked/tanglegram.png' | relative_url }}) (22 kB)

[unmasked.treefile]({{ '/assets/files/masked-and-unmasked/unmasked.treefile' | relative_url }}) (207 bytes)

[masked.treefile]({{ '/assets/files/masked-and-unmasked/masked.treefile' | relative_url }}) (207 bytes)

</details>

`tanglegram.png` draws the two trees facing each other with a line joining each isolate to itself. Open it. The isolates whose lines cross are the ones that moved.

{% include question.html id="masking-tanglegram" %}

The Robinson-Foulds distance counts the splits present in one tree and absent in the other, so it tells you how much of the topology changed without telling you which part. Use it to confirm the trees differ, and the tanglegram to see where.

{% include question.html id="masking-conclusion" %}

## Convert branch lengths into nucleotide differences

A tree reports branch lengths in substitutions **per site**, while an outbreak report usually gives a count of differences. To move between them, multiply the distance along the tree by the number of sites, as described in [Factors That Impact Tree Interpretation](../interpreting-trees/#ascertainment-bias).

First get the counts you're aiming for. Run `snp-dists` on both full alignments, which counts the positions where two isolates differ in A, C, G or T and skips masked positions:

```bash
snp-dists -q -m clean.full.aln  | awk '$1 < $2' | sort > dists_unmasked.tsv
snp-dists -q -m masked.full.aln | awk '$1 < $2' | sort > dists_masked.tsv
paste dists_unmasked.tsv dists_masked.tsv | cut -f1,2,3,6
```

`-m` prints one row per pair instead of a matrix, and `-q` suppresses the banner `snp-dists` otherwise writes above its results, which would end up in the saved files.

<!-- output: snp-dists-unmasked-and-masked file: dists_unmasked.tsv, dists_masked.tsv -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
2020JQ-00056	2021JQ-00003	18217	1766
2020JQ-00056	2021JQ-00471	18	14
2020JQ-00056	2023JQ-00512	2028	22
2020JQ-00056	2023JQ-00659	176	18
2020JQ-00056	Reference	34	18
2021JQ-00003	2021JQ-00471	18191	1767
2021JQ-00003	2023JQ-00512	18474	1748
2021JQ-00003	2023JQ-00659	18419	1778
2021JQ-00003	Reference	18526	1781
2021JQ-00471	2023JQ-00512	2012	19
2021JQ-00471	2023JQ-00659	23	16
2021JQ-00471	Reference	31	19
2023JQ-00512	2023JQ-00659	2166	25
2023JQ-00512	Reference	2052	25
2023JQ-00659	Reference	620	23
```
{: .output}

[dists_unmasked.tsv]({{ '/assets/files/masked-and-unmasked/dists_unmasked.tsv' | relative_url }}) (445 bytes)

[dists_masked.tsv]({{ '/assets/files/masked-and-unmasked/dists_masked.tsv' | relative_url }}) (430 bytes)

</details>

Now get the same pairs from the trees. The distance between two tips along the tree is the **patristic distance**, which is the sum of the branch lengths on the path between them:

```bash
cat > patristic.R << 'EOF'
library(ape)
args <- commandArgs(trailingOnly = TRUE)
tree <- read.tree(args[1])
sites <- as.numeric(args[2])
d <- cophenetic(tree)
pairs <- which(upper.tri(d), arr.ind = TRUE)
out <- data.frame(
  s1 = rownames(d)[pairs[, 1]],
  s2 = colnames(d)[pairs[, 2]],
  per_site = d[upper.tri(d)],
  scaled = round(d[upper.tri(d)] * sites, 1)
)
out <- out[order(out$s1, out$s2), ]
write.table(out, sep = "\t", quote = FALSE, row.names = FALSE)
EOF
```

The script needs the number of sites the branch lengths are relative to. IQ-TREE only saw the SNP alignment, so for these two trees that is the number of variable positions. Use the lengths you measured earlier:

```bash
UNMASKED_SNPS=$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' unmasked.snps.aln)
MASKED_SNPS=$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' masked.snps.aln)

Rscript patristic.R unmasked.treefile "$UNMASKED_SNPS"
```

<!-- output: patristic-distances-scaled-by-the-snp-alignment-length-no-fconst -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
s1	s2	per_site	scaled
2020JQ-00056	2021JQ-00003	2.8814573454	59398.4
2020JQ-00056	2021JQ-00471	0.0035822841	73.8
2020JQ-00056	2023JQ-00512	0.115754262	2386.2
2020JQ-00056	2023JQ-00659	0.0284210989	585.9
2020JQ-00056	Reference	0.0040554651	83.6
2021JQ-00003	2021JQ-00471	2.8835650367	59441.8
2021JQ-00003	2023JQ-00512	2.9567751316	60951
2021JQ-00003	2023JQ-00659	2.9084038515	59953.8
2021JQ-00003	Reference	2.8844970895	59461
2021JQ-00471	2023JQ-00659	0.0254473482	524.6
2021JQ-00471	Reference	0.0066220282	136.5
2023JQ-00512	2021JQ-00471	0.1178619533	2429.6
2023JQ-00512	2023JQ-00659	0.1427007681	2941.6
2023JQ-00512	Reference	0.1187940061	2448.8
2023JQ-00659	Reference	0.031460843	648.5
```
{: .output}

</details>

Compare the `scaled` column with the SNP distances from `snp-dists`. They will not agree, and they will not be close.

{% include question.html id="masking-scaled-mismatch" %}

For comparison, scale the same branch lengths by the size of the reference genome instead:

```bash
REF_BP=$(awk '!/^>/ {len += length($0)} END {print len}' reference.fna)
echo "reference genome: $REF_BP bp"

Rscript patristic.R unmasked.treefile "$REF_BP"
```

<!-- output: patristic-distances-scaled-by-the-reference-genome-size-no-fconst -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
s1	s2	per_site	scaled
2020JQ-00056	2021JQ-00003	2.8814573454	14385301.2
2020JQ-00056	2021JQ-00471	0.0035822841	17884.1
2020JQ-00056	2023JQ-00512	0.115754262	577888.1
2020JQ-00056	2023JQ-00659	0.0284210989	141888.6
2020JQ-00056	Reference	0.0040554651	20246.4
2021JQ-00003	2021JQ-00471	2.8835650367	14395823.6
2021JQ-00003	2023JQ-00512	2.9567751316	14761315.5
2021JQ-00003	2023JQ-00659	2.9084038515	14519828.1
2021JQ-00003	Reference	2.8844970895	14400476.7
2021JQ-00471	2023JQ-00659	0.0254473482	127042.6
2021JQ-00471	Reference	0.0066220282	33059.6
2023JQ-00512	2021JQ-00471	0.1178619533	588410.5
2023JQ-00512	2023JQ-00659	0.1427007681	712415
2023JQ-00512	Reference	0.1187940061	593063.6
2023JQ-00659	Reference	0.031460843	157064.2
```
{: .output}

</details>

This overshoots in the other direction. Neither denominator is right, because the branch lengths themselves are wrong: they came from an alignment in which every position varies.

> The reference genome size and the core alignment length are not the same number. The core is only the part of the reference that could be called in every isolate, so it is always smaller. Report which one you used.
{: .important}

## Tell the model about the constant sites

IQ-TREE can be given the constant positions as counts, without the alignment they came from. `snp-sites -C` reports them, in the order A, C, G, T:

```bash
snp-sites -C clean.full.aln
snp-sites -C masked.full.aln
```

<!-- output: snp-sites-c -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
1232036,1276886,1241294,1221540
1227575,1270734,1236117,1216486
```
{: .output}

</details>

Rebuild both trees with those counts, keeping everything else the same:

```bash
UNMASKED_CONST=$(snp-sites -C clean.full.aln)
MASKED_CONST=$(snp-sites -C masked.full.aln)

iqtree2 -s unmasked.snps.aln -m GTR+G -B 1000 -seed 12345 \
        -fconst "$UNMASKED_CONST" -pre unmasked_const
iqtree2 -s masked.snps.aln   -m GTR+G -B 1000 -seed 12345 \
        -fconst "$MASKED_CONST"   -pre masked_const
```

The branch lengths are now relative to every position that was examined, so the denominator is the constant positions plus the variable ones:

```bash
UNMASKED_TOTAL=$(( $(echo "$UNMASKED_CONST" | tr ',' '+' | bc) + UNMASKED_SNPS ))
MASKED_TOTAL=$(( $(echo "$MASKED_CONST" | tr ',' '+' | bc) + MASKED_SNPS ))
echo "unmasked sites: $UNMASKED_TOTAL"
echo "masked sites:   $MASKED_TOTAL"
```

<!-- output: site-totals -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
unmasked sites: 4992370
masked sites:   4952740
```
{: .output}

</details>

The masked total is smaller, because masking replaced bases with `N` and those positions are no longer counted in either category. Each tree therefore has its own denominator. Now scale both sets of branch lengths:

```bash
Rscript patristic.R unmasked_const.treefile "$UNMASKED_TOTAL"
Rscript patristic.R masked_const.treefile   "$MASKED_TOTAL"
```

<!-- output: patristic-distances-with-fconst file: unmasked_const.treefile, masked_const.treefile -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
s1	s2	per_site	scaled
2020JQ-00056	2021JQ-00003	0.0037988626	18965.3
2020JQ-00056	2021JQ-00471	2.01859e-05	100.8
2020JQ-00056	2023JQ-00512	0.0004139022	2066.4
2020JQ-00056	2023JQ-00659	0.0001098479	548.4
2020JQ-00056	Reference	1.99798e-05	99.7
2021JQ-00003	2021JQ-00471	0.0038133413	19037.6
2021JQ-00003	2023JQ-00512	0.0038994354	19467.4
2021JQ-00003	2023JQ-00659	0.0039030033	19485.2
2021JQ-00003	Reference	0.0038140554	19041.2
2021JQ-00471	2023JQ-00659	9.24912e-05	461.8
2021JQ-00471	Reference	3.53787e-05	176.6
2023JQ-00512	2021JQ-00471	0.0004283809	2138.6
2023JQ-00512	2023JQ-00659	0.0005180429	2586.3
2023JQ-00512	Reference	0.000429095	2142.2
2023JQ-00659	Reference	0.0001250407	624.2

s1	s2	per_site	scaled
2020JQ-00056	2021JQ-00003	0.0003607794	1786.8
2020JQ-00056	2021JQ-00471	3.3133e-06	16.4
2020JQ-00056	2023JQ-00512	4.6488e-06	23
2020JQ-00056	2023JQ-00659	4.1458e-06	20.5
2020JQ-00056	Reference	3.8387e-06	19
2021JQ-00003	2021JQ-00471	0.0003608775	1787.3
2021JQ-00003	2023JQ-00512	0.000362213	1793.9
2021JQ-00003	2023JQ-00659	0.00036171	1791.5
2021JQ-00003	Reference	0.0003604159	1785
2021JQ-00471	2023JQ-00512	3.8933e-06	19.3
2021JQ-00471	2023JQ-00659	3.8053e-06	18.8
2023JQ-00512	2023JQ-00659	5.1408e-06	25.5
Reference	2021JQ-00471	3.9368e-06	19.5
Reference	2023JQ-00512	5.2723e-06	26.1
Reference	2023JQ-00659	4.7693e-06	23.6
```
{: .output}

[unmasked_const.treefile]({{ '/assets/files/masked-and-unmasked/unmasked_const.treefile' | relative_url }}) (208 bytes)

[masked_const.treefile]({{ '/assets/files/masked-and-unmasked/masked_const.treefile' | relative_url }}) (207 bytes)

</details>

Put the four sets of numbers side by side for one pair of isolates, and check which came closest to the SNP distance:

<!-- TODO: paste the expected output here. Keep the row labels; fill the numbers
     from expected_outputs.md once the pipeline has been run. -->

| Pair | `snp-dists` | Tree, no `-fconst` | Tree, with `-fconst` |
|---|---|---|---|
| 2021JQ-00471 / 2020JQ-00056, unmasked | ... | ... | ... |
| 2021JQ-00471 / 2020JQ-00056, masked | ... | ... | ... |

{% include question.html id="masking-fconst-match" %}

> The corrected branch lengths will come close to the SNP distances but will not match them exactly, and should not. `snp-dists` counts the differences you can see, while a branch length estimates the change that occurred, including positions that changed more than once. The model's estimate is expected to be slightly larger.
{: .note}

## What this shows
{: .no-step}

**Masking changed where two isolates sit, not just how long their branches are.** On the unmasked alignment, 2021JQ-00471 and 2023JQ-00512 carry a set of dense differences that the model has to account for as change along their branches. After masking, those differences are gone, and both isolates move to a different part of the tree. Nothing about the isolates changed between the two runs, and both trees were built with the same model, so the difference comes entirely from which positions were in the alignment.

**The recombinant regions were a small part of the genome and a large part of the differences.** The Gubbins output gives you both numbers: the total length of the predicted regions, and how much the pairwise SNP distances fell once they were masked. A pair can drop from hundreds of differences to a handful, which is enough to move it across a typical outbreak threshold. This is why a distance should be reported alongside whether recombination was masked.

**Branch lengths from a SNP-only alignment cannot be converted into a count of differences.** Scaling them by the SNP alignment length, or by the reference genome size, gives numbers that do not resemble the SNP distances. Once IQ-TREE is given the constant-site counts with `-fconst`, the same multiplication produces values close to what `snp-dists` reported. The topology was usable either way, but only the corrected tree has branch lengths you can report as nucleotide differences or use for a rate estimate.

**Masking is a decision that needs a rationale.** Gubbins finds regions of unusually dense differences, so it needs enough isolates and enough divergence to recognize one. In a small or very closely related collection it may find nothing, and that is not evidence that no recombination occurred. Record the tool, its version, the alignment it ran on, and what was masked, so someone reading the tree knows which positions it was built from.
