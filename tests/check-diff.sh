#!/usr/bin/env bash
set -euo pipefail

# Exercise the public --diff entry point without a dependency on ImageMagick.
root=$(cd "$(dirname "$0")/.." && pwd)
fixture=$(mktemp -d)
trap 'rm -rf "$fixture"' EXIT
cd "$fixture"
mkdir -p bin template
cp "$root/scripts/check.sh" .
cat > typst.toml <<'TOML'
[package]
name = "comparison-fixture"
version = "0.1.0"
entrypoint = "lib.typ"
TOML
touch lib.typ
touch template/.keep
echo 'One comparable page.' > example.typ
git init -q
git add typst.toml lib.typ example.typ template
git -c user.name=Fixture -c user.email=fixture@example.invalid commit -qm baseline
cat > bin/magick <<'MAGICK'
#!/bin/sh
case "$1" in
  identify) echo 100x100 ;;
  compare)
    case "$COMPARE_STATUS" in
      0) echo 0 >&2 ;;
      1) echo 17 >&2 ;;
      2) echo "simulated comparison failure" >&2 ;;
    esac
    exit "$COMPARE_STATUS" ;;
  *) exit 3 ;;
esac
MAGICK
chmod +x bin/magick
export PATH="$fixture/bin:$PATH"

for status in 0 1 2; do
  rc=0
  COMPARE_STATUS=$status bash check.sh --diff HEAD > result.log 2>&1 || rc=$?
  case "$status" in
    0) expected='Unchanged: 1 | Changed: 0' ;;
    1) expected='Unchanged: 0 | Changed: 1' ;;
    2) expected='simulated comparison failure' ;;
  esac
  if { [ "$status" -eq 2 ] && [ "$rc" -eq 0 ]; } ||
     { [ "$status" -ne 2 ] && [ "$rc" -ne 0 ]; } ||
     ! grep -Fq "$expected" result.log; then
    cat result.log >&2
    echo "Unexpected --diff result for ImageMagick status $status (exit $rc)" >&2
    exit 1
  fi
done
echo 'PASS: comparison reports identical pages, changed pages and tool failures correctly.'
