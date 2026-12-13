# Catalogue of scouted problems

Every problem this project has looked at, including the ones that were dropped, so that nobody repeats a check that was already done or ruled out.

**This list goes stale.** Each entry records when we looked and when the published value we compared against was checked. Many of these areas move every month. Before working on any entry, check the literature again and update the "Prior result checked" date.

## Status words

- **Untried**: scouted, but no computation was run.
- **Attempted**: computation was run. If it produced something rerunnable (a search, a certificate or a construction), the row links its folder. Otherwise the row says what was tried and what came out. "In progress" means it has started and has no result yet.
- **Dropped**: decided not to compute, for the reason given.

## Table

Dates are YYYY-MM-DD. "Prior result" is the best published value or range we found, with its source.

### Conjectures

| Problem | Status | Scouted | Computed | Prior result (source) | Prior result checked | Folder or reason |
|---|---|---|---|---|---|---|
| Cazenave spectral inequalities 6(ii), 6(iii), 6(iv-b), 7 ([arXiv:2611.03879](https://arxiv.org/abs/2611.03879) §7) | Attempted | 2026-12-12 | 2026-12-12 | All connected graphs n ≤ 9 (n ≤ 10 for Conj. 7), plus structured families (the paper; trureturing issue #29416, 2026-11-12) | 2026-12-12 | [conjectures/cazenave-spectral](../conjectures/cazenave-spectral/) |
| Cazenave Conj. 1–5, 6(i), 6(iv-a) (same paper) | Dropped | 2026-12-12 | | Conj. 2 refuted; 1, 3, 4, 5 claimed proved by AI-solver repos; 6(i) and 6(iv-a) follow from Bollobás–Erdős | 2026-12-12 | Already settled or claimed |
| [Erdős #848](https://www.erdosproblems.com/848) (ab + 1 never squarefree) | Attempted | 2026-12-12 | 2026-12-12 | Certificates to N ≈ 10⁹ and ≈ 4.29 × 10⁹ ([bzanghi/erdos-848](https://github.com/bzanghi/erdos-848), [AstroCat93/erdos-848-verification](https://github.com/AstroCat93/erdos-848-verification)); several unrefereed all-N proof claims. When scouted, the accepted rigorous range was "N up to a few hundred" | 2026-12-13 | [conjectures/erdos-848](../conjectures/erdos-848/). Not in the results table, because published certificates cover a much larger range |
| [Erdős #149](https://www.erdosproblems.com/149) at Δ = 4 (strong edge colouring, sq(G) ≤ 20) | Untried | 2026-12-12 | | sq(G) ≤ 21 for Δ = 4 (Huang–Santana–Yu, [arXiv:1806.07012](https://arxiv.org/abs/1806.07012)); no published exhaustive search found | 2026-12-12 | Plan: all 4-regular graphs n ≤ 15 or 16, DSATUR then SAT |
| [Erdős #64](https://www.erdosproblems.com/64) (Erdős–Gyárfás: min degree 3 forces a cycle of length 2ᵏ) | Dropped | 2026-12-13 | | Holds for all graphs of order ≤ 40, cubic ≤ 48, bipartite ≤ 66 (Ducoffe–Dumitru, [arXiv:2609.28594](https://arxiv.org/abs/2609.28594), 2026-09-23, no proof certificate); cubic bipartite ≤ 58 certified (Tranquilli, [arXiv:2608.02675](https://arxiv.org/abs/2608.02675)); ≤ 23 with DRAT (Garcia, [arXiv:2609.04686](https://arxiv.org/abs/2609.04686)); all odd-order Cayley graphs (Burkhart, [arXiv:2611.05060](https://arxiv.org/abs/2611.05060)) | 2026-12-13 | Ducoffe–Dumitru already checked every graph up to 40 vertices, beyond what a short run can reach. A certified re-run of 24–40 would take days. Notes: [erdos64 report](#erdős-64-notes) |
| [Erdős #743](https://www.erdosproblems.com/743) (Gyárfás tree packing into Kₙ) | Untried | 2026-12-13 | | Verified for n ≤ 9 (Fishburn, 1983). A 2024 arXiv proof claim (Chalise–Clark–Gnang) is not accepted | 2026-12-13 | Plan: n = 10, about 45 million tree sequences, C backtracker |
| OEIS "Conjecture:" entries (Z.-W. Sun and others) | Dropped | 2026-12-12 | | Mined heavily by AI agents (open-math-agents issues past 260,000); recent disproofs needed n ≈ 2 × 10¹¹ to 3 × 10¹⁷ | 2026-12-12 | Crowded; easy cases gone |
| [Erdős #647](https://www.erdosproblems.com/647) | Dropped | 2026-12-12 | | Searched to 9.17 × 10¹⁸ | 2026-12-12 | Out of reach; on the project's do-not-attack list |
| [Erdős #617](https://www.erdosproblems.com/617) (balanced colourings) | Dropped | 2026-12-12 | | r = 5 proved ([arXiv:2610.24484](https://arxiv.org/abs/2610.24484)); r = 6–9 claimed | 2026-12-12 | Already settled or claimed |
| [Erdős #742](https://www.erdosproblems.com/742) (Murty–Simon) | Dropped | 2026-12-12 | | Proof claimed, [arXiv:2610.39032](https://arxiv.org/abs/2610.39032) | 2026-12-12 | Already claimed |
| [Erdős #835](https://www.erdosproblems.com/835) | Dropped | 2026-12-12 | | Open cases need many Steiner systems S(9,10,20) | 2026-12-12 | Out of reach |
| [Erdős #993](https://www.erdosproblems.com/993) (tree unimodality) | Dropped | 2026-12-12 | | Trees n ≤ 29 checked (8.7 × 10⁹ trees); n = 30 is about 1.46 × 10¹⁰ | 2026-12-12 | Too large for a short run |
| 3-decomposition conjecture | Dropped | 2026-12-12 | | SAT-verified to 28 vertices (CP 2025) | 2026-12-12 | Next order out of reach |
| Uniqueness of cubic non-1-planar graphs on 30 vertices | Dropped | 2026-12-12 | | About 8.45 × 10¹¹ graphs to check | 2026-12-12 | Out of reach |
| [Erdős #475](https://www.erdosproblems.com/475) (Graham rearrangement) | Dropped | 2026-12-13 | | "Resolved up to a finite check", but the threshold is not explicit | 2026-12-13 | No finite run can close it |
| Erdős [#723](https://www.erdosproblems.com/723) (projective plane of order 12), [#23](https://www.erdosproblems.com/23), [#583](https://www.erdosproblems.com/583) (Gallai paths), [#628](https://www.erdosproblems.com/628) (Tihany) | Dropped | 2026-12-13 | | Smallest open cases need very large objects | 2026-12-13 | Out of reach |
| [Erdős #1160](https://www.erdosproblems.com/1160) | Dropped | 2026-12-13 | | Problem page says finite computation cannot settle it | 2026-12-13 | Not computational |

### Optimisation tables

| Problem | Status | Scouted | Computed | Prior result (source) | Prior result checked | Folder or reason |
|---|---|---|---|---|---|---|
| van der Waerden W(r,3) lower bounds, r = 5–7, 9, 10, 12–24; W(4,4) > 1048 | Attempted | 2026-12-13 | 2026-12-13 | W(13..17,3) > 2396, 2717, 4091, 4137, 4271 (Lodha, Zenodo [10.5281/zenodo.25082920](https://doi.org/10.5281/zenodo.25082920), 2026-12-10/11; Schubr, Zenodo [10.5281/zenodo.25103543](https://doi.org/10.5281/zenodo.25103543), 2026-12-03; Ding, Zenodo [10.5281/zenodo.25033719](https://doi.org/10.5281/zenodo.25033719), 2026-12-10); W(10,3) > 940 (Amaru, Zenodo, 2026-11-25), W(11,3) > 1298 (Lodha, 2026-12-11); r = 18–24 only by the tripling rule (Lodha's table: 6987, 6987, 7188, 8151, 8151) and W(23,3) > 12275 (Schubr), W(24,3) > 12411 (tripling); summary in [arXiv:2611.41715](https://arxiv.org/abs/2611.41715) v2 (2026-12-11) | 2026-12-13 | r = 15: [optimisations/vdw-w-15-3](../optimisations/vdw-w-15-3/) (2816; below the published 2820 and 4091, comparison corrected 2026-12-13). r = 18–24: [optimisations/vdw-w-r-3-products](../optimisations/vdw-w-r-3-products/) (Z₃ products plus tabu: 6987, 7060, 7245, 8151, 8248, 12280, 12416). r ≤ 17: crowded, with at least six groups posting in 2026-11/12; no further attempt |
| Binary constant-weight codes A(n,d,w), lower bounds | Attempted | 2026-12-13 | 2026-12-13 | [Brouwer's table](https://aeb.win.tue.nl/codes/Andw.html), read 2026-12-13 (latest dated credit 2026-12-12; about 50 contributors since 2026-08). 2026 papers include [arXiv:2607.19550](https://arxiv.org/abs/2607.19550), [2608.13906](https://arxiv.org/abs/2608.13906), [2610.24025](https://arxiv.org/abs/2610.24025), [2611.24958](https://arxiv.org/abs/2611.24958) | 2026-12-13 | No entry exceeded. Tabu search from scratch, one-word growth of 17 downloaded table codes, and AGL(1,p)/PSL(2,p) orbit search all stayed at or below table values (best: A(31,8,6) = 155 vs 161; A(31,10,7) = 62 equals table). No folder, since nothing exceeded a table value; full notes are kept outside this repository |
| Degree–diameter problem, largest graphs N(Δ, D), Δ ≤ 16, D ≤ 10 | Attempted | 2026-12-13 | 2026-12-13 | [Comellas web table](https://web.mat.upc.edu/francesc.comellas/delta-d/table_degree_diameter.html), last changed 2026-12-11: for example N(12,5) ≥ 43,740 and N(16,5) ≥ 172,032. Since 2026-06 about 20 contributors have sent updates (Mizuno [arXiv:2606.15860](https://arxiv.org/abs/2606.15860); Yugeswardeenoo, Rajiv, Hashimoto, Taghiyev, Bhakar and others on Zenodo/GitHub), many using route-chart lifts | 2026-12-13 | No entry exceeded. Searched for larger 4-regular route-chart controllers; best was 144 vertices, short of the 169 to 181 needed. No folder. Notes: [degree–diameter notes](#degreediameter-notes) |
| Cubic cages (3,13) = 272, (3,15) = 620, (3,16) ≤ 936 (upper bounds on order) | Dropped | 2026-12-13 | | (3,14) moved 384 → 372 ([arXiv:2611.09000](https://arxiv.org/abs/2611.09000)); (3,13) and (3,15) resisted four methods ([arXiv:2511.07247](https://arxiv.org/abs/2511.07247)) | 2026-12-13 | Low odds; possible later candidate |
| q-ary covering codes K_q(n,R) | Dropped | 2026-12-13 | | GPU large-neighbourhood search over core-days (Marosi, 2026-09) | 2026-12-13 | Small cells exhausted |
| Schur number S(6) lower bound | Dropped | 2026-12-13 | | S(6) ≥ 537 (2026-10) | 2026-12-13 | Crowded |
| Snake-in-the-box | Dropped | 2026-12-13 | | Several papers and posts in 2025–26 | 2026-12-13 | Crowded |
| Covering arrays CAN | Dropped | 2026-12-13 | | Exact values need about 500 CPU-days ([arXiv:2510.17596](https://arxiv.org/abs/2510.17596)) | 2026-12-13 | Out of reach |
| Small Ramsey number lower bounds | Dropped | 2026-12-13 | | Mined by RL and LLM groups ([arXiv:2603.09172](https://arxiv.org/abs/2603.09172)) | 2026-12-13 | Crowded |

## Erdős #64 notes

Checked 2026-12-13, before any computation. Further bounds found: an unreviewed AI-generated repository ([mcolsen/erdos-gyarfas](https://github.com/mcolsen/erdos-gyarfas), 2026-07 to 2026-08) reports n ≤ 32 by SAT modulo symmetries and claims n ≥ 36, plus vertex-transitive graphs to 1,280 vertices and arc-transitive graphs to 10,000. Ducoffe–Dumitru's n = 40 general run took about 221,000 s on one core. Open theory questions from their paper: is a minimal counterexample biconnected, does it have at most 3n/2 + o(n) edges, and is the number of vertices of degree ≥ 4 at most n/k for some k > 3?

## Degree–diameter notes

Checked and computed 2026-12-13.

- **Table status.** The Comellas table changed 2026-12-11, and since 2026-06 about 20 people or groups have sent new entries, often several a week. The January 2026 values in [arXiv:2406.18994](https://arxiv.org/abs/2406.18994) v2, and Mizuno's June values (34,992 and 147,456), have since been passed. For example, (12,5) is now 43,740 and (16,5) is now 172,032. Of all the tables scouted so far, this is the most crowded.
- **Method tried.** Mizuno's route-chart lift ([arXiv:2606.15860](https://arxiv.org/abs/2606.15860)) gives a graph with |C|·q⁵ vertices, degree 4q and diameter at most 5. Here C is a 4-regular "controller" in which every ordered pair of vertices is joined by a non-backtracking walk of length exactly 5. The fibre data (universal route charts over GF(3) and GF(4)) do not depend on C, and the paper publishes them. So any controller with ≥ 181 vertices would exceed both (12,5) and (16,5), and one with ≥ 169 vertices would exceed (16,5).
- **Result.** These were searched with C code (gcc -O3, 4 cores): Cayley graphs of metacyclic groups Z_m ⋊ Z_n, where the best had 114 vertices; random abelian voltage lifts, best 115; and simulated annealing over abelian voltage lifts of 6- to 8-vertex base graphs. The annealing found a valid 144-vertex controller over Z₄ × Z₆ in 30 s, which is the same size as Mizuno's. At 174 to 192 vertices, 280 s runs ended with 44 to 87 vertex pairs still uncovered. Nothing exceeded a table value, so there is no folder. A further attempt would need non-abelian voltage groups or a smarter search, and it would compete with the groups already doing this.

## Updating this catalogue

- When work starts on an entry, change its status to Attempted, fill in "Computed", and re-check the prior result (update its date).
- When an entry is dropped, give the reason in a few words.
- Keep the wording factual: what was computed and how it compares with the published value. No "record" or "win" labels.
