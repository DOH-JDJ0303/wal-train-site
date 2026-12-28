#!/usr/bin/env python3
"""Fill the expected-output blocks in activity pages from a recorded run.

scripts/run-all-activities.sh writes one plain-text file per captured block,
at <results>/<activity>/blocks/<key>.txt. This script copies those into the
matching fenced blocks in the activity pages.

A page marks a block by putting a marker comment where the output should go:

    <!-- output: snp-sites-c -->
    <!-- TODO: paste the expected output here -->
    ```text
    ...
    ```
    {: .output}

Filling replaces everything from the marker to the end of that block with a
collapsed <details> element, so learners see the output only when they ask for
it. A marker can also name files to offer alongside the text, which must have
been published by run-all-activities.sh -p:

    <!-- output: rscript-compare-r file: tanglegram.png, unmasked.treefile -->

Give the key alone to show text only, and `text: no` to offer only the files,
which is the way to handle a result too large to read in the page.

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

MARKER = re.compile(r"^<!--\s*output:\s*([A-Za-z0-9._-]+)\s*(.*?)\s*-->\s*$")
LOOSE_MARKER = re.compile(r"^<!--\s*output:")
ATTR_FILE = re.compile(r"\bfile:\s*(.*?)(?=\s+\w+:|$)")
ATTR_TEXT = re.compile(r"\btext:\s*(yes|no)\b")


def marker_attrs(rest):
    """Parse the optional file: and text: attributes, in any order."""
    names = []
    mf = ATTR_FILE.search(rest)
    if mf:
        names = [n.strip() for n in mf.group(1).split(",") if n.strip()]
    mt = ATTR_TEXT.search(rest)
    return names, (mt.group(1) if mt else "yes") == "yes"
TODO = re.compile(r"^<!--\s*TODO: paste the expected output here\s*-->\s*$")
FENCE = re.compile(r"^```")
DETAILS_OPEN = re.compile(r"^<details\b")
DETAILS_CLOSE = re.compile(r"^</details>\s*$")

# Bytes to a human-readable size, for the download links.
def human_size(n):
    for unit, step in (("GB", 1 << 30), ("MB", 1 << 20), ("kB", 1 << 10)):
        if n >= step:
            return f"{n / step:.1f} {unit}".replace(".0 ", " ")
    return f"{n} bytes"


def published_files(results, activity, names):
    """Resolve each named file in <results>/<activity>/published/."""
    out = []
    for name in names:
        f = results / activity / "published" / name
        out.append((name, f if f.is_file() else None))
    return out


def details_block(key, text, files, show_text, activity):
    """Build the collapsed block that replaces a marker's region."""
    summary = "Expected output" if show_text and text is not None else "Result files"
    # The blank line matters: without it kramdown treats the marker comment and
    # this element as one HTML block and ignores markdown="1", so the fenced
    # block inside is never converted and the page shows raw markup.
    lines = ["",
             "<details class=\"output\" markdown=\"1\">",
             f"<summary>{summary}</summary>",
             ""]
    if show_text and text is not None:
        lines += ["```text", *text.splitlines(), "```", "{: .output}", ""]
    for name, path in files:
        if path is None:
            print(f"warning: {activity}: '{key}' names {name}, which was not "
                  f"published. Run run-all-activities.sh -p.", file=sys.stderr)
            continue
        size = human_size(path.stat().st_size)
        url = "{{ '/assets/files/%s/%s' | relative_url }}" % (activity, name)
        lines += [f"[{name}]({url}) ({size})", ""]
    lines.append("</details>")
    return lines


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


def rewrite(page_text, blocks, activity, results, check=False):
    """Return (new_text, filled, unchanged, missing, unmarked, mismatched).

    A marker owns everything from itself to the end of the block that follows,
    whether that is a bare fenced block (the first time it is filled) or a
    <details> element (every time after). The whole region is regenerated, so
    repeated runs converge instead of nesting.
    """
    lines = page_text.splitlines()
    out = []
    filled = unchanged = unmarked = 0
    missing, mismatched = [], []
    i = 0
    while i < len(lines):
        line = lines[i]
        if TODO.match(line):
            unmarked += 1
        m = MARKER.match(line)
        if not m:
            if LOOSE_MARKER.match(line):
                print(f"warning: {activity}: could not read the output marker on "
                      f"line {i + 1}: {line.strip()}", file=sys.stderr)
            out.append(line)
            i += 1
            continue

        key = m.group(1)
        names, show_text = marker_attrs(m.group(2) or "")

        # Skip blank lines and a leftover TODO comment to reach the region.
        j = i + 1
        while j < len(lines) and (not lines[j].strip() or TODO.match(lines[j])):
            j += 1

        region_end = None
        if j < len(lines) and DETAILS_OPEN.match(lines[j]):
            depth = 0
            for k in range(j, len(lines)):
                if DETAILS_OPEN.match(lines[k]):
                    depth += 1
                elif DETAILS_CLOSE.match(lines[k]):
                    depth -= 1
                    if depth == 0:
                        region_end = k
                        break
        elif j < len(lines) and FENCE.match(lines[j]):
            for k in range(j + 1, len(lines)):
                if FENCE.match(lines[k]):
                    region_end = k
                    break
            if region_end is not None:
                nxt = region_end + 1
                if nxt < len(lines) and lines[nxt].strip() == "{: .output}":
                    region_end = nxt

        if region_end is None:
            print(f"warning: {activity}: marker '{key}' is not followed by a "
                  f"fenced block or a <details> element (line {i + 1})",
                  file=sys.stderr)
            out.append(line)
            i += 1
            continue

        text = blocks.get(key)
        if show_text and text is None:
            missing.append(key)
            out.extend(lines[i:region_end + 1])
            i = region_end + 1
            continue

        files = published_files(results, activity, names)
        new_region = details_block(key, text, files, show_text, activity)
        existing = [l for l in lines[i + 1:region_end + 1] if l.strip()]
        if [l for l in new_region if l.strip()] == existing:
            unchanged += 1
            keep = lines[i + 1:region_end + 1]
        elif check:
            mismatched.append(key)
            keep = lines[i + 1:region_end + 1]
        else:
            filled += 1
            keep = new_region

        out.append(line)
        out.extend(keep)
        i = region_end + 1

    text_out = "\n".join(out)
    if page_text.endswith("\n"):
        text_out += "\n"
    return text_out, filled, unchanged, missing, unmarked, mismatched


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

    # Every file a page offers must actually be in the repository. Publishing
    # with -p leaves the files untracked, and "git commit -a" skips untracked
    # files, so the links can reach a page while the files never do.
    def check_links():
        missing = []
        for page in set(pages.values()):
            if not page.is_file():
                continue
            for ref in re.findall(r"/assets/files/([^']+?)'", page.read_text()):
                if not (REPO_ROOT / "assets" / "files" / ref).is_file():
                    missing.append((page.name, ref))
        return missing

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
            text, blocks, activity, results, check=args.check)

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

    broken = check_links()
    if broken:
        print()
        for page_name, ref in broken:
            print(f"warning: {page_name} offers assets/files/{ref}, which is not "
                  f"in the repository", file=sys.stderr)
        print(f"{len(broken)} download links would 404. Run "
              f"run-all-activities.sh -p, then 'git add assets/files'.",
              file=sys.stderr)
        problems += 1

    if args.check and problems:
        print("\nSome blocks are missing, unmarked, or out of date, or a "
              "download link has no file.", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
