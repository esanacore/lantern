#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0
# Lantern CAD checks. Run from the repository root:
#   bash tests/test_cad.sh                    # everything
#   bash tests/test_cad.sh --only T-004,T-006 # a subset (skips T-012)
#
# What it checks (IDs match docs/REQUIREMENTS_TRACEABILITY.md):
#   T-001  every printable part renders to a non-empty, closed (simple) solid
#   T-002  the tail and body geometry is sane: boom length is positive, the
#          hinge sits behind the wheel and within 10 mm of the ground, and
#          the wheels hold the body off the ground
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
#   T-009  the paddle's contact faces are closed: the coil lead channels
#          leave through the front edge, not through a face (NFR-004)
#   T-010  the part list is the same in the model, both build scripts, the
#          mass script, and the drawing generator
#   T-011  the wheel clears the motor screw heads and the shaft still
#          reaches far enough into the hub
#   T-012  negative cases: each check above fails on a broken copy of the
#          repository (tests/test_negative.sh)
#   T-013  the README and demo renders were made from the current model
#          revision, every image they list exists, and demo.html embeds
#          the current renders so it works as a single downloaded file
#
# Needs openscad and python3 on PATH.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL="$ROOT/hardware/chipbot.scad"
SHEETS="$ROOT/hardware/drawings/sheets"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

ONLY=""
while [ $# -gt 0 ]; do
  case "$1" in
    --only) ONLY="${2:-}"; [ -n "$ONLY" ] || { echo "--only needs a list such as T-004,T-006"; exit 2; }; shift 2 ;;
    -h|--help) sed -n '3,33p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "unknown option: $1"; exit 2 ;;
  esac
done

PARTS=(wheel body_tube end_cap tail_collar tail_boom paddle_half)
fails=0
ran=0

pass() { echo "PASS  $1"; ran=$((ran + 1)); }
fail() { echo "FAIL  $1"; fails=$((fails + 1)); ran=$((ran + 1)); }
want() { [ -z "$ONLY" ] && return 0; case ",$ONLY," in *",$1,"*) return 0 ;; *) return 1 ;; esac; }
# num_ok EXPR VAR=VALUE...: true when every value is a number and EXPR holds.
# A missing or non-numeric value fails instead of quietly comparing as zero.
num_ok() {
  local expr="$1"; shift
  local kv args=()
  for kv in "$@"; do
    [[ "${kv#*=}" =~ ^-?[0-9]+(\.[0-9]+)?$ ]] || return 1
    args+=(-v "$kv")
  done
  awk "${args[@]}" "BEGIN { exit !($expr) }"
}

command -v openscad >/dev/null || { echo "openscad not found on PATH"; exit 2; }
command -v python3 >/dev/null || { echo "python3 not found on PATH"; exit 2; }

# Bounding box of an ASCII STL: "xmin xmax ymin ymax zmin zmax", or nothing
# when the file is missing or has no triangles.
stl_bbox() {
  python3 - "$1" <<'PY'
import os, re, sys
path = sys.argv[1]
text = open(path).read() if os.path.exists(path) else ""
v = [tuple(map(float, m)) for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]
if v:
    xs, ys, zs = zip(*v)
    print("%.3f %.3f %.3f %.3f %.3f %.3f" % (min(xs), max(xs), min(ys), max(ys), min(zs), max(zs)))
PY
}

# T-001: each part renders, is closed, and is not empty
if want T-001; then
  for p in "${PARTS[@]}"; do
    log="$TMP/$p.log"
    if openscad -o "$TMP/$p.stl" -D "part=\"$p\"" "$MODEL" >"$log" 2>&1 \
       && grep -q "Simple: *yes" "$log" \
       && [ -n "$(stl_bbox "$TMP/$p.stl")" ]; then
      pass "T-001 $p renders as a closed solid"
    else
      fail "T-001 $p did not render cleanly (see openscad output below)"
      tail -n 20 "$log"
    fi
  done
fi

