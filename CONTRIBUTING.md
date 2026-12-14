# Adding results

> Everything in this repository is AI-generated and AI-verified. Keep that label on every new README.

## Layout

```
README.md            short index, one line per result
RESULTS_LOG.md       every computation, dated, compared with published values
CONTRIBUTING.md      this file
DATA.md              how large data files are stored
scripts/             helper scripts (fetching release assets)
catalogue/           every problem looked at, including dead ends
audits/              adversarial audits, one dated folder each
lean/                Lean 4 + Mathlib proofs (built by .github/workflows/lean.yml)
_template/           README template for a new result folder
group-sequencings/   sequencings, harmonious and related sequences in finite groups
permutation-counts/  counting problems in symmetric and related groups, OEIS comparisons
words-and-codes/     combinatorics on words, constrained codes
colourings/          van der Waerden and other colouring bounds
graphs/              graph-theory conjectures and constructions
number-theory/       number-theoretic checks
```

A result folder is always `<topic>/<problem-name>/` (lowercase, hyphens), two levels below the root, so relative links such as `../../catalogue/README.md` work the same in every folder. If no topic fits, add a new topic folder with a short README that lists its results, and add it to the index in [README.md](README.md).

### Where new results for an existing problem go

New runs on a problem that already has a folder go into that folder, not a new one. For example, further group orders for Javaheri's double sequences (such as orders 257–511) go into `group-sequencings/javaheri-double-sequences/`:

- certificates as `certificates/certificates_<lo>_<hi>_<run>.txt.gz` and attempt logs as `certificates/attempts_<run>.tsv[.gz]`;
- a new dated section in that README, and an updated status line in its "At a glance" block;
- a new row in [RESULTS_LOG.md](RESULTS_LOG.md) and an updated row in the catalogue.

## Checklist for a new result

1. **Always:** add or update the problem's row in the [catalogue](catalogue/README.md), even if nothing was found.
2. **Only if something rerunnable was computed:** add a folder `<topic>/<problem-name>/`, starting from [_template/README.md](_template/README.md). It needs the construction or certificate in a file, an independent verifier written separately from the search, and a `run_all.sh` or exact commands to rerun.
3. **Always, once something was computed:** add a row to [RESULTS_LOG.md](RESULTS_LOG.md), whatever the outcome, with the published value, its source, the date checked, and whether ours is below, equal to or above it.
4. Add or update the folder's line in the index in [README.md](README.md) and in its topic README.
5. Any new or changed solver must pass the existing, unchanged verifiers.

Describe results factually: what was computed, how it was verified, and how it compares with the published value (source and date). Don't use labels such as "record", "world record", "new" or "win".

## Status words

- **Certified**: stored witnesses or certificates, accepted by separately written checkers.
- **Checked**: a search or computation found no violation, but there is no certificate (for example floating point, or results resting on one program).
- **Counterexample**: a stored object that violates the statement, with a separate checker.
- **Proved**: a written proof. It is logged as proved only after a separate AI session that did not see the original reasoning has audited it; until then write "proof written, not yet audited".
- **Lean-checked**: a Lean 4 proof built by the CI with no `sorry`, no `native_decide` and only the standard axioms, plus a statement review.

## Large files

See [DATA.md](DATA.md): small files and SHA-256 manifests in git, full dumps as compressed GitHub release assets (or Zenodo), no Git LFS, and CI never downloads data. Files over about 20 MB never go into git.
