#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Render the bought-parts table and cost totals from hardware/bom.csv.

hardware/bom.csv is the single source for bought parts. This script writes
the table and totals into hardware/BOM.md between the GENERATED markers, so
the numbers in the document always match the CSV.

Usage (from the repository root):
    python3 scripts/bom_report.py          # rewrite the generated block
    python3 scripts/bom_report.py --check  # exit 1 if BOM.md is out of date
"""

import csv
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CSV_PATH = os.path.join(ROOT, "hardware", "bom.csv")
MD_PATH = os.path.join(ROOT, "hardware", "BOM.md")
START = "<!-- GENERATED:BOM START (scripts/bom_report.py) -->"
END = "<!-- GENERATED:BOM END -->"


COLUMNS = ["id", "category", "item", "part_number", "qty", "unit_usd",
           "price_status", "source", "checked", "notes"]
PRICE_STATUSES = ("verified", "estimate")


def load_rows(path=CSV_PATH):
    """Read and validate the CSV. Exits with a message on the first bad row,
    so a typo cannot quietly change the totals or break the table."""
    with open(path, newline="", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != COLUMNS:
            sys.exit("bom.csv: expected columns %s" % ",".join(COLUMNS))
        rows = list(reader)
    if not rows:
        sys.exit("bom.csv: no rows")
    seen = set()
    for n, r in enumerate(rows, start=2):
        where = "bom.csv line %d (%s)" % (n, r.get("id") or "no id")
        if None in r or None in r.values():
            sys.exit("%s: wrong number of fields" % where)
        if not re.fullmatch(r"B-\d{2,}", r["id"]):
            sys.exit("%s: id must look like B-01" % where)
        if r["id"] in seen:
            sys.exit("%s: duplicate id" % where)
        seen.add(r["id"])
        if r["price_status"] not in PRICE_STATUSES:
            sys.exit("%s: price_status must be one of %s" % (where, ", ".join(PRICE_STATUSES)))
        if not re.fullmatch(r"\d{4}-\d{2}-\d{2}", r["checked"]):
            sys.exit("%s: checked must be a YYYY-MM-DD date" % where)
        for k, v in r.items():
            if "|" in v or "\n" in v:
                sys.exit("%s: %s must not contain '|' or a line break" % (where, k))
        try:
            r["qty"] = int(r["qty"])
            r["unit_usd"] = float(r["unit_usd"])
        except ValueError:
            sys.exit("%s: qty must be a whole number and unit_usd a number" % where)
        if r["qty"] < 1 or r["unit_usd"] < 0:
            sys.exit("%s: qty must be at least 1 and unit_usd not negative" % where)
        r["ext_usd"] = r["qty"] * r["unit_usd"]
    missing = sorted(OPTIONAL_IDS - seen)
    if missing:
        sys.exit("bom.csv: optional ids not in the file: %s" % ", ".join(missing))
    return rows


def render(rows):
    """Build the markdown block: one table per category, then totals."""
    lines = [START, ""]
    categories = []
    for r in rows:
        if r["category"] not in categories:
            categories.append(r["category"])
    for cat in categories:
        lines += ["### " + cat, "",
                  "| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |",
                  "| --- | --- | --- | --- | --- | --- | --- | --- |"]
        for r in rows:
            if r["category"] != cat:
                continue
            lines.append("| %s | %s | %s | %d | $%.2f | $%.2f | %s, %s | %s |" % (
                r["id"], r["item"], r["part_number"], r["qty"], r["unit_usd"],
                r["ext_usd"], r["price_status"], r["checked"], r["notes"]))
        lines.append("")

    verified = sum(r["ext_usd"] for r in rows if r["price_status"] == "verified")
    estimate = sum(r["ext_usd"] for r in rows if r["price_status"] != "verified")
    optional = sum(r["ext_usd"] for r in rows if r["id"] in OPTIONAL_IDS)
    lines += ["### Totals", "",
              "| | USD |", "| --- | --- |",
              "| Verified prices | $%.2f |" % verified,
              "| Estimated prices | $%.2f |" % estimate,
              "| **All lines** | **$%.2f** |" % (verified + estimate),
              "| Of which optional (%s) | $%.2f |" % (", ".join(sorted(OPTIONAL_IDS)), optional),
              "", "Shipping and tax are not included.", "", END]
    return "\n".join(lines)


# Lines you can skip if you already own them, are only bench testing, or
# are not carrying the robot in a vehicle yet.
OPTIONAL_IDS = {"B-03", "B-10", "B-11", "B-23", "B-24"}


def main():
    check = "--check" in sys.argv
    block = render(load_rows())
    with open(MD_PATH, encoding="utf-8", newline="") as f:
        md = f.read()
    if START not in md or END not in md:
        sys.exit("BOM.md is missing the GENERATED markers")
    head, rest = md.split(START, 1)
    _, tail = rest.split(END, 1)
    new = head + block + tail
    if check:
        if new != md:
            print("hardware/BOM.md is out of date; run python3 scripts/bom_report.py")
            sys.exit(1)
        print("hardware/BOM.md matches hardware/bom.csv")
        return
    with open(MD_PATH, "w", encoding="utf-8", newline="") as f:
        f.write(new)
    print("updated hardware/BOM.md")


if __name__ == "__main__":
    main()
