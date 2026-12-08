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
- ChipBot v0.2 (model 0.2.0): works whichever way it lands. Symmetric tail with the boom in a collar clevis, two-face coil paddle printed as two identical halves, loose mud-tolerant hinge, closed paddle-tread wheels (ADR-0005).
- `assembly_flipped` view and test T-008: the paddle lies flat both as built and after a flip.
- Carry case and cleaning plan: washable IP65 hard case with closed-cell foam (BOM B-23, B-24), requirement FR-012.
- Materials requirement NFR-007 (bleach safe, never PLA), mud requirement NFR-008, bench tests B-006 (bleach soak) and B-007 (mud drive).
- `LICENSE.md` and `LICENSES/` with SPDX identifiers on source files.
- Verification test cases (field, firmware, security, inspection) in `docs/TEST_PLAN.md`, so every requirement traces to a defined test; unrun tests stay in the Coverage Gap Log.

### Changed

- Power plan moved from a 1S LiPo with a TP4056 charger to a 2S LiPo for motors and logic plus a separate 9 V supply for the reader, because the WL-134 needs 9 V and is sensitive to switching noise.
- The assembly sheet's parts list now comes from `hardware/bom.csv`.
- Hardware design files are now licensed CERN-OHL-S-2.0; software and documentation stay Apache-2.0.
- Hinge pin changed from a nylon screw to a PEEK screw (nylon degrades with bleach); boom bolts are now M3 x 16 for the clevis.
- Part `coil_paddle` replaced by `paddle_half` (print 2).
- Body parts are now ASA (sun, vehicle heat, bleach); TPU stays for the wheels; PETG only for bench prototypes.

### Fixed

### Removed

### Security
