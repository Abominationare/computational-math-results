# Optimisations

Record-style results: better constructions, codes, packings, coverings, colourings, or improved numerical bounds for a quantity that has a published best value.

This folder is empty so far. Copy [`_template/README.md`](_template/README.md) into a new folder named after the problem (lowercase, hyphens, e.g. `optimisations/kissing-number-dim-17/`) and fill it in.

## Rules for a result to go here

1. **A previous best with a source.** State the best known value and link where it was published (paper, table, OEIS entry, website), with the date you checked it. If you can't find a source, it is not a record claim.
2. **Our value, in a file.** The construction itself must be in the folder (coordinates, a set, a matrix, a graph in graph6, ...), not just the number.
3. **An independent verifier.** A short program, written separately from the search code, that reads the construction and recomputes the value from scratch. Prefer exact arithmetic (integers, rationals) over floating point.
4. **Status** is one of: *improved* (beats the published best, verified), *matched* (equals it), or *no win* (search ran, did not reach it). "No win" results are welcome too: they save the next person time.
