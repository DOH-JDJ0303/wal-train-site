---
layout: activity
section: your-section-id
order: 2
title: Activity Title
difficulty: introductory      # introductory | intermediate | advanced
activity_id: your-activity    # matches scripts/test-<activity_id>.sh, omit if none
description: One sentence shown under the title and on section pages.
duration: 45 min
objectives:
  - What learners will do
prerequisites:
  - "Anything learners need first (quote lines that contain `backticks` or colons)"
---

Text before the first "##" heading is an introduction, not a step.

## First step title

Explain what to do, then give the command:

```bash
echo "run me"
```

Show what learners should see. Leave the block marked, and let
`scripts/fill-expected-outputs.py` fill it from a real run:

<!-- output: a-heading-from-expected-outputs -->
<!-- TODO: paste the expected output here -->
```text
run me
```
{: .output}

Once filled, the block becomes a collapsed `<details>` that learners open when
they want it. Add `file:` to the marker to offer result files for download, and
`text: no` for a result too large to read in the page:

    <!-- output: the-key file: tree.treefile, distances.tsv -->
    <!-- output: the-key text: no file: alignment.aln -->

{% include question.html id="your-question-id" %}

## Second step title

<details class="hint" markdown="1">
<summary>Hint</summary>

Help for learners who get stuck.
</details>

<details class="solution" markdown="1">
<summary>Solution</summary>

```bash
the answer
```
</details>

## Wrap-up
{: .no-step}

A "##" heading marked {: .no-step} ends the steps and is not numbered.
