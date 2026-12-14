# Javaheri's Question 3.10, general part: binary groups with a cyclic Sylow 2-subgroup, checked up to order 1000

> **AI-generated work.** The code, the computations and this README were produced by an AI system (Claude, by Anthropic) at the request of the repository owner. The results were checked with separately written AI code, described under [Verification](#verification). No human mathematician has reviewed them. Please treat them as unreviewed.

## At a glance

### Statement

Javaheri, [arXiv:2511.19285](https://arxiv.org/abs/2511.19285) v2, Question 3.10, second part: *does every binary group with cyclic Sylow 2-subgroup of order at least 4 have a sequencing satisfying the hypotheses of Corollary 3.6?* That is, a sequencing whose partial products b₀ = 1, b₁, …, b_{N−1} satisfy b_{N−1} = z (the unique involution) and χ(b₁) = 1, for a homomorphism χ: G → Z₂ with χ(z) = 0. By Corollary 3.6, such a group is then DR-sequenceable.

Here: such a sequencing, and the resulting DR-sequencing, for every one of the 1,751 groups of this kind of order at most 1000 in the GAP SmallGroups library. **Checked up to order 1000.**

### Status

| Kind | What |
|---|---|
| Certified | All 1,751 binary groups with cyclic Sylow 2-subgroup of order ≥ 4 and order ≤ 1000: a sequencing with b_{N−1} = z and χ(b₁) = 1, accepted by the new GAP verifier `verify_seq.g`; the derived DR-sequencing accepted by the unchanged GAP verifier `verify.g` (all 1,751) and the unchanged Python verifier `verify_py.py` (the 600 with order ≤ 500) |
| Checked | The list of groups is complete for orders ≤ 1000: built by two separate methods that agree (see [The groups](#the-groups)) |
| Proved | Nothing new for the general question. The search itself rests on a short lifting argument (below), but the certificates do not: the verifiers test the hypotheses directly |
| Lean-checked | No |
| Audit | Not audited (finite computation, no new proof claimed) |

Of the 1,751 groups, 315 are abelian and 153 more are direct products H × Z_{2^k} with H non-abelian of odd order (all 468 covered by the paper's Theorem 3.7, which gives sequencings of exactly this kind); 124 are Dic₄ₘ with m odd (covered by [../javaheri-dicyclic-dr](../javaheri-dicyclic-dr/)). The remaining **1,159** groups (598 with Sylow 2-subgroup Z₄, 561 with Z₈ or larger) are not covered by a published or earlier repository construction as far as we know. For DR-sequenceability alone, the groups of order ≤ 511 were already certified by the general search in [../javaheri-double-sequences](../javaheri-double-sequences/); what is new here is the specific form asked for in Question 3.10, and orders 512 to 1000.

### Depends on

- Javaheri, arXiv:2511.19285 v2 (2026-11-10), Lemma 3.5 and Corollary 3.6 (doubling): only for the step "hypotheses ⇒ DR-sequenceable"; from the literature, proofs re-read in the [2026-12-14 audit](../../audits/2026-12-14-adversarial/README.md) and formalised in Lean in [lean/CmrLean/Dicyclic.lean](../../lean/CmrLean/Dicyclic.lean) (`doubling`, `drSequenceable_of_sequencing`). The DR-sequences themselves are checked directly by `verify.g`, so they do not depend on this.
- `verify_seq.g` (new, GAP) for the Corollary 3.6 hypotheses; `verify.g` and `verify_py.py` of [../javaheri-double-sequences](../javaheri-double-sequences/) (unchanged, SHA-256 `692f9f96…` and `1d8580df…`) for the DR-sequences.
- Completeness of the list: GAP 4.12.1 with SmallGrp 1.5.3 (library, not checked here), Burnside's normal p-complement theorem (classical, used by method A), and for orders 256, 512, 768 the remark under [The groups](#the-groups).

### How to rerun

Needs GAP 4.12.1 with SmallGrp 1.5.3, gcc, Python 3 with NumPy.

```sh
cd group-sequencings/javaheri-binary-q310
./run_all.sh            # list the groups two ways, search all 1,751, run the three verifiers (about 25 min on 4 cores)
xz -dc certificates/seq_le_1000.txt.xz > seq.txt     # or check the stored certificates directly:
echo 'Read("verify_seq.g"); VerifySeqFile("seq.txt"); QUIT;' | gap -q
```

### Prior published values (checked 2026-12-14)

| Value | Source |
|---|---|
| Question 3.10 open. Sequencings of this kind known for Z_{2^k} × H (H of odd order, k ≥ 2; Thm 3.7) and Dic₄ₘ for odd m ≤ 13 (Prop. 3.9) | Javaheri, arXiv:2511.19285 v2 (2026-11-10), still the latest version on 2026-12-14 |
| Every solvable binary group except Q₈ has a symmetric sequencing (so b_{N−1} = z holds), with no condition on b₁ | Anderson and Ihrig, J. Combin. Des. 1 (1993) 3–14, as cited in arXiv:2511.19285 v2 (§1, reference [AI93]); the 1993 paper itself was not reread |

---

| Computed | Prior work checked |
|---|---|
| 2026-12-14 | 2026-12-14 |

## The question

A group is *binary* if it has exactly one involution z (which is then central). If its Sylow 2-subgroup is cyclic of order 2^k ≥ 4, then by Burnside's theorem G = M ⋊ Z_{2^k} with M the normal subgroup of odd order, there is exactly one surjection χ: G → Z₂, and χ(z) = 0. The paper's Corollary 3.6 says: if G has a sequencing with partial products b₀ = 1, …, b_{N−1} such that b_{N−1} = z and χ(b₁) = 1, then the cyclic sequence b₁, …, b_{N−1}, φ(b₁), …, φ(b_{N−1}) with φ(x) = x z^{χ(x)} is a DR-sequencing. Question 3.10 asks whether such a sequencing always exists.

## The groups

`groups_le_1000.txt` lists the 1,751 groups (n, i) = SmallGroup(n, i) with n ≤ 1000. It was made in two ways:

- **Method A** (`enum_construct.g`): every such group is M ⋊ Z_{2^k} with M of odd order, the generator x acting by an automorphism a of M, and z = x^{2^{k−1}} is central exactly when a^{2^{k−1}} = 1. For every group M of odd order m ≤ 250, every k ≥ 2 with 2^k m ≤ 1000 and every conjugacy class of such a in Aut(M), the script builds the semidirect product and identifies it with `IdGroup` (SmallGroup(512, 1) for order 512, where `IdGroup` is unavailable and the group is cyclic).
- **Method B** (`enum_library.g`): scans every SmallGroup(n, i), n ≡ 0 mod 4, n ≤ 1000, and keeps those whose Sylow 2-subgroup is cyclic of order ≥ 4 and which have exactly one involution. It skips the orders with more than 30,000 groups: 256, 512, 768.

The two lists agree on every order except the three skipped ones. There, method A gives SmallGroup(256, 1) and SmallGroup(512, 1), which GAP confirms are cyclic (a 2-group with cyclic Sylow 2-subgroup is cyclic), and for 768 = 2⁸·3 the two groups Z₇₆₈ and Z₃ ⋊ Z₂₅₆ (SmallGroup(768, 1) and (768, 56093)); Aut(Z₃) = Z₂ allows only these two actions.

## How it was found

**Reduction (Anderson's correspondence, the direction the search uses).** Let Q = G/⟨z⟩, of order n = N/2. A *terrace* of Q is an ordering t₀, …, t_{n−1} of Q whose quotients t_{j−1}⁻¹t_j contain each involution of Q once and each pair {y, y⁻¹} of non-involutions twice in total. Given a terrace with t₀ = 1:

1. lift each quotient q_j to c_j ∈ G so that the 2-sets {c_j, c_j⁻¹} are pairwise disjoint. This is possible: the preimages of an involution y of Q are g, gz with g² = z, which form one inverse pair; the preimages of y and y⁻¹ (y² ≠ 1) form the two inverse pairs {g, g⁻¹} and {gz, g⁻¹z}, one for each of the two occurrences. So the sets {c_j, c_j⁻¹} partition G ∖ {1, z};
2. put c_n = z and c_{n+j} = c_{n−j}⁻¹. As in Step 3 of [../javaheri-dicyclic-dr](../javaheri-dicyclic-dr/), the partial products are β₀, …, β_{n−1}, zβ_{n−1}, …, zβ₀ with β_j mapping to t_j, so this is a symmetric sequencing of G with b_{N−1} = z and b₁ = c₁, a lift of t₁. χ factors through Q, so χ(b₁) = 1 exactly when t₁ lies outside the kernel of the induced map χ̄ on Q.

So it suffices to find a terrace of Q whose first quotient is outside ker χ̄ (after translating, one whose first *or* last quotient is, since a reversed terrace is a terrace). `terrace_sa.c` reads G's Cayley table, finds z and χ itself (ker χ is generated by the squares), builds Q, and searches for such a terrace by simulated annealing: the state is an ordering of Q, the cost is the number of excess uses of quotient classes plus 1 if both end quotients lie in ker χ̄, and a move reverses a segment (a 2-opt move). A reversal only changes the two quotients at its ends, because the quotients inside become their inverses, which are in the same class; so each move costs O(1) to evaluate. The program then lifts the terrace, checks the result itself, and prints the sequencing (`SEQ` line) and the DR-sequence (`FOUND … DR` line, in the format of the other folders).

**Method selection.** A randomized depth-first search for the terrace (as in `search.c` of the double-sequences folder) solved order 36 instantly but did not find a terrace for SmallGroup(504, 3) (Q of order 252) in 60 s, 400 million nodes. The annealing search found terraces for SmallGroup(504, 3), (996, 1) and (972, 300) in 0.3–0.4 s each, so it was used for all groups.

**Run.** 4-core cloud container (Intel Xeon), gcc 13 `-O3`, GAP 4.12.1, 300 s limit per group, seed 1. All 1,751 groups solved on the first restart; total search time 767 s, the slowest 10.5 s (SmallGroup(932, 1)). Wall time including the table export about 13 minutes.

## Verification

- **`verify_seq.g`** (new, GAP, written separately from the search): for each `SEQ n i …` line it builds SmallGroup(n, i) and checks with GAP's own arithmetic that G has exactly one involution z and a cyclic Sylow 2-subgroup of order ≥ 4; that 1, b₁, …, b_{N−1} are all of G and the quotients b_{j−1}⁻¹b_j are all of G ∖ {1}; that b_{N−1} = z; and that G has exactly one subgroup K of index 2 (from `MaximalSubgroupClassReps`, not from squares as in the search), with z ∈ K and b₁ ∉ K. Result: **1,751 ok, 0 failed**.
- **`verify.g`** (unchanged): **1,751 ok, 0 failed** on the DR-sequences.
- **`verify_py.py`** (unchanged, on Cayley tables, with group-axiom checks; run for orders ≤ 500 because its associativity check builds an n³ array): **600 ok, 0 failed**.
- **Corrupted inputs:** `verify_seq.g` rejected all 30 corrupted `SEQ` lines (`make_corrupt.py`: swapped entries, duplicated entries, rotations) and all 6 valid sequencings with χ(b₁) = 0 made on purpose for SmallGroup(12,1), (20,1), (36,7), (60,3), (100,1), (168,1) (search run with the end condition reversed). `verify.g` rejected all 20 corrupted DR lines, and `verify_py.py` all 5 of those with order ≤ 500.

## Files

| File | What |
|---|---|
| `groups_le_1000.txt` | the 1,751 groups, `n i` per line |
| `certificates/seq_le_1000.txt.xz` | `SEQ n i N−1 b₁ … b_{N−1}`, element k = `AsSSortedList(SmallGroup(n,i))[k+1]`; unpacked SHA-256 `aa93387aeee09aacece924a58b93a09c57a92668575336fb67d178d869f1432a` |
| `certificates/dr_le_1000.txt.xz` | `FOUND n i DR 2(N−1) …`, the DR-sequences; unpacked SHA-256 `3e70387d4c891499780cbb5279ef9e0b3a14de04e375b18ea917688ad8bfc0d1` |
| `enum_construct.g`, `enum_library.g` | the two methods for the list |
| `export_one.g`, `terrace_sa.c`, `worker.sh`, `run_all.sh` | table export, search, driver |
| `verify_seq.g`, `make_corrupt.py`, `classify.g` | verifier, corruption test, the counts by type |

## What this does not settle

The general part of Question 3.10 stays open beyond order 1000. The reduction above shows that it would follow from: *for every such G, the group G/⟨z⟩ has a terrace whose first quotient lies outside the index-2 subgroup ker χ̄.* Anderson and Ihrig's theorem gives terraces of G/⟨z⟩ (symmetric sequencings of G) for all these groups, but with no control of the first quotient; a proof would need to track that condition through their construction or find another one. The search found such terraces easily in every case, and also found terraces with both end quotients inside ker χ̄ when asked to (the corruption test above), so the condition is not automatic.
