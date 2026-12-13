# computational-math-results

Computer searches on open math problems: conjecture checks, counterexamples, and improved constructions and bounds.

> **Everything in this repository was generated and verified by AI, and has not been reviewed by a human.**
> The searches, code, certificates and write-ups were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. Each result was checked by separately written AI code, as described in its folder. No human mathematician has reviewed any of it. Please treat every result as unreviewed, and check the verifier yourself before relying on it.

## Results

| Problem | Folder | Status | Summary |
|---|---|---|---|
| Cazenave's open spectral-graph inequalities 6(ii), 6(iii), 6(iv-b), 7 ([arXiv:2611.03879](https://arxiv.org/abs/2611.03879), §7) | [conjectures/cazenave-spectral](conjectures/cazenave-spectral/) | **Checked**, no counterexample | All connected graphs with n ≤ 11 (about 1.02 billion), plus subcubic, sparse and blow-up families. Floating point with 50-digit re-checks of the tightest cases, so evidence rather than proof |
| [Erdős #848](https://www.erdosproblems.com/848) (ab + 1 never squarefree, 7 mod 25 extremal) | [conjectures/erdos-848](conjectures/erdos-848/) | **Certified** for N ≤ 100,000, solver-checked to 500,000. **No win**: others already reach about 10⁹ or more | Independent cross-check with two separate checkers. Prior work and proof claims are credited in the folder |

Status words:

- **Counterexample**: a violating object is stored, with an independent checker.
- **Certified**: a finite range is proved by a stored, machine-checkable certificate.
- **Checked**: a search found no violation, without a certificate.
- **Improved / matched**: for optimisation problems, our value beats or equals the published best.
- **No win**: nothing beyond what was already known.

## Layout

```
conjectures/      checks of conjectures and counterexample searches
  cazenave-spectral/
  erdos-848/
optimisations/    record-style results: better constructions and bounds
  _template/      copy this for a new optimisation result
```

Each problem folder has its own README with the statement and source, what was searched, the result, how it was verified, prior work, and limitations.

## Contributions

This repository holds only results produced in this project. Pull requests are not accepted. If you spot an error or have a question, please open an issue. You are welcome to fork the repository and build on it under the MIT licence.

## How results are added

- **Conjecture check or counterexample:** add `conjectures/<problem-name>/` and follow the pattern in [conjectures/README.md](conjectures/README.md).
- **Optimisation or record:** copy [optimisations/_template](optimisations/_template/) to `optimisations/<problem-name>/`. A record claim needs the previous best with its source, our construction in a file, and an independent verifier. See [optimisations/README.md](optimisations/README.md).
- Add a row to the table above.
- Keep files in git small (a few MB). Put large certificates in a GitHub release and link them with their SHA-256.

## Licence and citation

Code and data are under the [MIT licence](LICENSE). To cite, see [CITATION.cff](CITATION.cff).
