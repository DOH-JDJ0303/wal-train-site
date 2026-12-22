# Tone and style guide

Follow this guide when writing or editing any learner-facing text on this site: lectures, activities, section pages, `_data/*.yml` descriptions, questions, and figure captions. For page structure and markup, see `README.md`.

## The voice in brief

Write like an experienced public health bioinformatician teaching colleagues: plain, friendly, and precise. Guide the reader through each idea, explain why it matters for their work, and stop once the point is made.

**Reader:** public health laboratory and epidemiology staff. Assume they are capable and busy, know basic biology, and may be new to population genomics, phylogenetics, or the command line.

## Tone

1. **Teach alongside the reader.** In lectures, use "we" for the shared path through the material ("As we will see in...", "we must consider..."). Use "you" for the reader's own data, choices, and actions.
2. **Use plain words.** Keep the technical terms readers need, and make everything around them simple. Prefer "obscure" to "obfuscate" and "examined" to "interrogated."
3. **Be direct.** State the point first, then explain it. Cut openers such as "It is important to note that" and "It is worth being clear that."
4. **Be measured.** Use "often," "generally," or "can" where there are real exceptions, but hedge only once per claim. Avoid drama and absolutes such as "confidently wrong" or "says nothing about."
5. **Be practical.** Connect concepts to interpreting results, choosing methods, or investigating outbreaks. Say what a method can and cannot be used for.
6. **Respect the reader.** Acknowledge that a topic is difficult without talking down. Do not call things "easy" or "obvious," and do not blame the reader for mistakes.

## Sentences and paragraphs

- Use complete, connected sentences. Medium-length sentences joined with "while," "because," "however," or "whereas" suit this site better than strings of short, punchy ones.
- Give each paragraph one main idea, usually in two to four sentences.
- Prefer literal statements to metaphors, aphorisms, and rhetorical questions. A concrete example or simple analogy is welcome when it does explanatory work, such as aligning the words _cat_ and _rat_.
- Avoid the "not X, but Y" pattern unless readers are likely to believe X.
- Do not end a paragraph with a line that restates it.
- Avoid em dashes. Use a comma, colon, parentheses, or a new sentence.
- Use American spelling.

## Explaining a concept

1. Define the term in one plain sentence. Put it in **bold** the first time it is introduced.
2. Give a familiar or concrete example.
3. Explain why it matters or how it affects interpretation.
4. Link to the page that covers it in depth instead of explaining it again.

Leave out side arguments, edge cases, and mathematical detail unless they change how the reader would use or interpret a result. When a topic is covered later, say so briefly and link to it if the page exists.

## By page type

**Lectures:** Explain in prose, using "we." Use lists for parallel items and tables for comparisons, and introduce each figure with a sentence saying what it shows. End with a short summary of takeaways that the lecture actually covered.

**Activities:** Address the reader as "you." Start steps with a verb ("Download all three genomes"). Say what a command does before showing it, and explain what the output means afterward. Contractions are fine.

**Method and tool descriptions:** Be brief and factual. Say what goes in, what is done to it, and what the result can be used for.

**Objectives:** Start with an observable verb ("Describe," "Distinguish between," "Define"). Keep to one short idea each.

**Callouts:** Reserve `.important` for points that would lead to a wrong interpretation if missed.

## Examples

These pairs come from past edits to this site.

| Avoid | Prefer |
|---|---|
| It is important to note that gene differences and nucleotide differences arise through very different biological mechanisms. | Importantly, gene differences and nucleotide differences arise through very different biological mechanisms. |
| Where that fails it distorts the relationships, not only the lengths, and nothing in the output says so. | UPGMA assumes a constant rate of change across samples, which is rarely true. |
| Grouping only. No model can be applied to an allele distance, so the tree makes no claim about ancestry. | This method can only be used to infer general clustering patterns, not evolutionary relationships. |
| Explain why a Hamming distance requires both samples to be described by a series of equal length. | Describe the Hamming distance |

## Accuracy comes before tone

- Never change scientific meaning to improve style. If a sentence is unclear or seems wrong, flag it for the author and suggest a fix.
- Keep distinctions that affect interpretation, such as absent versus uncalled features, independent versus joint comparisons, and similarity versus dissimilarity.
- Do not invent facts, thresholds, citations, or command output. Support specific claims with a numbered reference, and check that numbering still matches after edits.
- Use one term for one concept within a page. If terms vary across the site (for example, SNP and SNV), follow the page being edited and flag the inconsistency.
- Check that text and figures agree, and that links and anchors still work.

## When editing existing text

- Make the smallest change that fixes the problem, and keep the author's wording where it already works.
- Do not alter code, commands, expected output, front matter keys, Liquid tags, or link targets during a tone edit.
- Report changes that affect meaning separately from wording changes.

## Final check

- Could a colleague new to this topic follow it on first reading?
- Does each paragraph make one point and explain why it matters?
- Can any sentence be removed without losing something the reader needs?
- Does it sound like a person teaching, rather than a paper or a sales pitch?
