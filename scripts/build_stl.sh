#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Build every printable part from hardware/chipbot.scad into build/stl/.
# Run from anywhere:  bash scripts/build_stl.sh
# Needs openscad on PATH. Output is not committed (see .gitignore).

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/build/stl"
mkdir -p "$OUT"

for p in wheel body_tube end_cap tail_collar tail_boom paddle_half; do
  echo "building $p.stl"
  openscad -o "$OUT/$p.stl" -D "part=\"$p\"" "$ROOT/hardware/chipbot.scad" >/dev/null 2>&1
done

echo "done: $OUT"
