# <Problem name>

> **AI-generated and AI-verified.** Produced and checked by an AI system (Claude, by Anthropic). Not reviewed by a human. Please treat it as unreviewed.

## At a glance

### Statement

One or two sentences: the conjecture, quantity or question, with its source (paper, version, date), and what this folder establishes.

### Status

| Kind | What |
|---|---|
| Certified | <range or object, and which checkers accept it> |
| Checked | <range, method, and why it is not certified> |
| Proved | <statement>; audited <YYYY-MM-DD>: <passed / issues> (or "proof written, not yet audited") |
| Lean-checked | <theorem names, or "No"> |
| Audit | <outcome and link to the audit report, or "not audited"> |

### Depends on

- <own lemma or proof>: <Lean-checked / audited YYYY-MM-DD / not audited>
- <cited theorem>: <author, title, arXiv id and version>, from the literature, <rechecked / not rechecked>
- <computation or verifier>: <file>, <independent of the search because ...>

### How to rerun

```sh
cd <topic>/<problem-name>
./run_all.sh     # <tools needed>, <time on what hardware>
```

### Prior published values (checked <YYYY-MM-DD>)

| Value | Source |
|---|---|
| <value> | <author, title, link, version and date> |

**Comparison:** <our value> is <larger than / equal to / smaller than> the published value <value> (<source>, checked <date>), by <difference>.

---

## How it was found

Search method, parameters, run time and hardware.

## Verification

How each verifier works, and why it is independent of the search code (different language, library or method; exact arithmetic where possible). Paste its output:

```
<output of the verifier>
```

## Files

| File | Purpose |
|---|---|
| `search.*` | The search |
| `construction.*` | The result |
| `verify.*` | Independent check |
| `run_all.sh` | Reruns everything |

## Limitations

What is not proved, precision issues, and anything a reader should double-check.
