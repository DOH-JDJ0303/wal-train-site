#!/usr/bin/env bash
# =============================================================================
#  Run every activity test script and collect the results
#
#  Each activity in sections/ that can be run end to end has a test script
#  named scripts/test-<activity>.sh. This driver runs all of them, keeps the
#  logs, and gathers what they produced into one results directory:
#
#    <results>/
#      summary.md                       pass/fail and timing for every activity
#      <activity>/run.log               everything the script printed
#      <activity>/expected_outputs.md   the script's own paste-ready file
#      <activity>/blocks/<key>.txt      one file per expected-output block
#      <activity>/artifacts/            trees, alignments, tables and figures
#
#  The blocks/ files are what scripts/fill-expected-outputs.py reads to fill
#  the "TODO: paste the expected output here" blocks in the activity pages.
#  Each file is named for the heading it came from in expected_outputs.md,
#  lowercased with runs of non-alphanumeric characters turned into hyphens, so
#  "## snp-sites -C" becomes blocks/snp-sites-c.txt. An activity page refers to
#  a block with a marker comment above the fenced block:
#
#    <!-- output: snp-sites-c -->
#
#  Usage:
#    scripts/run-all-activities.sh [options]
#
#  Options:
#    -o DIR        Results directory (default: ./activity-outputs)
#    -w DIR        Scratch directory for the runs (default: <results>/.work)
#    -t N          Threads to pass to scripts that accept -t (default: 4)
#    -f PATTERN    Only run activities whose name matches PATTERN
#    -s PATTERN    Skip activities whose name matches PATTERN
#    -c            Pass -c to each script, so it creates its micromamba env
#    -k            Keep going after a failing activity (default: stop)
#    -n            List what would run, then exit
#    -z            Also write <results>.tar.gz
#    -h            Show this help
#
#  Requirements: bash 4, micromamba (or every activity's tools on PATH), and
#  whatever the individual scripts need. Network access to NCBI is required by
#  every activity that downloads genomes.
#
#  Runtime: roughly an hour in total, most of it Snippy and Gubbins in
#  masked-and-unmasked. Environment creation adds 10-30 minutes the first time.
# =============================================================================
set -uo pipefail

RESULTS="./activity-outputs"
WORKROOT=""
THREADS=4
FILTER=""
SKIP=""
CREATE_ENV=0
KEEP_GOING=0
DRY_RUN=0
TARBALL=0

usage() { sed -n '2,/^# ====/p' "$0" | sed 's/^# \{0,1\}//; /^====/d'; exit "${1:-0}"; }

while getopts "o:w:t:f:s:cknzh" opt; do
  case "$opt" in
    o) RESULTS="$OPTARG" ;;
    w) WORKROOT="$OPTARG" ;;
    t) THREADS="$OPTARG" ;;
    f) FILTER="$OPTARG" ;;
    s) SKIP="$OPTARG" ;;
    c) CREATE_ENV=1 ;;
    k) KEEP_GOING=1 ;;
    n) DRY_RUN=1 ;;
    z) TARBALL=1 ;;
    h) usage 0 ;;
    *) usage 1 ;;
  esac
done

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/.." && pwd)
cd "$REPO_ROOT"

step() { printf '\n=== %s\n' "$*"; }
info() { printf '    %s\n' "$*"; }

