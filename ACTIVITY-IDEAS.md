# Candidate hands-on activities: High-Resolution Genomic Relatedness

Planning notes, not learner-facing. Excluded from the Jekyll build.

The lectures in `sections/genomic-relatedness/` are drafted. This file works through
candidate activities for the same section, including the three ideas already under
consideration, and ranks them by payoff against build effort.

Every activity here is built on the same principle: **make a distance move without
changing any biology.** That is the hardest thing to convey in a lecture and the
easiest thing to demonstrate at a terminal.

---

## Summary

| # | Activity | Demonstrates | Lecture | Effort | Runtime | Priority |
|---|----------|--------------|---------|--------|---------|----------|
| A1 | Recombination distorts the tree | Horizontal change breaks tree assumptions | 4 | Medium | 20–40 min | **Build first** |
| A2 | How much genome are you comparing? | The core is an intersection and it shrinks | 2 | Low–med | 15–30 min | **Build first** |
| A3 | One event, four answers | Gene events skew distance measures | 4 | Medium | 10–15 min | **Build first** |
| A4 | Reference choice changes the conclusion | Reference bias, callable fraction | 3 | Low | 15–25 min | High |
| A5 | What the assembler hides | Substrate error profiles | 3 | Medium | 30–60 min | High |
| A6 | Allele counts are not SNP counts | cgMLST compression and saturation | 4 | Med–high | 20–40 min | Medium |
| A7 | The missing invariant sites | Ascertainment bias in SNP alignments | 4 | **Very low** | 2–5 min | High (cheap) |
| A8 | Picking a threshold | Thresholds are local calibrations | 5 | Low | 15 min | Medium |
| A9 | A sample is a population | Within-host diversity, mixed infections | 5 | Low–med | 20–30 min | Medium |
| A10 | The same gene, five times over | Homoplasy of mobile elements | 2 / 4 | Low | 10 min | Medium (add-on) |

A2 is drafted at `sections/genomic-relatedness/core-genome-diversity.md` as a worked
example of the shape. The rest are specified below but not written.

**Minimum viable set:** A7 (cheapest, 15-minute bolt-on), A2 (drafted), A1 (highest
payoff). Those three cover the three ideas already under consideration plus the
correction most often missing from real pipelines.

---

## A1. Recombination distorts the tree

*Idea already under consideration.*

**What it demonstrates.** Recombination imports divergent sequence in tracts. Those
tracts inflate local SNV density, which inflates pairwise distances and pulls tree
topology. One horizontal event is counted as hundreds of independent differences.

**Design.**

1. Map a set of isolates from a recombinogenic organism, call core SNVs, build a tree.
2. Run Gubbins (or ClonalFrameML) to detect and mask recombinant tracts.
3. Rebuild the tree from the masked alignment.
4. Compare: pairwise SNV matrices (`snp-dists`) before and after, tree topology
   (Robinson-Foulds via `ete3` or `TreeDist` in R), and the recombination block plot.

**Dataset.** *Streptococcus pneumoniae* PMEN1 is the canonical Gubbins demonstration set
and gives the most dramatic result. For regional relevance, *Campylobacter jejuni* is a
strong alternative — high recombination and a genuine public health workload. Avoid
*Listeria* and *Salmonella* for the main demonstration: they are clonal enough that
masking changes little.

**Tools.** `snippy`, `snippy-core`, `gubbins`, `iqtree`, `snp-dists`.

**The moment it lands.** Pre-select one isolate pair that sits at a few hundred SNVs
unmasked and a handful masked. Have learners apply a plausible outbreak threshold to the
unmasked number, then to the masked number, and watch the answer reverse. Then show the
Gubbins block plot: the differences came from a small number of shared tracts, not from
accumulated point mutations.

**Extension worth including.** Run the same workflow on a clonal organism where masking
changes almost nothing. The contrast teaches that masking is a decision with a rationale,
not a step to copy from someone's pipeline.

**Risks.** Needs a dataset with enough recombination to be convincing — verify the
demonstrative pair before writing the page. Gubbins can fail to converge on very small
or very divergent sets.

---

## A2. How much genome are you comparing?

*Idea already under consideration. Drafted at `sections/genomic-relatedness/core-genome-diversity.md`.*

**What it demonstrates.** The core genome is an intersection, so it shrinks as diversity
is added — and adding one divergent genome costs resolution for every pair in the set,
including pairs that were already close. Also, that "core genome" means two different
things depending on the paradigm.

**Design.** Nested sets of assemblies at increasing diversity: same ST, then same
serotype different ST, then same species different phylogroup, then one genome from a
related species. At each step compute both senses of core:

- **Nucleotide core**: core alignment length in bp (`parsnp`, or `snippy-core`)
- **Gene core**: number of core genes (`panaroo`)

Plot both against the number of genomes. Then recompute the pairwise SNV distance for one
fixed, closely related pair at each step.

