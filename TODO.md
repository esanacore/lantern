# TODO

Living roadmap for Lantern.

## Features

- [ ] Firmware v0: ESP32 drives both N20s from a phone over Wi-Fi or ESP-NOW, motor stop on link loss (FR-001, NFR-001, NFR-003)
- [ ] Firmware: read the WL-134 over UART and send the chip number to the phone (FR-004, FR-008)
- [ ] Firmware: sweep routine that reverses onto the animal, stops motors, reads, repeats (FR-007)
- [ ] Phone UI: drive controls and chip number display (FR-008)
- [ ] Camera feed for driving and visual ID (FR-009)
- [ ] Registry lookup from the chip number (FR-010)
- [ ] Firmware: detect which way up the robot is (IMU) so "forward" stays intuitive after a flip (ADR-0005)
- [ ] CAD v0.3: end cap gaskets so the body can be rinsed, and a seal for the coil lead hole
- [ ] CAD v0.3: a reachable spot for the power switch and a charge port; the cap aux hole is behind the closed wheel (review 2026-12-07)
- [ ] CAD v0.3: make the electronics fit. The 2S pack and a 9 V battery do not both fit the 47.2 mm x 130 mm tube; decide the reader supply (D-3), then resize the tube (R-14, GAP-009)
- [ ] CAD v0.3: wheel hub that does not rely on 5 mm of shaft in TPU (rigid insert or metal hub, outboard support), if first prints slip or wobble (R-13)
- [ ] CAD v0.3: key or flat so the tail collar cannot turn on the tube (R-15)
- [ ] CAD: domed outer wheel faces and a hinge stop, if the toss test shows it resting on end or with the paddle folded under (R-12)
- [ ] Firmware: low-battery stop from the pack sense divider, about 3.3 V per cell (R-7)
- [ ] Any camera mounts on the tail collar, looking along the tail, so it still works after a flip
- [ ] CAD v0.3: mounts inside the tube for the 2S pack, 9 V battery, buck, DRV8833, ESP32, reader board (project plan, Phase 2)
- [ ] CAD v0.3: resize the paddle and coil groove after decision D-2
- [ ] Officer UI: failed read says "no ISO chip found", never "no chip" (FR-011)
- [ ] Evaluate a multi-frequency (125 and 134.2 kHz) reader module (decision D-4)
- [ ] Lighter wheels (less infill, or a hollow core) if the toss test says the robot is too heavy

## Technical Debt

- [ ] Fits and tolerances are model values only; tune `fit` and `shaft_fit` after first prints
- [ ] Coil groove size assumes a 60 mm coil; measure the real WL-134 coil and update `coil_od`
- [ ] Measure the real WL-134 board and 2S pack and add an electronics fit check to the model and tests (GAP-009)
- [ ] Wheel lug ends and the boom knuckle need print supports; chamfer them if that is annoying in TPU and ASA
- [ ] The part list is repeated in five files (T-010 keeps them in step); read it from one place
- [ ] README images in `docs/images/` are hand-rendered; add a script so they regenerate with the drawings
- [ ] No weather sealing on the body tube or caps

## Refactoring

- [ ] Drawing generator: move part metadata (titles, materials) into the model or a data file so it cannot drift from the parts list

## Testing

- [ ] Run the next hands-on device test as a guided manual trial (`constitution/TESTING.md`, "Guided Manual Trials", new in constitution 1.58.0): simulated device first where there is one, one step at a time, with a saved record the agent checks against each Pass. Start from `constitution/templates/docs/MANUAL_TRIAL.md`, and keep the raw record in a git-ignored folder.
- [ ] Bench tests B-001 to B-005: reader range in air, through tissue, with motors running, per 9 V supply, per coil size (GAP-003)
- [ ] Firmware unit tests for the reader frame parser and the link-loss failsafe (project plan, Phase 3)
- [ ] Print and fit-check every part, record results (GAP-005)
- [ ] Toss test, 10 tosses onto grass, including flip recovery and a note of every resting pose (GAP-002, GAP-010, FR-003)
- [ ] Tests for `make_drawings.py` helpers and a CI run of `build_stl.ps1` (GAP-011)
- [ ] Bleach soak B-006 and mud drive B-007 (GAP-008)
- [ ] Carry case fit and wash check (GAP-007, FR-012)
- [ ] Field drive test on grass, gravel, asphalt (GAP-001)

## Documentation

- [ ] Cleaning and disinfection procedure for robot and case in docs/OPERATIONS.md, after B-006 passes
- [ ] Agency use policy template (shoulder only, officer position)
- [ ] Replace estimated BOM prices with checked ones when ordering (hardware/bom.csv price_status)
- [ ] Bench test write-up with photos once run

## Nice-to-Have

- [ ] Build the long-wand-on-a-pole baseline and time it against the rover (decision D-1)
- [ ] Bigger custom-wound coil for more range, if the bench test says it helps
