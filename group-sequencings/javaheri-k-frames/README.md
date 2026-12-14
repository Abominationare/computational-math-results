# Javaheri's k-frames (Conjecture 4.10 of arXiv:2208.14334), k = 7 to 11

> **AI-generated and AI-verified.** The search code, the frames and this write-up were produced by an AI system (Claude, by Anthropic). The checker was written separately by the same AI. No human has reviewed any of it.

## At a glance

### Statement

Javaheri's Conjecture 4.10 ([arXiv:2208.14334](https://arxiv.org/abs/2208.14334) v5): a k-frame exists for every k ≥ 1. Here: explicit k-frames for every k from 1 to 11.

### Status

| Kind | What |
|---|---|
| Certified | Each stored file `frames/frame_k<k>.txt`, k = 1…11, is a k-frame (accepted by the separate checker `verify_frame.py`) |
| Proved | Nothing for general k |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit (no proof here) |

### Depends on

- `verify_frame.py`: own checker written from Definition 4.8, sharing no code with the search; tested on the paper's Table 1 frames and on its non-frame sequence (3).
- Definition 4.8 of arXiv:2208.14334 v5 (2026-11-09): literature, transcribed above.

### How to rerun

Needs gcc and Python 3.

```sh
cd group-sequencings/javaheri-k-frames
./verify_all.sh   # check the stored frames (seconds)
./run.sh          # rebuild k = 1 -> 11 byte for byte (about 5 min) and check
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| k-frames exist for 1 ≤ k ≤ 6 (Prop. 4.9); frames listed for k ≤ 4 (Table 1) | Javaheri, arXiv:2208.14334 v5 (2026-11-09) |

---

## Statement

Source: M. Javaheri, *Doubly sequenceable groups*, [arXiv:2208.14334](https://arxiv.org/abs/2208.14334) v5 (2026-11-09), §4.4.

Let E = (Z₂)ᵏ, written as the integers 0 … 2ᵏ − 1 with XOR as addition, and N = 2ᵏ⁺¹. A **k-frame** (Definition 4.8) is a circular sequence z₀, …, z₂N₋₁ in E (length 2ᵏ⁺²) such that

- **(F1)** every element of E occurs exactly twice among the zᵢ with i ≡ 0, 3 (mod 4);
- **(F2)** every element of E occurs exactly twice among the zᵢ with i ≡ 1, 2 (mod 4);
- **(F3)** the sums s_q = z₂q + z₂q₊₁ (0 ≤ q < N) are pairwise distinct over even q, and pairwise distinct over odd q;
- **(F4)** every element of E occurs exactly twice among the junction sums z₂q₋₁ + z₂q, q ∈ Z_N (indices mod 2N).

**Conjecture 4.10.** A k-frame exists for every k ≥ 1.

Why it matters there: by Proposition 5.1(ii) of the paper, if H is a terraced group and a k-frame exists, then H × (Z₂)ᵏ has a cyclic double sequencing (cyclic D-sequence), and Theorem D extends this to H × K for abelian K ≅ (Z₂)ᵏ × K′ where K′ has no direct summand of order 2.

## Prior result

- The paper (v5, 2026-11-09), Proposition 4.9: k-frames exist for 1 ≤ k ≤ 6. Table 1 lists frames for k ≤ 4. The text says frames for k = 5, 6 are in an ancillary file, but no ancillary file is attached to the arXiv record (checked 2026-12-13: the source tarball holds only the .tex file, and the abstract page lists no ancillary files). So the k = 5, 6 frames were not available to compare with.
- Literature recheck on 2026-12-13: no later version or follow-up on arXiv (author listing and keyword search); GitHub code, repository and issue search for the arXiv id, "doubly sequenceable" and "k-frame" found only arXiv RSS mirrors; Zenodo search found nothing relevant.

## What was computed (2026-12-13)

Frames for every k from 1 to 11, built one from the next, starting from the k = 1 frame of Table 1. The k ≤ 6 frames are a reproduction of what the paper states. The k = 7 to 11 frames go past the range stated in the paper as of 2026-12-13.

| k | length | file | SHA-256 |
|---|---|---|---|
| 1–6 | 8–256 | `frames/frame_k1.txt` … `frame_k6.txt` | see `frames/SHA256SUMS` |
| 7 | 512 | `frames/frame_k7.txt` | `cf270ea9…f4a9a` |
| 8 | 1024 | `frames/frame_k8.txt` | `8c89feca…37612` |
| 9 | 2048 | `frames/frame_k9.txt` | `28a89ead…1f1ae` |
| 10 | 4096 | `frames/frame_k10.txt` | `e4a8f322…99418` |
| 11 | 8192 | `frames/frame_k11.txt` | `15aacfeb…f3396` |

Each file is one line of whitespace-separated integers z₀ z₁ … (bit j of each integer is coordinate j of (Z₂)ᵏ).

## Method

This is the recursion sketched after Proposition 4.9 of the paper, implemented in `extend.c`:

1. Given a k-frame z of length L, pick s ∈ Z_{L/4} and an automorphism A of (Z₂)ᵏ, and set z′ᵢ = A(z_{i+4s}) + c with c = z₀ + A(z_{4s}), so that z′₀ = z₀. The concatenation w = z z′ (length 2L) then satisfies (F1)–(F4) with every multiplicity doubled; the choice of c keeps the two junction sums at the seams equal to the two wrap-around junction sums that the concatenation removes. (The paper uses A = identity; the program uses A = identity for its first 200 tries and random invertible matrices after that.)
2. Look for a new bit εᵢ so that (wᵢ, εᵢ) is a (k + 1)-frame. Each value that occurs 4 times in an (F1), (F2) or (F4) list is split at random into two pairs, and each pair is required to differ in the new bit; the two equal sums in each (F3) list are required to differ in the new bit. That is a linear system over F₂ in 2L unknowns, solved by Gaussian elimination on bitsets.
3. If the system has no solution, try new random s, A and pairings. A solution is checked against (F1)–(F4) inside the program before it is written.

Tries needed with the seeds used: from 27 (k = 2 → 3) up to 1891 (k = 10 → 11). The whole chain k = 1 → 11 reruns in about 5 minutes on 4 cores (`run.sh`, single-threaded; the k = 10 → 11 step takes most of it). k = 12 (16384 unknowns per try with dense elimination) was not attempted; it would need a sparse solver or a longer run.

## Verification

- `verify_frame.py` is a separate checker written directly from Definition 4.8 using Python `Counter`s. It shares no code with `extend.c`. `verify_all.sh` runs it on all stored frames.
- As a test of the checker itself, it accepts the four frames of the paper's Table 1 (`paper_data/`) and rejects the sequence (3) of Corollary 4.6 with an (F3) failure, which is what the paper says about that sequence.
- `run.sh` rebuilds every frame from the k = 1 frame with the recorded seeds and reproduces the stored files byte for byte (checked 2026-12-13).

**What is certified:** each stored file is a k-frame, by a finite check that anyone can rerun (`./verify_all.sh`). The existence of k-frames for k = 7 to 11 therefore rests only on that check, not on the search code.

**What follows from the paper, not checked here:** with Proposition 5.1(ii) of the paper, these frames give cyclic double sequencings of H × (Z₂)ᵏ for terraced H and k ≤ 11. We did not construct or check any such sequencing.

## Limitations

- Nothing here proves Conjecture 4.10 for all k. The linear system had a solution at every step tried, but there is no argument that it always will.
- The k = 5, 6 frames of the paper could not be compared with ours because the ancillary file is missing from arXiv.

## Files

- `extend.c`: lifts a k-frame to a (k + 1)-frame. `gcc -O3 -march=native -o extend extend.c`, then `./extend k in.txt out.txt seed maxtries`.
- `run.sh`: rebuilds the chain k = 1 → 11 into `out/` and checks it.
- `verify_frame.py`, `verify_all.sh`: the independent checker.
- `frames/`: the frames and their SHA-256 sums.
- `paper_data/`: Table 1 of the paper (k ≤ 4) and the non-frame sequence (3), transcribed from the PDF of v5.
