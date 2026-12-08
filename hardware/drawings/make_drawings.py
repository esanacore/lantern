#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Generate the Lantern drawing set and plate from the OpenSCAD model.

Every view on every sheet is a projection that OpenSCAD computes from
hardware/chipbot.scad, and every dimension is measured from those
projections or read from the model's parameters. Nothing is drawn by hand,
so a sheet cannot disagree with the model it was generated from.

Usage (from the repository root):
    python3 hardware/drawings/make_drawings.py            # sheets, PDF, plate
    python3 hardware/drawings/make_drawings.py --date 2026-12-07

Needs: openscad (2021.01 or newer) and rsvg-convert (for the PDF).
Writes:
    hardware/drawings/sheets/LAN-100.svg ... one SVG per sheet
    hardware/drawings/lantern-drawing-set.pdf
    docs/drawings/plate.svg
"""

import argparse
import atexit
import functools
import math
import datetime
import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
MODEL = os.path.join(ROOT, "hardware", "chipbot.scad")
SHEET_DIR = os.path.join(ROOT, "hardware", "drawings", "sheets")
PDF_PATH = os.path.join(ROOT, "hardware", "drawings", "lantern-drawing-set.pdf")
PLATE_PATH = os.path.join(ROOT, "docs", "drawings", "plate.svg")

INK = "#1b1b1b"
SHEET_W, SHEET_H = 420.0, 297.0  # A3 landscape, mm

# ---------------------------------------------------------------------------
# Made parts. Drawing numbers go up in tens so a part can be added later.
# "params" are the model parameters listed in each sheet's feature table.
# ---------------------------------------------------------------------------
PARTS = [
    {"name": "wheel", "dwg": "LAN-110", "title": "Wheel", "qty": 2,
     "material": "TPU 95A", "process": "FDM, hub face up, 3 walls, 10 to 15% gyroid; support the lug ends",
     "params": ["wheel_d", "wheel_w", "lugs", "lug_h", "lug_w", "side_chamfer",
                "hub_depth", "screw_relief", "n20_shaft_d", "n20_flat", "shaft_fit"]},
    {"name": "body_tube", "dwg": "LAN-120", "title": "Body tube", "qty": 1,
     "material": "ASA (PETG for bench prototypes)", "process": "FDM, standing on one end",
     "params": ["tube_od", "tube_wall", "tube_len"]},
    {"name": "end_cap", "dwg": "LAN-130", "title": "End cap", "qty": 2,
     "material": "ASA (PETG for bench prototypes)", "process": "FDM, flange on the bed",
     "params": ["tube_od", "cap_flange", "cap_plug", "front_wall", "n20_w",
                "n20_h", "n20_hole_sp", "aux_d", "fit"]},
    {"name": "tail_collar", "dwg": "LAN-140", "title": "Tail collar", "qty": 1,
     "material": "ASA (PETG for bench prototypes)", "process": "FDM, standing on one face",
     "params": ["tube_od", "collar_h", "collar_wall", "tab_len", "cheek_th",
                "boom_th", "tail_angle", "fit"]},
    {"name": "tail_boom", "dwg": "LAN-150", "title": "Tail boom", "qty": 1,
     "material": "ASA (PETG for bench prototypes)", "process": "FDM, standing on its long edge; support under the knuckle and neck",
     "params": ["boom_len", "boom_w", "boom_th", "knuckle_d", "knuckle_w", "pin_d", "tail_angle"]},
    {"name": "paddle_half", "dwg": "LAN-160", "title": "Coil paddle half (print 2, bond face to face)", "qty": 2,
     "material": "ASA (PETG for bench prototypes)", "process": "FDM, mating face (coil groove side) on the bed",
     "params": ["paddle_l", "paddle_w", "paddle_th", "ramp_len", "ramp_h", "coil_od",
                "coil_groove_w", "coil_skin", "lead_w", "lead_exit_h", "knuckle_d", "pk_w",
                "pin_d", "hinge_gap"]},
]

# Bought parts: listed on the assembly sheet, not drawn. Read from the BOM
# (hardware/bom.csv) so the sheet and the BOM cannot disagree. Filament and
# consumables are left off the sheet.
BOM_CSV = os.path.join(ROOT, "hardware", "bom.csv")
SHEET_SKIP_CATEGORIES = {"Filament", "Consumable", "Transport"}


def bought_parts():
    import csv
    with open(BOM_CSV, newline="", encoding="utf-8") as f:
        return [(r["item"], int(r["qty"]), r["id"]) for r in csv.DictReader(f)
                if r["category"] not in SHEET_SKIP_CATEGORIES]


# Plate numerals (key lives in docs/drawings/README.md). Index = model part index.
PLATE_NUMERALS = {0: 10, 2: 12, 3: 14, 5: 16, 6: 18, 7: 20}

# Orthographic view matrices (OpenSCAD multmatrix, 3x3 part). After the
# matrix, projection() keeps new X as horizontal and new Y as vertical (up).
VIEW_TOP = "[[1,0,0,0],[0,1,0,0],[0,0,1,0]]"
VIEW_FRONT = "[[1,0,0,0],[0,0,1,0],[0,-1,0,0]]"   # look along +Y, Z up
VIEW_RIGHT = "[[0,1,0,0],[0,0,1,0],[1,0,0,0]]"    # look along -X, Z up
# Oblique view for the exploded figures: spin about Z, then tilt about X.
SPIN, TILT = 150.0, -60.0
OBLIQUE = "rotate([%g,0,0]) rotate([0,0,%g])" % (TILT, SPIN)


# ---------------------------------------------------------------------------
# OpenSCAD helpers
# ---------------------------------------------------------------------------
@functools.lru_cache(maxsize=None)
def _tmp_root():
    """One scratch folder per run, removed on exit."""
    root = tempfile.mkdtemp(prefix="lantern-dwg-")
    atexit.register(shutil.rmtree, root, ignore_errors=True)
    return root


def write_text(path, content):
    """Same bytes on every platform: UTF-8, LF line endings."""
    with open(path, "w", encoding="utf-8", newline="\n") as f:
        f.write(content)


def openscad(body, defines=None, out_ext="svg"):
    """Run OpenSCAD on a wrapper that includes the model. Returns (stdout+stderr, out_path)."""
    tmp = tempfile.mkdtemp(dir=_tmp_root())
    src = os.path.join(tmp, "wrap.scad")
    out = os.path.join(tmp, "out." + out_ext)
    write_text(src, 'include <%s>\n%s\n' % (MODEL.replace("\\", "/"), body))
    cmd = ["openscad", "-D", 'part="none"', "-o", out, src]
    for k, v in (defines or {}).items():
        cmd[1:1] = ["-D", "%s=%s" % (k, v)]
    res = subprocess.run(cmd, capture_output=True, text=True)
    log = res.stdout + res.stderr
    if res.returncode != 0:
        raise RuntimeError("openscad failed:\n" + log)
    return log, out


class Shape:
    """A 2D projection: SVG path data plus its bounding box (SVG coords, Y down)."""

    def __init__(self, svg_file):
        with open(svg_file, encoding="utf-8") as f:
            text = f.read()
        self.d = " ".join(re.findall(r'<path d="([^"]*)"', text, re.S)).replace("\n", " ")
        nums = [float(n) for n in re.findall(r"-?\d+(?:\.\d+)?(?:e-?\d+)?", self.d)]
        xs, ys = nums[0::2], nums[1::2]
        if not xs:
            raise RuntimeError("empty projection in " + svg_file)
        self.x0, self.x1, self.y0, self.y1 = min(xs), max(xs), min(ys), max(ys)

    @property
    def w(self):
        return self.x1 - self.x0

    @property
    def h(self):
        return self.y1 - self.y0


def project(part_expr, matrix, cut=False):
    body = "projection(cut=%s) multmatrix(%s) %s;" % ("true" if cut else "false", matrix, part_expr)
    _, out = openscad(body)
    return Shape(out)


@functools.lru_cache(maxsize=None)
def project_oblique(i):
    body = "projection() %s placed(%d, 1);" % (OBLIQUE, i)
    _, out = openscad(body)
    return Shape(out)


def read_params():
    """Top-level numeric parameters from the model, plus the echoed derived values."""
    with open(MODEL, encoding="utf-8") as f:
        src = f.read()
    params = {}
    for m in re.finditer(r"^(\w+)\s*=\s*(-?[\d.]+)\s*;", src, re.M):
        params[m.group(1)] = float(m.group(2))
    log, _ = openscad("cube(1);", out_ext="stl")
    for m in re.finditer(r'ECHO: "(\w+) = ([^ "]+)', log):
        try:
            params[m.group(1)] = float(m.group(2))
        except ValueError:
            params[m.group(1)] = m.group(2)
    rev = re.search(r'model_rev\s*=\s*"([^"]+)"', src).group(1)
    return params, rev


# ---------------------------------------------------------------------------
# SVG drawing helpers
# ---------------------------------------------------------------------------
def fmt(v):
    v = round(v, 1)
    return ("%d" % v) if v == int(v) else ("%.1f" % v)


def text(x, y, s, size=3.5, anchor="start", weight="normal", style="normal"):
    s = s.replace("&", "&amp;").replace("<", "&lt;")
    return ('<text x="%.2f" y="%.2f" font-size="%.2f" text-anchor="%s" font-weight="%s" '
            'font-style="%s" fill="%s">%s</text>' % (x, y, size, anchor, weight, style, INK, s))


def line(x1, y1, x2, y2, w=0.25, dash=None):
    d = ' stroke-dasharray="%s"' % dash if dash else ""
    return ('<line x1="%.2f" y1="%.2f" x2="%.2f" y2="%.2f" stroke="%s" stroke-width="%.2f"%s/>'
            % (x1, y1, x2, y2, INK, w, d))


def arrow(x, y, dx, dy):
    """Filled arrowhead at (x, y) pointing along (dx, dy)."""
    n = (dx * dx + dy * dy) ** 0.5 or 1
    ux, uy = dx / n, dy / n
    l, h = 2.6, 0.8
    bx, by = x - ux * l, y - uy * l
    return ('<path d="M%.2f %.2f L%.2f %.2f L%.2f %.2f Z" fill="%s"/>'
            % (x, y, bx - uy * h, by + ux * h, bx + uy * h, by - ux * h, INK))


def hdim(x1, x2, y_feat, y_dim, label):
    """Horizontal dimension between x1 and x2, drawn at y_dim."""
    out = [line(x1, y_feat, x1, y_dim + 1.5 * (1 if y_dim > y_feat else -1), 0.18),
           line(x2, y_feat, x2, y_dim + 1.5 * (1 if y_dim > y_feat else -1), 0.18),
           line(x1, y_dim, x2, y_dim, 0.18), arrow(x1, y_dim, -1, 0), arrow(x2, y_dim, 1, 0),
           text((x1 + x2) / 2, y_dim - 1.0, label, 3.2, "middle")]
    return "\n".join(out)


def vdim(y1, y2, x_feat, x_dim, label):
    """Vertical dimension between y1 and y2, drawn at x_dim."""
    sgn = 1 if x_dim > x_feat else -1
    xm = x_dim - 1.0
    out = [line(x_feat, y1, x_dim + 1.5 * sgn, y1, 0.18),
           line(x_feat, y2, x_dim + 1.5 * sgn, y2, 0.18),
           line(x_dim, y1, x_dim, y2, 0.18), arrow(x_dim, y1, 0, -1), arrow(x_dim, y2, 0, 1),
           '<text x="%.2f" y="%.2f" font-size="3.2" text-anchor="middle" fill="%s" '
           'transform="rotate(-90 %.2f %.2f)">%s</text>' % (xm, (y1 + y2) / 2, INK, xm, (y1 + y2) / 2, label)]
    return "\n".join(out)


def place(shape, x, y, scale, fill="none", hatch=False, extra=""):
    """Draw a projection with its top-left corner at (x, y) on the sheet."""
    f = "url(#hatch)" if hatch else fill
    return ('<g transform="translate(%.3f %.3f) scale(%.4f) translate(%.3f %.3f)">'
            '<path d="%s" fill="%s" fill-rule="evenodd" stroke="%s" stroke-width="%.3f" '
            'stroke-linejoin="round"%s/></g>'
            % (x, y, scale, -shape.x0, -shape.y0, shape.d, f, INK, 0.35 / scale, extra))


SHEET_DEFS = """<defs>
<pattern id="hatch" width="2" height="2" patternUnits="userSpaceOnUse" patternTransform="rotate(45)">
<rect width="2" height="2" fill="#ffffff"/><line x1="0" y1="0" x2="0" y2="2" stroke="#1b1b1b" stroke-width="0.25"/>
</pattern></defs>"""


def sheet_frame(dwg, title, rev, scale_txt, date, sheet_no, sheet_count):
    """Border, title block, and projection symbol. Returns SVG fragments."""
    s = [line(10, 10, SHEET_W - 10, 10, 0.5), line(10, SHEET_H - 10, SHEET_W - 10, SHEET_H - 10, 0.5),
         line(10, 10, 10, SHEET_H - 10, 0.5), line(SHEET_W - 10, 10, SHEET_W - 10, SHEET_H - 10, 0.5)]
    # title block, bottom right
    tx, ty, tw, th = SHEET_W - 10 - 180, SHEET_H - 10 - 42, 180, 42
    s.append('<rect x="%.1f" y="%.1f" width="%.1f" height="%.1f" fill="#fff" stroke="%s" stroke-width="0.4"/>'
             % (tx, ty, tw, th, INK))
    rows = [ty + 14, ty + 24, ty + 33]
    for r in rows:
        s.append(line(tx, r, tx + tw, r, 0.2))
    s.append(line(tx + 90, ty + 14, tx + 90, ty + th, 0.2))
    s.append(line(tx + 135, ty + 14, tx + 135, ty + th, 0.2))
    s.append(text(tx + 3, ty + 6, "LANTERN  /  ChipBot roadside microchip rover", 3.4, weight="bold"))
    s.append(text(tx + 3, ty + 11.5, title, 4.2))
    cells = [
        (tx + 3, rows[0] + 3.2, "DRAWING NO."), (tx + 3, rows[0] + 8, dwg),
        (tx + 93, rows[0] + 3.2, "REVISION (MODEL)"), (tx + 93, rows[0] + 8, rev),
        (tx + 138, rows[0] + 3.2, "SHEET"), (tx + 138, rows[0] + 8, "%d of %d" % (sheet_no, sheet_count)),
        (tx + 3, rows[1] + 3.2, "STATUS"), (tx + 3, rows[1] + 7.5, "PROTOTYPE, UNRELEASED"),
        (tx + 93, rows[1] + 3.2, "SCALE"), (tx + 93, rows[1] + 7.5, scale_txt),
        (tx + 138, rows[1] + 3.2, "UNITS"), (tx + 138, rows[1] + 7.5, "mm"),
        (tx + 3, rows[2] + 3.2, "SOURCE"), (tx + 3, rows[2] + 7.5, "hardware/chipbot.scad"),
        (tx + 93, rows[2] + 3.2, "DATE"), (tx + 93, rows[2] + 7.5, date),
        (tx + 138, rows[2] + 3.2, "PROJECTION"), (tx + 138, rows[2] + 7.5, "Third angle"),
    ]
    for x, y, t in cells:
        small = t.isupper() and len(t) < 20 and t not in (dwg, rev)
        s.append(text(x, y, t, 2.2 if small else 3.4))
    return s


# ---------------------------------------------------------------------------
# Sheets
# ---------------------------------------------------------------------------
def part_sheet(part, params, rev, date, sheet_no, sheet_count):
    expr = part["name"] + "()"
    top = project(expr, VIEW_TOP)
    front = project(expr, VIEW_FRONT)
    right = project(expr, VIEW_RIGHT)
    sect = project(expr, VIEW_FRONT, cut=True)

    # Scale: 1:1 unless the views do not fit the drawing area.
    avail_w, avail_h = SHEET_W - 60, SHEET_H - 100
    need_w = front.w + right.w + sect.w + 90
    need_h = top.h + front.h + 45
    scale = 1.0
    for s in (1.0, 0.5, 0.25):
        scale = s
        if need_w * s <= avail_w and need_h * s <= avail_h:
            break
    scale_txt = "1:1" if scale == 1 else "1:%d" % round(1 / scale)

    x0, y0 = 35.0, 30.0
    fx, fy = x0, y0 + top.h * scale + 28          # front view origin
    rx = fx + front.w * scale + 30                # right view origin
    sx = rx + right.w * scale + 40                # section origin

    out = [SHEET_DEFS]
    out += sheet_frame(part["dwg"], part["title"], rev, scale_txt, date, sheet_no, sheet_count)
    out.append(place(top, fx, y0, scale))
    out.append(place(front, fx, fy, scale))
    out.append(place(right, rx, fy, scale))
    out.append(place(sect, sx, fy + (front.h - sect.h) * scale / 2, scale, hatch=True))

    # view labels
    out.append(text(fx, y0 - 4, "TOP VIEW", 3.0, weight="bold"))
    out.append(text(fx, fy - 4, "FRONT VIEW", 3.0, weight="bold"))
    out.append(text(rx, fy - 4, "RIGHT VIEW", 3.0, weight="bold"))
    out.append(text(sx, fy - 4, "SECTION A-A", 3.0, weight="bold"))

    # cutting plane A-A on the top view (the model's Y = 0 plane)
    cy = y0 + (0 - top.y0) * scale  # SVG y of model y=0 (svg y is flipped, 0 stays 0)
    out.append(line(fx - 6, cy, fx + top.w * scale + 6, cy, 0.3, "6 1.5 1 1.5"))
    out.append(text(fx - 8, cy + 1.2, "A", 3.4, "end", "bold"))
    out.append(text(fx + top.w * scale + 8, cy + 1.2, "A", 3.4, "start", "bold"))

    # overall dimensions, measured from the projections
    fw, fh = front.w * scale, front.h * scale
    out.append(hdim(fx, fx + fw, fy + fh, fy + fh + 9, fmt(front.w)))
    out.append(vdim(fy, fy + fh, fx, fx - 9, fmt(front.h)))
    out.append(vdim(y0, y0 + top.h * scale, fx, fx - 16, fmt(top.h)))
    out.append(hdim(rx, rx + right.w * scale, fy + right.h * scale, fy + right.h * scale + 9, fmt(right.w)))

    # notes and feature table, bottom left
    ny = SHEET_H - 10 - 42
    notes = [
        "NOTES",
        "1. Material: %s." % part["material"],
        "2. Process: %s." % part["process"],
        "3. Quantity per robot: %d." % part["qty"],
        "4. Values are model values, not inspection limits.",
        "   No tolerances have been measured yet.",
        "5. Hidden lines omitted. Section A-A cuts the model's Y = 0 plane.",
        "6. Overall sizes are measured from the projections; feature sizes",
        "   are the model parameters in the table.",
    ]
    for k, n in enumerate(notes):
        out.append(text(16, ny + 2 + k * 4.4, n, 3.0, weight="bold" if k == 0 else "normal"))

    tx = 140
    out.append(text(tx, ny + 2, "FEATURE PARAMETERS (from the model)", 3.0, weight="bold"))
    for k, p in enumerate(part["params"]):
        col, row = divmod(k, 7)
        v = params.get(p, "?")
        vs = fmt(v) if isinstance(v, float) else str(v)
        out.append(text(tx + col * 50, ny + 7 + row * 4.4, "%s = %s" % (p, vs), 2.8))

    return wrap_sheet(out, part["dwg"], rev)


def assembly_sheet(params, rev, date, sheet_count):
    shapes = {i: project_oblique(i) for i in range(8)}
    x0 = min(s.x0 for s in shapes.values())
    x1 = max(s.x1 for s in shapes.values())
    y0 = min(s.y0 for s in shapes.values())
    y1 = max(s.y1 for s in shapes.values())
    scale = min(250 / (x1 - x0), 175 / (y1 - y0), 1.0)
    ox, oy = 25.0, 25.0

    def to_sheet(x, y):
        return ox + (x - x0) * scale, oy + (y - y0) * scale

    out = [SHEET_DEFS]
    out += sheet_frame("LAN-100", "General assembly, exploded", rev,
                       "1:%.1f" % (1 / scale) if scale < 1 else "1:1", date, 1, sheet_count)
    for i in draw_order(params):
        s = shapes[i]
        px, py = to_sheet(s.x0, s.y0)
        out.append(place(s, px, py, scale, fill="#ffffff"))

    # balloons: item number = position in PARTS
    item_of = {0: 2, 2: 3, 3: 1, 5: 4, 6: 5, 7: 6}
    for i, (cx, cy, bx, by) in label_positions(shapes, item_of, to_sheet, 8).items():
        out.append(line(cx, cy, bx, by, 0.2))
        out.append('<circle cx="%.2f" cy="%.2f" r="0.7" fill="%s"/>' % (cx, cy, INK))
        out.append('<circle cx="%.2f" cy="%.2f" r="4" fill="#fff" stroke="%s" stroke-width="0.3"/>' % (bx, by, INK))
        out.append(text(bx, by + 1.3, str(item_of[i]), 3.6, "middle", "bold"))

    # parts list, right side
    px, py = 285, 22
    out.append(text(px, py, "PARTS LIST", 3.4, weight="bold"))
    py += 5
    out.append(text(px, py, "ITEM  QTY  PART", 2.8, weight="bold"))
    for k, p in enumerate(PARTS):
        py += 4.4
        # short title and a smaller face so the longest row stays inside the border
        out.append(text(px, py, "%-4d  %d    %s, %s, %s" % (k + 1, p["qty"], p["title"].split(" (")[0],
                                                         p["dwg"], p["material"]), 2.6))
    for name, qty, bom_id in bought_parts():
        py += 4.0
        out.append(text(px, py, "%s  %d    %s" % (bom_id, qty, name), 2.4))
    py += 5.5
    out.append(text(px, py, "Bought parts (B-xx, see hardware/BOM.md) are not drawn.", 2.6, style="italic"))

    notes = [
        "ASSEMBLY NOTES",
        "1. Slide each N20 into its end cap (3) from the inside; 2x M1.6 screws go in from the outside face.",
        "2. Wire motors, driver, ESP32, reader, batteries, fuse, switch; electronics go in the middle of the tube (2).",
        "3. Slide the tail collar (4) to the middle of the tube, tab toward the lead hole; lock with the set screw.",
        "4. Press the caps (3) into the tube. CA glue only after everything works.",
        "5. Press the wheels (1) onto the D-shafts.",
        "6. Lay the coil in one paddle half (6), leads out a side channel; epoxy the second half on top, pot both lead exits.",
        "7. Bolt the boom (5) into the collar clevis, 2x M3 x 16. Pin the paddle with the PEEK screw.",
        "8. Zip-tie the twisted coil leads along the boom and into the tube.",
        "Exploded view: parts moved along their assembly axes. Hinge sits %s mm behind the axle." % fmt(params.get("hinge_behind_axle", 0)),
    ]
    ny = SHEET_H - 10 - 44
    for k, n in enumerate(notes):
        out.append(text(16, ny + k * 4.2, n, 2.7, weight="bold" if k == 0 else "normal"))
    return wrap_sheet(out, "LAN-100", rev)


def part_centers(params):
    """Approximate world centre of each exploded part (matches placed(i, 1) in the model)."""
    p = params
    r = p["wheel_d"] / 2
    a = math.radians(p["tail_angle"])
    tdir = (-math.cos(a), 0.0, -math.sin(a))
    cap_y = p["tube_len"] / 2 + p["cap_flange"]
    wheel_y = cap_y + p["wheel_gap"]
    collar_ro = p["tube_od"] / 2 + p["fit"] + p["collar_wall"]
    boom_mid = collar_ro + 1 + p["boom_len"] / 2
    hinge_x = -p["hinge_behind_axle"]
    hinge_z = p["pivot_h"] if "pivot_h" in p else p["knuckle_d"] / 2 + 0.5
    return {
        0: (0, 0, r),
        1: (0, cap_y + 45 - 6, r), 2: (0, -cap_y - 45 + 6, r),
        3: (0, wheel_y + 90 + 14, r), 4: (0, -wheel_y - 90 - 14, r),
        5: (0, 0, r + 55),
        6: (tdir[0] * (boom_mid + 40), 0, r + tdir[2] * (boom_mid + 40)),
        7: (hinge_x - p["paddle_l"] / 2 + tdir[0] * 80, 0, hinge_z + tdir[2] * 80),
    }


def view_depth(pt):
    """Depth toward the viewer after the oblique rotation (bigger is nearer)."""
    x, y, z = pt
    c, s = math.cos(math.radians(SPIN)), math.sin(math.radians(SPIN))
    x, y = x * c - y * s, x * s + y * c
    c, s = math.cos(math.radians(TILT)), math.sin(math.radians(TILT))
    y, z = y * c - z * s, y * s + z * c
    return z


def draw_order(params):
    centers = part_centers(params)
    return sorted(range(8), key=lambda i: view_depth(centers[i]))


def label_positions(shapes, keys, to_xy, push):
    """Put each label outward from the figure centre, beyond the part's own outline."""
    fx = sum((shapes[i].x0 + shapes[i].x1) / 2 for i in shapes) / len(shapes)
    fy = sum((shapes[i].y0 + shapes[i].y1) / 2 for i in shapes) / len(shapes)
    out = {}
    for i in keys:
        s = shapes[i]
        mx, my = (s.x0 + s.x1) / 2, (s.y0 + s.y1) / 2
        dx, dy = mx - fx, my - fy
        n = math.hypot(dx, dy) or 1.0
        reach = max(s.w, s.h) / 2
        cx, cy = to_xy(mx, my)
        ex, ey = to_xy(mx + dx / n * reach, my + dy / n * reach)
        ex += dx / n * push
        ey += dy / n * push
        out[i] = (cx, cy, ex, ey)
    return out


