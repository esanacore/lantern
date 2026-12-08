# Test Plan

How Lantern is tested, what it targets, and where the gaps are. Update it whenever the strategy, targets, or known gaps change.

## Test Strategy

- **Unit tests (CAD)**: every printable part renders as a closed solid; derived tail and body geometry stays in bounds; the paddle's contact faces are closed; the wheel clears the motor screws. `bash tests/test_cad.sh` (T-001 to T-003, T-009, T-011).
- **Integration tests (docs from CAD and BOM)**: the drawing set and plate carry the current `model_rev`, every part has a sheet, BOM.md matches bom.csv, and the assembly parts list carries every bought part. Same script (T-004 to T-007, and T-010 for the part list).
- **Render freshness**: the README and demo images carry the model revision they were rendered from, and every listed image exists (T-013).
- **Pose tests (CAD)**: the paddle lies flat both as built and after a flip (T-008, ADR-0005). This checks the resting pose only, not whether the tail really swings over.
- **Negative cases**: `tests/test_negative.sh` breaks a copy of the repository one way at a time (wrong revision, missing sheet, bad BOM row, lead channel through the face, and so on) and confirms the matching check fails. The full suite runs it as T-012. Any new or changed check gets a negative case here.
- **Bench tests (manual, hardware)**: reader range and interference, listed below. Results are recorded here.
- **End-to-end tests**: drive to a stand-in animal and read a chip. Not possible until firmware exists.

## How to Run Tests

- Full suite: `bash tests/test_cad.sh`
- With coverage: not applicable yet (no firmware or app code)
- A single test or subset: `bash tests/test_cad.sh --only T-004,T-006` (skips the negative cases); `bash tests/test_negative.sh` for the negative cases alone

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

## Verification Test Cases

Every requirement traces to at least one test case. Automated CAD tests are `T-0xx` (in `tests/test_cad.sh`) and bench tests are `B-0xx` (above). The rest are defined here so each requirement has a written procedure and pass criterion before the hardware or firmware exists. "Not run" means the case is defined and waiting; the Coverage Gap Log below tracks what has not been executed.

| ID | Verifies | Method | Procedure | Pass when | Result |
| --- | --- | --- | --- | --- | --- |
| F-001 | FR-001-AC-1 | Field | Drive forward, reverse, and turn on grass, gravel, and asphalt, 10 m each | Holds walking pace (about 1 m/s) on each surface and turns in place | not run |
| F-002 | FR-002-AC-1, FR-003-AC-2 | Field | 10 underhand tosses of about 3 m onto grass; after each, note how it came to rest (tail behind, tail in front, on end, paddle folded under), then drive (flipping over if needed) and read a test chip in a bag. Check the wheels, shafts, and collar position after each toss | No cracked parts, no loose wheel, no bent shaft; drives and reads after all 10; every resting pose recovered without a hand | not run |
| FW-001 | FR-007 | Bench, firmware | Sweep routine over a test chip in a bag; log motor PWM and reader activity | Motors at zero whenever the reader is listening; chip read within 3 sweeps | not run |
| FW-002 | FR-008 | Bench, firmware | Read each of the 10 test chips | Phone shows the same 15-digit number as a reference scanner, every time | not run |
| FW-003 | FR-009 | Bench | Stream the camera to the phone at 10 m line of sight | At least 10 fps, under 500 ms delay | not run |
| FW-004 | FR-010 | Bench | Tap the lookup link after a read | Opens the universal registry lookup with the number filled in | not run |
| FW-005 | FR-011-AC-1 | Bench, firmware | Sweep with no chip present; also search the UI strings | Shows "no ISO chip found"; the phrases "no chip" and "not a pet" appear nowhere | not run |
| FW-006 | NFR-003 | Bench, firmware | Drive, then cut the Wi-Fi link (power off the phone radio) | Motors stop within 1 s, measured on video or a log | not run |
| SEC-001 | NFR-001-AC-1 | Bench, security | Send drive commands from an unpaired device | Every command ignored; robot does not move | not run |
| SEC-002 | NFR-002 | Review and inspection | Review the firmware data model; dump flash after 10 reads | No owner names, phones, or addresses stored, only chip numbers if anything | not run |
| I-001 | FR-012-AC-1 | Inspection | Fit the robot in the case; wash case and foam with dilute bleach, rinse, dry | Robot fits with the lid closed; no fabric; no damage after washing | not run |
| I-002 | NFR-004-AC-2 | Inspection | Check a printed, bonded paddle | Contact faces are closed (no holes, grooves, or seams open to the face); both lead exits on the front edge are filled with epoxy | not run |
| I-003 | NFR-007-AC-1 | Inspection | Check the material note on every drawing sheet | Every printed part is ASA or TPU (PETG only on bench prototypes); no PLA | not run |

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
| 2026-12-07 | Model 0.2.1: 6 of 6 parts, T-001 to T-012, 25 negative cases, 28 BOM lines | Review: closed paddle faces (T-009), part list (T-010), wheel to cap fit (T-011), negative suite (T-012) |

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
| GAP-009 | Nothing checks that the electronics fit inside the tube (they do not in v0.2) | high | FR-001 | Open | TODO Features |
| GAP-010 | Self-righting is argued on paper only (ADR-0005 torque check); resting on end or with the paddle folded under is untested | med | FR-003 | Open | TODO Testing |
| GAP-011 | `make_drawings.py` and the PowerShell build script have no automated tests beyond the sheets they produce | low | NFR-005 | Open | TODO Testing |

## Requirement Coverage

See `docs/REQUIREMENTS_TRACEABILITY.md`.
