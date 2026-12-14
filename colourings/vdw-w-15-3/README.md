# van der Waerden number W(15,3): a 15-colouring of length 2816

> **AI-generated work.** Produced and checked by an AI system (Claude, by Anthropic). Not reviewed by a human. Please treat it as unreviewed.

## At a glance

### Statement

A 15-colouring of {1, …, 2816} with no monochromatic 3-term arithmetic progression, so W(15,3) > 2816.

### Status

| Kind | What |
|---|---|
| Certified | `construction.txt` has no monochromatic 3-term progression (two separate checkers, every triple) |
| Proved | Nothing beyond the finite check |
| Lean-checked | No |
| Audit | Not part of the 2026-12-14 proof audit |

### Depends on

- Baur's 10-colouring, W(10,3) > 938 (Zenodo, 2026-11-01, doi:10.5281/zenodo.23853961, CC BY 4.0): used as input; checked here by `verify.py`.
- The Z₃ product construction: standard; the result is checked directly, so it does not rely on it.
- `verify.c`, `verify.py`: own checkers, written separately from the search.

### How to rerun

```sh
cd colourings/vdw-w-15-3
gcc -O2 -o verify_c verify.c && ./verify_c construction.txt
python3 verify.py construction.txt 15
```

### Prior published values (checked 2026-12-13)

| Value | Source |
|---|---|
| W(15,3) > 4091 (our 2816 is below this) | R. Ding, Zenodo, 2026-12-10, doi:10.5281/zenodo.25033719 |
| W(15,3) > 2820 | from Amaru's 10-colouring (Zenodo, 2026-11-25), noted in arXiv:2611.41715 v2 |

---

| Computed | Published value checked |
|---|---|
| 2026-12-13 | 2026-12-13 |

