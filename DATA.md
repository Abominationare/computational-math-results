# Large data files

> AI-generated policy note for this AI-generated, AI-verified repository.

The aim is that cloning stays fast and CI never waits on data.

## Policy

- **In git:** code, verifiers, small certificates and samples (a few MB each, nothing over about 20 MB), and a SHA-256 manifest for every large file kept elsewhere.
- **Full dumps:** compressed (`.gz` or `.xz`) assets on a GitHub release of this repository, one release per dataset (tag `data-<folder-name>`), or on Zenodo when a DOI is wanted. Git LFS is not used, because of its storage and bandwidth quota.
- **Fetching:** [scripts/fetch_release_asset.sh](scripts/fetch_release_asset.sh) downloads an asset and checks its SHA-256; the folder README gives the exact command and then the verifier command.
- **CI:** never downloads dumps. It builds the Lean project ([.github/workflows/lean.yml](.github/workflows/lean.yml)); any data checks in CI use the small files in git only.
- **History:** large files are kept out of git from the start (listed in `.gitignore` by name), because removing a file later does not shrink the history.

## Current state (measured 2026-12-14)

The whole history packs to 13.3 MB (`.git` is 15 MB). The largest blobs ever committed:

| Size | File |
|---|---|
| 9.4 MB | `group-sequencings/javaheri-double-sequences/certificates/certificates_65_255_plex.txt.gz` |
| 1.6 MB | `number-theory/erdos-848/certificates/c10000.bin` |
| 1.1 MB | `group-sequencings/javaheri-double-sequences/certificates/certificates_65_255_run1.txt.gz` |
| 0.7 MB | `group-sequencings/javaheri-dicyclic-dr/certificates/certificates_dic_DR_m3_499.txt.gz` |
| 0.7 MB | `group-sequencings/javaheri-double-sequences/certificates/certificates_4_64.txt` |

Everything else is under 0.5 MB. These files stay in git: they are below the limit, and rewriting history to remove the 9.4 MB file would save at most about 9 MB per clone while needing a force-push to `main`.

Files kept outside git:

| File | Size | SHA-256 | Where | Folder |
|---|---|---|---|---|
| `certificates_256.txt.xz` (Javaheri double sequences, order 256) | 132 MB | `4f31da063c61eae4da1e0291b1010d8655e2d98658fd835800eef0455e0713aa` | Release [`data-javaheri-double-sequences`](https://github.com/Abominationare/computational-math-results/releases/tag/data-javaheri-double-sequences) | [group-sequencings/javaheri-double-sequences](group-sequencings/javaheri-double-sequences/) |
| `certificates_384.txt.xz` (Javaheri double sequences, order 384) | 76 MB | `2cffa0a5e468e418919bd44693ad8db8d9e2c4f48f1a302c3bbf106392b9cdc1` | Release [`data-javaheri-double-sequences`](https://github.com/Abominationare/computational-math-results/releases/tag/data-javaheri-double-sequences) | [group-sequencings/javaheri-double-sequences](group-sequencings/javaheri-double-sequences/) |
| `certificates_257_511.txt.xz` (Javaheri double sequences, orders 257–511 except 384) | 37 MB | `ec197354fd1ae4b1cdcef3a98a5a1c65743b6b8a68629041c65a0f76145f2c38` | Release [`data-javaheri-double-sequences`](https://github.com/Abominationare/computational-math-results/releases/tag/data-javaheri-double-sequences) | [group-sequencings/javaheri-double-sequences](group-sequencings/javaheri-double-sequences/) |
| `c100000.bin.gz` (Erdős #848 certificate, M = 100,000) | 50 MB | `f96afd1682c68b53cb72e3006314992f28ad7985110f3df81939b0c007a70230` | Release [`data-erdos-848`](https://github.com/Abominationare/computational-math-results/releases/tag/data-erdos-848) | [number-theory/erdos-848](number-theory/erdos-848/) |

## For new large runs

For a run such as Javaheri double sequences for orders 257–511: commit a small sample (for example the certificates of a few orders), the SHA-256 manifest of the full files, and the coverage table; upload the full compressed certificates to release `data-javaheri-double-sequences`; and give the fetch and verify commands in the folder README.
