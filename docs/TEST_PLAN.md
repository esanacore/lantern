# Test Plan

How Lantern is tested, what it targets, and where the gaps are. Update it whenever the strategy, targets, or known gaps change.

## Test Strategy

- **Unit tests (CAD)**: every printable part renders as a closed solid; derived tail geometry stays in bounds. `bash tests/test_cad.sh` (T-001 to T-003).
- **Integration tests (docs from CAD)**: the drawing set and plate carry the current `model_rev` and every part has a sheet. Same script (T-004, T-005).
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

## Coverage Gap Log

| Gap ID | Area / behavior | Risk | Related requirement | Status | TODO ref |
| --- | --- | --- | --- | --- | --- |
| GAP-001 | Field driving on grass, gravel, asphalt | med | FR-001 | Open | TODO Testing |
| GAP-002 | Toss survival | med | FR-002 | Open | TODO Testing |
| GAP-003 | Reader range and interference (bench) | high | FR-004, FR-006 | Open | TODO Testing |
| GAP-004 | Firmware and app behavior | high | FR-008, NFR-001 to NFR-003 | Open | TODO Features |
| GAP-005 | Physical fit of printed parts (tolerances never measured) | med | FR-001 | Open | TODO Testing |

## Requirement Coverage

See `docs/REQUIREMENTS_TRACEABILITY.md`.
