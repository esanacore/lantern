# Test Plan

How Lantern is tested, what it targets, and where the gaps are. Update it whenever the strategy, targets, or known gaps change.

## Test Strategy

- **Unit tests (CAD)**: every printable part renders as a closed solid; derived tail geometry stays in bounds. `bash tests/test_cad.sh` (T-001 to T-003).
- **Integration tests (docs from CAD and BOM)**: the drawing set and plate carry the current `model_rev`, every part has a sheet, BOM.md matches bom.csv, and the assembly parts list carries every bought part. Same script (T-004 to T-007).
- **Pose tests (CAD)**: the paddle lies flat both as built and after a flip (T-008, ADR-0005).
- **Bench tests (manual, hardware)**: reader range and interference, listed below. Results are recorded here.
- **End-to-end tests**: drive to a stand-in animal and read a chip. Not possible until firmware exists.

## How to Run Tests

- Full suite: `bash tests/test_cad.sh`
- With coverage: not applicable yet (no firmware or app code)
- A single test or subset: `openscad -o /tmp/x.stl -D 'part="wheel"' hardware/chipbot.scad` for one part

## Bench Tests

| ID | What | Setup | Pass when | Result |
| --- | --- | --- | --- | --- |
| B-001 | Read FDX-B test chips in free air | WL-134 on ESP32, stock coil | correct number for all 10 chips; record max distance | not run |
| B-002 | Read through tissue | chip behind a water bag or raw meat | record max distance | not run |
| B-003 | Coil in printed paddle, motor running | N20 running at the robot's real spacing | record distance, compare with motors off | not run |
| B-004 | Reader supply options | alkaline 9 V vs USB-C Li-ion 9 V vs filtered boost from 2S | record distance on each; feeds decision D-3 | not run |
| B-005 | Coil size | stock antenna vs 60 mm coil, both through tissue | record distance on each; feeds decision D-2 | not run |
| B-006 | Bleach soak | printed ASA, PETG, and TPU coupons, a PEEK screw, a bonded epoxy joint, a case foam sample; one week each in dilute bleach, a quaternary ammonium disinfectant, and accelerated hydrogen peroxide (the common shelter and animal control disinfectants) | no cracking, softening, swelling, or bond failure | not run |
| B-007 | Mud drive | wet mud after rain; drive 5 m out and back, flip it and repeat | no bogging down; hinge still swings freely; reads a chip after | not run |

## Coverage Targets

| Scope | Metric | Floor |
| --- | --- | --- |
| Printable parts | Parts with a render check | 100% |
| Made parts | Parts with a drawing sheet | 100% |
| Firmware (when it exists) | Line | 80% |

## Continuous Coverage Evaluation

| Date | Overall coverage | Notes |
| --- | --- | --- |
| 2026-12-07 | 6 of 6 parts render-checked, 6 of 6 drawn | Baseline, CAD only |
| 2026-12-07 | Same, plus BOM consistency (22 lines) | BOM checks added |
| 2026-12-07 | Model 0.2.0: 6 of 6 parts, paddle flat both ways (T-008), 24 BOM lines | Symmetric tail |

## Coverage Gap Log

| Gap ID | Area / behavior | Risk | Related requirement | Status | TODO ref |
| --- | --- | --- | --- | --- | --- |
| GAP-001 | Field driving on grass, gravel, asphalt | med | FR-001 | Open | TODO Testing |
| GAP-002 | Toss survival | med | FR-002 | Open | TODO Testing |
| GAP-003 | Reader range and interference (bench), B-001 to B-005 | high | FR-004, FR-006 | Open | TODO Testing |
| GAP-004 | Firmware and app behavior | high | FR-008, NFR-001 to NFR-003 | Open | TODO Features |
| GAP-005 | Physical fit of printed parts (tolerances never measured) | med | FR-001 | Open | TODO Testing |
| GAP-006 | Wording for a failed read (no ISO chip vs no chip) | high | FR-011 | Open | TODO Features |
| GAP-007 | Carry case fit and wash | low | FR-012 | Open | TODO Testing |
| GAP-008 | Bleach soak and mud drive | med | NFR-007, NFR-008 | Open | TODO Testing |

## Requirement Coverage

See `docs/REQUIREMENTS_TRACEABILITY.md`.
