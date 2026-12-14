# Optimisations

Constructions and numerical bounds (codes, packings, coverings, colourings, graphs, ...) for quantities that have a published best-known value.

A problem gets a folder here only when there is a construction and a verifier to store. Every computation, whatever its outcome, also gets a row in the results log of the [top-level README](../README.md#results-log) and in the [catalogue](../catalogue/README.md).

Results so far:

- [vdw-w-15-3](vdw-w-15-3/): a 15-colouring of {1, …, 2816} with no monochromatic 3-term progression (computed 2026-12-13; below published values, see its correction note).
- [vdw-w-r-3-products](vdw-w-r-3-products/): r-colourings for 18 ≤ r ≤ 24 from Z₃ products of recent colourings plus tabu search (computed 2026-12-13).
- [dna-ssa-capacity](dna-ssa-capacity/): a generating set giving a certified lower bound c₄ ≥ 1.6011 bits per nucleotide for DNA secondary-structure-avoidance codes with stem length 4 (computed 2026-12-14; scouting run, lower bound only).

To add one, copy [`_template/README.md`](_template/README.md) into a new folder named after the problem (lowercase, hyphens, e.g. `optimisations/vdw-w-5-3/`) and fill it in.

## What a result needs

1. **The published best value with a source and a date.** Link where it was published (paper, table, OEIS entry, website) and give the date you checked it. Tables change often, so the date matters.
2. **Our value, in a file.** The construction itself must be in the folder (coordinates, a set, a matrix, a graph in graph6, ...), not just the number.
3. **An independent verifier.** A short program, written separately from the search code, that reads the construction and recomputes the value from scratch. Prefer exact arithmetic (integers, rationals) over floating point.
4. **A factual comparison.** Say whether our value is larger than, equal to, or smaller than the published value, and by how much. Don't use labels such as "record", "world record" or "win". Searches that fall short still get a catalogue row, so the next search can skip them.
