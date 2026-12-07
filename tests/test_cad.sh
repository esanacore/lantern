#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Lantern CAD checks. Run from the repository root:
#   bash tests/test_cad.sh
#
# What it checks (IDs match docs/REQUIREMENTS_TRACEABILITY.md):
#   T-001  every printable part renders to a non-empty, closed (simple) solid
#   T-002  the tail geometry is sane: boom length is positive and the coil
#          paddle hinge sits behind the wheel, so the paddle clears it
#   T-003  the coil sits far enough from the motors (hinge at least 80 mm
#          behind the axle, a placeholder floor until the bench test sets one)
#   T-004  every drawing sheet and the plate carry the model's revision, so
#          the drawing set cannot fall behind the model unnoticed
#   T-005  every made part has a drawing sheet, and the PDF exists
#   T-006  hardware/BOM.md tables and totals match hardware/bom.csv
#   T-007  every bought part in hardware/bom.csv (except filament,
#          consumables, and transport) is on the assembly sheet's parts list
#   T-008  the coil paddle lies flat on the ground both as built and after
#          the robot lands the other way (ADR-0005)
#
# Needs openscad and python3 on PATH.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL="$ROOT/hardware/chipbot.scad"
SHEETS="$ROOT/hardware/drawings/sheets"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PARTS=(wheel body_tube end_cap tail_collar tail_boom paddle_half)
fails=0

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

command -v openscad >/dev/null || { echo "openscad not found on PATH"; exit 2; }

# T-001: each part renders, is closed, and is not empty
for p in "${PARTS[@]}"; do
  log="$TMP/$p.log"
  if openscad -o "$TMP/$p.stl" -D "part=\"$p\"" "$MODEL" >"$log" 2>&1 \
     && grep -q "Simple: *yes" "$log" \
     && [ -s "$TMP/$p.stl" ]; then
    pass "T-001 $p renders as a closed solid"
  else
    fail "T-001 $p did not render cleanly (see openscad output below)"
    tail -n 20 "$log"
  fi
done

# Read the echoed values once (part="none" draws nothing, so this is fast)
openscad -o "$TMP/echo.stl" -D 'part="none"' "$MODEL" >"$TMP/echo.log" 2>&1 || true
val() { sed -n "s/^ECHO: \"$1 = \([-0-9.]*\).*/\1/p" "$TMP/echo.log" | head -n 1; }
rev="$(sed -n 's/^ECHO: "model_rev = \([^"]*\)".*/\1/p' "$TMP/echo.log" | head -n 1)"
boom_len="$(val boom_len)"
hinge="$(val hinge_behind_axle)"
wheel_d="$(sed -n 's/^wheel_d *= *\([0-9.]*\);.*/\1/p' "$MODEL")"

# T-002
if awk -v b="$boom_len" -v h="$hinge" -v d="$wheel_d" 'BEGIN { exit !(b > 0 && h > d / 2 + 5) }'; then
  pass "T-002 boom_len=$boom_len mm, hinge $hinge mm behind axle clears the ${wheel_d} mm wheel"
else
  fail "T-002 tail geometry: boom_len=$boom_len hinge=$hinge wheel_d=$wheel_d"
fi

# T-003
if awk -v h="$hinge" 'BEGIN { exit !(h >= 80) }'; then
  pass "T-003 coil paddle hinge is $hinge mm from the axle (floor 80 mm)"
else
  fail "T-003 coil paddle hinge only $hinge mm from the axle (floor 80 mm)"
fi

# T-004
if [ -z "$rev" ]; then
  fail "T-004 model_rev not echoed by the model"
else
  for f in "$SHEETS"/*.svg "$ROOT/docs/drawings/plate.svg"; do
    if grep -q "data-model-rev=\"$rev\"" "$f"; then
      pass "T-004 $(basename "$f") is at model revision $rev"
    else
      fail "T-004 $(basename "$f") is behind model revision $rev; run python3 hardware/drawings/make_drawings.py"
    fi
  done
fi

# T-005
for p in "${PARTS[@]}"; do
  dwg="$(sed -n "s/.*\"name\": \"$p\", \"dwg\": \"\(LAN-[0-9]*\)\".*/\1/p" "$ROOT/hardware/drawings/make_drawings.py")"
  if [ -n "$dwg" ] && [ -s "$SHEETS/$dwg.svg" ]; then
    pass "T-005 $p has drawing sheet $dwg"
  else
    fail "T-005 $p has no drawing sheet"
  fi
done
if [ -s "$ROOT/hardware/drawings/lantern-drawing-set.pdf" ]; then
  pass "T-005 drawing set PDF exists"
else
  fail "T-005 drawing set PDF missing"
fi

# T-008: paddle flat both ways up. The paddle's lowest point must sit just
# above the ground and its height span must be no more than its thickness.
th="$(sed -n 's/^paddle_th *= *\([0-9.]*\);.*/\1/p' "$MODEL")"
for pose in paddle_assembled paddle_flipped; do
  openscad -o "$TMP/$pose.stl" -D "part=\"$pose\"" "$MODEL" >/dev/null 2>&1 || true
  span="$(python3 - "$TMP/$pose.stl" <<'PY'
import re, sys
zs = [float(m) for m in re.findall(r"vertex\s+\S+\s+\S+\s+(\S+)", open(sys.argv[1]).read())]
print("%.2f %.2f" % (min(zs), max(zs)) if zs else "nan nan")
PY
)"
  zmin="${span% *}"; zmax="${span#* }"
  if awk -v a="$zmin" -v b="$zmax" -v t="$th" 'BEGIN { exit !(a >= 0 && a <= 1.5 && (b - a) <= t + 0.6) }'; then
    pass "T-008 $pose lies flat (z $zmin to $zmax)"
  else
    fail "T-008 $pose is not flat on the ground (z $zmin to $zmax, thickness $th)"
  fi
done

# T-006
if python3 "$ROOT/scripts/bom_report.py" --check >/dev/null; then
  pass "T-006 BOM.md matches bom.csv"
else
  fail "T-006 BOM.md is out of date; run python3 scripts/bom_report.py"
fi

# T-007
while IFS=, read -r id category _; do
  [ "$id" = "id" ] && continue
  case "$category" in Filament|Consumable|Transport) continue ;; esac
  if grep -q ">$id " "$SHEETS/LAN-100.svg"; then
    pass "T-007 $id is on the assembly parts list"
  else
    fail "T-007 $id is missing from LAN-100; run python3 hardware/drawings/make_drawings.py"
  fi
done < "$ROOT/hardware/bom.csv"

echo
if [ "$fails" -eq 0 ]; then
  echo "All CAD checks passed."
else
  echo "$fails CAD check(s) failed."
  exit 1
fi
