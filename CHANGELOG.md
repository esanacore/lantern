# Changelog

All notable user-facing changes to this project are documented in this file.

This project follows semantic versioning.

## Unreleased

### Added

- ChipBot v0.1 parametric OpenSCAD model: wheels, body tube, end caps, tail collar, tail boom, hinged coil paddle (`hardware/chipbot.scad`).
- STL build scripts for bash and PowerShell.
- Drawing set (assembly plus one sheet per part, SVG and PDF) and plate, generated from the model.
- CAD test suite (`tests/test_cad.sh`).
- Product requirements, traceability matrix, test plan, and ADRs 0002 to 0004.
- Eric's Engineering Constitution as the `constitution/` submodule.
- Bill of materials: `hardware/bom.csv` as the source, `hardware/BOM.md` generated from it with prices, totals, power plan, mass estimate, and gotchas.
- Project plan (`docs/PROJECT_PLAN.md`): phases with exit gates, decision points D-1 to D-5, risk register R-1 to R-9, budget.
- `scripts/bom_report.py` and `scripts/part_mass.py`; CAD tests T-006 and T-007 keep the BOM and the assembly parts list in sync.
- Requirement FR-011: a failed read says "no ISO chip found", never "no chip".

### Changed

- Power plan moved from a 1S LiPo with a TP4056 charger to a 2S LiPo for motors and logic plus a separate 9 V supply for the reader, because the WL-134 needs 9 V and is sensitive to switching noise.
- The assembly sheet's parts list now comes from `hardware/bom.csv`.

### Fixed

### Removed

### Security
