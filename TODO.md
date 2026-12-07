# TODO

Living roadmap for Lantern.

## Features

- [ ] Firmware v0: ESP32 drives both N20s from a phone over Wi-Fi or ESP-NOW, motor stop on link loss (FR-001, NFR-001, NFR-003)
- [ ] Firmware: read the WL-134 over UART and send the chip number to the phone (FR-004, FR-008)
- [ ] Firmware: sweep routine that reverses onto the animal, stops motors, reads, repeats (FR-007)
- [ ] Phone UI: drive controls and chip number display (FR-008)
- [ ] Camera feed for driving and visual ID (FR-009)
- [ ] Registry lookup from the chip number (FR-010)
- [ ] Self-righting: tail or firmware routine for landing upside down (FR-003)
- [ ] Mount for the electronics inside the body tube

## Technical Debt

- [ ] Fits and tolerances are model values only; tune `fit` and `shaft_fit` after first prints
- [ ] Coil groove size assumes a 60 mm coil; measure the real WL-134 coil and update `coil_od`
- [ ] No weather sealing on the body tube or caps

## Refactoring

- [ ] Drawing generator: move part metadata (titles, materials) into the model or a data file so it cannot drift from the parts list

## Testing

- [ ] Bench tests B-001 to B-003: reader range in air, through tissue, and with motors running (GAP-003)
- [ ] Print and fit-check every part, record results (GAP-005)
- [ ] Toss test, 10 tosses onto grass (GAP-002)
- [ ] Field drive test on grass, gravel, asphalt (GAP-001)

## Documentation

- [ ] Paddle cleaning and disinfection procedure
- [ ] Agency use policy template (shoulder only, officer position)
- [ ] Bench test write-up with photos once run

## Nice-to-Have

- [ ] Compare against a reader on an extension pole as the baseline (ADR-0002)
- [ ] Bigger custom-wound coil for more range, if the bench test says it helps
