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
- Project plan (`docs/PROJECT_PLAN.md`): phases with exit gates, decision points D-1 to D-5, risk register, budget.
- `scripts/bom_report.py` and `scripts/part_mass.py`; CAD tests T-006 and T-007 keep the BOM and the assembly parts list in sync.
- Requirement FR-011: a failed read says "no ISO chip found", never "no chip".
- ChipBot v0.2 (model 0.2.0): works whichever way it lands. Symmetric tail with the boom in a collar clevis, two-face coil paddle printed as two identical halves, loose mud-tolerant hinge, closed paddle-tread wheels (ADR-0005).
- `assembly_flipped` view and test T-008: the paddle lies flat both as built and after a flip.
- Carry case and cleaning plan: washable IP65 hard case with closed-cell foam (BOM B-23, B-24), requirement FR-012.
- Materials requirement NFR-007 (bleach safe, never PLA), mud requirement NFR-008, bench tests B-006 (bleach soak) and B-007 (mud drive).
- `LICENSE.md` and `LICENSES/` with SPDX identifiers on source files.
- Verification test cases (field, firmware, security, inspection) in `docs/TEST_PLAN.md`, so every requirement traces to a defined test; unrun tests stay in the Coverage Gap Log.
- Tests T-009 (closed paddle faces), T-010 (one part list everywhere), T-011 (wheel to cap fit), and T-012, a negative suite (`tests/test_negative.sh`) that proves each check fails on a broken copy. `tests/test_cad.sh --only` runs a subset.
- Torque check for the swing-over in ADR-0005, and risks R-12 to R-15 (resting on end, wheel hub and shaft loads, electronics fit, collar slip).

### Added (visuals)

- Rendered images of ChipBot from the CAD model: a hero shot, a turntable GIF, both resting poses side by side, a labeled exploded view, and a parts gallery (`docs/images/`).
- `scripts/render/render_images.mjs`: OpenSCAD exports the meshes, three.js renders them in headless Chromium with soft shadows, and Pillow and FFmpeg compose the captions and GIF. Test T-013 fails if the renders fall behind the model revision.
- `demo.html` embeds its renders as data URIs (`scripts/render/inline_demo.py`), so it works when downloaded on its own; T-013 checks they are current.
- Redesigned demo page: hero render, the real side render driving in the simulation, a phone panel, reader field animation, and light and dark themes.

### Changed

- Power plan moved from a 1S LiPo with a TP4056 charger to a 2S LiPo for motors and logic plus a separate 9 V supply for the reader, because the WL-134 needs 9 V and is sensitive to switching noise.
- The assembly sheet's parts list now comes from `hardware/bom.csv`.
- Hardware design files are now licensed CERN-OHL-S-2.0; software and documentation stay Apache-2.0.
- Hinge pin changed from a nylon screw to a PEEK screw (nylon degrades with bleach); boom bolts are now M3 x 16 for the clevis.
- Part `coil_paddle` replaced by `paddle_half` (print 2).
- Body parts are now ASA (sun, vehicle heat, bleach); TPU stays for the wheels; PETG only for bench prototypes.

### Fixed

- Model 0.2.1: the paddle's coil lead channels cut clean through both contact faces at the front ramp. They now taper and leave through the front edge, so the faces are closed (NFR-004).
- Model 0.2.1: the wheel sat 1.2 mm from the cap, closer than the M1.6 screw heads that hold the motor are tall. The hub face now has a 1.2 mm relief pocket; shaft engagement is about 5 mm.
- Wheel print orientation is now hub face up, and the docs say where supports are needed (wheel lug ends, boom knuckle).
- BOM: added an inline fuse, a pack connector, a 9 V snap, and battery sense resistors; the power switch is now DPDT so it turns off both batteries. Total is about USD 342.
- Docs no longer claim the cap aux hole holds a switch or charge port (the closed wheel covers it) or that the electronics fit the tube (the two batteries do not). Both are open TODO items.
- Stale v0.1 numbers: the hinge is about 108 mm behind the axle and the coil about 154 mm, not 90 and 140.
- `scripts/bom_report.py` rejects malformed rows (duplicate id, unknown price status, a `|` in a field) and reads and writes UTF-8 on every platform.
- `tests/test_cad.sh`: T-007 parses the CSV properly, numeric checks no longer pass on a missing value, and T-002 really checks ground clearance and hinge height.
- The assembly sheet's parts list no longer runs off the sheet; the drawing generator cleans up its temp files.

### Removed

### Security
