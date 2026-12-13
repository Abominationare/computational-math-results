# Conjectures

Computer checks of open conjectures: exhaustive verification up to some size, structured searches, and counterexamples.

A problem gets a folder here only when something rerunnable was computed. Problems that were only scouted or dropped are listed in the [catalogue](../catalogue/README.md) instead.

Each problem gets its own folder with a README that states the conjecture with a source, the dates (when it was computed and when prior work was checked), what was checked, the result, how it was verified independently, prior work, and limitations. See [`cazenave-spectral/`](cazenave-spectral/), [`erdos-848/`](erdos-848/) or [`javaheri-k-frames/`](javaheri-k-frames/) for examples.

Describe the result with one of these, plus the range covered:

- *counterexample*: a violating object, in a file, with an independent checker.
- *certified*: no violation in a finite range, with a stored certificate that a separate checker accepts.
- *checked*: a search found no violation, but there is no certificate (for example floating-point eigenvalues).

Then state how the range compares with the published range, with sources and the date they were checked. Don't use labels such as "record" or "win".