def wrap_sheet(parts, dwg, rev):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %d %d" width="%dmm" height="%dmm" '
            'font-family="DejaVu Sans, Arial, Helvetica, sans-serif" data-drawing="%s" data-model-rev="%s">\n'
            '<!-- SPDX-License-Identifier: CERN-OHL-S-2.0 -->\n'
            '<rect width="%d" height="%d" fill="#ffffff"/>\n%s\n</svg>\n'
            % (SHEET_W, SHEET_H, SHEET_W, SHEET_H, dwg, rev, SHEET_W, SHEET_H, "\n".join(parts)))


# ---------------------------------------------------------------------------
# Plate: the exploded figure in the manner of an antique patent drawing
# ---------------------------------------------------------------------------
PLATE_HEAD = """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 216.0 300.0" width="216.0mm" height="300.0mm" font-family="'IM Fell English', 'Libre Caslon Text', Baskerville, 'Times New Roman', 'DejaVu Serif', serif" data-model-rev="{rev}">
<!-- SPDX-License-Identifier: CERN-OHL-S-2.0 -->
<!-- Generated by hardware/drawings/make_drawings.py from hardware/chipbot.scad. Do not edit by hand. -->
<defs>
<filter id="paper" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency="0.9" numOctaves="3" seed="4" result="n"/><feColorMatrix in="n" type="matrix" values="0 0 0 0 0.45  0 0 0 0 0.36  0 0 0 0 0.22  0 0 0 -0.55 0.34"/></filter>
<filter id="hand" x="-2%" y="-2%" width="104%" height="104%"><feTurbulence type="fractalNoise" baseFrequency="0.045" numOctaves="2" seed="11" result="t"/><feDisplacementMap in="SourceGraphic" in2="t" scale="1.1" xChannelSelector="R" yChannelSelector="G"/></filter>
<radialGradient id="age" cx="50%" cy="48%" r="75%"><stop offset="60%" stop-color="#f3e9d2"/><stop offset="100%" stop-color="#dcc9a2"/></radialGradient>
</defs>
<rect width="216.0" height="300.0" fill="url(#age)"/><rect width="216.0" height="300.0" filter="url(#paper)" opacity="0.5"/>
<rect x="9" y="9" width="198.0" height="282.0" fill="none" stroke="#231a12" stroke-width="0.45"/><rect x="10.6" y="10.6" width="194.8" height="278.8" fill="none" stroke="#231a12" stroke-width="0.14"/>
<g filter="url(#hand)">
"""


