#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Negative cases for the Lantern checks. A check that can only pass is worse
# than no check, so each case copies the repository's hardware, scripts, and
# tests into a temp folder, breaks one thing, and confirms the matching check
# in tests/test_cad.sh (or the script itself) fails.
#
#   bash tests/test_negative.sh
#
# tests/test_cad.sh runs this as T-012. Needs openscad and python3 on PATH.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
fails=0

pass() { echo "PASS  $1"; }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }

# fresh_copy NAME: a small working copy of what the checks read. Prints its path.
fresh_copy() {
  local d="$TMP/$1"
  mkdir -p "$d/docs/drawings" "$d/hardware"
  cp -R "$ROOT/scripts" "$ROOT/tests" "$d/"
  cp "$ROOT/hardware/chipbot.scad" "$ROOT/hardware/bom.csv" "$ROOT/hardware/BOM.md" "$d/hardware/"
  cp -R "$ROOT/hardware/drawings" "$d/hardware/"
  cp "$ROOT/docs/drawings/plate.svg" "$d/docs/drawings/"
  cp -R "$ROOT/docs/images" "$d/docs/"
  cp "$ROOT/demo.html" "$d/"
  echo "$d"
}

# edit FILE OLD NEW: replace OLD (must occur exactly once) with NEW.
edit() {
  python3 - "$1" "$2" "$3" <<'PY'
import sys
path, old, new = sys.argv[1:4]
text = open(path, encoding="utf-8").read()
if text.count(old) != 1:
    sys.exit("mutation target not found exactly once in %s: %r" % (path, old))
open(path, "w", encoding="utf-8", newline="").write(text.replace(old, new))
PY
}

# expect_fail LABEL DIR TEST_ID [PATTERN]: the check must exit 1 and print a
# FAIL line for that test (matching PATTERN when given).
expect_fail() {
  local label="$1" dir="$2" tid="$3" pattern="${4:-}" out rc=0
  out="$(LANTERN_SKIP_NEGATIVE=1 bash "$dir/tests/test_cad.sh" --only "$tid" 2>&1)" || rc=$?
  if [ "$rc" -eq 1 ] && grep -q "^FAIL  $tid" <<<"$out" && { [ -z "$pattern" ] || grep -q "^FAIL  $tid.*$pattern" <<<"$out"; }; then
    pass "$tid fails when $label"
  else
    fail "$tid did not fail when $label (exit $rc)"
    echo "$out" | tail -n 8
  fi
}

# Control: an untouched copy passes, so a failure below comes from the
# mutation and not from the copy.
C="$(fresh_copy control)"
if out="$(LANTERN_SKIP_NEGATIVE=1 bash "$C/tests/test_cad.sh" --only T-002,T-003,T-004,T-005,T-006,T-007,T-008,T-009,T-010,T-011,T-013 2>&1)"; then
  pass "control copy passes"
else
  fail "control copy does not pass, so the cases below prove nothing"
  echo "$out" | grep -v '^PASS' | tail -n 12
fi

M="hardware/chipbot.scad"

D="$(fresh_copy t001)"; edit "$D/$M" "wheel_w   = 32;" "wheel_w   = 0;"
expect_fail "a part renders empty" "$D" T-001 "wheel"

D="$(fresh_copy t002a)"; edit "$D/$M" "wheel_d   = 110;" "wheel_d   = 50;"
expect_fail "the wheels are smaller than the body" "$D" T-002 "ground"

D="$(fresh_copy t002b)"; edit "$D/$M" "pivot_h   = paddle_th/2 + 0.5;" "pivot_h   = paddle_th/2 + 20;"
expect_fail "the hinge rides high" "$D" T-002 "hinge height"

D="$(fresh_copy t003)"; edit "$D/$M" "tail_angle  = 25;" "tail_angle  = 60;"
expect_fail "the tail is too short" "$D" T-003

D="$(fresh_copy t004)"; edit "$D/$M" '";  // bump when geometry changes' '.9";  // bump when geometry changes'
expect_fail "the model revision moves ahead of the drawings" "$D" T-004 "LAN-100"

D="$(fresh_copy t005)"; rm "$D/hardware/drawings/sheets/LAN-150.svg"
expect_fail "a drawing sheet is missing" "$D" T-005 "tail_boom"

D="$(fresh_copy t006a)"; edit "$D/hardware/bom.csv" ",2,23.95," ",2,24.95,"
expect_fail "a price changes without regenerating BOM.md" "$D" T-006

D="$(fresh_copy t006b)"; edit "$D/hardware/BOM.md" "<!-- GENERATED:BOM END -->" ""
expect_fail "BOM.md loses a GENERATED marker" "$D" T-006

# bom_report.py refuses bad rows, in --check and in write mode
bad_bom() {
  local label="$1" old="$2" new="$3" d rc=0
  d="$(fresh_copy "bom$RANDOM")"; edit "$d/hardware/bom.csv" "$old" "$new"
  python3 "$d/scripts/bom_report.py" >/dev/null 2>&1 || rc=$?
  if [ "$rc" -ne 0 ] && cmp -s "$d/hardware/BOM.md" "$ROOT/hardware/BOM.md"; then
    pass "bom_report.py refuses $label and leaves BOM.md alone"
  else
    fail "bom_report.py accepted $label (exit $rc)"
  fi
}
bad_bom "a duplicate id" "B-02,Reader" "B-01,Reader"
bad_bom "an unknown price_status" ",42.00,estimate," ",42.00,guess,"
bad_bom "a '|' that would break the table" "Standard pet chip size" "Standard | pet chip size"
bad_bom "a non-numeric price" ",1,42.00," ",1,forty-two,"
bad_bom "a zero quantity" ",1,42.00," ",0,42.00,"