**The moment it lands.** The fixed pair's SNV distance changes as unrelated genomes are
added to the set, even though neither isolate changed. Two curves on one plot also show
that the nucleotide core and the gene core are different objects with different sizes.

**Why this one first.** No simulation, no ambiguity, fast, and it fails safely — if the
numbers come out differently than expected, the lesson still holds.

---

## A3. One event, four answers

*Idea already under consideration.*

**What it demonstrates.** A single gene-gain event produces many correlated locus
differences. Distance measures that count loci treat those as independent evidence; core
SNV barely moves; ANI does not move at all.

**Design.** Take two closely related isolates that differ principally by one plasmid or
prophage. Compute four measures on the pair:

| Measure | Expected behavior |
|---------|-------------------|
| Core SNV distance | Barely moves |
| Gene presence/absence (Hamming or Jaccard) | Large jump |
| Mash distance | Moves measurably |
| ANI | Does not move; **alignment fraction** does |

Then build two trees over a wider set: one from core SNVs, one from the presence/absence
matrix. The plasmid carriers group together in the second regardless of lineage.

**Make it controlled.** Rather than relying on two natural isolates, drop the plasmid
contigs from one assembly in silico (`seqkit grep -v -f plasmid_contigs.txt`) and
recompute all four measures on the modified and unmodified versions of the *same* genome.
Now there is exactly one variable and no argument about what caused the change. This is
the version worth writing.

**Tools.** `seqkit`, `snippy`/`parsnp`, `panaroo` or `roary`, `mash`, `fastANI`,
`snp-dists`.

**The moment it lands.** A table with one row per measure and two columns, before and
after removing one plasmid. Core SNV: 0 difference. Presence/absence: 80-odd. ANI:
unchanged. Alignment fraction: down several percent. Same genome, four different answers
about how related it is to itself.

---

## A4. Reference choice changes the conclusion

**What it demonstrates.** Reference choice sets how much genome enters the comparison,
and reference quality sets how many false shared variants you inherit.

**Design.** Map one fixed read set against four references:

1. A closed assembly from inside the lineage
2. A closed assembly from the same species, different lineage
3. A closed assembly from a related species
4. A **fragmented draft** of reference 1

For each: percentage of reads mapped, callable core in bp, and the pairwise SNV matrix.
Apply the same threshold to all four.

**The moment it lands.** The same isolates give four different SNV counts, and at least
one crosses a plausible threshold while another does not. Reference 4 shows that a draft
reference quietly loses sequence that is then invisible in every sample.

**Effort.** Low — mapping only, no assembly, no simulation. High payoff for lecture 3.

---

## A5. What the assembler hides

**What it demonstrates.** Assemblies must commit to a sequence and keep no record of
uncertainty. Read-based calling can decline to call instead.

**Design.** Downsample one isolate's reads (`rasusa` or `seqtk sample`) to 60×, 30×, 15×,
10×. At each depth, compute the distance to a fixed comparator two ways:

- Assemble, then compare assembly to assembly
- Map reads, call variants with a callable mask (`snippy`)

Plot distance against depth for both routes, plus the no-call fraction for the read route.

**The moment it lands.** The assembly-based distance drifts as depth falls and never
signals a problem. The read-based distance stays flat while the no-call fraction rises —
the pipeline reports that it does not know, instead of guessing. One route is wrong
quietly; the other is honest.

**Extension.** Examine *where* the spurious differences sit. They concentrate in repeats
and low-coverage regions, which makes the "error is not randomly distributed" point
concrete.

**Risks.** Several assemblies means real runtime. Use a small genome, or pre-compute the
assemblies and ship them so learners can run the comparison without waiting.

---

## A6. Allele counts are not SNP counts

**What it demonstrates.** cgMLST compresses: one SNV and fifty SNVs both score as one
allele difference. That compression is what makes it robust to recombination and what
destroys its linearity.

**Design.** Run cgMLST (`chewBBACA`) and core SNV on the same isolate set. Scatter allele
differences against SNV differences for all pairs.

Then two targeted demonstrations:

- A pair where one recombination tract spans several loci: a handful of allele
  differences concealing many SNVs.
- Introduce a single base change into one assembly (`seqkit mutate`) and re-run allele
  calling. One sequencing-level error produces a novel allele and therefore one locus
  difference, indistinguishable from real divergence.

**The moment it lands.** The scatter is not a line, and it flattens. Allele identifiers
are categorical labels, so the plot makes visible what the lecture can only assert.

**Risks.** chewBBACA schema setup is the main cost. Use an established scheme rather than
building one, and pre-stage it.

---

## A7. The missing invariant sites

**What it demonstrates.** A SNP-only alignment has no constant sites, so branch lengths
are badly overestimated unless the model is told how many invariant sites were removed.

**Design.** Ship a small SNP alignment in `assets/files/`. Run IQ-TREE twice:

```bash
iqtree2 -s core.aln -m GTR+G            # wrong
iqtree2 -s core.aln -m GTR+G+ASC        # corrected
# or supply the constant-site counts directly with -fconst
```

