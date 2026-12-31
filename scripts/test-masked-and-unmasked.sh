#!/usr/bin/env bash
# =============================================================================
#  Test run for the activity
#  "Masked and Unmasked"
#  (sections/phylogenetic-methods/masked-and-unmasked.md)
#
#  Runs every step of the activity in order, using the same commands learners
#  are given, then checks what the activity relies on:
#
#    1. All six assemblies download from NCBI
#    2. Snippy calls variants from each assembly against 2020JQ-00052
#    3. snippy-core writes a full alignment holding all six isolates
#    4. Gubbins predicts at least one recombinant region, and the regions are
#       assigned to 2021JQ-00471 and 2023JQ-00512
#    5. Masking replaces bases in those isolates, and the SNP count falls
#    6. The masked and unmasked trees differ in topology
#    7. On the masked tree, branch lengths scaled without -fconst overstate the
#       outgroup pairs, and branch lengths scaled with -fconst come closer
#
#  It also writes expected_outputs.md, with text you can paste into the
#  activity's "TODO" output blocks.
#
#  Files worth keeping for learners, copied into assets/files/ by
#  scripts/run-all-activities.sh -p:
#  publish: unmasked.snps.aln masked.snps.aln unmasked.treefile masked.treefile
#  publish: masked_const.treefile tanglegram.png scaled_trees.png
#  publish: gubbins.recombination_predictions.gff dists_unmasked.tsv dists_masked.tsv
#
#  Usage:
#    scripts/test-masked-and-unmasked.sh [options]
#
#  Options:
#    -w DIR        Working directory (default: ./masked-and-unmasked-test)
#    -e NAME       micromamba environment to use (default: masking)
#    -t N          Threads for snippy and gubbins (default: 4)
#    -c            Create the micromamba environment, removing any existing one
#                  of the same name first, so the pinned versions below apply
#    -h            Show this help
#
#  Requirements: micromamba (or the tools already on PATH), unzip, awk, bc.
#  The -c option pins snippy=4.6.0 and iqtree=2.4.0. The iqtree pin matters:
#  the unpinned package resolves to IQ-TREE 3, which installs iqtree3 and no
#  iqtree2, so every tree-building step would fail to find its program.
#  Runtime: roughly 20-40 minutes, most of it Snippy and Gubbins.
# =============================================================================
set -euo pipefail

REFERENCE="2020JQ-00052"
OUTGROUP="2021JQ-00003"
FOCAL=("2021JQ-00471" "2023JQ-00512")

# accession<TAB>sample name. Four of these have more than one GENBANK version;
# the version is pinned so the alignment length does not shift between runs.
read -r -d '' NAMES <<'EOF' || true
GCA_020824495.1	2020JQ-00052
GCA_020824755.4	2020JQ-00056
GCA_020693885.4	2021JQ-00003
GCA_022477255.1	2021JQ-00471
GCA_032848785.2	2023JQ-00512
GCA_035079705.1	2023JQ-00659
EOF

WORKDIR="./masked-and-unmasked-test"
ENV_NAME="masking"
THREADS=4
CREATE_ENV=0

usage() { sed -n '2,/^# ====/p' "$0" | sed 's/^# \{0,1\}//; /^====/d'; exit "${1:-0}"; }

while getopts "w:e:t:ch" opt; do
  case "$opt" in
    w) WORKDIR="$OPTARG" ;;
    e) ENV_NAME="$OPTARG" ;;
    t) THREADS="$OPTARG" ;;
    c) CREATE_ENV=1 ;;
    h) usage 0 ;;
    *) usage 1 ;;
  esac
done

