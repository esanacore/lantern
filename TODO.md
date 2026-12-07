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
- [ ] CAD v0.3: end cap gaskets so the body can be rinsed, and a charge port in a cap
- [ ] Any camera mounts on the tail collar, looking along the tail, so it still works after a flip
- [ ] CAD v0.3: mounts inside the tube for the 2S pack, 9 V battery, buck, DRV8833, ESP32, reader board (project plan, Phase 2)
- [ ] CAD v0.3: resize the paddle and coil groove after decision D-2
- [ ] Officer UI: failed read says "no ISO chip found", never "no chip" (FR-011)
- [ ] Evaluate a multi-frequency (125 and 134.2 kHz) reader module (decision D-4)
- [ ] Lighter wheel spokes if the toss test says the robot is too heavy

## Technical Debt

- [ ] Fits and tolerances are model values only; tune `fit` and `shaft_fit` after first prints
- [ ] Coil groove size assumes a 60 mm coil; measure the real WL-134 coil and update `coil_od`
- [ ] No weather sealing on the body tube or caps

## Refactoring

- [ ] Drawing generator: move part metadata (titles, materials) into the model or a data file so it cannot drift from the parts list

## Testing

- [ ] Bench tests B-001 to B-005: reader range in air, through tissue, with motors running, per 9 V supply, per coil size (GAP-003)
- [ ] Firmware unit tests for the reader frame parser and the link-loss failsafe (project plan, Phase 3)
- [ ] Print and fit-check every part, record results (GAP-005)
- [ ] Toss test, 10 tosses onto grass, including flip recovery (GAP-002, FR-003)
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
