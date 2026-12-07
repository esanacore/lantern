#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Print the solid volume and mass of each printed part from build/stl/.

Run scripts/build_stl.sh first. Mass is for a solid part (100% infill), so
it is an upper bound. Body parts printed with 4 walls and 30% infill are
usually 50 to 70% of it; the closed TPU wheels at 3 walls and 10 to 15%
infill are closer to 30 to 40%.

Usage:  python3 scripts/part_mass.py
"""

import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STL_DIR = os.path.join(ROOT, "build", "stl")

# part: (material, density g/cm3, quantity per robot)
PARTS = {
    "wheel": ("TPU 95A", 1.21, 2),
    "body_tube": ("PETG", 1.27, 1),
    "end_cap": ("PETG", 1.27, 2),
    "tail_collar": ("PETG", 1.27, 1),
    "tail_boom": ("PETG", 1.27, 1),
    "paddle_half": ("PETG", 1.27, 2),
}


def stl_volume_mm3(path):
    """Volume of a closed ASCII STL by summing signed tetrahedra."""
    text = open(path).read()
    v = [tuple(map(float, m)) for m in re.findall(r"vertex\s+(\S+)\s+(\S+)\s+(\S+)", text)]
    vol = 0.0
    for i in range(0, len(v) - 2, 3):
        a, b, c = v[i], v[i + 1], v[i + 2]
        vol += (a[0] * (b[1] * c[2] - b[2] * c[1])
                - a[1] * (b[0] * c[2] - b[2] * c[0])
                + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6.0
    return abs(vol)


def main():
    totals = {}
    print("%-12s %-8s %4s %10s %12s" % ("part", "material", "qty", "cm3 each", "g solid all"))
    for name, (mat, dens, qty) in PARTS.items():
        path = os.path.join(STL_DIR, name + ".stl")
        if not os.path.exists(path):
            sys.exit("missing %s; run scripts/build_stl.sh first" % path)
        cm3 = stl_volume_mm3(path) / 1000.0
        grams = cm3 * dens * qty
        totals[mat] = totals.get(mat, 0.0) + grams
        print("%-12s %-8s %4d %10.1f %12.1f" % (name, mat, qty, cm3, grams))
    for mat, g in totals.items():
        print("total %s: %.0f g solid (upper bound)" % (mat, g))


if __name__ == "__main__":
    main()