step() { printf '\n==> %s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$*"; }
note() { printf 'NOTE: %s\n' "$*"; }

# ---- Tools ------------------------------------------------------------------
step "Checking tools"
if command -v micromamba >/dev/null 2>&1; then
  if [ "$CREATE_ENV" -eq 1 ]; then
    if micromamba env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
      step "Removing the existing '$ENV_NAME' environment"
      micromamba env remove -y -n "$ENV_NAME" \
        || fail "could not remove the '$ENV_NAME' environment"
    fi
    step "Creating '$ENV_NAME'"
    micromamba create -y -n "$ENV_NAME" -c conda-forge -c bioconda \
      ncbi-datasets-cli 'snippy=4.6.0' gubbins snp-sites snp-dists \
      'iqtree=2.4.0' r-ape \
      || fail "could not create the '$ENV_NAME' environment"
  elif ! micromamba env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
    fail "micromamba environment '$ENV_NAME' not found (rerun with -c to create it)"
  fi
  RUN=(micromamba run -n "$ENV_NAME")
else
  RUN=()
fi
for tool in datasets snippy snippy-core snippy-clean_full_aln run_gubbins.py \
            mask_gubbins_aln.py snp-sites snp-dists iqtree2 Rscript; do
  if ! "${RUN[@]}" bash -c "command -v $tool" >/dev/null; then
    if [ "$tool" = "iqtree2" ] && "${RUN[@]}" bash -c "command -v iqtree3" >/dev/null; then
      fail "iqtree2 not found, but iqtree3 is installed. The 'iqtree' package now
      resolves to IQ-TREE 3, which provides no iqtree2. Recreate the environment with
      'iqtree=2.4.0' pinned, as the activity and this script's -c option do."
    fi
    fail "$tool not found"
  fi
done
"${RUN[@]}" Rscript -e 'library(ape)' >/dev/null 2>&1 || fail "the R package 'ape' is not installed"
pass "every tool and the R package ape are available"
VERSIONS=$("${RUN[@]}" bash -c '
  datasets --version
  snippy --version 2>&1 | head -1
  run_gubbins.py --version
  snp-sites -V
  snp-dists -v
  iqtree2 --version | head -1' 2>&1)

mkdir -p "$WORKDIR"
cd "$WORKDIR"
printf '%s\n' "$NAMES" > names.tsv
cut -f1 names.tsv > accessions.txt

# ---- Download ---------------------------------------------------------------
step "Downloading six assemblies"
"${RUN[@]}" datasets download genome accession --inputfile accessions.txt \
  --include genome --filename ecoli.zip
unzip -o -q ecoli.zip
mkdir -p assemblies
while IFS=$'\t' read -r acc name; do
  [ -n "$acc" ] || continue
  cat ncbi_dataset/data/"$acc"/*.fna > assemblies/"$name".fna \
    || fail "no assembly found for $acc ($name) - check the version suffix"
done < names.tsv
n=$(ls assemblies/*.fna | wc -l)
[ "$n" -eq 6 ] || fail "expected 6 assemblies, found $n"
pass "all six assemblies downloaded"
ASSEMBLY_LS=$(ls -s assemblies)

cp "assemblies/$REFERENCE.fna" reference.fna
REF_CONTIGS=$(grep -c ">" reference.fna)
REF_BP=$(awk '!/^>/ {len += length($0)} END {print len}' reference.fna)
REF_INFO=$(printf '%s\n%s\n' "$REF_CONTIGS" "$(wc -c < reference.fna)")
step "Reference $REFERENCE: $REF_CONTIGS contigs, $REF_BP bp"

# ---- Snippy -----------------------------------------------------------------
step "Calling variants with snippy --ctgs"
for name in $(cut -f2 names.tsv | grep -v "^$REFERENCE$"); do
  "${RUN[@]}" snippy --cpus "$THREADS" --outdir "snippy/$name" \
    --ref reference.fna --ctgs "assemblies/$name.fna" --force >/dev/null 2>&1 \
    || fail "snippy failed for $name"
done
VCF_COUNTS=$(for d in snippy/*/; do
  printf "%s\t%s\n" "$(basename "$d")" "$(grep -vc '^#' "$d/snps.vcf")"
done)
printf '%s\n' "$VCF_COUNTS"
pass "snippy ran for all five isolates"

step "Building the core alignment"
CORE_OUT=$("${RUN[@]}" snippy-core --ref reference.fna --prefix core snippy/*/ 2>&1 | tail -20)
printf '%s\n' "$CORE_OUT"
n=$(grep -c ">" core.full.aln)
[ "$n" -eq 6 ] || fail "expected 6 sequences in core.full.aln, found $n"
pass "core.full.aln holds all six isolates"

"${RUN[@]}" snippy-clean_full_aln core.full.aln > clean.full.aln

# ---- Gubbins ----------------------------------------------------------------
step "Running Gubbins"
"${RUN[@]}" run_gubbins.py --prefix gubbins --threads "$THREADS" clean.full.aln \
  > gubbins.log 2>&1 || { tail -30 gubbins.log; fail "run_gubbins.py failed"; }
GUBBINS_LOG=$(tail -12 gubbins.log)
printf '%s\n' "$GUBBINS_LOG"

[ -s gubbins.recombination_predictions.gff ] \
  || fail "Gubbins predicted no recombinant regions, so steps 4 onward have nothing to show"

GFF_SUMMARY=$(awk -F'\t' '!/^#/ {
    len = $5 - $4 + 1
    match($9, /taxa="[^"]*"/)
    taxa = substr($9, RSTART + 6, RLENGTH - 7)
    gsub(/^ +| +$/, "", taxa)
    n[taxa]++; bp[taxa] += len
  }
  END { for (t in n) printf "%s\t%d\t%d\n", t, n[t], bp[t] }' \
  gubbins.recombination_predictions.gff | sort -k3,3nr)
printf '%s\n' "$GFF_SUMMARY"

for f in "${FOCAL[@]}"; do
  if printf '%s\n' "$GFF_SUMMARY" | grep -q "$f"; then
    pass "Gubbins assigned recombinant regions involving $f"
  else
    note "no predicted regions involve $f. The activity says this isolate moves when"
    note "masked; with six genomes Gubbins may miss it. Consider adding background"
    note "isolates from the same collection rather than relaxing Gubbins' thresholds."
  fi
done

step "Masking"
"${RUN[@]}" mask_gubbins_aln.py --aln clean.full.aln \
  --gff gubbins.recombination_predictions.gff --out masked.full.aln >/dev/null
MASKED_NS=$(awk '/^>/ {if (name != "") print name "\t" n; name = substr($1, 2); n = 0; next}
     {seq = toupper($0); n += gsub(/N/, "", seq)}
     END {print name "\t" n}' masked.full.aln)
printf '%s\n' "$MASKED_NS"

# ---- SNP alignments ---------------------------------------------------------
step "Reducing both alignments to variable sites"
"${RUN[@]}" snp-sites -o unmasked.snps.aln clean.full.aln
"${RUN[@]}" snp-sites -o masked.snps.aln   masked.full.aln
aln_len() { awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' "$1"; }
UNMASKED_SNPS=$(aln_len unmasked.snps.aln)
MASKED_SNPS=$(aln_len masked.snps.aln)
SNP_LENS=$(printf "unmasked.snps.aln\t%s\nmasked.snps.aln\t%s\n" "$UNMASKED_SNPS" "$MASKED_SNPS")
printf '%s\n' "$SNP_LENS"
if [ "$MASKED_SNPS" -lt "$UNMASKED_SNPS" ]; then
  pass "masking removed $(( UNMASKED_SNPS - MASKED_SNPS )) variable positions"
else
  fail "masking did not reduce the number of variable positions"
fi

# ---- Trees ------------------------------------------------------------------
step "Building both trees with a fixed model"
"${RUN[@]}" iqtree2 -s unmasked.snps.aln -m GTR+G -B 1000 -seed 12345 -pre unmasked \
  > /dev/null 2>&1 || fail "iqtree2 failed on the unmasked alignment"
"${RUN[@]}" iqtree2 -s masked.snps.aln -m GTR+G -B 1000 -seed 12345 -pre masked \
  > /dev/null 2>&1 || fail "iqtree2 failed on the masked alignment"

cat > compare.R <<'EOF'
library(ape)
unmasked <- root(read.tree("unmasked.treefile"), "2021JQ-00003", resolve.root = TRUE)
masked   <- root(read.tree("masked.treefile"),   "2021JQ-00003", resolve.root = TRUE)

cat("unmasked:", write.tree(unmasked), "\n")
cat("masked:  ", write.tree(masked), "\n")
cat("unmasked total tree length:", sum(unmasked$edge.length), "\n")
cat("masked total tree length:  ", sum(masked$edge.length), "\n")

png("tanglegram.png", width = 1400, height = 900, res = 150)
cophyloplot(unmasked, masked,
            assoc = cbind(unmasked$tip.label, unmasked$tip.label),
            length.line = 4, space = 90, gap = 4, show.tip.label = TRUE)
dev.off()
EOF
COMPARE=$("${RUN[@]}" Rscript compare.R 2>&1 | grep -v '^null device\|^ *1$')
printf '%s\n' "$COMPARE"
# Not shown in the activity: Robinson-Foulds is never introduced in the lectures,
# so it stays here as an instructor check rather than appearing on the page.
RF=$("${RUN[@]}" Rscript -e 'suppressWarnings(library(ape));
  a <- root(read.tree("unmasked.treefile"), "2021JQ-00003", resolve.root = TRUE);
  b <- root(read.tree("masked.treefile"),   "2021JQ-00003", resolve.root = TRUE);
  cat(suppressWarnings(dist.topo(a, b)))' 2>/dev/null)
if awk -v r="$RF" 'BEGIN {exit !(r > 0)}'; then
  pass "the two topologies differ (Robinson-Foulds = $RF)"
else
  note "the topologies are identical. Masking changed only the branch lengths, so the"
  note "tanglegram and the questions about isolates moving will not work as written."
fi
[ -s tanglegram.png ] || note "tanglegram.png was not written"

# ---- Distances --------------------------------------------------------------
step "Pairwise SNP distances"
"${RUN[@]}" snp-dists -q -m clean.full.aln  | awk '$1 < $2' | sort > dists_unmasked.tsv
"${RUN[@]}" snp-dists -q -m masked.full.aln | awk '$1 < $2' | sort > dists_masked.tsv
DISTS=$(paste dists_unmasked.tsv dists_masked.tsv | cut -f1,2,3,6)
printf '%s\n' "$DISTS"

cat > lengths.R <<'EOF'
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
write.table(out, sep = "\t", quote = FALSE, row.names = FALSE)
EOF

step "Masked tree: branch lengths scaled by the SNV alignment length (instructor check)"
PAT_NOCONST=$("${RUN[@]}" Rscript lengths.R masked.treefile "$MASKED_SNPS")
printf '%s\n' "$PAT_NOCONST"

# ---- Constant sites ---------------------------------------------------------
step "Constant site counts from snp-sites -C"
MASKED_CONST=$("${RUN[@]}" snp-sites -C masked.full.aln)
CONST_OUT="$MASKED_CONST"
printf '%s\n' "$CONST_OUT"

"${RUN[@]}" iqtree2 -s masked.snps.aln -m GTR+G -B 1000 -seed 12345 \
  -fconst "$MASKED_CONST" -pre masked_const > /dev/null 2>&1 \
  || fail "iqtree2 -fconst failed on the masked alignment"

UNMASKED_TOTAL=$(( $(echo "$("${RUN[@]}" snp-sites -C clean.full.aln)" | tr ',' '+' | bc) + UNMASKED_SNPS ))
MASKED_TOTAL=$(( $(echo "$MASKED_CONST" | tr ',' '+' | bc) + MASKED_SNPS ))
SITE_TOTALS=$(printf "masked sites: %s\n" "$MASKED_TOTAL")
printf '%s\n' "$SITE_TOTALS"
step "Comparing the core alignment length with the reference genome size"
echo "core (constant + variable): $UNMASKED_TOTAL bp"
echo "reference genome:           $REF_BP bp"

step "Combined branch length table"
cat > combine.R <<'EOF'
library(ape)
args <- commandArgs(trailingOnly = TRUE)
scaled <- function(file, sites) {
  d <- cophenetic(read.tree(file))
  p <- which(upper.tri(d), arr.ind = TRUE)
  a <- rownames(d)[p[, 1]]; b <- colnames(d)[p[, 2]]
  setNames(round(d[upper.tri(d)] * sites, 1), paste(pmin(a, b), pmax(a, b)))
}
snps <- read.table("dists_masked.tsv", sep = "\t")
out  <- data.frame(pair = paste(snps$V1, snps$V2), snp_dists = snps$V3)
out$no_fconst   <- scaled(args[1], as.numeric(args[2]))[out$pair]
out$with_fconst <- scaled(args[3], as.numeric(args[4]))[out$pair]
out <- out[order(-out$snp_dists, out$pair), ]
write.table(out, sep = "\t", quote = FALSE, row.names = FALSE)
EOF
COMBINED=$("${RUN[@]}" Rscript combine.R masked.treefile "$MASKED_SNPS" \
  masked_const.treefile "$MASKED_TOTAL")
printf '%s\n' "$COMBINED"
PAT_CONST_MASKED=$("${RUN[@]}" Rscript lengths.R masked_const.treefile "$MASKED_TOTAL")

step "Both masked trees drawn with their own scale bars"
cat > scaled_trees.R <<'EOF'
library(ape)
og     <- "2021JQ-00003"
before <- root(read.tree("masked.treefile"),       og, resolve.root = TRUE)
after  <- root(read.tree("masked_const.treefile"), og, resolve.root = TRUE)

png("scaled_trees.png", width = 1600, height = 800, res = 150)
par(mfrow = c(1, 2), mar = c(4, 1, 3, 1))
plot(before, main = "Masked, no -fconst")
add.scale.bar(lwd = 2, cex = 0.8)
plot(after, main = "Masked, with -fconst")
add.scale.bar(lwd = 2, cex = 0.8)
dev.off()
EOF
SCALED_TREES=$("${RUN[@]}" Rscript scaled_trees.R 2>&1 | grep -v '^null device\|^ *1$')
printf '%s\n' "$SCALED_TREES"
RF_CONST=$("${RUN[@]}" Rscript -e 'suppressWarnings(library(ape));
  a <- root(read.tree("masked.treefile"),       "2021JQ-00003", resolve.root = TRUE);
  b <- root(read.tree("masked_const.treefile"), "2021JQ-00003", resolve.root = TRUE);
  cat(suppressWarnings(dist.topo(a, b)))' 2>/dev/null)
if [ "$RF_CONST" = "0" ]; then
  pass "-fconst left the topology unchanged"
else
  note "-fconst changed the topology (Robinson-Foulds = $RF_CONST). The activity says"
  note "both panels hold the same arrangement, so check this before teaching it."
fi
[ -s scaled_trees.png ] || note "scaled_trees.png was not written"

# ---- Does -fconst actually help? -------------------------------------------
step "Checking that -fconst brings the branch lengths closer to the SNP distances"
mean_abs_err() {  # $1 = lengths.R table (pair/per_site/scaled), $2 = snp-dists table
  awk -F'\t' 'NR == FNR { if (FNR > 1) d[$1] = $3; next }
    { key = $1 " " $2; rev = $2 " " $1
      v = (key in d) ? d[key] : d[rev]
      if (v != "") { e += (v > $3) ? v - $3 : $3 - v; n++ } }
    END { if (n) printf "%.1f\n", e / n; else print "NA" }' <(printf '%s\n' "$1") "$2"
}
ERR_NOCONST=$(mean_abs_err "$PAT_NOCONST" dists_masked.tsv)
ERR_CONST=$(mean_abs_err "$PAT_CONST_MASKED" dists_masked.tsv)
echo "mean absolute difference from snp-dists, no -fconst: $ERR_NOCONST"
echo "mean absolute difference from snp-dists, -fconst:    $ERR_CONST"
if [ "$ERR_NOCONST" != "NA" ] && [ "$ERR_CONST" != "NA" ] \
   && awk -v a="$ERR_CONST" -v b="$ERR_NOCONST" 'BEGIN {exit !(a < b)}'; then
  pass "-fconst branch lengths are closer to the snp-dists counts"
else
  note "-fconst did not improve the match. Check the site totals before teaching this,"
  note "because the final step of the activity depends on it."
fi

# ---- Expected outputs -------------------------------------------------------
cat > expected_outputs.md <<EOF
# Expected outputs for masked-and-unmasked.md

## Tool versions
\`\`\`text
$VERSIONS
\`\`\`

## ls -s assemblies
\`\`\`text
$ASSEMBLY_LS
\`\`\`

## Reference contigs and file size
\`\`\`text
$REF_INFO
\`\`\`

## Variants called per isolate
\`\`\`text
$VCF_COUNTS
\`\`\`

## snippy-core
\`\`\`text
$CORE_OUT
\`\`\`

## run_gubbins.py (tail of the log)
\`\`\`text
$GUBBINS_LOG
\`\`\`

## Predicted recombinant regions by branch
\`\`\`text
$GFF_SUMMARY
\`\`\`

## Masked bases per isolate
\`\`\`text
$MASKED_NS
\`\`\`

## Variable positions before and after masking
\`\`\`text
$SNP_LENS
\`\`\`

## Rscript compare.R
\`\`\`text
$COMPARE
\`\`\`

## snp-dists, unmasked and masked
\`\`\`text
$DISTS
\`\`\`

## snp-sites -C
\`\`\`text
$CONST_OUT
\`\`\`

## Site totals
\`\`\`text
$SITE_TOTALS
\`\`\`

## Combined branch length table
\`\`\`text
$COMBINED
\`\`\`

## Rscript scaled_trees.R
\`\`\`text
$SCALED_TREES
\`\`\`

## Notes for the instructor
Mean absolute difference from snp-dists, no -fconst: $ERR_NOCONST
Mean absolute difference from snp-dists, with -fconst: $ERR_CONST
Robinson-Foulds distance, unmasked vs masked: $RF
Robinson-Foulds distance, masked with vs without -fconst: $RF_CONST
Core alignment length: $UNMASKED_TOTAL bp; reference genome: $REF_BP bp
EOF

step "Done"
echo "Working directory: $(pwd)"
echo "Paste from:        $(pwd)/expected_outputs.md"
echo "Tanglegram:        $(pwd)/tanglegram.png"
echo "Scaled trees:      $(pwd)/scaled_trees.png"
