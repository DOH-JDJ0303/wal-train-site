# Activity test scripts

Every activity that can be run end to end has a script here named
`test-<activity>.sh`. Each one runs the activity's commands in order, checks
what the activity's text relies on, and writes `expected_outputs.md` with
paste-ready text for the activity's output blocks.

Run one on its own while writing or revising an activity:

```bash
scripts/test-masked-and-unmasked.sh -c -w /tmp/masking
```

## Running all of them

`run-all-activities.sh` runs every `test-*.sh`, keeps the logs, and gathers
what they produced into one directory:

```bash
scripts/run-all-activities.sh -c -k -o activity-outputs
```

```text
activity-outputs/
  summary.md                       result, time, memory and disk per activity
  <activity>/run.log               everything the script printed
  <activity>/expected_outputs.md   the script's own paste-ready file
  <activity>/blocks/<key>.txt      one file per expected-output block
  <activity>/published/            small result files learners can download
  <activity>/artifacts/            trees, alignments, tables and figures
  <activity>/resources.tsv         wall time, peak memory, threads, disk
```

Useful options: `-n` lists what would run without running it, `-f PATTERN`
runs one activity, `-s PATTERN` skips one, `-t N` sets threads, and `-z`
writes a tarball of the results to share with someone who cannot run the
pipeline themselves.

Note that `-c` removes an existing environment of the same name before creating
it. That is what makes pinned versions take effect, and it is why a rerun with
`-c` costs the solve time again.

## Publishing result files

`-p` copies each activity's small result files into `assets/files/<activity>/`,
so the activity pages can offer them as downloads and a learner can work
through the later steps without running the whole pipeline.

Each test script decides what is worth keeping, on a `publish:` line in its own
header comment:

```text
#  publish: unmasked.snps.aln masked.snps.aln unmasked.treefile
```

A file larger than the cap (5 MB, `-m N` to change) is reported and skipped, so
assemblies and full-length alignments stay out of the repository. Published
files are tracked in git on purpose; the rest of `activity-outputs/` is ignored.

## Recording what an activity used

`-r` writes `_data/activity_resources.yml` with the wall time, peak memory,
threads and working-directory size of each activity that passed. The activity
header shows it when the page's `activity_id` matches a key in that file.

Peak memory comes from GNU time. The system `/usr/bin/time` on macOS cannot
report it, so install GNU time (conda-forge `time`) or expect the memory column
to read "not measured". Nothing else depends on it.

A full run that records everything:

```bash
scripts/run-all-activities.sh -c -k -p -r
scripts/fill-expected-outputs.py --results activity-outputs
```

Expect about an hour in total, plus 10 to 30 minutes the first time for
`-c` to build the environments. Every activity that downloads genomes needs
network access to NCBI.

## Filling the activity pages

`fill-expected-outputs.py` copies the captured blocks into the activity pages:

```bash
scripts/fill-expected-outputs.py --results activity-outputs --dry-run
scripts/fill-expected-outputs.py --results activity-outputs
```

A page marks a block by putting a marker comment where the output should go:

````markdown
<!-- output: snp-sites-c -->
```text
1153497,1246401,1249833,1151002
```
{: .output}
````

The key is the heading the block came from in `expected_outputs.md`,
lowercased with runs of non-alphanumeric characters turned into hyphens, so
`## snp-sites -C` becomes `snp-sites-c`. `--list` prints the keys a run
captured, with the first line of each, which is the quickest way to find the
key for a block.

Filling replaces everything from the marker to the end of the block that
follows it with a collapsed `<details class="output">`, so the output starts
hidden and learners open it when they want it. A marker can also name result
files to offer alongside the text, which `-p` must have published:

```text
<!-- output: rscript-compare-r file: tanglegram.png, unmasked.treefile -->
<!-- output: core-alignment text: no file: core.aln -->
```

`text: no` offers the files without the text, which is the way to handle a
result too large to read in the page. Each link shows the file's size.

Filling is idempotent: the marker owns the whole region, so repeated runs
regenerate it rather than nesting. It also removes the `TODO: paste the
expected output here` comment once a block has real output in it.

## Checking that the pages still match

`--check` compares the pages against a recorded run without writing anything,
and exits non-zero if a block is missing, unmarked, or different:

```bash
scripts/fill-expected-outputs.py --results activity-outputs --check
```

This is what to run after changing a command in an activity, or after a tool
version changes. A block reported as `differ` means the page and the pipeline
no longer agree, which is a content bug rather than a formatting one.

It also reports any download link whose file is not in the repository. That
happens when `-p` has published the files but they were never staged: they are
new files, and `git commit -a` does not pick up untracked files, so the links
reach the site while the files do not. Fix it with `git add assets/files`.

## Adding a script for a new activity

Follow the shape of `test-measles-distances.sh`. Two things matter for the
harness:

1. Record the page in the header comment as `#  (sections/<section>/<page>.md)`.
   `run-all-activities.sh` and `fill-expected-outputs.py` both read that line
   to work out which page an activity belongs to.
2. Write `expected_outputs.md` into the working directory, with one `## `
   heading per block and the output in the first fenced block under it.
   Headings with no fenced block are ignored, which is the way to record a
   value that goes into prose or a table rather than into an output block.
3. List any small result files worth offering to learners on a `publish:` line
   in the header.

Give the page matching front matter: `activity_id` equal to the script's name
without `test-` and `.sh`, and a `difficulty` of `introductory`,
`intermediate` or `advanced`.

Accept `-w DIR` for the working directory, and `-c` to create the micromamba
environment. Accept `-t N` for threads if the activity has a step that
benefits from it.
