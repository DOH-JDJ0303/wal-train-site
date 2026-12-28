#!/usr/bin/env bash
# =============================================================================
#  Test run for the activity
#  "Absolute or Relative? Comparing Measles Genomes"
#  (sections/genomic-relatedness/measles-distances.md)
#
#  Runs every step of the activity in order, using the same commands learners
#  are given, then checks what the activity relies on:
#
#    1. All three genomes download from NCBI
#    2. The alignment holds three sequences of equal length
#    3. The pairwise counts with -a and without it are reported
#    4. The ambiguous bases and gaps in each aligned genome are counted
#    5. The first and last two lines of each aligned sequence are shown, which is
#       where the activity looks for terminal gaps
#
#  It also writes expected_outputs.md, with text you can paste into the
#  activity's "TODO" output blocks, and notes whether the closest pair
#  changes when only A, C, G and T are compared.
#
#  Files worth keeping for learners, copied into assets/files/ by
#  scripts/run-all-activities.sh -p:
#  publish: measles_aln.fasta
#
#  Usage:
#    scripts/test-measles-distances.sh [options]
#
#  Options:
#    -w DIR        Working directory (default: ./measles-distances-test)
#    -e NAME       micromamba environment to use (default: distances)
#    -c            Create the micromamba environment, removing any existing one
#                  of the same name first
#    -h            Show this help
#
#  Requirements: micromamba (or the tools already on PATH), unzip, awk.
# =============================================================================
set -euo pipefail

ACCESSIONS=(PZ988141.1 QB017949.1 PZ017009.1)

WORKDIR="./measles-distances-test"
ENV_NAME="distances"
CREATE_ENV=0

usage() { sed -n '2,/^# ====/p' "$0" | sed 's/^# \{0,1\}//; /^====/d'; exit "${1:-0}"; }

while getopts "w:e:ch" opt; do
  case "$opt" in
    w) WORKDIR="$OPTARG" ;;
    e) ENV_NAME="$OPTARG" ;;
    c) CREATE_ENV=1 ;;
    h) usage 0 ;;
    *) usage 1 ;;
  esac
done

step() { printf '\n==> %s\n' "$*"; }
fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
pass() { printf 'PASS: %s\n' "$*"; }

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
      ncbi-datasets-cli mafft snp-dists \
      || fail "could not create the '$ENV_NAME' environment"
  elif ! micromamba env list | awk '{print $1}' | grep -qx "$ENV_NAME"; then
    fail "micromamba environment '$ENV_NAME' not found (rerun with -c to create it)"
  fi
  RUN=(micromamba run -n "$ENV_NAME")
else
  RUN=()
fi
for tool in datasets mafft snp-dists; do
  "${RUN[@]}" bash -c "command -v $tool" >/dev/null || fail "$tool not found"
done
pass "datasets, mafft and snp-dists are available"

mkdir -p "$WORKDIR"
cd "$WORKDIR"

# ---- Download ---------------------------------------------------------------
step "Downloading ${ACCESSIONS[*]}"
"${RUN[@]}" datasets download virus genome accession "${ACCESSIONS[@]}" \
  --filename measles.zip
unzip -o -q measles.zip
cp ncbi_dataset/data/genomic.fna measles.fna
n=$(grep -c ">" measles.fna)
[ "$n" -eq 3 ] || fail "expected 3 sequences in measles.fna, found $n"
pass "measles.fna holds 3 sequences"
HEADERS=$(grep ">" measles.fna)

# ---- Align ------------------------------------------------------------------
step "Aligning with MAFFT"
"${RUN[@]}" mafft --auto measles.fna > measles_aln.fasta 2> mafft.log
ALN_LEN=$(awk '/^>/ {n++; next} n == 1 {len += length($0)} END {print len}' measles_aln.fasta)
lens=$(awk '/^>/ {if (l) print l; l = 0; next} {l += length($0)} END {print l}' measles_aln.fasta | sort -u | wc -l)
[ "$lens" -eq 1 ] || fail "aligned sequences are not all the same length"
pass "alignment length is $ALN_LEN"

# ---- Distances --------------------------------------------------------------
step "Relative distances (all differences)"
RELATIVE=$("${RUN[@]}" snp-dists -q -a -m measles_aln.fasta \
  | awk -v len="$ALN_LEN" '$1 < $2 {printf "%s\t%s\t%.3f%%\n", $1, $2, 100 * $3 / len}')