# T-007 with quoted commas: a new bought part that is not on the sheet must
# be the only failure, and the quoted fields must not confuse the parser.
D="$(fresh_copy t007)"
printf '%s\n' 'B-99,Wiring,"Test part, with a comma",generic,1,1.00,estimate,"any, anywhere",2026-12-07,"a note, with a comma"' >>"$D/hardware/bom.csv"
rc=0; out="$(LANTERN_SKIP_NEGATIVE=1 bash "$D/tests/test_cad.sh" --only T-007 2>&1)" || rc=$?
if [ "$rc" -eq 1 ] && [ "$(grep -c '^FAIL' <<<"$out")" -eq 1 ] && grep -q "^FAIL  T-007 B-99 " <<<"$out" && grep -q "^PASS  T-007 B-01 " <<<"$out"; then
  pass "T-007 fails only for a bought part that is missing from the sheet"
else
  fail "T-007 did not single out the missing part (exit $rc)"
  echo "$out" | grep -v '^PASS' | tail -n 8
fi

D="$(fresh_copy t007b)"; : >"$D/hardware/bom.csv"
expect_fail "bom.csv is empty" "$D" T-007

D="$(fresh_copy t008)"; edit "$D/$M" "rotate([0, -side * tail_angle, 0])" "rotate([0, -side * (tail_angle + 10), 0])"
expect_fail "the paddle hangs at the wrong angle" "$D" T-008

D="$(fresh_copy t009)"; edit "$D/$M" "lead_exit_h    = 1.2;" "lead_exit_h    = 5.6;"
expect_fail "a lead channel breaks through the paddle face" "$D" T-009

D="$(fresh_copy t010)"; edit "$D/scripts/build_stl.ps1" '"tail_boom", ' ''
expect_fail "a build script drops a part" "$D" T-010 "tail_boom"

D="$(fresh_copy stale_renders)"
edit "$D/docs/images/renders.json" '"model_rev": "' '"model_rev": "stale-'
expect_fail "the renders are from an older model" "$D" T-013 "revision"

D="$(fresh_copy missing_render)"
rm "$D/docs/images/hero.png"
expect_fail "a listed render is missing" "$D" T-013 "hero.png"

D="$(fresh_copy stale_demo)"
printf "x" >> "$D/docs/images/hero.png"  # any change to the render makes the embedded copy stale
expect_fail "the demo embeds an older render" "$D" T-013 "demo.html"

D="$(fresh_copy t011a)"; edit "$D/$M" "screw_relief = 1.2;" "screw_relief = 0;"
expect_fail "the wheel has no screw head relief" "$D" T-011 "screw heads"

D="$(fresh_copy t011b)"; edit "$D/$M" "hub_depth = 7;" "hub_depth = 3;"
expect_fail "the hub bore is too shallow" "$D" T-011 "shaft"

# Option handling
rc=0; LANTERN_SKIP_NEGATIVE=1 bash "$ROOT/tests/test_cad.sh" --bogus >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] && pass "test_cad.sh rejects an unknown option" || fail "test_cad.sh accepted an unknown option (exit $rc)"
rc=0; LANTERN_SKIP_NEGATIVE=1 bash "$ROOT/tests/test_cad.sh" --only T-999 >/dev/null 2>&1 || rc=$?
[ "$rc" -eq 2 ] && pass "test_cad.sh --only with no matching test is an error, not a pass" || fail "test_cad.sh --only T-999 exited $rc"

# part_mass.py: volume of a known solid, and a missing STL is an error
if python3 - "$ROOT/scripts" "$TMP" <<'PY'
import os, sys
sys.path.insert(0, sys.argv[1])
import part_mass
# 10 mm cube as 12 outward-facing triangles: 1000 mm3
v = [(0,0,0),(10,0,0),(10,10,0),(0,10,0),(0,0,10),(10,0,10),(10,10,10),(0,10,10)]
faces = [(0,2,1),(0,3,2),(4,5,6),(4,6,7),(0,1,5),(0,5,4),(1,2,6),(1,6,5),(2,3,7),(2,7,6),(3,0,4),(3,4,7)]
path = os.path.join(sys.argv[2], "cube.stl")
with open(path, "w") as f:
    f.write("solid cube\n")
    for a, b, c in faces:
        f.write("facet normal 0 0 0\nouter loop\n")
        for i in (a, b, c):
            f.write("vertex %g %g %g\n" % v[i])
        f.write("endloop\nendfacet\n")
    f.write("endsolid cube\n")
vol = part_mass.stl_volume_mm3(path)
sys.exit(0 if abs(vol - 1000.0) < 1e-6 else "cube volume was %r" % vol)
PY
then pass "part_mass.py measures a 10 mm cube as 1000 mm3"; else fail "part_mass.py cube volume"; fi

D="$(fresh_copy mass)"; rc=0
python3 "$D/scripts/part_mass.py" >/dev/null 2>&1 || rc=$?
[ "$rc" -ne 0 ] && pass "part_mass.py errors when the STLs have not been built" || fail "part_mass.py passed with no STLs"

echo
if [ "$fails" -eq 0 ]; then
  echo "All negative cases behaved."
else
  echo "$fails negative case(s) did not behave."
  exit 1
fi