# Read the echoed values once (part="none" draws nothing, so this is fast)
openscad -o "$TMP/echo.stl" -D 'part="none"' "$MODEL" >"$TMP/echo.log" 2>&1 || true
val() { sed -n "s/^ECHO: \"$1 = \([-0-9.]*\).*/\1/p" "$TMP/echo.log" | head -n 1; }
param() { sed -n "s/^$1 *= *\([-0-9.]*\);.*/\1/p" "$MODEL" | head -n 1; }
rev="$(sed -n 's/^ECHO: "model_rev = \([^"]*\)".*/\1/p' "$TMP/echo.log" | head -n 1)"
boom_len="$(val boom_len)"
hinge="$(val hinge_behind_axle)"
hinge_h="$(val hinge_height)"
clearance="$(val ground_clearance)"
wheel_d="$(param wheel_d)"

# T-002
if want T-002; then
  if num_ok 'b > 0 && h > d / 2 + 5' "b=$boom_len" "h=$hinge" "d=$wheel_d"; then
    pass "T-002 boom_len=$boom_len mm, hinge $hinge mm behind axle clears the ${wheel_d} mm wheel"
  else
    fail "T-002 tail geometry: boom_len=$boom_len hinge=$hinge wheel_d=$wheel_d"
  fi
  if num_ok 'z > 0 && z <= 10' "z=$hinge_h"; then
    pass "T-002 hinge is $hinge_h mm above the ground (limit 10 mm)"
  else
    fail "T-002 hinge height $hinge_h mm is not within 10 mm of the ground"
  fi
  if num_ok 'c >= 10' "c=$clearance"; then
    pass "T-002 wheels hold the body $clearance mm off the ground (floor 10 mm)"
  else
    fail "T-002 body ground clearance is $clearance mm (floor 10 mm)"
  fi
fi

# T-003
if want T-003; then
  if num_ok 'h >= 80' "h=$hinge"; then
    pass "T-003 coil paddle hinge is $hinge mm from the axle (floor 80 mm)"
  else
    fail "T-003 coil paddle hinge only $hinge mm from the axle (floor 80 mm)"
  fi
fi

# T-004
if want T-004; then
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
fi

# T-005
if want T-005; then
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
fi

# T-008: paddle flat both ways up. The paddle's lowest point must sit just
# above the ground and its height span must be no more than its thickness.
if want T-008; then
  th="$(param paddle_th)"
  for pose in paddle_assembled paddle_flipped; do
    openscad -o "$TMP/$pose.stl" -D "part=\"$pose\"" "$MODEL" >/dev/null 2>&1 || true
    read -r _ _ _ _ zmin zmax _ <<<"$(stl_bbox "$TMP/$pose.stl") x x x x x x"
    if num_ok 'a >= 0 && a <= 1.5 && (b - a) <= t + 0.6' "a=$zmin" "b=$zmax" "t=$th"; then
      pass "T-008 $pose lies flat (z $zmin to $zmax)"
    else
      fail "T-008 $pose is not flat on the ground (z $zmin to $zmax, thickness $th)"
    fi
  done
fi

# T-009: paddle contact faces are closed where the lead channels run. Cut a
# thin slice of the bonded paddle along each lead channel. The slice must
# reach the paddle's front edge (a channel that breaks through the faces
# leaves nothing there), and just behind the edge there must still be skin
# above the channel.
if want T-009; then
  x0="$(val paddle_x0)"
  for side in 1 -1; do
    cat >"$TMP/slice.scad" <<EOF
include <$MODEL>
side = $side;
mode = 0;
if (mode == 0) intersection() { paddle_full(); translate([-20, side*wire_y - 0.2, -50]) cube([60, 0.4, 100]); }
if (mode == 1) intersection() { paddle_half(); translate([paddle_x0 + 0.45, side*wire_y - 0.2, -50]) cube([0.1, 0.4, 100]); }
EOF
    openscad -o "$TMP/slice0.stl" -D 'part="none"' -D mode=0 "$TMP/slice.scad" >/dev/null 2>&1 || true
    openscad -o "$TMP/slice1.stl" -D 'part="none"' -D mode=1 "$TMP/slice.scad" >/dev/null 2>&1 || true
    read -r xmin _ <<<"$(stl_bbox "$TMP/slice0.stl") x x"
    read -r _ _ _ _ smin smax _ <<<"$(stl_bbox "$TMP/slice1.stl") x x x x x x"
    if num_ok 'x <= p + 0.05 && (b - a) >= 0.3' "x=$xmin" "p=$x0" "a=$smin" "b=$smax"; then
      pass "T-009 lead channel (side $side) leaves through the front edge; skin there is $(awk -v a="$smin" -v b="$smax" 'BEGIN { printf "%.2f", b - a }') mm"
    else
      fail "T-009 lead channel (side $side) breaks through a contact face (slice starts at x=$xmin, edge at $x0, skin z $smin to $smax)"
    fi
  done
fi

# T-010: one part list everywhere
if want T-010; then
  for p in "${PARTS[@]}"; do
    missing=""
    grep -q "part == \"$p\"" "$MODEL" || missing="$missing chipbot.scad"
    grep -Eq "(^| )$p( |;)" <(grep '^for p in' "$ROOT/scripts/build_stl.sh") || missing="$missing build_stl.sh"
    grep -q "\"$p\"" <(grep 'foreach' "$ROOT/scripts/build_stl.ps1") || missing="$missing build_stl.ps1"
    grep -q "^    \"$p\": (" "$ROOT/scripts/part_mass.py" || missing="$missing part_mass.py"
    grep -q "{\"name\": \"$p\", \"dwg\"" "$ROOT/hardware/drawings/make_drawings.py" || missing="$missing make_drawings.py"
    if [ -z "$missing" ]; then
      pass "T-010 $p is in the model, build scripts, mass script, and drawing generator"
    else
      fail "T-010 $p is missing from:$missing"
    fi
  done
  n_sh="$(grep '^for p in' "$ROOT/scripts/build_stl.sh" | sed 's/^for p in //; s/; do.*//' | wc -w | tr -d ' ')"
  n_dw="$(grep -c '{"name": "[a-z_]*", "dwg"' "$ROOT/hardware/drawings/make_drawings.py")"
  if [ "$n_sh" = "${#PARTS[@]}" ] && [ "$n_dw" = "${#PARTS[@]}" ]; then
    pass "T-010 no extra parts in build_stl.sh or the drawing generator (${#PARTS[@]} each)"
  else
    fail "T-010 part counts differ: tests ${#PARTS[@]}, build_stl.sh $n_sh, make_drawings.py $n_dw"
  fi
fi

# T-011: wheel to cap fit
if want T-011; then
  head_clear="$(val screw_head_clearance)"
  engage="$(val shaft_engagement)"
  if num_ok 'c >= 0.5' "c=$head_clear"; then
    pass "T-011 wheel clears the M1.6 screw heads by $head_clear mm (floor 0.5 mm)"
  else
    fail "T-011 wheel is only $head_clear mm from the M1.6 screw heads (floor 0.5 mm)"
  fi
  if num_ok 'e >= 4.5' "e=$engage"; then
    pass "T-011 motor shaft reaches $engage mm into the hub (floor 4.5 mm)"
  else
    fail "T-011 motor shaft reaches only $engage mm into the hub (floor 4.5 mm)"
  fi
fi

# T-013: renders match the model. render_images.mjs stamps model_rev into
# docs/images/renders.json; a geometry change without a re-render fails here.
if want T-013; then
  manifest="$ROOT/docs/images/renders.json"
  if [ ! -s "$manifest" ]; then
    fail "T-013 docs/images/renders.json is missing; run node scripts/render/render_images.mjs"
  else
    rrev="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["model_rev"])' "$manifest" 2>/dev/null || true)"
    if [ -n "$rev" ] && [ "$rrev" = "$rev" ]; then
      pass "T-013 renders are at model revision $rev"
    else
      fail "T-013 renders are at model revision '${rrev}' but the model is '${rev}'; run node scripts/render/render_images.mjs"
    fi
    imgs="$(python3 -c 'import json,sys; print("\n".join(json.load(open(sys.argv[1]))["images"]))' "$manifest" 2>/dev/null || true)"
    if [ -z "$imgs" ]; then
      fail "T-013 renders.json lists no images"
    fi
    if python3 "$ROOT/scripts/render/inline_demo.py" --check >/dev/null 2>&1; then
      pass "T-013 demo.html embeds the current renders, so it works as a single file"
    else
      fail "T-013 demo.html images are missing or stale; run python3 scripts/render/inline_demo.py"
    fi
    for img in $imgs; do
      if [ -s "$ROOT/docs/images/$img" ]; then
        pass "T-013 docs/images/$img exists"
      else
        fail "T-013 docs/images/$img is listed but missing"
      fi
    done
  fi
fi

# T-006
if want T-006; then
  if python3 "$ROOT/scripts/bom_report.py" --check >/dev/null; then
    pass "T-006 BOM.md matches bom.csv"
  else
    fail "T-006 BOM.md is out of date or bom.csv is invalid; run python3 scripts/bom_report.py"
  fi
fi

# T-007 (the csv module handles quoted fields with commas)
if want T-007; then
  ids="$(python3 - "$ROOT/hardware/bom.csv" <<'PY'
import csv, sys
for r in csv.DictReader(open(sys.argv[1], newline="", encoding="utf-8")):
    if r["category"] not in ("Filament", "Consumable", "Transport"):
        print(r["id"])
PY
)" || ids=""
  if [ -z "$ids" ]; then
    fail "T-007 no bought parts could be read from hardware/bom.csv"
  fi
  for id in $ids; do
    if grep -q ">$id " "$SHEETS/LAN-100.svg"; then
      pass "T-007 $id is on the assembly parts list"
    else
      fail "T-007 $id is missing from LAN-100; run python3 hardware/drawings/make_drawings.py"
    fi
  done
fi

# T-012: the checks above must fail when they should. Only in a full run.
if [ -z "$ONLY" ] && [ -z "${LANTERN_SKIP_NEGATIVE:-}" ]; then
  if bash "$ROOT/tests/test_negative.sh" >"$TMP/negative.log" 2>&1; then
    pass "T-012 negative cases: $(grep -c '^PASS' "$TMP/negative.log") broken copies were all caught"
  else
    fail "T-012 negative cases (output below)"
    cat "$TMP/negative.log"
  fi
fi

echo
if [ "$ran" -eq 0 ]; then
  echo "No checks ran (--only $ONLY matched nothing)."
  exit 2
elif [ "$fails" -eq 0 ]; then
  echo "All CAD checks passed."
else
  echo "$fails CAD check(s) failed."
  exit 1
fi
