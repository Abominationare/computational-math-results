#!/bin/sh
# AI-generated. Download a large data file from a GitHub release of this repository
# and check it against the SHA-256 recorded in the repository. Never run by CI.
# Usage: scripts/fetch_release_asset.sh <release-tag> <file-name> <expected-sha256> [dest-dir]
# Example (once the release exists):
#   scripts/fetch_release_asset.sh data-erdos-848 c100000.bin.gz f96afd1682c68b53cb72e3006314992f28ad7985110f3df81939b0c007a70230 number-theory/erdos-848
set -e
[ $# -ge 3 ] || { echo "usage: $0 tag file sha256 [dest-dir]"; exit 2; }
tag=$1; file=$2; want=$3; dest=${4:-.}
url="https://github.com/Abominationare/computational-math-results/releases/download/$tag/$file"
mkdir -p "$dest"
curl -fL --retry 3 -o "$dest/$file" "$url"
got=$(sha256sum "$dest/$file" | cut -d' ' -f1)
if [ "$got" = "$want" ]; then echo "$dest/$file: SHA-256 ok"; else echo "$dest/$file: SHA-256 MISMATCH ($got)"; exit 1; fi