# ---- Which activities ------------------------------------------------------
ACTIVITIES=()
for s in "$SCRIPT_DIR"/test-*.sh; do
  [ -f "$s" ] || continue
  name=$(basename "$s" .sh); name=${name#test-}
  [ -n "$FILTER" ] && [[ "$name" != *"$FILTER"* ]] && continue
  [ -n "$SKIP" ] && [[ "$name" == *"$SKIP"* ]] && continue
  ACTIVITIES+=("$name")
done

if [ "${#ACTIVITIES[@]}" -eq 0 ]; then
  echo "No activity scripts matched." >&2
  exit 1
fi

step "Activities to run (${#ACTIVITIES[@]})"
for a in "${ACTIVITIES[@]}"; do
  page=$(sed -n 's|^#  *(\(sections/.*\.md\))|\1|p' "$SCRIPT_DIR/test-$a.sh" | head -1)
  info "$a  ->  ${page:-(no page recorded in the script header)}"
done
[ "$DRY_RUN" -eq 1 ] && exit 0

mkdir -p "$RESULTS"
RESULTS=$(cd "$RESULTS" && pwd)
[ -n "$WORKROOT" ] || WORKROOT="$RESULTS/.work"
mkdir -p "$WORKROOT"
WORKROOT=$(cd "$WORKROOT" && pwd)

# ---- Split expected_outputs.md into one file per block ----------------------
# Takes the first fenced block under each "## " heading. Headings with no
# fenced block are skipped, and so is anything before the first heading.
split_blocks() {
  local src="$1" dest="$2"
  mkdir -p "$dest"
  awk -v dest="$dest" '
    function slug(s,   t) {
      t = tolower(s)
      gsub(/[^a-z0-9]+/, "-", t)
      gsub(/^-+|-+$/, "", t)
      return t
    }
    /^## / {
      key = slug(substr($0, 4)); have = 0; infence = 0; next
    }
    key == "" { next }
    /^```/ {
      if (infence) { infence = 0; have = 1; close(dest "/" key ".txt"); next }
      if (!have) { infence = 1; printf "" > (dest "/" key ".txt") }
      next
    }
    infence { print >> (dest "/" key ".txt") }
  ' "$src"
  find "$dest" -name '*.txt' -size -1c -delete 2>/dev/null || true
}

# ---- Collect artifacts worth keeping ---------------------------------------
collect_artifacts() {
  local work="$1" dest="$2"
  mkdir -p "$dest"
  find "$work" -maxdepth 2 -type f \( \
      -name '*.treefile' -o -name '*.tre' -o -name '*.nwk' -o \
      -name '*.png' -o -name '*.svg' -o \
      -name '*.aln' -o -name '*.fasta' -o -name '*.fna' -o \
      -name '*.tsv' -o -name '*.csv' -o -name '*.gff' -o \
      -name '*.iqtree' -o -name '*.log' \) \
      -size -20M -print0 2>/dev/null \
    | while IFS= read -r -d '' f; do
        rel=${f#"$work"/}
        mkdir -p "$dest/$(dirname "$rel")"
        cp -p "$f" "$dest/$rel" 2>/dev/null || true
      done
}

# ---- Run each activity ------------------------------------------------------
declare -A STATUS ELAPSED BLOCKS
OVERALL=0

for a in "${ACTIVITIES[@]}"; do
  script="$SCRIPT_DIR/test-$a.sh"
  out="$RESULTS/$a"
  work="$WORKROOT/$a"
  mkdir -p "$out"
  rm -rf "$work"; mkdir -p "$work"

  args=(-w "$work")
  [ "$CREATE_ENV" -eq 1 ] && args+=(-c)
  grep -q '"w:e:t:ch"' "$script" && args+=(-t "$THREADS")

  step "Running $a"
  info "log: $out/run.log"
  start=$(date +%s)
  if bash "$script" "${args[@]}" > "$out/run.log" 2>&1; then
    STATUS[$a]="PASS"
  else
    STATUS[$a]="FAIL"
    OVERALL=1
  fi
  ELAPSED[$a]=$(( $(date +%s) - start ))
  info "${STATUS[$a]} in ${ELAPSED[$a]}s"

  if [ -f "$work/expected_outputs.md" ]; then
    cp "$work/expected_outputs.md" "$out/expected_outputs.md"
    rm -rf "$out/blocks"
    split_blocks "$out/expected_outputs.md" "$out/blocks"
    BLOCKS[$a]=$(find "$out/blocks" -name '*.txt' 2>/dev/null | wc -l | tr -d ' ')
    info "${BLOCKS[$a]} output blocks captured"
  else
    BLOCKS[$a]=0
    info "no expected_outputs.md was written"
  fi

  collect_artifacts "$work" "$out/artifacts"

  if [ "${STATUS[$a]}" = "FAIL" ] && [ "$KEEP_GOING" -eq 0 ]; then
    echo
    echo "$a failed. Its log is at $out/run.log" >&2
    echo "Rerun with -k to continue past failures." >&2
    break
  fi
done

# ---- Summary ----------------------------------------------------------------
{
  echo "# Activity run summary"
  echo
  echo "Generated $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "| Activity | Page | Result | Time | Blocks captured |"
  echo "|---|---|---|---|---|"
  for a in "${ACTIVITIES[@]}"; do
    [ -n "${STATUS[$a]:-}" ] || continue
    page=$(sed -n 's|^#  *(\(sections/.*\.md\))|\1|p' "$SCRIPT_DIR/test-$a.sh" | head -1)
    printf '| %s | `%s` | %s | %ss | %s |\n' \
      "$a" "${page:-?}" "${STATUS[$a]}" "${ELAPSED[$a]}" "${BLOCKS[$a]}"
  done
  echo
  echo "Fill the activity pages from these results with:"
  echo
  echo '```bash'
  echo "scripts/fill-expected-outputs.py --results $RESULTS"
  echo '```'
} > "$RESULTS/summary.md"

step "Summary"
cat "$RESULTS/summary.md"

if [ "$TARBALL" -eq 1 ]; then
  tar -czf "$RESULTS.tar.gz" -C "$(dirname "$RESULTS")" \
      --exclude='.work' "$(basename "$RESULTS")"
  info "wrote $RESULTS.tar.gz"
fi

exit "$OVERALL"