def plate(params, rev):
    shapes = {i: project_oblique(i) for i in range(8)}
    x0 = min(s.x0 for s in shapes.values())
    x1 = max(s.x1 for s in shapes.values())
    y0 = min(s.y0 for s in shapes.values())
    y1 = max(s.y1 for s in shapes.values())
    scale = min(170 / (x1 - x0), 170 / (y1 - y0))
    ox = 108 - (x1 - x0) * scale / 2
    oy = 62

    def to_plate(x, y):
        return ox + (x - x0) * scale, oy + (y - y0) * scale

    ink = "#231a12"
    out = [PLATE_HEAD.replace("{rev}", rev)]
    for i in draw_order(params):
        s = shapes[i]
        px, py = to_plate(s.x0, s.y0)
        out.append('<g transform="translate(%.3f %.3f) scale(%.4f) translate(%.3f %.3f)">'
                   '<path d="%s" fill="#f1e6cd" fill-rule="evenodd" stroke="%s" stroke-width="%.3f" '
                   'stroke-linejoin="round"/></g>'
                   % (px, py, scale, -s.x0, -s.y0, s.d, ink, 0.4 / scale))

    for i, (cx, cy, ex, ey) in label_positions(shapes, PLATE_NUMERALS, to_plate, 6).items():
        dx, dy = ex - cx, ey - cy
        qx, qy = (cx + ex) / 2 + dy * 0.15, (cy + ey) / 2 - dx * 0.15
        out.append('<path d="M%.2f %.2fQ%.2f %.2f %.2f %.2f" stroke="%s" stroke-width="0.2" fill="none"/>'
                   % (cx, cy, qx, qy, ex, ey, ink))
        anchor = "end" if dx < 0 else "start"
        tx = ex - 1.2 if dx < 0 else ex + 1.2
        out.append('<text x="%.2f" y="%.2f" font-size="5" font-style="italic" text-anchor="%s" fill="%s">%d</text>'
                   % (tx, ey + 1.6, anchor, ink, PLATE_NUMERALS[i]))

    fig_y = oy + (y1 - y0) * scale + 14
    out.append('<text x="108" y="%.1f" font-size="7" text-anchor="middle" font-style="italic" fill="%s">Fig. 1.</text>' % (fig_y, ink))
    out.append(
        '<text x="108" y="20" font-size="6.2" text-anchor="middle" letter-spacing="0.8" fill="{c}">LANTERN.</text>'
        '<text x="108" y="29" font-size="5.2" text-anchor="middle" letter-spacing="1.4" fill="{c}">ROADSIDE MICROCHIP ROVER.</text>'
        '<text x="16" y="38" font-size="3.6" fill="{c}">Plate I. The rover drawn apart along its axes.</text>'
        '<text x="200" y="38" font-size="3.6" text-anchor="end" fill="{c}">Drawn for model {r}.</text>'
        '<line x1="16" y1="40.5" x2="200" y2="40.5" stroke="{c}" stroke-width="0.3"/>'
        '<line x1="16" y1="41.5" x2="200" y2="41.5" stroke="{c}" stroke-width="0.12"/>'
        '<text x="108" y="287.6" font-size="2.9" text-anchor="middle" font-style="italic" fill="{c}">'
        'A decorative plate in the manner of an antique patent drawing. It is not a patent or a patent application.</text>'
        .format(c=ink, r=rev))
    out.append("</g>\n</svg>\n")
    return "\n".join(out)


