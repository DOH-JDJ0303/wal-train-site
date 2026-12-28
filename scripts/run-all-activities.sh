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
#      <activity>/published/            small result files learners can download
#      <activity>/artifacts/            trees, alignments, tables and figures
#      <activity>/resources.tsv         wall time, peak memory, threads, disk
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
#    -c            Pass -c to each script, which removes and recreates its
#                  micromamba environment
#    -k            Keep going after a failing activity (default: stop)
#    -n            List what would run, then exit
#    -p            Copy each activity's published files into assets/files/,
#                  so the activity pages can offer them as downloads
#    -r            Update _data/activity_resources.yml with what each run used
#    -m N          Size cap in MB for a published file (default: 5)
#    -z            Also write <results>.tar.gz
#    -h            Show this help
#
#  Each test script declares the files worth keeping for learners on a
#  "publish:" line in its own header comment. A file over the size cap is
#  reported and skipped, so assemblies and full-length alignments stay out of
#  the repository.
#
#  Peak memory needs GNU time. The system /usr/bin/time on macOS cannot report
#  it, so install GNU time (conda-forge "time") or expect memory to be blank.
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
PUBLISH=0
RECORD=0
MAX_PUBLISH_MB=5

usage() { sed -n '2,/^# ====/p' "$0" | sed 's/^# \{0,1\}//; /^====/d'; exit "${1:-0}"; }

while getopts "o:w:t:f:s:m:cknprzh" opt; do
  case "$opt" in
    o) RESULTS="$OPTARG" ;;
    w) WORKROOT="$OPTARG" ;;
    t) THREADS="$OPTARG" ;;
    f) FILTER="$OPTARG" ;;
    s) SKIP="$OPTARG" ;;
    c) CREATE_ENV=1 ;;
    k) KEEP_GOING=1 ;;
    n) DRY_RUN=1 ;;
    p) PUBLISH=1 ;;
    r) RECORD=1 ;;
    m) MAX_PUBLISH_MB="$OPTARG" ;;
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

# ---- How to measure peak memory --------------------------------------------
# GNU time reports maximum resident set size and can write to a file. The
# system time on macOS can do neither, so memory is left blank there.
TIME_BIN=""
for cand in /usr/bin/time "$(command -v gtime 2>/dev/null)" "$(command -v time 2>/dev/null)"; do
  [ -n "$cand" ] && [ -x "$cand" ] || continue
  if "$cand" -v -o /dev/null true >/dev/null 2>&1; then TIME_BIN="$cand"; break; fi
done
HOST_CPUS=$( (command -v nproc >/dev/null && nproc) || sysctl -n hw.ncpu 2>/dev/null || echo "" )

