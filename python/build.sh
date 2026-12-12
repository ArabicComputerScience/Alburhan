#!/usr/bin/env bash
# Build the `pip install alburhan` package (a wheel and a source package) into
# python/dist/. Builds the AlBurhan library with Lake first and copies it, with
# its sources and its Lean version, into alburhan/lib.
# Needs Lean (elan) and Python with the `build` package (pip install build);
# PYTHON=… picks the Python.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
repo="$(dirname "$here")"
OUT="${1:-$here/dist}"
cd "$repo"
lake build AlBurhan
lib="$here/alburhan/lib"
rm -rf "$lib" "$here/build" "$here"/*.egg-info
mkdir -p "$lib"
cp lean-toolchain AlBurhan.lean "$lib/"
cp -r AlBurhan "$lib/"
( cd .lake/build/lib/lean && find . \( -name "*.olean" -o -name "*.ilean" \) -exec cp --parents {} "$lib/" \; )
cp LICENSE "$here/LICENSE"
PY="${PYTHON:-python3}"
"$PY" -m build --wheel --sdist --outdir "$OUT" "$here"
rm -rf "$here/build" "$here"/*.egg-info
ls -l "$OUT"
