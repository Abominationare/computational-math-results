# computational-math-results

Computer searches on open math problems: conjecture checks, counterexample searches, sequences compared with the OEIS, and constructions compared with published bounds, with proofs (some checked in Lean) where there are any.

> **Everything in this repository was generated and verified by AI, and has not been reviewed by a human.**
> The searches, code, certificates, proofs and write-ups were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. Each result was checked by separately written AI code, and proofs not checked in Lean were audited by a separate AI session. No human mathematician has reviewed any of it. Please treat every result as unreviewed, and check the verifier yourself before relying on it.

Last updated: 2026-12-14.

## Results

One line per result folder. Status words: **certified** (stored witnesses accepted by separate checkers), **checked** (no certificate), **proved** (written proof, audited by a separate AI session), **Lean-checked** (machine-checked proof). Each folder's README starts with the same summary: statement, status, depends on, how to rerun, and prior published values with dates.

| Topic | Result | Status |
|---|---|---|
| [Group sequencings](group-sequencings/) | [Javaheri's double sequences, all groups of order 4–511 except 512](group-sequencings/javaheri-double-sequences/) | Certified |
| | [Dic₄ₘ is DR-sequenceable for odd m](group-sequencings/javaheri-dicyclic-dr/) | Proved (audited); Lean-checked (statement reviewed); certified m ≤ 499 |
| | [Javaheri's k-frames, k ≤ 11](group-sequencings/javaheri-k-frames/) | Certified |
| [Permutation counts](permutation-counts/) | [xᵃ = yᵇ in S_n, A_n, B_n, D_n, Z_r ≀ S_n](permutation-counts/power-equation-family/) | Proved (audited), partly Lean-checked; tables checked |
| | [A232219 and x⁴ = y⁴ in S_n](permutation-counts/a232219-x4-y4/) | Proved (audited); terms checked |
| | [OEIS scouting, December 2026 (four families)](permutation-counts/oeis-scouting-2026-12/) | Checked |
| [Words and codes](words-and-codes/) | [Words avoiding x·σ(x)](words-and-codes/twisted-repeat-words/) | Proved (audited), partly Lean-checked; tables checked |
| | [DNA secondary-structure-avoidance capacity, stem length 4](words-and-codes/dna-ssa-capacity/) | Certified lower bound |
| [Colourings](colourings/) | [van der Waerden W(15,3) > 2816](colourings/vdw-w-15-3/) | Certified (below published values) |
| | [van der Waerden W(r,3), 18 ≤ r ≤ 24](colourings/vdw-w-r-3-products/) | Certified |
| [Graphs](graphs/) | [Cazenave's spectral-graph conjectures, n ≤ 11](graphs/cazenave-spectral/) | Checked |
| [Number theory](number-theory/) | [Erdős Problem #848, N ≤ 500,000](number-theory/erdos-848/) | Certified N ≤ 100,000; checked to 500,000 |
| [Lean](lean/) | [Lean 4 proofs from two folders above](lean/) | Lean-checked (statement review passed) |

## Also here

- [RESULTS_LOG.md](RESULTS_LOG.md): every computation, dated, with how it compares with the published value as of a stated date.
- [catalogue/](catalogue/README.md): every problem looked at, including dead ends, with dates and reasons.
- [audits/](audits/): adversarial audits of the proofs, with their own check code.
- [CONTRIBUTING.md](CONTRIBUTING.md): where new results go and the README template.
- [DATA.md](DATA.md): how large certificate files are stored (GitHub releases, SHA-256 manifests).

## Licence and citation

Code and data are under the [MIT licence](LICENSE). To cite, see [CITATION.cff](CITATION.cff).
