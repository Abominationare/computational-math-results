# Javaheri's Conjecture 1.3 (double sequences) for all groups of order 4 to 511 (except 512)

> **AI-generated work.** The code, the computations and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. The results were checked with independently written AI code, described under [Verification](#verification). No human mathematician has reviewed them. Please treat them as unreviewed.

## At a glance

### Statement

Javaheri's Conjecture 1.3 ([arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2): every group of order at least 4 is doubly sequenceable (`DS`), doubly R-sequenceable (`DR`), doubly harmonious (`DH`) and doubly #-harmonious (`DSH`). Here: explicit sequences for every group of order 4 to 511 in the GAP SmallGroups library (order 512 is not in the library).

### Status

| Kind | What |
|---|---|
| Certified | All four properties for all 583 groups of order 4–64 (2,332 sequences) and all 6,426 groups of order 65–255 (25,704 sequences) and all 85,792 groups of order 256–511 except 512 (343,168 sequences, full files in release `data-javaheri-double-sequences`): stored sequences accepted by both verifiers, GAP coverage check 0 missing |
| Proved | Nothing new; this folder is a finite computation |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit (no proof here). That audit did exercise both verifiers: they rejected all 41 corrupted Dic₄ₘ certificates |

### Depends on

- `verify.g` (GAP, rebuilds each group with GAP's own multiplication) and `verify_py.py` (Python, on exported Cayley tables, with group-axiom checks): own verifiers, written separately from the searches.
- Our reading of Definition 1.1 of arXiv:2511.19285 v2: checked against the seven rows of the paper's Table 2 (`check_paper_examples.py`).
- GAP 4.12.1 with SmallGrp 1.5.3: the list of groups of each order is complete (literature/library, not checked here).

### How to rerun

Needs GAP 4.12.1 with SmallGrp 1.5.3, gcc, Python 3 with NumPy.

```sh
cd group-sequencings/javaheri-double-sequences
./run_all.sh                               # orders 4-64: export, search, both verifiers (about 25 min on 4 cores)
python3 driver.py --lo 65 --hi 255 --workers 4 --exporters 2 --hours 1.5 --passes 60,120,600 --seed 1   # orders 65-255
python3 verify_py.py tables -- certs.txt   # then verify.g and CheckCoverage as shown below
python3 driver_chunks.py --orders 257-511 --exclude 384,512 --workers 26   # orders 256-511 (then --orders 256, --orders 384 --chunk 50)
```

Results for further orders (for example 257–511) go in this folder: certificates as `certificates/certificates_<lo>_<hi>_<run>.txt.gz`, attempts logs as `certificates/attempts_<run>.tsv[.gz]`, a new section in this README, and a row in [RESULTS_LOG.md](../../RESULTS_LOG.md). Large dumps go to a GitHub release with only a sample and SHA-256 manifest in git (see [DATA.md](../../DATA.md)).

### Prior published values (checked 2026-12-14)

| Value | Source |
|---|---|
| Computer check of all groups with \|G\| ≤ 12 plus D₁₄, D₁₈, D₂₂, Dic₂₀, Dic₂₈, Dic₃₆ (Prop. 5.1); true for all sufficiently large groups (Thm 4.14, no explicit bound) | Javaheri, arXiv:2511.19285 v2 (2026-11-10) |
| All four properties proved for abelian groups | arXiv:2208.14334 v5; De Wolf–Javaheri arXiv:2408.16207 v1 Thms 7, 15; arXiv:2511.19285 v2 Thm 3.7 |
| `DS` follows for non-abelian orders 10–255 from published sequenceability results | Ollis, EJC Dynamic Survey DS10 v3 (2025-02-14), Thm 13, with arXiv:2208.14334 Lemma 4.12 |

---

| Computed | Prior work checked |
|---|---|
| 2026-12-13 (orders 4–64), 2026-12-14 (orders 65–511) | 2026-12-14 |

**Update 2026-12-14 (orders 256 to 511):** a PC run of the same search found all four sequences for all 85,792 groups of order 256 to 511 in the SmallGroups library (order 512 is not in the library). Both verifiers accept all 343,168 sequences. See [below](#orders-256-to-511-pc-run-2026-12-14).

**Update 2026-12-14 (orders 65 to 255):** a new search (`search_plex.c`, [below](#orders-65-to-255-complete-run-with-search_plex-2026-12-14)) found all four sequences for every one of the 6,426 groups of order 65 to 255 in a 10-minute cloud run. Both verifiers accept all 25,704 sequences and the GAP coverage check reports 0 missing, so with the result for orders 4 to 64 below, Conjecture 1.3 holds for all groups of order 4 to 255 (**certified** in the same sense). The sections on the earlier, partial runs for orders 65 to 255 are kept as a record.

**Summary (orders 4 to 64):** for every one of the 583 groups G with 4 ≤ |G| ≤ 64 in the GAP SmallGroups library, we found an explicit doubly sequenceable arrangement, a double R-sequencing, a doubly harmonious sequence and a doubly #-harmonious sequence. All 2,332 sequences are stored and were accepted by two separately written verifiers. So Conjecture 1.3 holds for all groups of order 4 to 64 (**certified** in the sense of this repository: stored witnesses, checked by separate programs). The published computer check, as of 2026-12-13, covers all groups of order 4 to 12 plus six further dihedral and dicyclic groups.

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

The result also covers the paper's Question 3.10 (is Dic₄ₘ doubly R-sequenceable for every odd m ≥ 3?) for m = 3, 5, 7, 9, 11, 13, 15, i.e. SmallGroup(12,1), (20,1), (28,1), (36,1), (44,1), (52,1), (60,3), where the paper had m ≤ 9. For every odd m, see the explicit construction in [../javaheri-dicyclic-dr](../javaheri-dicyclic-dr/) (2026-12-14).

## What was already known (checked 2026-12-13, rechecked 2026-12-14)

- **Abelian groups:** all four properties are proved for every abelian group of order ≥ 4. Rechecked 2026-12-14 against the sources themselves:
  - `DS`: every abelian group, every group of odd order, and every sequenceable or R-sequenceable group has a (cyclic) double sequencing (Javaheri, *Doubly sequenceable groups*, J. Combin. Des. 32 (2024) 371–387, [arXiv:2208.14334](https://arxiv.org/abs/2208.14334) v5, abstract).
  - `DH`: every finite abelian group (De Wolf and Javaheri, [arXiv:2408.16207](https://arxiv.org/abs/2408.16207) v1, Theorem 7; also G × H with |G| odd and H abelian, Theorem 11).
  - `DSH`: every abelian group of order ≥ 4 (same paper, Theorem 15).
  - `DR`: every abelian group except Z₂ ([arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2, Theorem 3.7). The theorem is stated for Z_{2^k} × H with |H| odd, which looks narrower, but its last sentence and proof cover all abelian groups: an abelian group with no unique involution is R-sequenceable (Friedlander, Gordon and Miller, the paper's [1]) and repeating an R-sequencing gives a double one, and an abelian group with a unique involution has a cyclic Sylow 2-subgroup, so it is Z_{2^k} × H with H abelian of odd order.

  So abelian groups could be skipped. We did not skip them: with `search_plex` they take well under a second each, and our own stored sequences give a second, independent check of the published proofs for these orders.
- **Doubly sequenceable:** every sequenceable group is doubly sequenceable (same paper, Lemma 4.12), and all non-abelian groups of order 10 to 255 are sequenceable according to Ollis's survey (*EJC* Dynamic Survey DS10 v3, 2025-02-14, Theorem 13; taken from the survey, not rechecked here). So the `DS` column was already implied for every group here except the non-abelian groups of order 6 and 8, which the paper checks directly.
- **The other three properties for non-abelian groups:** the paper's computer check (Prop. 5.1) covers |G| ≤ 12 and D₁₄, D₁₈, D₂₂, Dic₂₀, Dic₂₈, Dic₃₆. The paper proves the conjecture for all *sufficiently large* groups (Theorem 4.14), with no explicit bound. For non-abelian groups that satisfy the Hall–Paige condition, some cases may follow from published single-property results via Lemma 4.12; we did not sort out which, and computed every group directly instead.
- **Recheck 2026-12-14:** 2511.19285 is still at v2 and 2208.14334 at v5. Javaheri's arXiv author listing shows two further recent preprints, *R-harmonious groups* ([arXiv:2512.08830](https://arxiv.org/abs/2512.08830) v2, 2026-11-10) and *Symmetric harmoniousness of odd-order groups* ([arXiv:2511.13430](https://arxiv.org/abs/2511.13430) v2, 2026-11-09); both are about single (not double) sequences. GitHub issue and repository search for "doubly sequenceable", "doubly harmonious" and "doubly R-sequenceable" found only the same arXiv listing issue as before; Zenodo: no records.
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

## Orders 65 to 255: complete run with `search_plex` (2026-12-14)

| Computed | Prior work checked |
|---|---|
| 2026-12-14 | 2026-12-14 |

**Result:** all four sequences for every one of the 6,426 groups of order 65 to 255 in the SmallGroups library (25,704 sequences), including orders 128 and 192. Both verifiers accept all of them, and `CheckCoverage(…, 65, 255)` reports 0 missing. Every case was solved on its first try.

### The search: `search_plex.c`

Read a cyclic sequence g₁, …, g_L as a closed walk whose step gₜ₋₁ → gₜ carries the label dₜ (the quotient gₜ₋₁⁻¹gₜ for `DS` and `DR`, the product gₜ₋₁gₜ for `DH` and `DSH`). Every element of A is visited twice and every label of A is used twice. So the L steps are L cells (x, a) of the table x → x·a (or x → x⁻¹a for products), with every row x, every column a and every entry used exactly twice: a 2-plex of that Latin square. Conversely, if a 2-plex gives a connected digraph, that digraph has in-degree and out-degree 2 at every vertex, so it has an Euler circuit, and the circuit's vertex sequence is a valid sequence.

`search_plex` therefore looks for a 2-plex by tabu local search (it moves a cell within its column to the row that most reduces the number of over-used rows and entries), checks connectivity when it finds one (if the digraph is not connected it perturbs and keeps searching; this never happened in the run), and builds the Euler circuit with Hierholzer's method. Dropping the order of the sequence from the search space is what makes it fast: the order is only fixed at the end, by the Euler circuit.

For `DS` (linear quotients, g₁ = 1) it adds a closing step z → 1 from the last element z = g_L, with label z⁻¹, which is not counted. The label 1 is then used once by real steps (d₁ = g₁ = 1 is its other use), z must lie in the commutator subgroup G′ (see the third run above), the cell (z, z⁻¹) is fixed, and the Euler circuit is rotated so that the closing step comes last. z = 1 is tried on half of the restarts, a random element of G′ on the others.

The program's output is only a candidate. Every sequence is checked by the unchanged verifiers `verify_py.py` and `verify.g`, which do not use any of this reasoning; they test the definitions directly. `driver.py` now also runs `verify_py.py` on `certs.txt` at the end of every run.

### Benchmark against `search_sa`

36 cases (`bench/cases.txt`) drawn with a fixed seed from orders 80 to 135: up to 6 per property that the earlier runs left unsolved, and 3 per property that took the earlier search more than 20 s. Both programs got 60 s per case, 4 cases in parallel, seed 1, on the same 4-core cloud container (Intel Xeon at 2.3 GHz, gcc 13.3 `-O3 -march=native`). Times are wall-clock per case, including start-up.

| | `search_sa` (earlier runs) | `search_plex` |
|---|---|---|
| Solved within 60 s | 18 of 36 | 36 of 36 |
| Median time of the solved cases | 22.9 s | 0.01 s |
| Slowest solved case | 59.2 s | 0.22 s |
| Total time for the 36 cases | 1,420 s | 0.9 s |

Per-case results are in `bench/search_sa_60s.tsv` and `bench/search_plex_60s.tsv`; `bench/run_bench.sh` reruns the benchmark and checks every sequence found with `verify_py.py` (36 of 36 and 18 of 18 accepted). As a further check, `search_plex` redid all 2,332 cases of orders 4 to 64 in 3.3 s (30 s limit, 4 in parallel); both verifiers accepted all of them and `CheckCoverage(…, 4, 64)` reported 0 missing (these sequences are not stored, since `certificates_4_64.txt` already covers those orders).

We did not try a SAT encoding, restarts tuning or symmetry breaking, since no case needed them.

### The run

```
driver.py --lo 65 --hi 255 --workers 4 --exporters 2 --hours 1.5 --passes 60,120,600 --seed 1
```

on the 4-core cloud container above, with GAP 4.12.1 and SmallGrp 1.5.3 (the same versions as the earlier runs, so the element numbering is the same). From start to the last job took 10 minutes (2026-12-14, 03:51 to 04:01 UTC), most of it exporting the Cayley tables with GAP. Each case got `search_plex` with a 60 s limit and none needed a second try. The slowest case took 6.0 s and the median was under 0.1 s (`certificates/attempts_plex.tsv.gz`, times rounded to 0.1 s).

### Verifying this run

```
$ gunzip -k certificates/certificates_65_255_plex.txt.gz
$ python3 verify_py.py tables -- certificates/certificates_65_255_plex.txt
25704 ok, 0 failed, 6426 group tables checked for group axioms
$ gap -q    # Read("verify.g"); VerifyFile(...) on three parts of the file; CheckCoverage(..., 65, 255)
part_00: 12006 ok, 0 failed
part_01: 7623 ok, 0 failed
part_02: 6075 ok, 0 failed
coverage 65..255: 6426 groups, 0 missing
```

Both verifiers also rejected all 40 of 40 corrupted certificates (two unequal entries swapped) drawn from this file. SHA-256 of the unzipped file: `2935481aae83b0636536e61318bc1eb69dbf619951f51111999ee6465b92a54a`. `certificates/coverage_65_255.tsv` now counts all four runs together and marks every order from 65 to 255 complete.

## Orders 256 to 511 (PC run, 2026-12-14)

| Computed | Prior work checked |
|---|---|
| 2026-12-14 | 2026-12-14 |

**Result:** all four sequences for every group of order 256 to 511 in the SmallGroups library, 85,792 groups and 343,168 sequences. That is 56,092 groups of order 256, 20,169 of order 384 and 9,531 of the other orders. Order 512 is not in the library and is left out. Every sequence was accepted by both unchanged verifiers, `verify_py.py` and `verify.g`. The GAP coverage check `CheckCoverage` reports 0 missing for 256, for 384, and for 257–383 and 385–511 (56,092 + 20,169 + 4,320 + 5,211 groups). Together with the sections above, Conjecture 1.3 holds for every group of order 4 to 511 except the groups of order 512 (**certified** in the same sense as above).

### How it was run

The search is the same `search_plex.c` as for orders 65 to 255, without changes. `driver.py` writes every Cayley table of an order with one GAP process and keeps them all on disk. For order 256 that would be about 15 GB, so a new driver, `driver_chunks.py`, splits each order into chunks of group ids (200 per chunk, 50 for order 384). Each chunk goes to one worker, which does four things in turn:

1. It exports the chunk's tables with GAP, in the same format and element numbering as `export.g`.
2. It runs `search_plex` on every (group, property) with a 60 s limit, up to three tries with new seeds.
3. It runs both verifiers on the chunk's sequences. `verify.g` rebuilds each group in GAP and does not read the tables.
4. If both verifiers accept every sequence, it stores the chunk's sequences, writes a done marker with the verifiers' output, and deletes the tables.

A rerun skips chunks that are done and reuses sequences already found, so the run can be stopped and resumed at any time.

It ran on a 16-core desktop PC (AMD Ryzen 9 9950X, WSL2 Ubuntu 24.04, gcc 13 `-O3 -march=native`, GAP 4.12.1, SmallGrp 1.5.3, 26 workers at low priority):

| Part | Groups | Wall time | Note |
|---|---|---|---|
| Orders 257–511 except 384 | 9,531 | 5.9 h (06:13–12:07 CET) | Chunks of 200; a few chunks of slow groups ran alone at the end. 94 cases were still open after three 60 s tries |
| Sample of 256 and 384 | 3,600 + 2,400 | 4 min and 53 min | Run alongside the part above, on the spare cores |
| Order 256 | 56,092 | 43 min | |
| Order 384 | 20,169 | 2.7 h | Chunks of 50 |
| Retry of the 94 open cases | | 21 min | 600 s limit, new seeds; all 94 found |

Of the 343,168 cases, 829 needed more than one try (590 groups, all non-abelian, spread over the four properties). 94 needed the 600 s retry. These include the dihedral groups D₄₃₄, D₄₄₂ and D₄₅₄, and several groups of order 432 to 510. The median search time was 0.24 s, the 99th percentile 21.5 s, and the slowest case took 369 s (SmallGroup(474,5), `DSH`). Every try is logged in `certificates/attempts_256_511.tsv.xz` (order, id, property, try, seconds, result; tries are numbered from 0 within each of the two runs).

### Where the sequences are

The full files are too large for git (131.6 MB, 76.0 MB and 37.1 MB with `xz -9`), so they are assets of the release [`data-javaheri-double-sequences`](https://github.com/Abominationare/computational-math-results/releases/tag/data-javaheri-double-sequences), as described in [DATA.md](../../DATA.md). In git are:

- `certificates/SHA256SUMS_256_511.txt`: SHA-256 of every file, compressed and uncompressed, with the number of sequences.
- `certificates/certificates_257_300_sample.txt.xz`: a sample, all 5,608 sequences of orders 257 to 300 (3.8 MB).
- `certificates/coverage_256_511.tsv`: per order, the number of groups and of sequences found for each property, and whether the order is complete (all 256 orders are).

| File | Sequences | SHA-256 of the uncompressed file |
|---|---|---|
| `certificates_256.txt.xz` | 224,368 | `b28328847e2d3337c1e147360fd51ab392b7779a1dbc155725e7d1e2dba7ce4f` |
| `certificates_384.txt.xz` | 80,676 | `4fe80f771c6d346b53b5e39dff41c9c805e96b384de5e413d23dab9dd3a0c84b` |
| `certificates_257_511.txt.xz` | 38,124 | `ec72558a756b2777414bd28c128208b6b2e55aa2b7feab56a99d1cb3d204634c` |

The line format is the same as the other certificate files, sorted by order, id and property. To fetch them (from the repository root):

```sh
scripts/fetch_release_asset.sh data-javaheri-double-sequences certificates_256.txt.xz 4f31da063c61eae4da1e0291b1010d8655e2d98658fd835800eef0455e0713aa group-sequencings/javaheri-double-sequences/certificates
scripts/fetch_release_asset.sh data-javaheri-double-sequences certificates_384.txt.xz 2cffa0a5e468e418919bd44693ad8db8d9e2c4f48f1a302c3bbf106392b9cdc1 group-sequencings/javaheri-double-sequences/certificates
scripts/fetch_release_asset.sh data-javaheri-double-sequences certificates_257_511.txt.xz ec197354fd1ae4b1cdcef3a98a5a1c65743b6b8a68629041c65a0f76145f2c38 group-sequencings/javaheri-double-sequences/certificates
```

### Verifying this run

Each chunk was checked as it finished. All 936 done markers record `0 failed` from both verifiers, and together they accept 343,168 sequences each. To recheck from the release files:

```
$ unxz -k certificates_384.txt.xz
$ gap -q    # Read("verify.g"); VerifyFile("certificates_384.txt"); CheckCoverage("certificates_384.txt", 384, 384);
```

`verify.g` needs no tables, so it is the simpler full recheck. For `verify_py.py`, export the tables of a range of ids with the GAP code in `driver_chunks.py` (`EXPORT_G`) and check that range, a few hundred groups at a time to keep memory small.

## Orders 65 to 255: first run (partial)

| Computed | Prior work checked |
|---|---|
| 2026-12-13 | 2026-12-13 |

A 4-hour run on a desktop PC (Ryzen 9 9950X, 28 worker processes, WSL2 Ubuntu 24.04, gcc 13.3 `-O3 -march=native`, GAP 4.12.1 with SmallGrp 1.5.3) worked through orders 65 to 255, with orders 192 and 128 queued last. It did not finish: each (group, property) case got one try of at most 60 s, and the time ran out before any case got a second, longer try. Order 128 was not reached.

| | Count |
|---|---|
| Sequences found | 3,996 (DS 498, DR 1,192, DH 1,158, DSH 1,148) |
| Accepted by `verify.g` (GAP) | 3,996 of 3,996 |
| Accepted by `verify_py.py` (Python) | 3,996 of 3,996 (1,420 group tables checked for the group axioms) |
| Orders with all four properties found for every group | 38 orders, 70 groups: 65, 66, 67, 68, 69, 70, 71, 73, 74, 76, 77, 78, 79, 82, 83, 85, 86, 87, 89, 91, 92, 95, 97, 98, 99, 101, 103, 105, 106, 107, 109, 115, 119, 121, 123, 127, 137, 185 |

So, for the 70 groups of those 38 orders, the four double properties are **certified** in the same sense as for orders 4 to 64 (stored sequences accepted by both verifiers; `CheckCoverage` run for each of these orders reports 0 missing). For every other order from 65 to 255 the run is incomplete: `certificates/coverage_65_255.tsv` gives, per order, how many groups have a sequence for each property. A case that was not solved says nothing about the group; it only timed out.

Of these 70 groups, 44 are abelian, where all four properties were already proved in general (see below). The other 26 are non-abelian: SmallGroup(66, 1–3), (68, 1), (68, 3), (68, 4), (70, 1–3), (74, 1), (76, 1), (76, 3), (78, 1–5), (82, 1), (86, 1), (92, 1), (92, 3), (98, 1), (98, 3), (98, 4), (105, 1) and (106, 1).

The weak spot of the new search is the doubly sequenceable property (`DS`, the one with linear rather than cyclic quotients): only 498 of the sequences found are `DS`, and it often failed even for cyclic groups of prime order. The older depth-first search (`search.c`) found `DS` easily up to order 64, so a follow-up run should use both searches for `DS`.

### Second run: 30 minutes of retries (2026-12-13)

`driver.py` now sends `DS` cases to the older depth-first search (`search.c`, now allowing groups up to order 260) on even passes and to `search_sa` on odd passes, takes a fresh seed from the clock, and with `--retry-first` retries the cases an earlier run left unsolved, in random order. Before the run, `search.c` with 60 s solved `DS` for SmallGroup(72, 3), (75, 2), (88, 4), (98, 1) and (90, 3), all of which `search_sa` had missed, and did not solve (131, 1), (100, 1), (199, 1), (240, 90) or (250, 5).

The run (`run_pc.sh 0.5 28 "--retry-first --passes 120,600,3600"`) gave 487 of the 6,290 unsolved cases a second try of up to 120 s, and solved 56 of them: DR 16 of 113, DH 18 of 116, DSH 20 of 122, DS 2 of 136. By order: 3 of 6 below order 100, 17 of 61 for 100–149, 26 of 135 for 150–199, 10 of 261 for 200–249 and 0 of 24 for 250–255. Both verifiers accept all 56 (`certificates/certificates_65_255_run2.txt.gz`, SHA-256 of the unzipped file `4cb6bc8bd319bd48b376d4cf456372fd6265951edcd58532bb182a182b178053`). No further order became complete, so the totals are 4,052 sequences and the same 38 complete orders.

### Third run: commutator-subgroup fix for DS (2026-12-13)

For `DS` the derived values multiply, in order, to the last element g_L (the quotients telescope and g₁ = 1). In the abelianization G/G′ the target multiset (every element twice) sums to 0, so a `DS` sequence must end in an element of the commutator subgroup G′ (for abelian groups, the identity). `search_sa` ignored this, so most of its `DS` restarts could never reach cost 0. It now computes G′ from the table, puts an element of G′ last, and never moves an element outside G′ into the last place. With this change, `DS` for SmallGroup(131, 1), (199, 1), (150, 7) and (100, 1) was found within 30 s, where all searches had failed before. The driver now gives `DS` to `search_sa` on even passes and to `search.c` on odd passes.

Both programs also have a `DSQ` mode, which looks for a sequencing (every element and quotient once) a₁, …, aₙ and prints the `DS` sequence (a₁, …, aₙ, aₙa₁, …, aₙaₙ): its quotients are those of the sequencing twice plus two identities. It works, and the verifiers accept its output, but finding sequencings was no easier for either search above order 100 (2 of 10 hard cases in 60 s), so the driver does not use it.

The 30-minute run (`run_pc.sh 0.5 28 "--retry-first --passes 120,600,3600"`) retried 553 of the 6,234 open cases for up to 120 s each and solved 126: DS 65 of 189, DR 20 of 126, DH 23 of 106, DSH 18 of 132. By order: 6 of 7 for 50–99, 46 of 81 for 100–149, 52 of 154 for 150–199, 22 of 291 for 200–249, 0 of 20 for 250–255. Both verifiers accept all 126 (`certificates/certificates_65_255_run3.txt.gz`, SHA-256 of the unzipped file `db83582da0c529e1a0250c9be5fe3c30b6cf7714018506dff489ab6b365ff045`). Orders 113 and 139 (cyclic) became complete, so after three runs there are 4,178 sequences and 40 complete orders with 72 groups (`CheckCoverage` reports 0 missing for each); the 26 non-abelian groups listed above are unchanged.

### Fourth run: overnight, orders up to 200 (2026-12-13/14, stopped early)

Started before `search_plex` existed, with the annealing setup of the third run (`search_sa` for everything, `search.c` for `DS` on the second pass; `--sa-only` gives the same assignment in the current `driver.py`). Command: `run_pc.sh 12 28 "--hi 200 --retry-first --passes 120,300 --last-after-retries --drop-after-last-pass"`. The two options added for it hold back the `--last` orders (192, then 128) until every other case has had all its passes, and give up on a case after its last pass. It ran from 18:25 to 05:26 local time (11 hours) and was stopped by hand, once `search_plex` had covered everything; order 128 was never started.

Every open case of order ≤ 200 other than 128 and 192 got a 120 s try and, if needed, a 300 s try; then order 192 got its first tries. 9,000 tries solved 2,358 cases (median 43 s, 90th percentile 116 s). By property, first pass / second pass: DS 792 of 2,252 / 1 of 444 (the DFS on the second pass solved almost nothing), DR 338 of 1,718 / 149 of 370, DH 381 of 1,731 / 153 of 352, DSH 353 of 1,739 / 191 of 394. Order 192: 720 of 4,817 tries.

Both verifiers accept all 2,358 (`certificates/certificates_65_255_run4.txt.gz`, SHA-256 of the unzipped file `72a865f4146225aadbf62e6d022e0445f088e723b3edd4b3c76404e7cefba632`), and all 6,536 annealing-run sequences together (SHA-256 of the sorted union `c809b58fa14f387eb19f944e9e5bac010d999ea5292bce1bbc955e5c4f8f87ef`): `verify_py.py` 6,536 ok on 2,199 checked tables, `verify.g` 6,536 ok. With them, 90 orders (613 groups) of 65 to 200 have all four properties from the annealing runs alone, a second set of sequences found independently of `search_plex` for those groups (`certificates/coverage_65_255_sa_runs.tsv`).

After both tries, 1,031 cases of order ≤ 200 (other than 128 and 192) were still open, in 44 orders, mostly 144, 160, 162, 168, 176, 180 and 200. All 1,031 are in non-abelian groups: every abelian case was solved. 432 are `DS`, 213 `DR`, 191 `DH`, 195 `DSH`, and 300 of them are in groups that fail the Hall–Paige condition. `search_plex` solved every one of these cases in its run, so they were limits of the annealing search, not of the groups.

### The search: `search_sa.c`

Simulated annealing on arrangements of the multiset (every element of A twice). A move swaps two positions; the cost counts derived values (quotients or products) that fall outside A or occur more than twice, and cost 0 is a valid sequence. Moves are biased towards positions next to a bad derived value (min-conflicts), and each restart runs 30·L² moves with the temperature falling from 0.6 to 0.05. On the cases where `search.c` had stalled it did better in a test with a 30 s limit: D₉₈ (`DS`, `DR`, `DH`, `DSH`), SmallGroup(90, 3) (`DS`, `DR`, `DH`, `DSH`) and SmallGroup(100, 1) (`DS`, `DH`, `DSH`) were all solved, and SmallGroup(100, 1) `DR` was not.

`driver.py` runs it in parallel. It exports the Cayley table of each group with GAP (one file per group, `tables/<n>/<n>_<i>.txt`, same format as `export.g`), and appends each sequence to `certs.txt` as soon as it is found, so the run can be stopped and resumed without losing solved cases. `attempts.tsv` logs every try (`certificates/attempts_run1.tsv` for this run). `run_pc.sh HOURS WORKERS` starts it in tmux.

### Verifying this run

```
$ gunzip -k certificates/certificates_65_255_run1.txt.gz
$ python3 verify_py.py tables -- certificates/certificates_65_255_run1.txt
3996 ok, 0 failed, 1420 group tables checked for group axioms
$ gap -q    # Read("verify.g"); VerifyFile(...); CheckCoverage(..., n, n) for each complete order
certificates_65_255_run1.txt: 3996 ok, 0 failed
coverage n..n: ..., 0 missing        (all 38 complete orders)
```

`verify_py.py` now also accepts a directory of per-group table files, and checks associativity with NumPy when it is installed (all n³ triples, as before). Both verifiers rejected all 40 of 40 corrupted certificates (two unequal entries swapped) drawn from this run.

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
| `search_sa.c` | Annealing search used for orders 65 to 255 |
| `driver.py`, `run_pc.sh` | Parallel, checkpointed runner for `search_sa.c`, and its tmux launcher |
| `certificates/certificates_65_255_run1.txt.gz` | The 3,996 sequences of the first order-65-to-255 run, same line format. SHA-256 of the unzipped file `c2a0329666a9bd8c4684e857d55fbb0b9f5fe9fa4f87090ad259f2dc6e9f1372` |
| `certificates/certificates_65_255_run2.txt.gz`, `certificates/attempts_run2.tsv` | The 56 sequences and the attempts log of the 30-minute retry run |
| `certificates/certificates_65_255_run3.txt.gz`, `certificates/attempts_run3.tsv` | The 126 sequences and the attempts log of the third run |
| `certificates/certificates_65_255_run4.txt.gz`, `certificates/attempts_run4.tsv` | The 2,358 sequences and the attempts log of the overnight run |
| `certificates/coverage_65_255_sa_runs.tsv` | Per order, what the four annealing runs found together |
| `certificates/coverage_65_255.tsv` | All runs together, per order: number of groups, sequences found for each property, and whether the order is complete |
| `certificates/attempts_run1.tsv` | Every try of the first run: order, id, property, pass, seconds, result |
| `search_plex.c` | 2-plex local search plus Euler circuit, used for the complete run of 2026-12-14; `driver.py` now uses it on even passes and `search_sa` on odd passes (`--sa-only` restores the earlier assignment) |
| `certificates/certificates_65_255_plex.txt.gz`, `certificates/attempts_plex.tsv.gz` | The 25,704 sequences of the complete run (sorted by order, id, property) and its attempts log |
| `driver_chunks.py` | Chunked, resumable driver for orders 256 to 511: export, search and both verifiers per chunk of group ids |
| `certificates/attempts_256_511.tsv.xz` | Every try of the orders 256 to 511 run |
| Release `data-javaheri-double-sequences` | `certificates_256.txt.xz`, `certificates_384.txt.xz`, `certificates_257_511.txt.xz` (too large for git) |
| `certificates/SHA256SUMS_256_511.txt`, `certificates/certificates_257_300_sample.txt.xz`, `certificates/coverage_256_511.tsv` | SHA-256 manifest, sample of orders 257–300, and per-order coverage of the orders 256 to 511 run |
| `bench/` | The benchmark of `search_plex` against `search_sa`: cases, per-case results, and `run_bench.sh` to rerun it |

## Limitations

- The indices refer to `AsSSortedList` of SmallGroup(n, i) in GAP 4.12.1 / SmallGrp 1.5.3. Another version could in principle order the elements differently; the readable file and `verify.g` would then show the mismatch.
- Completeness of the list of groups relies on the SmallGroups library, which is the standard source for groups of these orders.
- Both verifiers implement our reading of Definition 1.1. The check against the paper's own examples supports that reading, but a reader should confirm it.
- We also tried a few groups of order 90 to 100 with the same search and 100 s per job. It stalled on D₉₈ (`DR`, `DH`, `DSH`) and on SmallGroup(90,3) (`DS`, `DH`). This says nothing about those groups; the simple search just does not scale there. (`search_plex` later covered all orders 65 to 255; see above.)
- The 2026-12-14 run was done in the cloud with GAP 4.12.1 and SmallGrp 1.5.3 from Ubuntu 24.04 packages, the same versions as the earlier PC runs. The GAP verifier rebuilds every group itself, so a numbering mismatch would show up as a failure.
