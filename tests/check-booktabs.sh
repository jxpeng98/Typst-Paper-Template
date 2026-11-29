#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
output=$(mktemp -d)
trap 'rm -rf "$output"' EXIT

# Supplying just the outer rules must retain the default rule under the header.
for middle in implicit explicit; do
  typst compile --root . --input "middle=$middle" tests/booktabs-edges.typ "$output/$middle.png"
done
cmp "$output/implicit.png" "$output/explicit.png"
echo 'PASS: partial and explicit booktabs rules produce identical pages.'