# ---- Copy the files an activity declares as worth keeping ------------------
# Each test script names them on a "publish:" line in its header comment.
publish_files() {
  local script="$1" work="$2" dest="$3" activity="$4"
  local names cap_bytes=$(( MAX_PUBLISH_MB * 1024 * 1024 )) kept=0
  names=$(sed -n 's/^#  *publish:[[:space:]]*//p' "$script" | tr ' ' '\n' | sed '/^$/d')
  [ -n "$names" ] || { echo 0; return 0; }
  mkdir -p "$dest"
  while IFS= read -r name; do
    local src
    src=$(find "$work" -maxdepth 3 -type f -name "$name" -print -quit 2>/dev/null)
    if [ -z "$src" ]; then
      info "publish: $name was not produced by $activity" >&2
      continue
    fi
    local size
    size=$(wc -c < "$src" | tr -d ' ')
    if [ "$size" -gt "$cap_bytes" ]; then
      info "publish: $name is $(( size / 1024 / 1024 )) MB, over the ${MAX_PUBLISH_MB} MB cap, skipped" >&2
      continue
    fi
    cp -p "$src" "$dest/$name" >&2 && kept=$(( kept + 1 ))
  done <<< "$names"
  echo "$kept"
}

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
declare -A STATUS ELAPSED BLOCKS PEAKMB DISKMB PUBLISHED
PUBLISHED_DIRS=()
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
  rm -f "$out/time.raw"
  if [ -n "$TIME_BIN" ]; then
    runner=("$TIME_BIN" -v -o "$out/time.raw" bash "$script")
  else
    runner=(bash "$script")
  fi
  if "${runner[@]}" "${args[@]}" > "$out/run.log" 2>&1; then
    STATUS[$a]="PASS"
  else
    STATUS[$a]="FAIL"
    OVERALL=1
  fi
  ELAPSED[$a]=$(( $(date +%s) - start ))

  # Peak memory, in MB, from GNU time's "Maximum resident set size (kbytes)".
  PEAKMB[$a]=""
  if [ -f "$out/time.raw" ]; then
    PEAKMB[$a]=$(awk -F': *' '/Maximum resident set size/ {printf "%.0f", $2 / 1024}' "$out/time.raw")
  fi
  DISKMB[$a]=$( (du -sm "$work" 2>/dev/null || echo "") | awk '{print $1}')
  info "${STATUS[$a]} in ${ELAPSED[$a]}s, peak ${PEAKMB[$a]:-?} MB, ${DISKMB[$a]:-?} MB on disk"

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

  PUBLISHED[$a]=$(publish_files "$script" "$work" "$out/published" "$a")
  info "${PUBLISHED[$a]} files published"
  if [ "$PUBLISH" -eq 1 ] && [ "${PUBLISHED[$a]}" -gt 0 ]; then
    mkdir -p "$REPO_ROOT/assets/files/$a"
    cp -p "$out"/published/* "$REPO_ROOT/assets/files/$a/"
    info "copied into assets/files/$a/"
    PUBLISHED_DIRS+=("assets/files/$a")
  fi

  {
    printf 'activity\twall_seconds\tpeak_memory_mb\tthreads\thost_cpus\tdisk_mb\n'
    printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$a" "${ELAPSED[$a]}" "${PEAKMB[$a]}" \
      "$THREADS" "$HOST_CPUS" "${DISKMB[$a]}"
  } > "$out/resources.tsv"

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
  echo "| Activity | Page | Result | Time | Peak memory | Threads | Disk | Blocks | Published |"
  echo "|---|---|---|---|---|---|---|---|---|"
  for a in "${ACTIVITIES[@]}"; do
    [ -n "${STATUS[$a]:-}" ] || continue
    page=$(sed -n 's|^#  *(\(sections/.*\.md\))|\1|p' "$SCRIPT_DIR/test-$a.sh" | head -1)
    printf '| %s | `%s` | %s | %ss | %s | %s | %s | %s | %s |\n' \
      "$a" "${page:-?}" "${STATUS[$a]}" "${ELAPSED[$a]}" \
      "${PEAKMB[$a]:-not measured}" "$THREADS" "${DISKMB[$a]:-?} MB" \
      "${BLOCKS[$a]}" "${PUBLISHED[$a]:-0}"
  done
  if [ -z "$TIME_BIN" ]; then
    echo
    echo "Peak memory was not measured: GNU time was not found on this machine."
  fi
  echo
  echo "Fill the activity pages from these results with:"
  echo
  echo '```bash'
  echo "scripts/fill-expected-outputs.py --results $RESULTS"
  echo '```'
} > "$RESULTS/summary.md"

# ---- Optionally record what each activity used ------------------------------
if [ "$RECORD" -eq 1 ]; then
  RES_FILE="$REPO_ROOT/_data/activity_resources.yml"
  {
    echo "# What each activity used on one real run."
    echo "# Written by scripts/run-all-activities.sh -r. Do not edit by hand."
    echo "# Shown in the activity header by _includes/lesson-header.html."
    echo "#"
    echo "# measured_on  the date of the run"
    echo "# wall_minutes how long the whole activity took"
    echo "# peak_memory_mb  largest resident set size of any step"
    echo "# threads      what the activity was given (-t)"
    echo "# host_cpus    how many the machine had"
    echo "# disk_mb      working directory size at the end"
    for a in "${ACTIVITIES[@]}"; do
      [ "${STATUS[$a]:-}" = "PASS" ] || continue
      echo
      echo "$a:"
      echo "  measured_on: $(date '+%Y-%m-%d')"
      printf '  wall_minutes: %s\n' "$(awk -v s="${ELAPSED[$a]}" 'BEGIN {printf "%.0f", (s + 59) / 60}')"
      [ -n "${PEAKMB[$a]}" ] && echo "  peak_memory_mb: ${PEAKMB[$a]}"
      echo "  threads: $THREADS"
      [ -n "$HOST_CPUS" ] && echo "  host_cpus: $HOST_CPUS"
      [ -n "${DISKMB[$a]}" ] && echo "  disk_mb: ${DISKMB[$a]}"
    done
  } > "$RES_FILE"
  info "wrote $RES_FILE"
fi

step "Summary"
cat "$RESULTS/summary.md"

if [ "${#PUBLISHED_DIRS[@]}" -gt 0 ]; then
  step "Published files are not staged yet"
  info "They are new files, and 'git commit -a' does not pick up untracked files,"
  info "so the download links in the activity pages would 404. Stage them with:"
  info ""
  info "  git add ${PUBLISHED_DIRS[*]}"
fi

if [ "$TARBALL" -eq 1 ]; then
  tar -czf "$RESULTS.tar.gz" -C "$(dirname "$RESULTS")" \
      --exclude='.work' "$(basename "$RESULTS")"
  info "wrote $RESULTS.tar.gz"
fi

exit "$OVERALL"