# ---------------------------------------------------------------------------
def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--date", default=datetime.date.today().isoformat())
    ap.add_argument("--no-pdf", action="store_true")
    args = ap.parse_args()

    for tool in ("openscad",) + (() if args.no_pdf else ("rsvg-convert",)):
        if not shutil.which(tool):
            sys.exit("missing tool: %s" % tool)

    params, rev = read_params()
    os.makedirs(SHEET_DIR, exist_ok=True)
    count = len(PARTS) + 1
    files = []

    path = os.path.join(SHEET_DIR, "LAN-100.svg")
    write_text(path, assembly_sheet(params, rev, args.date, count))
    files.append(path)
    print("wrote", os.path.relpath(path, ROOT))

    for k, p in enumerate(PARTS):
        path = os.path.join(SHEET_DIR, p["dwg"] + ".svg")
        write_text(path, part_sheet(p, params, rev, args.date, k + 2, count))
        files.append(path)
        print("wrote", os.path.relpath(path, ROOT))

    write_text(PLATE_PATH, plate(params, rev))
    print("wrote", os.path.relpath(PLATE_PATH, ROOT))

    if not args.no_pdf:
        subprocess.run(["rsvg-convert", "-f", "pdf", "-o", PDF_PATH] + files, check=True)
        print("wrote", os.path.relpath(PDF_PATH, ROOT))


if __name__ == "__main__":
    main()
