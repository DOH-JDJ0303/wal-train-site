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
  summary.md                       pass/fail and timing for every activity
  <activity>/run.log               everything the script printed
  <activity>/expected_outputs.md   the script's own paste-ready file
  <activity>/blocks/<key>.txt      one file per expected-output block
  <activity>/artifacts/            trees, alignments, tables and figures
```

Useful options: `-n` lists what would run without running it, `-f PATTERN`
runs one activity, `-s PATTERN` skips one, `-t N` sets threads, and `-z`
writes a tarball of the results to share with someone who cannot run the
pipeline themselves.

Expect about an hour in total, plus 10 to 30 minutes the first time for
`-c` to build the environments. Every activity that downloads genomes needs
network access to NCBI.

## Filling the activity pages

`fill-expected-outputs.py` copies the captured blocks into the activity pages:

```bash
scripts/fill-expected-outputs.py --results activity-outputs --dry-run
scripts/fill-expected-outputs.py --results activity-outputs
```

A page marks a block by putting a marker comment directly above the fence:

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

Filling is idempotent, and it removes the `TODO: paste the expected output
here` comment once a block has real output in it.

## Checking that the pages still match

`--check` compares the pages against a recorded run without writing anything,
and exits non-zero if a block is missing, unmarked, or different:

```bash
scripts/fill-expected-outputs.py --results activity-outputs --check
```

This is what to run after changing a command in an activity, or after a tool
version changes. A block reported as `differ` means the page and the pipeline
no longer agree, which is a content bug rather than a formatting one.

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

Accept `-w DIR` for the working directory, and `-c` to create the micromamba
environment. Accept `-t N` for threads if the activity has a step that
benefits from it.
