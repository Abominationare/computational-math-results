# computational-math-results

Computer searches on open math problems: conjecture checks, counterexample searches, and constructions compared against published bounds.

Last updated: 2026-12-14.

> **Everything in this repository was generated and verified by AI, and has not been reviewed by a human.**
> The searches, code, certificates and write-ups were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. Each result was checked by separately written AI code, as described in its folder. No human mathematician has reviewed any of it. Please treat every result as unreviewed, and check the verifier yourself before relying on it.

## What goes where

| Place | What it holds | Current contents |
|---|---|---|
| [Catalogue](catalogue/README.md) | Every problem we have looked at, including dead ends: a dated row with what was done and why we stopped, so no work is repeated | 47 entries |
| Problem folders (`conjectures/`, `optimisations/`, `sequences/`) | Only problems where something was computed that someone else can rerun: a search, a certificate or a construction, with an independent checker | Cazenave spectral, Erdős #848, Javaheri double sequences, Javaheri k-frames, W(15,3), W(r,3) for 18 ≤ r ≤ 24, OEIS scouting of four sequence families, A232219 and x⁴ = y⁴, xᵃ = yᵇ in six permutation groups, words avoiding twisted repeats |
| [Results log](#results-log) | Every computation we ran, whatever came out: the date, what was computed, the published value it was compared with (source and date checked), and whether ours is below, equal to or above it | 20 entries |

The results log is a personal record of work done. It is not a list of new results: most entries are below or equal to published values, and an entry that is above a published value only says so as of the date checked.

## Results log

Everything this project computed, newest first. "Compared with published" gives the published value we compared against, where it is from, and the date we checked it. Published values change, so each comparison is only as current as its date. Nothing here has been reviewed by a human or submitted anywhere.

| Computed | Problem | Folder | What was computed | Compared with published (checked on) |
|---|---|---|---|---|
| 2026-12-14 | Lean 4 formalisation of proofs from the B_n/D_n and twisted-repeat folders | [lean](lean/) | Machine-checked proofs (Lean 4.36.0, Mathlib v4.36.0, no `sorry` or `native_decide`, axioms checked in the build): words over {0,1,2} avoid x·π(x), π = (0 1), exactly when their ladder walk is self-avoiding, so their counts equal A038577 for every n; the nesting lemma and the involution statement for reversed twists; for B_n/D_n, Step 1 of the proof and N_D/\|D_n\| = N_B/\|B_n\| for a odd and n odd (the full theorem when a, b are both odd). The case b even, n even, and the cycle-type product formula, are not formalised. Lean also evaluates the definitions for small n and matches the repository tables (n ≤ 4 for B_n/D_n, A038577 to n = 12) | Not a computation with a published value. The ladder identity's count is A038577 (Zeilberger, [arXiv:math/9506214](https://arxiv.org/abs/math/9506214)); the other statements are the repository's own (2026-12-14) |
| 2026-12-14 | Javaheri's Conjecture 1.3, orders 65 to 255 (complete run) | [conjectures/javaheri-double-sequences](conjectures/javaheri-double-sequences/) | New search `search_plex` (2-plex of the Cayley table by tabu search, then an Euler circuit). On 36 hard cases of order 80–135 it solved 36 of 36 within 60 s (slowest 0.22 s), where the earlier annealing search solved 18. A 10-minute cloud run found all four sequences for all 6,426 groups of order 65–255 (25,704 sequences), each accepted by the unchanged GAP and Python verifiers; GAP coverage check: 0 missing. Certified for orders 4–255 together with the orders 4–64 row | The published computer check covers \|G\| ≤ 12 plus six dihedral and dicyclic groups up to order 36 (arXiv:2511.19285 v2, Prop. 5.1, 2026-11-10; still the latest version on 2026-12-14). Abelian groups are proved in general (2208.14334, 2408.16207 Thms 7 and 15, 2511.19285 Thm 3.7), and the `DS` case follows from published sequenceability results for non-abelian orders 10–255 (DS10 v3). Checked 2026-12-14 |
| 2026-12-13 | Words avoiding x·σ(x), \|x\| ≥ m, for reversed twists σ(x) = π(xᴿ) and letterwise twists σ(x) = π(x) (follow-up to the words row below) | [sequences/twisted-repeat-words](sequences/twisted-repeat-words/) | Reversed twists: 41 settings (k = 2–6) with proved rational generating functions, recurrences and growth rates (automaton plus exact recurrence check); proved that an involution π gives the plain-reversal counts; conjectured closed forms for reversal with m = 2, 3 and all k (proved for k ≤ 6). Ternary transposition twist with m = 1 proved equal to self-avoiding walks on the ladder. Letterwise twists: 13 tables to n = 22–62 (antisquares to n = 41 and 36), checked by a second program on the lower range, with proved upper bounds on the growth rates | OEIS snapshot 2026-12-13: all settings with m ≥ 2 not found except binary reversal m = 2 (A245989, explained by the proved recurrence); the ladder case is A038577 (Zeilberger 1995 formula agrees). No count tables for these settings found in arXiv:1911.11704, 1911.12464, 1904.09157, 2209.09223 (checked 2026-12-13) |
| 2026-12-13 | B_n versus D_n for xᵃ = yᵇ: the both-even case and the small extra agreements | [sequences/power-equation-family](sequences/power-equation-family/) | Proved that the extra agreements happen when n is below the least prime factor of an odd exponent; for n ≤ 200 this accounts for all of them. Both exponents even: the difference is nonzero for all 15 pairs and n ≤ 200 (checked), proved only for x² = y² (a class-count argument). The difference changes sign for x¹⁰ = y¹⁰ at n = 20 | No statement found in the literature (arXiv:2312.08904 v3, checked 2026-12-13) |
| 2026-12-13 | B_n versus D_n counts of pairs with xᵃ = yᵇ (pattern from the row below) | [sequences/power-equation-family](sequences/power-equation-family/) | Proof that for a or b odd, N_D/\|D_n\| = N_B/\|B_n\| unless 2^{v₂(ab)+1} divides n, via an explicit product for the difference. That product is checked against the tables for all 30 pairs, n ≤ 100, and the vanishing for n ≤ 200. Not an "if and only if": 16 pairs have extra zeros at small n | No statement found in the literature (arXiv:2312.08904 v3, rechecked 2026-12-13) or in the OEIS snapshot of 2026-12-13 |
| 2026-12-13 | Pairs (x, y) with xᵃ = yᵇ in S_n, A_n, B_n, D_n, Z₃ ≀ S_n, Z₄ ≀ S_n, 2 ≤ a ≤ b ≤ 10 | [sequences/power-equation-family](sequences/power-equation-family/) | Proved product formula over cycle types for Z_r ≀ S_n and its subgroups; 540 sequences (raw and divided by the group order) to n = 100. Formula, class sums, brute force and GAP character tables agree on 2,640 values (n ≤ 6–10); formula and class sums on 8,745 (n ≤ 11–45). Proved: N(2,2)/\|H\| is the number of real classes | OEIS snapshot 2026-12-13: 527 of 540 not found; the 13 hits are the known S_n entries and the x² = y² real-class counts (A000041, A053529, A000712, A234254, A002513, A029863), each explained in the folder. Literature checked 2026-12-13 (arXiv:2312.08904 v3, 1907.00548, 2611.38356 v2): no pair-count tables found |
| 2026-12-13 | [OEIS A232219](https://oeis.org/A232219) and pairs (x, y) in S_n with x⁴ = y⁴ | [sequences/a232219-x4-y4](sequences/a232219-x4-y4/) | Literature check: the source paper defines A232219(n) as (1/n!) Σ δ(γ⁴σ⁴) over S_n², which is #{x⁴ = y⁴} / n! after y = γ⁻¹, so the equality found in scouting holds by definition. Terms for n ≤ 200 from the cycle-type formula; a character-theory computation agrees for n ≤ 32 and brute force over S_n for n ≤ 11 | Equal to all 13 published terms (OEIS A232219 and arXiv:1307.6490 v1, App. B); no published terms beyond n = 13 found. The identity is the paper's definition, not a new result (2026-12-13) |
| 2026-12-13 | Javaheri's Conjecture 1.3, orders 65 to 255 (three runs, partial) | [conjectures/javaheri-double-sequences](conjectures/javaheri-double-sequences/) | 4-hour run of an annealing search over orders 65–255 (order 128 not reached). 3,996 sequences, all accepted by the GAP and the Python verifier. All four properties found for every group of 38 orders (70 groups, 26 of them non-abelian, e.g. D₉₈); the other orders are incomplete. Two 30-minute retry runs added 56 and 126 sequences (4,178 in all) and completed orders 113 and 139, giving 40 complete orders (72 groups). Certified for those 72 groups only | The published computer check covers \|G\| ≤ 12 plus six dihedral and dicyclic groups up to order 36 (arXiv:2511.19285 v2, Prop. 5.1, 2026-11-10; still the latest version on 2026-12-13). Abelian groups were already proved in general (same paper, Thm 3.7). Checked 2026-12-13 |
| 2026-12-13 | Javaheri's Conjecture 1.3 (double sequences in groups, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2) | [conjectures/javaheri-double-sequences](conjectures/javaheri-double-sequences/) | Explicit doubly sequenceable, doubly R-sequenceable, doubly harmonious and doubly #-harmonious sequences for all 583 groups of order 4 to 64 (2,332 sequences), randomized search in C. Certified: every sequence accepted by a GAP verifier working on SmallGroup directly and by a Python verifier on the Cayley tables | Above the published computer check, which covers \|G\| ≤ 12 plus six dihedral and dicyclic groups up to order 36 (the paper, Prop. 5.1, v2 2026-11-10). Abelian groups were already proved in general, and the doubly sequenceable case follows from published sequenceability results for non-abelian orders 10–255 (DS10 v3). Checked 2026-12-13 |
| 2026-12-13 | Pairs (x, y) in S_n with xᵃ = yᵇ, 2 ≤ a ≤ b ≤ 8 | [sequences/oeis-scouting-2026-12](sequences/oeis-scouting-2026-12/) | Counts for n ≤ 30 (raw and divided by n!) from a cycle-type formula; brute force over S_n agrees for n ≤ 9 | OEIS snapshot 2026-12-13: 9 of the 56 sequences are in the OEIS (a, b ≤ 4), 47 not found. A232219 (13 terms) agrees with the x⁴ = y⁴ count / n! on all its terms; this turned out to be the source paper's definition (see the A232219 row) (2026-12-13) |
| 2026-12-13 | Pairs (x, y) in the hyperoctahedral group B_n with xᵃ = yᵇ, 2 ≤ a ≤ b ≤ 8 | [sequences/oeis-scouting-2026-12](sequences/oeis-scouting-2026-12/) | Counts for n ≤ 18 (raw and divided by 2ⁿ n!) from signed cycle types; brute force over B_n agrees for n ≤ 6 | OEIS snapshot 2026-12-13: 1 of 56 in the OEIS (x² = y², A000712), 55 not found. Root-enumeration theory in arXiv:2312.08904; no tables of these counts found (2026-12-13) |
| 2026-12-13 | Words avoiding x·σ(x) (squares, reversed, shifted, shifted-reversed), 2 and 3 letters | [sequences/oeis-scouting-2026-12](sequences/oeis-scouting-2026-12/) | 32 settings, binary to n = 28–40, ternary to n = 17–60, by backtracking; brute force agrees for binary n ≤ 14, ternary n ≤ 9 | OEIS snapshot 2026-12-13: 9 in the OEIS, 19 not found, 4 trivial. Counts may exist in the pseudosquare-avoidance literature (arXiv:1904.09157, arXiv:1911.11704) (2026-12-13) |
| 2026-12-13 | Elementary cellular automata on C_n, 88 rules: periodic configurations, cycles, Garden-of-Eden configurations | [sequences/oeis-scouting-2026-12](sequences/oeis-scouting-2026-12/) | n ≤ 22 by functional-graph walk; NumPy second method agrees for n ≤ 18 | OEIS snapshot 2026-12-13: 67 in the OEIS, 179 not found, 18 trivial. Cycle lists for n = 13..24 are public with arXiv:2610.10967 (2026-10-09), so most of these are likely derivable from published data (2026-12-13) |
| 2026-12-13 | Javaheri's k-frames, Conjecture 4.10 of [arXiv:2208.14334](https://arxiv.org/abs/2208.14334) v5 | [conjectures/javaheri-k-frames](conjectures/javaheri-k-frames/) | k-frames (circular sequences of length 2ᵏ⁺² in (Z₂)ᵏ with conditions (F1)–(F4)) for every k from 1 to 11, by the doubling plus F₂ linear-system method the paper describes. Each stored frame is accepted by a separately written checker, so existence for these k is certified by a rerunnable finite check | The paper states frames exist for k ≤ 6 (Prop. 4.9, v5, 2026-11-09); k ≤ 6 here reproduces that, and k = 7 to 11 is beyond the range stated there. No later work found on arXiv, GitHub or Zenodo (2026-12-13) |
| 2026-12-13 | van der Waerden numbers W(r,3), 18 ≤ r ≤ 24, lower bounds | [optimisations/vdw-w-r-3-products](optimisations/vdw-w-r-3-products/) | Z₃ products of colourings posted by Lodha and Ding, then tabu extension. Colourings with no monochromatic 3-term progression of lengths 6987 (r = 18), 7060 (19), 7245 (20), 8151 (21), 8248 (22), 12280 (23), 12416 (24). Two separate checkers. A SAT search over periodic cell colourings found nothing longer | r = 18, 21: equal to the published 6987 and 8151. r = 19, 20, 22: above the values 6987, 7188 and 8151 that the published tables give by the tripling rule (Lodha, Zenodo, 2026-12-11), by 73, 57 and 97. r = 23, 24: 5 above 12275 (Schubr, Zenodo, 2026-12-11) and 12411 (tripling of Lodha's 16-colouring). The values for r ≥ 18 are corollaries in those sources, not search targets (2026-12-13) |
| 2026-12-13 | van der Waerden number W(15,3), lower bound | [optimisations/vdw-w-15-3](optimisations/vdw-w-15-3/) | A 15-colouring of {1, …, 2816} with no monochromatic 3-term progression: Z₃ product of Baur's W(10,3) > 938 colouring, plus 2 positions by tabu search. Two separate checkers | Below published values: 2820 follows from Amaru's 10-colouring (Zenodo, 2026-11-25; noted in [arXiv:2611.41715](https://arxiv.org/abs/2611.41715) v2), and W(15,3) > 4091 was posted by Ding (Zenodo, 2026-12-10). First compared only with the 2776 of arXiv:2611.41715 v1, which was out of date (2026-12-13) |
| 2026-12-13 | Degree–diameter problem, largest graphs N(Δ, D) | none (notes in the [catalogue](catalogue/README.md)) | Search for larger 4-regular route-chart controllers; best found had 144 vertices | Below the 169 to 181 needed to improve entries of the [Comellas table](https://web.mat.upc.edu/francesc.comellas/delta-d/table_degree_diameter.html) (last changed 2026-12-11); no entry exceeded (2026-12-13) |
| 2026-12-13 | Binary constant-weight codes A(n,d,w), lower bounds | none (notes in the [catalogue](catalogue/README.md)) | Tabu search, one-word growth of 17 table codes, and orbit searches under AGL(1,p) and PSL(2,p) | Below or equal to [Brouwer's table](https://aeb.win.tue.nl/codes/Andw.html) in every case tried, e.g. A(31,8,6): 155 against 161; A(31,10,7): 62, equal (2026-12-13) |
| 2026-12-12 | Erdős Problem #848 (ab + 1 never squarefree) | [conjectures/erdos-848](conjectures/erdos-848/) | The 7 (mod 25) answer holds for every N ≤ 500,000: certified for N ≤ 100,000, solver-checked above that | Far below published certificates, which reach about 10⁹ and 4.29 × 10⁹ ([bzanghi/erdos-848](https://github.com/bzanghi/erdos-848), [AstroCat93/erdos-848-verification](https://github.com/AstroCat93/erdos-848-verification)); several unrefereed proofs for all N have been posted (2026-12-13) |
| 2026-12-12 | Cazenave's open spectral-graph inequalities 6(ii), 6(iii), 6(iv-b), 7 ([arXiv:2611.03879](https://arxiv.org/abs/2611.03879), §7) | [conjectures/cazenave-spectral](conjectures/cazenave-spectral/) | No violation in all connected graphs with n ≤ 11 (about 1.02 billion), plus subcubic, sparse and blow-up families. Floating point, with 50-digit re-checks of the tightest cases, so checked but not certified | The paper reports exhaustive checks for n ≤ 9 (n ≤ 10 for Conj. 7); our range goes further, as of 2026-12-12 (2026-12-12) |

Terms used in the result folders:

- **Certificate**: a stored file that a separate checker program reads to confirm a finite range.
- **Checked**: a search found no violation, but there is no certificate.
- **Counterexample**: a stored object that violates the statement, with a separate checker.

## Catalogue

The [catalogue](catalogue/README.md) lists every problem this project has scouted, so the repository also records what has already been looked at and ruled out. Each entry gives a status (untried, attempted, or dropped with the reason), the date it was scouted or computed, the best published result with its source, and the date that result was checked. Entries go stale, so re-check the literature before starting on one.

As of 2026-12-13 it holds 47 entries: 14 attempted (12 with folders here, seven of them sequence rows that point to four sequences folders, plus constant-weight codes and the degree–diameter table, where no table value was exceeded), 4 untried and 29 dropped.

## Layout

```
catalogue/        every scouted problem, with status and dates
conjectures/      checks of conjectures and counterexample searches
  cazenave-spectral/
  erdos-848/
  javaheri-double-sequences/
  javaheri-k-frames/
lean/             Lean 4 formalisations of proofs from the folders below
sequences/        counting sequences compared against the OEIS
  a232219-x4-y4/
  oeis-scouting-2026-12/
  power-equation-family/
  twisted-repeat-words/
optimisations/    constructions compared against published best-known values
  vdw-w-15-3/
  vdw-w-r-3-products/
  _template/      copy this for a new optimisation result
```

- **conjectures/** holds checks of open conjectures: exhaustive or structured searches, finite-range certificates, and counterexamples if any are found.
- **optimisations/** holds constructions for quantities with a published best-known value (codes, colourings, graphs and so on), each compared with that value.
- **sequences/** holds counting sequences computed by two independent methods and compared against a dated OEIS snapshot. "Not found in the OEIS" is only a statement about that snapshot.
- **lean/** holds machine-checked Lean 4 + Mathlib proofs of some of the proved statements in the other folders, with a GitHub Action that builds them on every change.
- **catalogue/** is the dated list of every scouted problem.

Each problem folder has its own README with the statement and source, the dates, what was searched, the result, how it was verified independently, prior work, and limitations.

## Adding a result

- **Always:** add or update the problem's row in the [catalogue](catalogue/README.md), even if nothing was found.
- **Only if something rerunnable was computed:** add a folder as below.
- **Conjecture check or counterexample:** add `conjectures/<problem-name>/` and follow the pattern in [conjectures/README.md](conjectures/README.md).
- **Optimisation:** copy [optimisations/_template](optimisations/_template/) to `optimisations/<problem-name>/`. It needs the published best value with its source and date, our construction in a file, and an independent verifier. See [optimisations/README.md](optimisations/README.md).
- **Always, once something was computed:** add a row to the [results log](#results-log), whatever the outcome, with the published value, its source, the date checked, and whether ours is below, equal to or above it.
- Describe results factually: what was computed and how it compares with the published value. Don't use labels such as "record", "world record", "new" or "win".
- Keep files in git small (a few MB). Put large certificates in a GitHub release and link them with their SHA-256.

## Licence and citation

Code and data are under the [MIT licence](LICENSE). To cite, see [CITATION.cff](CITATION.cff).
