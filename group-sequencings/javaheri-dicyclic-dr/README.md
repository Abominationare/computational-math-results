# Dicyclic groups Dic₄ₘ (m odd) are DR-sequenceable: an explicit construction (Javaheri, Question 3.10)

> **AI-generated work.** The construction, the proof below, the code and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. The computer checks were run with independently written AI code, described under [What is certified and what is only checked](#what-is-certified-and-what-is-only-checked). No human mathematician has reviewed the proof. Please treat it as unreviewed.

## At a glance

### Statement

For every odd m ≥ 3 the dicyclic group Dic₄ₘ is DR-sequenceable (doubly R-sequenceable), by an explicit construction. This is the first part of Question 3.10 of Javaheri, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2.

### Status

| Kind | What | |
|---|---|---|
| Proved | Every odd m ≥ 3 (Steps 1–4 below with the paper's Lemma 3.5 and Corollary 3.6) | Audited 2026-12-14: passed |
| Lean proof | Every odd m (also m = 1), including the paper's Lemma 3.5 and Corollary 3.6: [lean/CmrLean/Dicyclic.lean](../../lean/CmrLean/Dicyclic.lean), see [lean/README.md, section 4](../../lean/README.md#4-dic₄ₘ-is-dr-sequenceable-for-odd-m-from-pr-23). Built by the CI with no `sorry`, no `native_decide`, standard axioms only (2026-12-14). Formalising found no error in Steps 1–4. Statement review 2026-12-14: passed ([report](../../audits/2026-12-14-dic4m-lean-statements/README.md)) | |
| Certified | Odd m ≤ 499 (orders 12–1996): stored DR-sequences accepted by the unchanged GAP verifier; m ≤ 175 also by the unchanged Python verifier | |
| Checked | Odd m ≤ 9999 by `check_formula.py` (shares the construction code) | |
| Checked | 41 of 56 groups Dic₄ₘ with 65 ≤ m ≤ 175 by the unrelated `search_plex` search (120 s each) | |

Audit (2026-12-14, passed): a separate AI session that had not seen the original reasoning re-derived Steps 1–4 and re-checked the paper's Lemma 3.5 and Corollary 3.6 against the arXiv:2511.19285 v2 source; it found no gap. Its own check in a matrix representation of Dic₄ₘ (odd m ≤ 401) agrees with `construct.py`, the stored certificates for m ≤ 21 rebuild identically, and both verifiers reject all 41 corrupted certificates tried. Details: [audit report](../../audits/2026-12-14-adversarial/README.md). The audit is AI work and has not been reviewed by a person.

Lean statement review (2026-12-14, passed): a separate AI session compared the Lean definitions (P_k, cyclic quotients, DR-sequenceable, sequencing) and the statements of Lemma 3.5, Corollary 3.6 and the main theorem with Definition 1.1 and the statements in arXiv:2511.19285 v2, and checked that Mathlib's `QuaternionGroup m` is Dic₄ₘ of order 4m; it found no mismatch. The Lean Corollary 3.6 assumes only "z central, z² = 1", which the paper's hypotheses imply. Details: [review](../../audits/2026-12-14-dic4m-lean-statements/README.md).

### Depends on

- Steps 1–4 of the construction below (own proof): audited 2026-12-14.
- Javaheri, arXiv:2511.19285 v2 (2026-11-10), Lemma 3.5 and Corollary 3.6 (doubling a sequencing with b₁ outside ker χ and b_{N−1} = z into a DR-sequencing): from the literature; proofs re-read in the 2026-12-14 audit.
- For the certificates: the unchanged verifiers `verify.g` and `verify_py.py` of [../javaheri-double-sequences](../javaheri-double-sequences/); GAP 4.12.1 with SmallGrp 1.5.3 (identifying Dic₄ₘ in the SmallGroups library).

### How to rerun

Needs GAP 4.12.1 with SmallGrp 1.5.3 (including the extra data), Python 3 with NumPy.

```sh
cd group-sequencings/javaheri-dicyclic-dr
./run_all.sh                                   # construction check to m = 3001, certificates m <= 499, both verifiers
python3 check_formula.py construct.py 3 9999   # the full table-free check (longer)
```

### Prior published values (checked 2026-12-14)

| Value | Source |
|---|---|
| Question 3.10 open; sequencings with the needed endpoints for odd m ≤ 13 (Prop. 3.9); DR checked by computer for Dic₁₂, Dic₂₀, Dic₂₈, Dic₃₆ (Prop. 5.1) | Javaheri, arXiv:2511.19285 v2 (2026-11-10), still the latest version on 2026-12-14 |

---

| Computed | Prior work checked |
|---|---|
| 2026-12-14 | 2026-12-14 |

## The question

Javaheri, *Partial sequencings and other combinatorial aspects of large groups*, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2 (2026-11-10), Question 3.10: *Is Dic₄ₘ DR-sequenceable for every odd m ≥ 3?* Here Dic₄ₘ = ⟨a, b | a²ᵐ = 1, b² = aᵐ, b⁻¹ab = a⁻¹⟩, and a group G is DR-sequenceable (doubly R-sequenceable) if there is a cyclic sequence g₁, …, g_L in which every element of G∖{1} occurs exactly twice and whose cyclic quotients gᵢ₋₁⁻¹gᵢ also contain every element of G∖{1} exactly twice (the paper's Def. 1.1(ii)).

For odd m, Dic₄ₘ has a cyclic Sylow 2-subgroup Z₄, so it fails the Hall–Paige condition and is not R-sequenceable. The paper's route to DR-sequenceability is Corollary 3.6: if a binary group G (unique involution z) has a homomorphism χ: G → Z₂ with χ(z) = 0 and a sequencing whose partial products b₀ = 1, b₁, …, b_{N−1} satisfy b_{N−1} = z and χ(b₁) = 1, then G is DR-sequenceable. For Dic₄ₘ, χ(a) = 0, χ(b) = 1. The paper's Proposition 3.9 lists such sequencings found for m = 3, 5, …, 13 (Table 4), and its computer check (Prop. 5.1) covers DR for Dic₁₂, Dic₂₀, Dic₂₈, Dic₃₆.

## Result

For every odd m ≥ 3 the section below gives an explicit sequencing of Dic₄ₘ with b₁ = b and b_{4m−1} = aᵐ, so by the paper's Corollary 3.6 Dic₄ₘ is DR-sequenceable. The DR-sequence itself is explicit too (`construct.py`). This answers the first part of Question 3.10 in the affirmative, **subject to the proof below being correct**; the proof is short and elementary, and it has been checked by computer for many m (see below), but it has not been reviewed by a person.

The second part of Question 3.10 (every binary group with a cyclic Sylow 2-subgroup of order ≥ 4) is not settled here; see the remark at the end of the proof.

## The construction

Write Q = G/⟨z⟩ for G = Dic₄ₘ and z = aᵐ. Q is the dihedral group of order 2m; write its elements as (x, 0) = āˣ and (x, 1) = āˣb̄ with x ∈ Z_m. Then (x, 0)(y, e) = (x + y, e) and (x, 1)(y, e) = (x − y, 1 + e). The quotient u⁻¹v of two consecutive terms is:

| step u → v | quotient |
|---|---|
| (x, 0) → (y, 0) | (y − x, 0) |
| (x, 1) → (y, 1) | (x − y, 0) |
| (x, 0) → (y, 1) | (y − x, 1) |
| (x, 1) → (y, 0) | (x − y, 1) |

**Step 1: a terrace of Q starting with a reflection.** Let k = (m − 1)/2 and define t₀, …, t_{2m−1} by t₀ = (0, 0), and for p = 1, …, k

t_{4p−3} = (−2(p−1), 1), t_{4p−2} = (2p, 1), t_{4p−1} = (p, 0), t_{4p} = (−p, 0),

and t_{2m−1} = t_{4k+1} = (−2k, 1). (So the pattern of types is R F F R R F F R R … F F R R F.)

* *The tᵢ are distinct and cover Q.* The rotations are 0, ±1, …, ±k, i.e. all of Z_m. The reflections have x ∈ {0, −2, …, −2k} ∪ {2, 4, …, 2k} = 2·{−k, …, k} = Z_m, as 2 is invertible mod m.
* *The quotients qⱼ = tⱼ₋₁⁻¹tⱼ (j = 1, …, 2m − 1).* From the table:
  * changes of type give reflections: t₀ → t₁ gives (0, 1); t_{4p−2} → t_{4p−1} gives (2p − p, 1) = (p, 1); t_{4p} → t_{4p+1} gives (−2p − (−p), 1) = (−p, 1), for p = 1, …, k. So every reflection (x, 1), x ∈ Z_m, occurs exactly once.
  * steps F → F: t_{4p−3} → t_{4p−2} gives (2 − 4p, 0) = (−2(2p − 1), 0), p = 1, …, k;
  * steps R → R: t_{4p−1} → t_{4p} gives (−2p, 0), p = 1, …, k.

  Call ±x the *class* of a non-zero x ∈ Z_m; there are k classes. The R → R quotients hit each class exactly once, because the classes of 1, …, k are all the classes and multiplying by −2 permutes the classes. The F → F quotients hit each class exactly once as well: the classes of the odd numbers 1, 3, …, m − 2 are distinct (if 2p − 1 ≡ −(2p′ − 1) then m divides 2(p + p′ − 1), an even number between 2 and 2m − 4, which is impossible for odd m), so they are all k classes, and multiplying by −2 permutes them.

So t is a terrace of Q (every involution of Q occurs once among the quotients and every pair {y, y⁻¹} of non-involutions occurs twice), and its first quotient q₁ = (0, 1) is a reflection.

**Step 2: lift to Dic₄ₘ.** Since m is odd, every residue x mod m has exactly one even and one odd representative in Z_{2m}; call them x̂ (even) and x̌ (odd). Put

* cⱼ = a^{x̂} b if qⱼ = (x, 1) is a reflection,
* cⱼ = a^{x̂} if qⱼ = (x, 0) comes from an R → R step,
* cⱼ = a^{x̌} if qⱼ = (x, 0) comes from an F → F step.

Each cⱼ maps to qⱼ in Q. *Claim: the sets {cⱼ, cⱼ⁻¹}, j = 1, …, 2m − 1, partition G∖{1, z}.* The set G∖{1, z} splits into inverse pairs: {aⁱb, aⁱ⁺ᵐb} (because (aⁱb)² = z), one for each i mod m; and {aⁱ, a⁻ⁱ} for i ∈ Z_{2m}∖{0, m}. In the second kind, i and −i have the same parity, and for each class ±x of Z_m and each parity there is exactly one such pair (i ≡ ±x mod m with the given parity). The reflection quotients cover each pair of the first kind once (x runs over Z_m once); the R → R quotients cover each class once with even exponent and the F → F quotients cover each class once with odd exponent, so each pair of the second kind is covered once. The count matches: m + 2k = 2m − 1 pairs.

**Step 3: a symmetric sequencing with b₁ = b and b_{N−1} = z.** Let N = 4m, n = 2m, and extend the quotients by c_n = z and c_{n+j} = c_{n−j}⁻¹ for j = 1, …, n − 1. By Step 2, c₁, …, c_{N−1} is G∖{1} with every element once. Let βⱼ = c₁⋯cⱼ (j < n); βⱼ maps to tⱼ, so β₀, …, β_{n−1} are distinct modulo ⟨z⟩. The partial products of the full sequence are bⱼ = βⱼ for j < n and, since z is central, b_{n+j} = β_{n−1} z c_{n−1}⁻¹ ⋯ c_{n−j}⁻¹ = z β_{n−1−j} for j = 0, …, n − 1. So the bⱼ are β₀, …, β_{n−1}, zβ_{n−1}, …, zβ₀, which are all 4m elements of G. Hence 1, c₁, …, c_{N−1} is a (symmetric) sequencing of G, with b₁ = c₁ = a^{0̂}b = b and b_{N−1} = zβ₀ = z.

**Step 4: the DR-sequencing.** With χ(aⁱbᵉ) = e we have χ(z) = 0 and χ(b₁) = 1, so the paper's Corollary 3.6 applies: with φ(x) = x z^{χ(x)}, the cyclic sequence b₁, …, b_{N−1}, φ(b₁), …, φ(b_{N−1}) is a DR-sequencing of Dic₄ₘ (Lemma 3.5 of the paper). `construct.py` builds exactly this sequence.

**Example, m = 3** (iᵉ means aⁱbᵉ, written i or i\*): the terrace of D₆ is (0,0), (0,1), (2,1), (1,0), (2,0), (1,1); the sequencing's partial products b₁, …, b₁₁ are 0\*, 5\*, 4, 2, 4\*, 1\*, 5, 1, 2\*, 3\*, 3; the DR-sequencing is these 11 followed by 3\*, 2\*, 4, 2, 1\*, 4\*, 5, 1, 5\*, 0\*, 3.

**Remark (the general part of Question 3.10).** Steps 2 and 3 do not use much about Dic₄ₘ. For any binary group G with unique involution z, a terrace of G/⟨z⟩ lifts in the same way to a symmetric sequencing of G whose first quotient is a lift of the terrace's first quotient (this is the direction of Anderson's correspondence between symmetric sequencings of G and 2-sequencings of G/⟨z⟩ that the paper cites). So, for a homomorphism χ: G → Z₂ with χ(z) = 0, the second part of Question 3.10 would follow if G/⟨z⟩ has a terrace whose first quotient lies outside the kernel of the induced map. We did not try to prove that in general.

## What is certified and what is only checked

* **Proved (on paper, unreviewed):** Dic₄ₘ is DR-sequenceable for every odd m ≥ 3, by Steps 1–4 above together with the paper's Lemma 3.5 and Corollary 3.6.
* **Certified by the repository's unchanged verifiers** (the files `verify.g` and `verify_py.py` in [../javaheri-double-sequences](../javaheri-double-sequences/), SHA-256 `692f9f96…` and `1d8580df…`, not modified): the explicit DR-sequences for all 249 odd m from 3 to 499 (orders 12 to 1996), stored in `certificates/certificates_dic_DR_m3_499.txt.gz` (SHA-256 of the unzipped file `a18e5bf32f09f3c914ce060818784972bb52ff573a5e1bd562d608f7ecbd62cb`).
  * `verify.g` (GAP 4.12.1, SmallGrp 1.5.3 with its extra data) accepts all 249. It works in SmallGroup(4m, i) with GAP's own multiplication. `export_dic.g` finds, for each m, the SmallGroup(4m, i) that contains elements a, b with a²ᵐ = 1, b² = aᵐ, b⁻¹ab = a⁻¹ generating the whole group (a quotient of Dic₄ₘ of the same order, hence Dic₄ₘ), and writes where each aʲbᵉ sits in `AsSSortedList`; `make_certs.py` uses that to translate. A mistake in this translation could only make the check fail, not pass, since `verify.g` tests the definition directly.
  * `verify_py.py` accepts the 87 with m ≤ 175 (orders up to 700), on Cayley tables exported by `export_tables.g`. Larger orders were not run with it, because its associativity check builds an n³ array.
  * Both verifiers rejected all 20 of 20 corrupted certificates (two unequal entries swapped).
* **Only checked (not stored as certificates):** `check_formula.py` rebuilds the sequence from `construct.py` and checks the DR condition with its own Dic₄ₘ arithmetic (no tables, no GAP) for every odd m from 3 to 9999 (run separately as `python3 check_formula.py construct.py 3 9999`; `run_all.sh` stops at m = 3001 to keep the rerun short). It shares the construction code, so it checks the proof's claims for these m, not the code independently of itself.

These checks are consistent with the proof but are not part of it; the proof covers all odd m.

### Cross-check with the 2-plex search

As a separate check, unrelated to the construction, the unchanged `search_plex.c` from [../javaheri-double-sequences](../javaheri-double-sequences/) (2-plex tabu search plus Euler circuit) was run for DR on the 56 groups Dic₄ₘ with 65 ≤ m ≤ 175 (orders 260 to 700), 120 s each, 4 in parallel, seed 1, on a 4-core cloud container. It found 41 of the 56 (slowest 94 s); the other 15 timed out (orders 452, 492, 500, 508, 556, 588, 596, 604, 620, 628, 652, 668, 676, 684, 692). Both verifiers accept the 41 (`certificates/search_plex_DR_orders_260_700.txt`, log in the `.log` file). Dicyclic groups are noticeably harder for that search than the general groups of order 65 to 255 were. Odd m ≤ 63 (orders up to 252) were already covered by the complete run for orders 4 to 255 in [../javaheri-double-sequences](../javaheri-double-sequences/).

## Prior work (checked 2026-12-14)

* arXiv:2511.19285 is still at v2 (2026-11-10), and its Question 3.10 is still open there. Its Proposition 3.9 covers odd m ≤ 13 by computer-found sequencings, and Prop. 5.1 checks Dic₂₀, Dic₂₈, Dic₃₆ (and Dic₁₂ among orders ≤ 12).
* arXiv API searches for "doubly R-sequenceable", "doubly sequenceable", "dicyclic" with "sequenceable" or "R-sequenceable", and Javaheri's author listing: no newer version and no follow-up on this question. Javaheri's other recent preprints (arXiv:2512.08830 v2, 2511.13430 v2, 2208.14334 v5) are about other properties.
* GitHub repository and issue search ("R-sequenceable", "doubly sequenceable", "2511.19285", "dicyclic terrace"): only an arXiv daily-listing issue and unrelated items. Zenodo search: nothing relevant.
* Background used in the proof, as cited in the paper: Anderson's correspondence between symmetric sequencings of a binary group G and 2-sequencings of G/⟨z⟩ (B. A. Anderson, *Ars Combin.* 23 (1987)), and Anderson–Ihrig (*J. Combin. Des.* 1 (1993)) for symmetric sequencings of solvable binary groups. The proof above does not depend on either; it constructs the sequencing directly.

## Files

| File | Purpose |
|---|---|
| `construct.py` | The construction (Steps 1–4); `python3 construct.py 3 5` prints the DR-sequences |
| `check_formula.py` | Table-free check of the DR condition for a range of odd m |
| `export_dic.g` | Finds Dic₄ₘ in the SmallGroups library and writes `maps.txt` (not kept in git; about 2 min) |
| `make_certs.py` | Writes certificate lines `FOUND n i DR len e1 …` (0-based indices into `AsSSortedList(SmallGroup(n,i))`) |
| `export_tables.g` | Cayley tables for `verify_py.py` (not kept in git) |
| `run_all.sh` | Reruns everything above with the unchanged verifiers |
| `certificates/` | The 249 certificates (gzip), and the 41 `search_plex` sequences with their log |