Compare total tree length and root-to-tip distances, and convert both to a rate estimate.

**The moment it lands.** The topology may look similar while the branch lengths differ by
a large factor. Any dating, rate estimate, or "SNPs per year" built on the uncorrected
tree is wrong by that factor.

**Why build this one.** No downloads, no assembly, runs in seconds, and it corrects a
mistake that is genuinely common in published and in-house pipelines. Best
payoff-per-effort on this list. Works as a 15-minute bolt-on to lecture 4 rather than a
standalone session.

---

## A8. Picking a threshold

**What it demonstrates.** Thresholds are empirical local calibrations, not constants, and
their performance depends on the background diversity in the dataset.

**Design.** Supply a pre-computed pairwise distance matrix for a known outbreak plus
same-ST background isolates, with the true epidemiological links given. Learners sweep
the cutoff and compute sensitivity and specificity at each value.

**The moment it lands.** No cutoff gets everything right, and the best cutoff shifts when
the background set changes. Repeat with a denser background and the optimum moves.

**Effort.** Low — a shipped CSV and a short script. Could also be a small interactive page
using the site's existing question machinery.

**Note.** This overlaps the *Interpreting Phylogenomic Evidence* section. It may belong
there instead, or be split: mechanism here, interpretation there.

---

## A9. A sample is a population

**What it demonstrates.** One sample is not one genome. Mixed infections and within-host
diversity break the single-sequence assumption, and only read-level data shows it.

**Design.** Mix reads from two isolates at 90:10, 70:30, and 50:50 (`seqtk sample` + `cat`).
At each ratio:

- Call variants from reads: observe intermediate allele fractions and heterozygous calls
- Assemble: observe a consensus that belongs to neither parent, and distances to both
  parents that are wrong in different directions

**The moment it lands.** At 50:50 the assembly produces a confident, clean-looking
consensus that is not either organism. The allele fractions in the read data were the only
warning, and the assembly threw them away.

**Effort.** Low to medium, fully reproducible offline once reads are staged.

---

## A10. The same gene, five times over

**What it demonstrates.** Homoplasy. Mobile elements are gained and lost repeatedly, so
their presence is not a marker of lineage.

**Design.** Take the core-SNV tree and presence/absence matrix from A1 or A3 and annotate
the tree with presence/absence of one IS element or AMR gene (`ggtree`, `phytools`, or an
iTOL annotation file).

**The moment it lands.** The element appears in several unrelated clades. A phylogenetic
method handed that character would read it as shared ancestry.

**Effort.** Low, if it reuses outputs from an earlier activity. Best as a short add-on
rather than a standalone session.

---

## Cross-cutting build notes

**Pre-stage the data.** The existing `ecoli-mlst-floc` activity downloads from NCBI at
run time. That is fine for three accessions, but these activities need 15–30 genomes
each, and a live NCBI dependency means a slow or failed download takes the class with it.
Publish the staged inputs as a GitHub release asset or object-store bucket and have
learners fetch a single archive.

**Pre-compute the slow steps.** For A1, A5, and A6, ship the intermediate outputs
alongside the commands so a learner who falls behind can skip forward. The existing site
conventions (`{: .output}`, `<details class="solution">`) already support this.

**One environment, reused.** These activities share a tool set. A single environment
spec, pinned, reused across the section, saves repeated setup time:

```
snippy snp-dists gubbins iqtree panaroo parsnp mash fastani seqkit rasusa chewbbaca
```

Note that some of these conflict in a single conda solve — expect to split into two
environments, or provide a container as the `floc` activity does.

**Test scripts.** Repo convention is one `scripts/test-<activity>.sh` per activity that
runs every learner-facing command and asserts the result the activity depends on, then
emits the expected-output blocks. Each activity above needs one before release. Those
assertions are also what protects the pedagogical point: if a tool update changes the
numbers, the test fails before a class does.

**Pin tool versions.** Several of these activities depend on specific numeric outcomes.
An unpinned environment will eventually produce different numbers and break the teaching
point rather than the command.

---

## Suggested section ordering

Lectures are currently 1–5. With activities interleaved:

| Order | Page | Type |
|-------|------|------|
| 1 | What Genomic Relatedness Measures | Lecture |
| 2 | Pangenome, Core, and Accessory | Lecture |
| 3 | How much genome are you comparing? (A2) | Activity |
| 4 | Reads, Assemblies, and Reference Choice | Lecture |
| 5 | Reference choice changes the conclusion (A4) | Activity |
| 6 | Methods for Measuring Relatedness | Lecture |
| 7 | The missing invariant sites (A7) | Activity |
| 8 | Recombination distorts the tree (A1) | Activity |
| 9 | One event, four answers (A3) | Activity |
| 10 | Confounders and Choosing a Method | Lecture |

A5, A6, A9, and A10 are candidates for a second pass, or for the case-studies section
where they can be folded into a scenario rather than taught as mechanisms.

The drafted A2 currently carries `order: 6` so it sorts after the five lectures. Renumber
when the section is finalized.
