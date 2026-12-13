# computational-math-results

Computer searches on open math problems: conjecture checks, counterexample searches, and constructions compared against published bounds.

Last updated: 2026-12-13.

> **Everything in this repository was generated and verified by AI, and has not been reviewed by a human.**
> The searches, code, certificates and write-ups were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. Each result was checked by separately written AI code, as described in its folder. No human mathematician has reviewed any of it. Please treat every result as unreviewed, and check the verifier yourself before relying on it.

## What goes where

| Place | What it holds | Current contents |
|---|---|---|
| [Catalogue](catalogue/README.md) | Every problem we have looked at, including dead ends: a dated row with what was done and why we stopped, so no work is repeated | 26 problems |
| Problem folders (`conjectures/`, `optimisations/`) | Only problems where something was computed that someone else can rerun: a search, a certificate or a construction, with an independent checker | Cazenave spectral, Erdős #848, W(15,3) |
| [Results table](#results) | Only computed results that go beyond the published values they were compared with, as of the date checked | Cazenave spectral, W(15,3) |

So a problem can have a catalogue row without a folder (for example the constant-weight code and degree–diameter searches, where no table value was exceeded), and a folder without a row in the results table (Erdős #848, where published certificates already cover a much larger range).

## Results

Results that go beyond the published values they were compared with. Each comparison has the date it was checked; published values change, so a comparison is only as current as its date.

### Conjectures

| Problem | Folder | Computed | What was computed | Comparison with published results (checked on) |
|---|---|---|---|---|
| Cazenave's open spectral-graph inequalities 6(ii), 6(iii), 6(iv-b), 7 ([arXiv:2611.03879](https://arxiv.org/abs/2611.03879), §7) | [conjectures/cazenave-spectral](conjectures/cazenave-spectral/) | 2026-12-12 | No violation in all connected graphs with n ≤ 11 (about 1.02 billion), plus subcubic, sparse and blow-up families. Floating point, with 50-digit re-checks of the tightest cases, so no certificate | The paper reports exhaustive checks for n ≤ 9 (n ≤ 10 for Conj. 7). n = 10 for 6(ii), 6(iii), 6(iv-b) and n = 11 for all four go past that (2026-12-12) |

### Optimisations

| Problem | Folder | Computed | What was computed | Comparison with published results (checked on) |
|---|---|---|---|---|
| van der Waerden number W(15,3), lower bound | [optimisations/vdw-w-15-3](optimisations/vdw-w-15-3/) | 2026-12-13 | A 15-colouring of {1, …, 2816} with no monochromatic 3-term progression, so W(15,3) > 2816. Built as a Z₃ product of Baur's published W(10,3) > 938 colouring (length 2814), then extended by 2 positions with tabu search. Two separate checkers (C and Python) test all 1,981,056 progressions | Published value W(15,3) > 2776 (Roldán-Pensado, Raggi, Garibay, [arXiv:2611.41715](https://arxiv.org/abs/2611.41715), 2026-12-01). 2816 is larger by 40, of which 38 come from combining two published results (2026-12-13) |

Terms used in the result folders:

- **Certificate**: a stored file that a separate checker program reads to confirm a finite range.
- **Checked**: a search found no violation, but there is no certificate.
- **Counterexample**: a stored object that violates the statement, with a separate checker.

## Catalogue

The [catalogue](catalogue/README.md) lists every problem this project has scouted, so the repository also records what has already been looked at and ruled out. Each entry gives a status (untried, attempted, or dropped with the reason), the date it was scouted or computed, the best published result with its source, and the date that result was checked. Entries go stale, so re-check the literature before starting on one.

As of 2026-12-13 it holds 26 problems: 5 attempted (3 with folders here, plus constant-weight codes and the degree–diameter table, where no table value was exceeded), 2 untried and 19 dropped.

## Layout

```
catalogue/        every scouted problem, with status and dates
conjectures/      checks of conjectures and counterexample searches
  cazenave-spectral/
  erdos-848/
optimisations/    constructions compared against published best-known values
  vdw-w-15-3/
  _template/      copy this for a new optimisation result
```

- **conjectures/** holds checks of open conjectures: exhaustive or structured searches, finite-range certificates, and counterexamples if any are found.
- **optimisations/** holds constructions for quantities with a published best-known value (codes, colourings, graphs and so on), each compared with that value.
- **catalogue/** is the dated list of every scouted problem.

Each problem folder has its own README with the statement and source, the dates, what was searched, the result, how it was verified independently, prior work, and limitations.

## Adding a result

- **Always:** add or update the problem's row in the [catalogue](catalogue/README.md), even if nothing was found.
- **Only if something rerunnable was computed:** add a folder as below.
- **Conjecture check or counterexample:** add `conjectures/<problem-name>/` and follow the pattern in [conjectures/README.md](conjectures/README.md).
- **Optimisation:** copy [optimisations/_template](optimisations/_template/) to `optimisations/<problem-name>/`. It needs the published best value with its source and date, our construction in a file, and an independent verifier. See [optimisations/README.md](optimisations/README.md).
- **Only if the result goes beyond the published value:** add a row to the matching results table above.
- Describe results factually: what was computed and how it compares with the published value. Don't use labels such as "record", "world record" or "win".
- Keep files in git small (a few MB). Put large certificates in a GitHub release and link them with their SHA-256.

## Licence and citation

Code and data are under the [MIT licence](LICENSE). To cite, see [CITATION.cff](CITATION.cff).