printf '%s\n' "$RELATIVE"

step "Absolute distances (all differences)"
ABSOLUTE=$("${RUN[@]}" snp-dists -q -a -m measles_aln.fasta | awk '$1 < $2')
printf '%s\n' "$ABSOLUTE"

step "Absolute distances (A, C, G and T only)"
ACGT=$("${RUN[@]}" snp-dists -q -m measles_aln.fasta | awk '$1 < $2')
printf '%s\n' "$ACGT"

step "Ambiguous bases and gaps per genome"
AMBIG=$(awk 'BEGIN {print "sequence\tNs\tgaps"}
     /^>/ {if (name != "") print name "\t" n "\t" g; name = substr($1, 2); n = 0; g = 0; next}
     {seq = toupper($0); n += gsub(/N/, "", seq); g += gsub(/-/, "", seq)}
     END {print name "\t" n "\t" g}' measles_aln.fasta)
printf '%s\n' "$AMBIG"
if printf '%s\n' "$AMBIG" | awk 'NR > 1 && ($2 + $3) > 0 {found = 1} END {exit !found}'; then
  pass "at least one genome carries ambiguous bases or gaps"
else
  echo "NOTE: no ambiguous bases or gaps were found, so the missing-data step has nothing"
  echo "      to show. The activity's table of dropped positions assumes there are some."
fi

step "First two lines of each aligned sequence"
HEAD2=$(awk '/^>/ {c = 0} ++c <= 2' measles_aln.fasta)
printf '%s\n' "$HEAD2"

step "Last two lines of each aligned sequence"
TAIL2=$(awk '/^>/ {if (name != "") print name ORS p2 ORS p1; name = $0; p1 = ""; p2 = ""; next}
     {p2 = p1; p1 = $0}
     END {print name ORS p2 ORS p1}' measles_aln.fasta)
printf '%s\n' "$TAIL2"

if printf '%s\n' "$HEAD2" "$TAIL2" | grep -q -- '-'; then
  pass "the ends of the alignment carry gaps, as the activity describes"
else
  echo "NOTE: no gaps at the ends of the alignment. The activity's explanation of terminal"
  echo "      gaps from trimming will not match what learners see."
fi

closest() { sort -t$'\t' -k3,3n | head -1 | awk -F'\t' '{print $1 " and " $2 " (" $3 ")"}'; }
CLOSE_ALL=$(printf '%s\n' "$ABSOLUTE" | closest)
CLOSE_ACGT=$(printf '%s\n' "$ACGT" | closest)
step "Closest pair"
echo "All differences:     $CLOSE_ALL"
echo "A, C, G and T only:  $CLOSE_ACGT"
pair_all=${CLOSE_ALL% (*}; pair_acgt=${CLOSE_ACGT% (*}
if [ "$pair_all" = "$pair_acgt" ]; then
  echo "NOTE: the closest pair is the same both ways. The last question still works,"
  echo "      but the teaching point is stronger if the counts change noticeably."
else
  pass "the closest pair changes when only A, C, G and T are compared"
fi

# ---- Expected outputs -------------------------------------------------------
cat > expected_outputs.md <<EOF
# Expected outputs for measles-distances.md

## grep ">" measles.fna
\`\`\`text
$HEADERS
\`\`\`

## echo "\$ALN_LEN"
\`\`\`text
$ALN_LEN
\`\`\`

## Percentages (snp-dists -a, divided by alignment length)
\`\`\`text
$RELATIVE
\`\`\`

## Counts (snp-dists -a)
\`\`\`text
$ABSOLUTE
\`\`\`

## Counts (A, C, G and T only)
\`\`\`text
$ACGT
\`\`\`

## Ambiguous bases and gaps per genome
\`\`\`text
$AMBIG
\`\`\`

## First two lines of each aligned sequence
\`\`\`text
$HEAD2
\`\`\`

## Last two lines of each aligned sequence
\`\`\`text
$TAIL2
\`\`\`

Closest pair, all differences: $CLOSE_ALL
Closest pair, A, C, G and T only: $CLOSE_ACGT
EOF
step "Wrote $(pwd)/expected_outputs.md"
