#!/usr/bin/env python3
"""Fill the expected-output blocks in activity pages from a recorded run.

scripts/run-all-activities.sh writes one plain-text file per captured block,
at <results>/<activity>/blocks/<key>.txt. This script copies those into the
matching fenced blocks in the activity pages.

A page marks a block by putting a marker comment directly above the fence:

    <!-- output: snp-sites-c -->
    ```text
    ...
    ```
    {: .output}

The key is the heading the block came from in expected_outputs.md, lowercased
with runs of non-alphanumeric characters turned into hyphens. Run with --list
to see the keys a run captured, and --check to verify the pages still match
the recorded outputs without changing anything.

Usage:
    scripts/fill-expected-outputs.py [--results DIR] [--activity NAME]
    scripts/fill-expected-outputs.py --check
    scripts/fill-expected-outputs.py --list
    scripts/fill-expected-outputs.py --dry-run

Exit status is 1 if --check finds a block that is missing, unfilled, or
different from the recorded output.
"""

import argparse
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent
SCRIPT_DIR = REPO_ROOT / "scripts"

MARKER = re.compile(r"^<!--\s*output:\s*([A-Za-z0-9._-]+)\s*-->\s*$")
TODO = re.compile(r"^<!--\s*TODO: paste the expected output here\s*-->\s*$")
FENCE = re.compile(r"^```")


def activity_pages():
    """Map activity name -> page path, read from each test script's header."""
    pages = {}
    for script in sorted(SCRIPT_DIR.glob("test-*.sh")):
        name = script.stem[len("test-"):]
        m = re.search(r"^#\s+\((sections/.*\.md)\)", script.read_text(), re.M)
        if m:
            pages[name] = REPO_ROOT / m.group(1)
        else:
            print(f"warning: {script.name} records no page in its header",
                  file=sys.stderr)
    return pages


def load_blocks(results, activity):
    d = results / activity / "blocks"
    if not d.is_dir():
        return {}
    return {f.stem: f.read_text().rstrip("\n") for f in sorted(d.glob("*.txt"))}


def rewrite(page_text, blocks, activity, check=False):
    """Return (new_text, filled, unchanged, missing, unmarked, mismatched)."""
    lines = page_text.splitlines()
    out = []
    filled = unchanged = unmarked = 0
    missing, mismatched = [], []
    i = 0
    while i < len(lines):
        line = lines[i]
        m = MARKER.match(line)
        if TODO.match(line):
            unmarked += 1
        if not m:
            out.append(line)
            i += 1
            continue

        key = m.group(1)
        # Find the fence that opens the block this marker refers to. Allow a
        # TODO comment and blank lines between the marker and the fence.
        j = i + 1
        while j < len(lines) and (not lines[j].strip() or TODO.match(lines[j])):
            j += 1
        if j >= len(lines) or not FENCE.match(lines[j]):
            print(f"warning: {activity}: marker '{key}' is not followed by a "
                  f"fenced block (line {i + 1})", file=sys.stderr)
            out.append(line)
            i += 1
            continue

        close = j + 1
        while close < len(lines) and not FENCE.match(lines[close]):
            close += 1
        if close >= len(lines):
            print(f"warning: {activity}: unterminated block for '{key}'",
                  file=sys.stderr)
            out.append(line)
            i += 1
            continue

        current = "\n".join(lines[j + 1:close]).rstrip("\n")
        if key not in blocks:
            missing.append(key)
            out.extend(lines[i:close + 1])
            i = close + 1
            continue

        new = blocks[key]
        if current == new:
            unchanged += 1
        else:
            if check:
                mismatched.append(key)
            else:
                filled += 1
        # Keep the marker, drop any TODO comment now that we have real output.
        out.append(line)
        out.extend(l for l in lines[i + 1:j] if not TODO.match(l))
        out.append(lines[j])
        out.extend((new if not check else current).splitlines())
        out.append(lines[close])
        i = close + 1

    text = "\n".join(out)
    if page_text.endswith("\n"):
        text += "\n"
    return text, filled, unchanged, missing, unmarked, mismatched


def main():
    p = argparse.ArgumentParser(add_help=True, description=__doc__,
                                formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--results", default="activity-outputs", type=Path,
                   help="results directory written by run-all-activities.sh")
    p.add_argument("--activity", help="only this activity")
    p.add_argument("--check", action="store_true",
                   help="report differences without writing, exit 1 if any")
    p.add_argument("--list", action="store_true",
                   help="list the captured keys and exit")
    p.add_argument("--dry-run", action="store_true",
                   help="say what would change without writing")
    args = p.parse_args()

    results = args.results if args.results.is_absolute() else REPO_ROOT / args.results
    if not results.is_dir():
        sys.exit(f"no results directory at {results}. "
                 f"Run scripts/run-all-activities.sh first.")

    pages = activity_pages()
    if args.activity:
        if args.activity not in pages:
            sys.exit(f"unknown activity '{args.activity}'. "
                     f"Known: {', '.join(sorted(pages))}")
        pages = {args.activity: pages[args.activity]}

    if args.list:
        for activity in sorted(pages):
            blocks = load_blocks(results, activity)
            print(f"{activity} ({len(blocks)} captured)")
            for key in sorted(blocks):
                first = blocks[key].splitlines()[:1]
                preview = first[0][:60] if first else ""
                print(f"    {key:<48} {preview}")
        return 0

    problems = 0
    for activity in sorted(pages):
        page = pages[activity]
        if not page.is_file():
            print(f"warning: {activity}: page {page} not found", file=sys.stderr)
            continue
        blocks = load_blocks(results, activity)
        if not blocks:
            print(f"{activity}: nothing captured, skipped")
            continue

        text = page.read_text()
        new_text, filled, unchanged, missing, unmarked, mismatched = rewrite(
            text, blocks, activity, check=args.check)

        bits = []
        if filled:
            bits.append(f"{filled} to fill" if args.dry_run or args.check
                        else f"{filled} filled")
        if unchanged:
            bits.append(f"{unchanged} already current")
        if mismatched:
            bits.append(f"{len(mismatched)} differ: {', '.join(mismatched)}")
        if missing:
            bits.append(f"{len(missing)} not captured: {', '.join(missing)}")
        if unmarked:
            bits.append(f"{unmarked} TODO blocks have no marker")
        print(f"{activity}: " + ("; ".join(bits) if bits else "nothing to do"))

        if mismatched or missing or unmarked:
            problems += 1

        if not args.check and not args.dry_run and new_text != text:
            page.write_text(new_text)

    if args.check and problems:
        print("\nSome blocks are missing, unmarked, or out of date.",
              file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
