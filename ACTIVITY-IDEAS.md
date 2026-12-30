# Candidate hands-on activities: relatedness and tree building

Planning notes, not learner-facing. Excluded from the Jekyll build.

The lectures in `sections/genomic-relatedness/` and the three inherited lectures in
`sections/phylogenetic-methods/` are drafted. This file works through candidate
activities for both sections, including the three ideas already under consideration, and
ranks them by payoff against build effort.

**Section assignment.** Four of these activities were originally scoped to the
relatedness section and have been reassigned, on the rule that relatedness owns *how the
number is produced*, tree building owns *what happens when it becomes a tree*, and
phylogenomic evidence owns *what it means for an investigation*. The destination column
below is authoritative.

Every activity here is built on the same principle: **make a distance move without
changing any biology.** That is the hardest thing to convey in a lecture and the
easiest thing to demonstrate at a terminal.



---

## Summary

| # | Activity | Demonstrates | Destination section | Pairs with | Effort | Runtime | Priority |
|---|----------|--------------|---------------------|-----------|--------|---------|----------|
| A1 | Recombination distorts the tree | Horizontal change breaks tree assumptions | **Tree building** | Recombination and Tree Inference | Medium | 20–40 min | **Build first** |
| A2 | How much genome are you comparing? | The core is an intersection and it shrinks | Relatedness | Why We Focus on the Core Genome | Low–med | 15–30 min | **Build first** |
| A3 | One event, four answers | Gene events skew distance measures | Relatedness | Methods for Measuring Relatedness | Medium | 10–15 min | **Build first** |
| A4 | Reference choice changes the conclusion | Reference bias, callable fraction | Relatedness | Choosing a Substrate and a Reference | Low | 15–25 min | High |
| A5 | What the assembler hides | Substrate error profiles | Relatedness | Choosing a Substrate and a Reference | Medium | 30–60 min | High |
| A6 | Allele counts are not SNP counts | cgMLST compression and saturation | Relatedness | Methods for Measuring Relatedness | Med–high | 20–40 min | Medium |
| A7 | The missing invariant sites | Ascertainment bias in SNP alignments | **Tree building** | Branch Lengths, Invariant Sites, and Time | **Very low** | 2–5 min | High (cheap) |
| A8 | Picking a threshold | Thresholds are local calibrations | **Phylogenomic evidence** | — (section not yet written) | Low | 15 min | Medium |
| A9 | A sample is a population | Substrate hides mixed populations | Relatedness (split) | Choosing a Substrate and a Reference | Low–med | 20–30 min | Medium |
| A10 | The same gene, five times over | Homoplasy of mobile elements | **Tree building** | Trees from Distances and Trees from Characters | Low | 10 min | Medium (add-on) |

A2 was drafted at `sections/genomic-relatedness/core-genome-diversity.md` (removed until it is finished; see git history) as a worked
example of the shape. The rest are specified below but not written.

**Minimum viable set:** A7 (cheapest, 15-minute bolt-on, tree building), A2 (drafted,
relatedness), A1 (highest payoff, tree building). Those three cover the three ideas
already under consideration plus the correction most often missing from real pipelines.
Note that two of the three now sit in the tree-building section, so building them means
that section gets its first activities before its lecture set is complete.

---

## A1. Recombination distorts the tree

*Built, together with A7, as `sections/phylogenetic-methods/masked-and-unmasked.md`,
verified by `scripts/test-masked-and-unmasked.sh`. Output blocks are still marked TODO.
Uses six WAPHL E. coli isolates rather than PMEN1, because two of them change position
when masked. Pairs with the lecture `interpreting-trees.md`.*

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

*Idea already under consideration. Drafted at `sections/genomic-relatedness/core-genome-diversity.md`, removed until it is finished (see git history).*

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

*Built as the last three steps of `sections/phylogenetic-methods/masked-and-unmasked.md`,
so the constant-site correction is applied to an alignment learners have already built
rather than to a shipped example. Pairs with the lecture `interpreting-trees.md`.*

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

*Reassigned to the phylogenomic-evidence section, which owns threshold interpretation,
background diversity, and epidemiological integration. That section is still a stub, so
this activity is blocked until it has lectures to attach to.*

**What it demonstrates.** Thresholds are empirical local calibrations, not constants, and
their performance depends on the background diversity in the dataset.

**Design.** Supply a pre-computed pairwise distance matrix for a known outbreak plus
same-ST background isolates, with the true epidemiological links given. Learners sweep
the cutoff and compute sensitivity and specificity at each value.

