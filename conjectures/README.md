# Conjectures

Computer checks of open conjectures: exhaustive verification up to some size, structured searches, and counterexamples.

Each problem gets its own folder with a README that states the conjecture with a source, what was checked, the result, how it was verified independently, prior work, and limitations. See [`cazenave-spectral/`](cazenave-spectral/) or [`erdos-848/`](erdos-848/) for examples.

**Status** is one of:

- *counterexample*: a violating object, in a file, with an independent checker.
- *certified*: the conjecture was proved for a finite range with a stored, machine-checkable certificate.
- *checked*: a search found no violation, but there is no certificate (for example floating-point eigenvalues).
- *no win*: nothing new beyond the published range.
