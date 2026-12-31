---
layout: activity
section: phylogenetic-methods
order: 3
title: "What the Tree Does Not Show: Recombination and Ascertainment Bias"
difficulty: advanced
activity_id: masked-and-unmasked
nav_title: "Optional: Recombination and Ascertainment Bias"
description: Work a suspected outbreak cluster of six E. coli isolates through both of the biases covered in the lecture, and see what each one does and does not change about the tree.
duration: 40 min read, 90 min hands-on
objectives:
  - Call core genome variants from assemblies with Snippy
  - Detect and mask candidate recombinant regions with Gubbins
  - Compare trees built before and after masking, and describe how the clustering changed
  - Scale branch lengths from the masked tree into nucleotide differences and compare them with pairwise SNV distances
  - Rebuild the masked tree with the constant-site counts, and set both sets of branch lengths side by side in one table
  - Explain what each bias changes about a tree, and why neither is visible in the tree itself
prerequisites:
  - Completed the lecture [Factors That Impact Tree Interpretation](../interpreting-trees/)
  - A Linux, macOS, or WSL terminal with [micromamba](https://mamba.readthedocs.io/en/latest/installation/micromamba-installation.html) installed
  - About 8 GB of memory and 10 GB of free disk space
---

<!-- TODO (instructor): every output block below is still marked TODO. Each one
     carries an `output:` marker, so run the pipeline and fill them in with:
         scripts/run-all-activities.sh -c -f masked-and-unmasked
         scripts/fill-expected-outputs.py --results activity-outputs
     The teaching points do not depend on the exact values, but learners should
     see the same numbers you do. The combined table in the last step and the
     patristic table before it were computed from the recorded masked.treefile
     and masked_const.treefile; both carry markers and will be overwritten by a
     run.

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

A tree is only as good as the alignment it was built from. [Factors That Impact Tree Interpretation](../interpreting-trees/) described two ways an alignment can bias a tree without the tree itself looking wrong: **recombination**, which gives one part of the genome a different history from the rest, and **ascertainment bias**, which comes from showing the model only the positions that vary. This activity meets both, in that order, on one collection.

You have six *Escherichia coli* isolates sequenced by the Washington State Public Health Laboratories (WAPHL) and submitted together as a suspected outbreak. You have been asked which of them are closely related, and how closely.

| Sample | GENBANK accession |
|---|---|
| 2020JQ-00052 | GCA_020824495.1 |
| 2020JQ-00056 | GCA_020824755.4 |
| 2021JQ-00003 | GCA_020693885.4 |
| 2021JQ-00471 | GCA_022477255.1 |
| 2023JQ-00512 | GCA_032848785.2 |
| 2023JQ-00659 | GCA_035079705.1 |

2020JQ-00052 is used as the reference for variant calling, and 2021JQ-00003 is the most distantly related of the six, so it serves as the outgroup the trees are rooted on. Neither bias announces itself, so work through the steps before deciding what you would report.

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
Have a suggestion? Tell me at http://github.com/tseemann/snippy/issues
Done.
```
{: .output}

</details>

Gubbins needs the full alignment, not the SNV alignment, because it looks for regions where differences are unusually dense and cannot measure density without the positions in between. Clean it first, which replaces the characters Snippy uses for low-confidence and absent positions with `N`:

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
gubbins -r -v clean.full.aln.gaps.vcf -a 100 -b 10000 -f /home/jdj0303/dev/western-region-leads/wal-train-site/activity-outputs/.work/masked-and-unmasked/tmp7zgin7xd/clean.full.aln -t clean.full.iteration_4.tre -m 3 -p 0.05 -i 1.0 -n 4 /home/jdj0303/dev/western-region-leads/wal-train-site/activity-outputs/.work/masked-and-unmasked/tmp7zgin7xd/clean.full.iteration_4.internal.joint.aln
...done. Run time: 72.63 s

Checking for convergence...
Convergence after 4 iterations: Tree observed before.

Exiting the main loop.

Creating the final output...
...finished. Total run time: 72.65 s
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

## Build a tree before and after masking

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

The distances moved as well. Run `snp-dists` on both full alignments, which counts the positions where two isolates differ in A, C, G or T and skips masked positions:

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

The last two columns are the same pair before and after masking. Several pairs fall from thousands of differences to fewer than thirty, which is the kind of change that moves a pair across an outbreak threshold.

{% include question.html id="masking-conclusion" %}

## Turn the branch lengths into counts

Recombination has been dealt with. From here on, work only with the masked alignment and the tree built from it, and ask a different question: do the branch lengths on that tree mean what they appear to mean?

A tree reports branch lengths in substitutions **per site**, while an outbreak report usually gives a count of differences. To move between them, multiply the distance along the tree by the number of sites, as described in [Factors That Impact Tree Interpretation](../interpreting-trees/#ascertainment-bias). The distance between two tips along the tree is the **patristic distance**, which is the sum of the branch lengths on the path between them:

```bash
cat > lengths.R << 'EOF'
library(ape)
args  <- commandArgs(trailingOnly = TRUE)
tree  <- read.tree(args[1])
sites <- as.numeric(args[2])
d <- cophenetic(tree)
p <- which(upper.tri(d), arr.ind = TRUE)
a <- rownames(d)[p[, 1]]
b <- colnames(d)[p[, 2]]
out <- data.frame(
  pair     = paste(pmin(a, b), pmax(a, b)),
  per_site = d[upper.tri(d)],
  scaled   = round(d[upper.tri(d)] * sites, 1)
)
out <- out[order(out$pair), ]
write.table(out, sep = "	", quote = FALSE, row.names = FALSE)
EOF
```

The script needs the number of sites the branch lengths are relative to. IQ-TREE only saw the SNV alignment, so for this tree that is the number of variable positions:

```bash
MASKED_SNPS=$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' masked.snps.aln)

Rscript lengths.R masked.treefile "$MASKED_SNPS"
```

<!-- output: patristic-distances-no-fconst -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
pair	per_site	scaled
2020JQ-00056 2021JQ-00003	3.816000712	6975.6
2020JQ-00056 2021JQ-00471	0.0091712147	16.8
2020JQ-00056 2023JQ-00512	0.0130211214	23.8
2020JQ-00056 2023JQ-00659	0.0114444068	20.9
2020JQ-00056 Reference	0.0106131819	19.4
2021JQ-00003 2021JQ-00471	3.816214407	6976
2021JQ-00003 2023JQ-00512	3.820064314	6983.1
2021JQ-00003 2023JQ-00659	3.818487599	6980.2
2021JQ-00003 Reference	3.817660405	6978.7
2021JQ-00471 2023JQ-00512	0.0109414225	20
2021JQ-00471 2023JQ-00659	0.0104885209	19.2
2021JQ-00471 Reference	0.0108309082	19.8
2023JQ-00512 2023JQ-00659	0.0143384276	26.2
2023JQ-00512 Reference	0.0146808149	26.8
2023JQ-00659 Reference	0.0131041003	24
```
{: .output}

</details>

Set the `scaled` column against the masked `snp-dists` counts from the previous step. The closely related pairs are believable: 16.8 against a count of 14, 26.2 against 25. The five pairs involving the outgroup are not. Each comes out near 6,980 against a count of about 1,770, which is roughly four times too large.

Look at the `per_site` column for those same pairs. A value above 3 means the model estimates more than three substitutions at every position, which cannot be read as a count of anything. No choice of denominator repairs that, because the problem is in the branch lengths themselves rather than in the multiplication.

{% include question.html id="masking-scaled-mismatch" %}

> This is why the error is easy to miss. On the pairs a cluster investigation cares about, the numbers look reasonable, and nothing in the tree marks the long branch as untrustworthy.
{: .warning}

## Tell the model about the constant sites

IQ-TREE can be given the constant positions as counts, without the alignment they came from. `snp-sites -C` reports them, in the order A, C, G, T:

```bash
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

Rebuild the masked tree with those counts, keeping every other setting the same so that the constant sites are the only thing that changed:

```bash
MASKED_CONST=$(snp-sites -C masked.full.aln)

iqtree2 -s masked.snps.aln -m GTR+G -B 1000 -seed 12345 \
        -fconst "$MASKED_CONST" -pre masked_const
```

The branch lengths are now relative to every position that was examined, so the denominator is the constant positions plus the variable ones:

```bash
MASKED_TOTAL=$(( $(echo "$MASKED_CONST" | tr ',' '+' | bc) + MASKED_SNPS ))
echo "masked sites: $MASKED_TOTAL"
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

> Masking replaced bases with `N`, and those positions count as neither constant nor variable, so this total is smaller than the core alignment. The reference genome size is smaller again for a different reason: the core is only the part of the reference that could be called in every isolate. Report which number you used.
{: .important}

## Put the two trees side by side

Both trees came from the same alignment under the same model. Only the constant-site counts differ. Build one table that carries the counts and both sets of scaled branch lengths, so each pair can be read across:

```bash
cat > combine.R << 'EOF'
library(ape)
args <- commandArgs(trailingOnly = TRUE)
scaled <- function(file, sites) {
  d <- cophenetic(read.tree(file))
  p <- which(upper.tri(d), arr.ind = TRUE)
  a <- rownames(d)[p[, 1]]; b <- colnames(d)[p[, 2]]
  setNames(round(d[upper.tri(d)] * sites, 1), paste(pmin(a, b), pmax(a, b)))
}
snps <- read.table("dists_masked.tsv", sep = "	")
out  <- data.frame(pair = paste(snps$V1, snps$V2), snp_dists = snps$V3)
out$no_fconst   <- scaled(args[1], as.numeric(args[2]))[out$pair]
out$with_fconst <- scaled(args[3], as.numeric(args[4]))[out$pair]
out <- out[order(-out$snp_dists, out$pair), ]
write.table(out, sep = "	", quote = FALSE, row.names = FALSE)
EOF

Rscript combine.R masked.treefile "$MASKED_SNPS" masked_const.treefile "$MASKED_TOTAL"
```

<!-- output: combined-branch-length-table file: masked_const.treefile -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
pair	snp_dists	no_fconst	with_fconst
2021JQ-00003 Reference	1781	6978.7	1785
2021JQ-00003 2023JQ-00659	1778	6980.2	1791.5
2021JQ-00003 2021JQ-00471	1767	6976	1787.3
2020JQ-00056 2021JQ-00003	1766	6975.6	1786.8
2021JQ-00003 2023JQ-00512	1748	6983.1	1793.9
2023JQ-00512 2023JQ-00659	25	26.2	25.5
2023JQ-00512 Reference	25	26.8	26.1
2023JQ-00659 Reference	23	24	23.6
2020JQ-00056 2023JQ-00512	22	23.8	23
2021JQ-00471 2023JQ-00512	19	20	19.3
2021JQ-00471 Reference	19	19.8	19.5
2020JQ-00056 2023JQ-00659	18	20.9	20.5
2020JQ-00056 Reference	18	19.4	19
2021JQ-00471 2023JQ-00659	16	19.2	18.8
2020JQ-00056 2021JQ-00471	14	16.8	16.4
```
{: .output}

[masked_const.treefile]({{ '/assets/files/masked-and-unmasked/masked_const.treefile' | relative_url }}) (207 bytes)

</details>

Read down the `with_fconst` column against `snp_dists`. Every pair is now within a few differences of its count, including the outgroup pairs that were four times too large a moment ago.

{% include question.html id="masking-fconst-match" %}

> The corrected branch lengths come close to the SNV distances but do not match them exactly, and should not. `snp-dists` counts the differences you can see, while a branch length estimates the change that occurred, including positions that changed more than once. The model's estimate is expected to be slightly larger, and the gap grows with distance.
{: .note}

Now draw the two trees. Each panel gets its own scale bar, because the branch lengths are on scales that cannot share an axis:

```bash
cat > scaled_trees.R << 'EOF'
library(ape)
og     <- "2021JQ-00003"
before <- root(read.tree("masked.treefile"),       og, resolve.root = TRUE)
after  <- root(read.tree("masked_const.treefile"), og, resolve.root = TRUE)

cat("Robinson-Foulds distance:", dist.topo(before, after), "\n")

png("scaled_trees.png", width = 1600, height = 800, res = 150)
par(mfrow = c(1, 2), mar = c(4, 1, 3, 1))
plot(before, main = "Masked, no -fconst")
add.scale.bar(lwd = 2, cex = 0.8)
plot(after, main = "Masked, with -fconst")
add.scale.bar(lwd = 2, cex = 0.8)
dev.off()
EOF

Rscript scaled_trees.R
```

<!-- output: rscript-scaled-trees-r file: scaled_trees.png -->

<details class="output" markdown="1">
<summary>Expected output</summary>

```text
TODO: paste the expected output here
```
{: .output}

</details>

Open `scaled_trees.png` and compare the two panels. The arrangement of the tips is the same in both, and the Robinson-Foulds distance confirms it: correcting the branch lengths moved nothing. What changed is the scale bar under each panel, which differs by about three orders of magnitude for drawings of the same six isolates.

{% include question.html id="masking-same-shape" %}

## What this shows
{: .no-step}

**Neither bias was visible in the tree.** Both trees in each comparison were well formed, carried bootstrap support, and gave no sign that anything was wrong. The unmasked tree did not look like a tree built on imported sequence, and the uncorrected tree did not look like a tree whose branch lengths were four times too long. In each case the only way to see the problem was to go back to the alignment and ask what the model had been shown.

**Recombination changed which isolates group together.** Masking moved 2021JQ-00471 and 2023JQ-00512 to a different part of the tree, and the Robinson-Foulds distance confirmed that the topology, not just the branch lengths, had changed. Pairwise distances fell with them, some from thousands of differences to fewer than thirty. A cluster definition built on the unmasked alignment would have drawn its boundary in a different place, which is a conclusion about who is related to whom.

**Ascertainment bias changed none of that, but limited what the tree could be used for.** The corrected tree has the same shape as the uncorrected one and groups the isolates identically, so any statement about clustering survives it. What did not survive was the branch lengths. Before the correction, the outgroup pairs scaled to around 6,980 differences against a count of about 1,770, and the per-site values exceeded three substitutions per position. After it, every pair landed within a few differences of its count. Until the model is told how many constant sites were examined, a tree supports claims about topology but not about distance, dates, or rates.

**The dangerous part is that the bias looks fine where you are looking.** Among the closely related isolates, the uncorrected lengths were off by two or three differences, which no one would question. The error only became obvious on the longest branch. A pipeline that reports SNV distances from an uncorrected tree can be wrong by a wide margin without ever producing a number that looks implausible.

**Masking is a decision that needs a rationale.** Gubbins finds regions of unusually dense differences, so it needs enough isolates and enough divergence to recognize one. In a small or very closely related collection it may find nothing, and that is not evidence that no recombination occurred. Record the tool, its version, the alignment it ran on, and what was masked, so someone reading the tree knows which positions it was built from.