**The moment it lands.** No cutoff gets everything right, and the best cutoff shifts when
the background set changes. Repeat with a denser background and the optimum moves.

**Effort.** Low — a shipped CSV and a short script. Could also be a small interactive page
using the site's existing question machinery.

**Note.** The mechanical half — that a threshold is tied to the core size and pipeline
that produced it — is already covered by lecture 5 and demonstrated by A2, so this
activity should carry only the interpretive half.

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

**Split.** The biology of within-host diversity and mixed infections is already taught in
`population-genomics/diversity-population-structure.md`, and what it means for a
transmission claim belongs to phylogenomic evidence. Keep only the substrate half here:
read data exposes intermediate allele fractions, assemblies discard them and emit a
confident consensus belonging to neither component.

---

## A10. The same gene, five times over

*Reassigned to the tree-building section — the point is what a tree does with a
homoplastic character. Pairs with
`sections/phylogenetic-methods/trees-from-distances.md`.*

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

### High-Resolution Genomic Relatedness

| Order | Page | Type |
|-------|------|------|
| 1 | How We Measure Differences | Lecture |
| 2 | Why We Focus on the Core Genome | Lecture |
| 3 | How much genome are you comparing? (A2) | Activity |
| 4 | Methods for Measuring Relatedness | Lecture |
| 5 | One event, four answers (A3) | Activity |
| 6 | Choosing a Substrate and a Reference | Lecture |
| 7 | Reference choice changes the conclusion (A4) | Activity |
| 8 | Confounders and Method Selection | Lecture |

The lectures currently carry orders 1-5 with the activity at 6; the interleaving above
requires renumbering once the remaining activities exist.

A5, A6, and A9 are candidates for a second pass. The drafted A2 currently carries
`order: 6` so it sorts after the five lectures; renumber when the section is finalized.

### Phylogenetic Methods and Tree Building

Three lectures are in place, inherited from the relatedness drafts. Orders are 1–3 and
will need renumbering once the missing lectures are written.

| Order | Page | Status |
|-------|------|--------|
| — | Substitution models and model selection | **Not written** |
| 1 | Trees from Distances and Trees from Characters | Drafted |
| — | Rooting | **Not written** |
| 2 | Branch Lengths, Invariant Sites, and Time | Drafted |
| — | Support values: bootstrap, aLRT, posterior probabilities | **Not written** |
| 3 | Recombination and Tree Inference | Drafted |
| — | A7, the missing invariant sites | Activity, not written |
| — | A1, recombination distorts the tree | Activity, not written |
| — | A10, the same gene five times over | Activity add-on, not written |

The three missing lectures are the section's own material rather than inherited, so they
need writing from scratch. Suggested scope:

- **Substitution models** — JC69 through GTR, rate heterogeneity, model selection with
  ModelFinder, and why model choice matters less than people fear for topology and more
  than they expect for branch lengths.
- **Rooting** — outgroup, midpoint, and molecular-clock rooting; why an unrooted tree
  carries no direction of time; the practical problem of choosing an outgroup close
  enough to align and distant enough to be outside the clade.
- **Support values** — what a bootstrap resamples and what it does not test, why high
  support on a recombining alignment is not reassuring, and the distinction between
  support for a split and confidence in the whole topology.

### Foundations of Microbial Population Genomics

The partition material (pangenome, core, accessory, thresholds, mobile element classes)
now sits in this section as `pangenome-core-accessory.md` at order 3, since it describes
genome biology rather than measurement. Lecture orders shifted accordingly:

| Order | Page | Change |
|-------|------|--------|
| 1 | Why Evolution Matters | unchanged |
| 2 | Mutation, Recombination, and Horizontal Gene Transfer | unchanged |
| 3 | Pangenome, Core, and Accessory | **new** |
| 4 | Genetic Diversity and Population Structure | was 3; its own pangenome section removed as duplicative |
| 5 | Species Delineation and Bringing It Together | was 4 |

The relatedness section retains the measurement consequences, as
`why-the-core-genome.md`: why high-resolution comparison concentrates on the core given
what is known about vertical inheritance and recombination, that recombination
nonetheless acts within the core, shrinkage altering a pairwise distance, the two senses
of "core genome", and why bacterial and fungal analyses compare a partition rather than
the whole genome.

### Interpreting Phylogenomic Evidence

Still a stub. It has inherited one activity (A8) and the interpretive halves of the
threshold and mixed-sample material. Worth recording so the relatedness and tree-building
lectures can link forward to it once it exists.
