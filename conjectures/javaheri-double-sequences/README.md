# Javaheri's Conjecture 1.3 (double sequences) for all groups of order 4 to 64

> **AI-generated work.** The code, the computations and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. The results were checked with independently written AI code, described under [Verification](#verification). No human mathematician has reviewed them. Please treat them as unreviewed.

| Computed | Prior work checked |
|---|---|
| 2026-12-13 | 2026-12-13 |

**Summary:** for every one of the 583 groups G with 4 ≤ |G| ≤ 64 in the GAP SmallGroups library, we found an explicit doubly sequenceable arrangement, a double R-sequencing, a doubly harmonious sequence and a doubly #-harmonious sequence. All 2,332 sequences are stored and were accepted by two separately written verifiers. So Conjecture 1.3 holds for all groups of order 4 to 64 (**certified** in the sense of this repository: stored witnesses, checked by separate programs). The published computer check, as of 2026-12-13, covers all groups of order 4 to 12 plus six further dihedral and dicyclic groups.

## The conjecture

Javaheri, *Partial sequencings and other combinatorial aspects of large groups*, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2 (2026-11-10), Conjecture 1.3 (attributed there to earlier papers): every group of order at least 4 is doubly sequenceable, doubly R-sequenceable, doubly harmonious and doubly #-harmonious.

Definitions (the paper's Def. 1.1). For a sequence g₁, …, g_m let ḡᵢ = gᵢ₋₁⁻¹gᵢ and ĝᵢ = gᵢ₋₁gᵢ, indices cyclic (g₀ = g_m). P₂(A) is the set of sequences of length 2|A| that contain every element of A exactly twice.

| Property | Code name | Condition |
|---|---|---|
| doubly sequenceable | `DS` | g ∈ P₂(G), g₁ = 1, and (g₁, ḡ₂, …, ḡ_m) ∈ P₂(G) (linear quotients, not cyclic) |
| doubly R-sequenceable | `DR` | g ∈ P₂(G∖{1}) and (ḡ₁, …, ḡ_m) ∈ P₂(G∖{1}) (cyclic quotients) |
| doubly harmonious | `DH` | g ∈ P₂(G) and (ĝ₁, …, ĝ_m) ∈ P₂(G) (cyclic products) |
| doubly #-harmonious | `DSH` | g ∈ P₂(G∖{1}) and (ĝ₁, …, ĝ_m) ∈ P₂(G∖{1}) |

To check that we read the definitions the same way as the paper, `check_paper_examples.py` applies the same tests to the D₆ and D₁₀ rows of the paper's Table 2; all seven rows pass.

## Result

| Orders | Groups | Sequences found | Accepted by both verifiers |
|---|---|---|---|
| 4–48 | 247 | 988 | 988 |
| 49–63 | 69 | 276 | 276 |
| 64 | 267 | 1,068 | 1,068 |
| **4–64** | **583** | **2,332** | **2,332** |

No group needed an exhaustive or UNSAT argument, because the search found every sequence it looked for.

Of these groups, 57 are non-abelian with a cyclic non-trivial Sylow 2-subgroup (they fail the Hall–Paige condition). The paper notes that for such groups the double properties do not follow from the single ones (§5). Nine of the 57 are in the paper's Proposition 5.1 (S₃, D₁₀, Dic₁₂, D₁₄, D₁₈, D₂₂, Dic₂₀, Dic₂₈, Dic₃₆); the other 48 have orders 18 to 62 (there are none of order 64). Their sequences are written out with GAP's element names in `certificates/certificates_non_HP_readable.txt`.

The result also covers the paper's Question 3.10 (is Dic₄ₘ doubly R-sequenceable for every odd m ≥ 3?) for m = 3, 5, 7, 9, 11, 13, 15, i.e. SmallGroup(12,1), (20,1), (28,1), (36,1), (44,1), (52,1), (60,3), where the paper had m ≤ 9.

## What was already known (checked 2026-12-13)

- **Abelian groups:** all four properties are proved for every abelian group of order ≥ 4 ([arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2, Theorem 3.7 and the references [9], [15] there).
- **Doubly sequenceable:** every sequenceable group is doubly sequenceable (same paper, Lemma 4.12), and all non-abelian groups of order 10 to 255 are sequenceable according to Ollis's survey (*EJC* Dynamic Survey DS10 v3, 2025-02-14, Theorem 13; taken from the survey, not rechecked here). So the `DS` column was already implied for every group here except the non-abelian groups of order 6 and 8, which the paper checks directly.
- **The other three properties for non-abelian groups:** the paper's computer check (Prop. 5.1) covers |G| ≤ 12 and D₁₄, D₁₈, D₂₂, Dic₂₀, Dic₂₈, Dic₃₆. The paper proves the conjecture for all *sufficiently large* groups (Theorem 4.14), with no explicit bound. For non-abelian groups that satisfy the Hall–Paige condition, some cases may follow from published single-property results via Lemma 4.12; we did not sort out which, and computed every group directly instead.
- **Newer work:** arXiv (API, 2026-12-13): no newer version of 2511.19285 (v2 is the latest) or of the companion paper [arXiv:2208.14334](https://arxiv.org/abs/2208.14334) (v5, 2026-11-09), and no follow-up paper on doubly harmonious or doubly R-sequenceable groups. GitHub repository and issue search for "doubly sequenceable", "doubly harmonious", "DR-sequenceable" and the arXiv ids found only an arXiv daily-listing issue (bguanmath/ArXiv_MathNT #448). Zenodo: no records.

## How it was found

`export.g` writes the Cayley table of every SmallGroup(n, i), 4 ≤ n ≤ 64 (element k is `AsSSortedList(G)[k+1]`; the identity is always element 0). `search.c` is a randomized depth-first search with restarts: it builds the sequence one element at a time, keeps counts of how often each element and each quotient (or product) has been used, shuffles the candidates at each step, and restarts after 200·m nodes. For the cyclic properties it checks the closing quotient or product at the end.

Each (group, property) job had a 120 s limit (30 s for orders ≤ 48), 4 jobs in parallel on a 4-core Intel Xeon at 2.3 GHz, gcc 13.3 `-O3`, GAP 4.12.1 with SmallGrp 1.5.3. Wall time: about 15 s for orders 4–48, 86 s for 49–63, and about 20 min for the 1,068 jobs of order 64. No job hit its time limit. `run_all.sh` reruns everything (the random seed is fixed, but the found sequences depend on timing only through the time limit, which was never reached).

## Verification

Two verifiers, both written separately from the search and from each other:

- `verify.g` (GAP) does **not** read the exported tables. For each certificate line it builds SmallGroup(n, i) afresh, maps the indices to group elements with `AsSSortedList`, and checks the definitions above using GAP's own multiplication and inverses. `CheckCoverage` then checks that every SmallGroup(n, i) with 4 ≤ n ≤ 64 has an accepted certificate for all four properties.
- `verify_py.py` (Python, no GAP) reads the exported tables, checks that each table is a group (unique identity, Latin square, associativity on all triples), then checks each certificate against the definitions.

Both rejected all 40 of 40 corrupted certificates (two entries swapped) in a test. Output on the stored file:

```
$ python3 verify_py.py tables.txt -- certificates/certificates_4_64.txt
2332 ok, 0 failed, 583 group tables checked for group axioms
$ gap -q   # Read("verify.g"); VerifyFile(...); CheckCoverage(..., 4, 64);
certificates_4_64.txt: 2332 ok, 0 failed
coverage 4..64: 583 groups, 0 missing
$ python3 check_paper_examples.py
D6 DS: passes ... D10 DSH: passes   (all 7 rows of the paper's Table 2 tried)
```

## Files

| File | Purpose |
|---|---|
| `export.g` | Writes `tables.txt` (Cayley tables, regenerated in a few seconds; not kept in git) |
| `search.c` | The search |
| `certificates/certificates_4_64.txt` | All 2,332 sequences: `FOUND n i PROP length e1 e2 …`, with 0-based indices into `AsSSortedList(SmallGroup(n,i))`. SHA-256 `71098f984214e59ceaa2987fff65ca666c0ba788af825f0867bc1c3905b68d09` |
| `certificates/certificates_non_HP_readable.txt` | The 228 sequences for the 57 non-Hall–Paige groups, with elements written as GAP pc words (made by `readable.g`) |
| `verify.g` | GAP verifier and coverage check |
| `verify_py.py` | Python verifier, including group-axiom checks of the tables |
| `check_paper_examples.py` | Applies our tests to rows of the paper's Table 2 |
| `run_all.sh` | Reruns export, search and both verifiers |

## Limitations

- The indices refer to `AsSSortedList` of SmallGroup(n, i) in GAP 4.12.1 / SmallGrp 1.5.3. Another version could in principle order the elements differently; the readable file and `verify.g` would then show the mismatch.
- Completeness of the list of groups relies on the SmallGroups library, which is the standard source for groups of these orders.
- Both verifiers implement our reading of Definition 1.1. The check against the paper's own examples supports that reading, but a reader should confirm it.
- We also tried a few groups of order 90 to 100 with the same search and 100 s per job. It stalled on D₉₈ (`DR`, `DH`, `DSH`) and on SmallGroup(90,3) (`DS`, `DH`). This says nothing about those groups; the simple search just does not scale there. Orders 65 to 100 are not covered.