> **Correction (2026-12-13, later the same day).** W(15,3) > 2816 is **below** published values. When this folder was written we compared against version 1 of arXiv:2611.41715 and missed newer work:
>
> - L. Amaru, *New lower bounds for van der Waerden, Schur and weak Schur numbers*, Zenodo, 2026-11-25, [doi:10.5281/zenodo.24538011](https://doi.org/10.5281/zenodo.24538011), gives a 10-colouring of length 940. Its Z₃ product gives W(15,3) > 2820, and version 2 of arXiv:2611.41715 (source dated 2026-12-11, Remark "Bounds from the colorings of others") states this. That is the same construction we used, applied to a longer input.
> - Since then much longer 15-colourings have been posted: W(15,3) > 2911 (S. Schubr, Zenodo, 2026-12-03/05, [doi:10.5281/zenodo.24791336](https://doi.org/10.5281/zenodo.24791336)), W(15,3) > 4090 (A. Lodha, Zenodo, 2026-12-10, [doi:10.5281/zenodo.25031144](https://doi.org/10.5281/zenodo.25031144)) and W(15,3) > 4091 (R. Ding, Zenodo, 2026-12-10, [doi:10.5281/zenodo.25033719](https://doi.org/10.5281/zenodo.25033719)).
>
> The colouring and the checks below are still correct; only the comparison was wrong. Checked on 2026-12-13.

## The problem

W(r,3) is the least N such that every colouring of {1, …, N} with r colours contains a monochromatic 3-term arithmetic progression x, x+d, x+2d (d ≥ 1). A colouring of {1, …, n} with r colours and no such progression shows W(r,3) > n. Here r = 15, and the aim is to make n as large as possible.

## Published value

| Value | Source | Checked on |
|---|---|---|
| W(15,3) > 2776 | Roldán-Pensado, Raggi, Garibay, *Bounds for Sidon-Ramsey and van der Waerden numbers*, [arXiv:2611.41715](https://arxiv.org/abs/2611.41715) (v1, 2026-12-01), Table 2 (previous value there: 2676) | 2026-12-13 |
| W(10,3) > 938 (used as input) | J. Baur, *An explicit ten-color certificate for the van der Waerden lower bound W(10,3) > 938*, Zenodo, 2026-11-01, [doi:10.5281/zenodo.23853961](https://doi.org/10.5281/zenodo.23853961), CC BY 4.0 | 2026-12-13 |

We also checked Mouhib, [arXiv:2611.22205](https://arxiv.org/abs/2611.22205) (2026-11-17), which gives r = 8, 11, 17 only and cites Baur's W(10,3) > 938. arXiv:2611.41715 uses W(10,3) > 892 as its ten-colour input.

## Our value

| Value | Construction file | Verified by |
|---|---|---|
| W(15,3) > 2816 | `construction.txt` | `verify.c`, `verify.py` |
| W(15,3) > 2814 (intermediate) | `construction_2814_product.txt` | same |

**Comparison:** 2816 is larger than the value 2776 in version 1 of arXiv:2611.41715 (2026-12-01), but smaller than the 2820 that follows from Amaru's colouring (2026-11-25) and far below the 4091 of Ding (2026-12-10). See the correction at the top.

File format: one line of 2816 letters `a`–`o`; character i (1-based) is the colour of the integer i.

## How it was found

1. **Product with Z₃ (2814).** Take three sets in Z₃ that contain no 3-term progression mod 3: {0,1}, {1,2}, {0,2}. Use each five times, giving 15 colours, so that every residue mod 3 lies in exactly 10 of the 15 sets. For each residue u, list the 10 colours whose set contains u (its palette). Given a 10-colouring β of {0, …, 937} with no monochromatic 3-AP (Baur's certificate), colour 3t + u with the β(t)-th colour of u's palette. A monochromatic progression with difference divisible by 3 would give one in β; any other difference gives three distinct residues mod 3, i.e. all of Z₃, which no colour's set contains. This is the q = 3 case of the product construction in arXiv:2611.41715 (their bound W(r,3) − 1 ≥ q(W(s,3) − 1)), applied with Baur's s = 10 colouring instead of the 892 one: 3 × 938 = 2814. Code: `build_product.py`.
2. **Tabu extension (2816).** `search_tabu.c` adds one position at the end and repairs the whole colouring by tabu search (pick a monochromatic progression, recolour the best of its three positions, short random tabu tenure, 2% random moves), the same style of search as Mouhib's. Starting from the reversed 2814 colouring it reached 2816 in about 30 seconds; 229 positions differ from the product colouring. Four further runs of 10 minutes each from the 2816 colouring (both orientations) did not reach 2817. Hardware: one 4-core cloud container, gcc -O3.

Reproduce:

```
python3 build_product.py input_baur_W_10_3_gt_938.txt > construction_2814_product.txt
gcc -O3 -march=native -o tabu search_tabu.c
rev construction_2814_product.txt | tr -d '\n' > rev.txt
./tabu 15 2815 2900 300 4 rev.txt      # writes sol_r15_n<N>.txt for each solved length
```

The tabu search is randomised; the seed shown is the one used, but timing-dependent stopping means a rerun may finish at a different length.

## Verification

Two checkers, written separately from the search code and from each other (C and Python), read the file and test every triple x < x+d < x+2d in {1, …, n} for equal colours, with no shortcuts. Both were also run on a copy with two planted errors and reported them (8 monochromatic progressions).

```
$ gcc -O2 -o verify_c verify.c && ./verify_c construction.txt
n=2816 checked=1981056 mono=0
$ python3 verify.py construction.txt 15
length 2816 colours used 15 mono APs 0 APs checked 1981056
$ python3 verify.py construction_2814_product.txt 15
length 2814 colours used 15 mono APs 0 APs checked 1978242
$ python3 verify.py input_baur_W_10_3_gt_938.txt 10
length 938 colours used 10 mono APs 0 APs checked 219492
```

`input_baur_W_10_3_gt_938.txt` is Baur's file as downloaded from Zenodo (md5 `5eb19161d4ca0f8bacf0022f386d7d34`, matching the record), redistributed under CC BY 4.0 with attribution above.

## Files

| File | Purpose |
|---|---|
| `construction.txt` | The 15-colouring of length 2816 |
| `construction_2814_product.txt` | The Z₃ product colouring of length 2814 |
| `input_baur_W_10_3_gt_938.txt` | Baur's 10-colouring (input to the product) |
| `build_product.py` | Builds the 2814 colouring from Baur's |
| `search_tabu.c` | Tabu search used for the extension |
| `verify.c`, `verify.py` | Independent checks |

## Limitations

- Most of the gain (2776 → 2814) comes from combining two existing published results: Baur's colouring and the known Z₃ product construction. Only the last 2 positions come from new search.
- The comparison is against arXiv preprints and Zenodo datasets, none of them refereed, all from November–December 2026. The same combination had already been noted, with a longer input (see the correction at the top).
- This is a lower bound only; nothing is claimed about the exact value of W(15,3).
- Other routes tried in the same session, with nothing found: a from-scratch tabu search (reached only 121 positions for r = 5, against 170 published) and multiplicatively symmetric colourings of Z_p for r = 10 and primes 463 ≤ p ≤ 620 (none valid). Direct searches for the other r values were not run at useful scale.
