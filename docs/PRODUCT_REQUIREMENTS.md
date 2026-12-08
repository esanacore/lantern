# Product Requirements

This document translates product intent into concrete implementation requirements. The mapping from requirement to verifying test is in `docs/REQUIREMENTS_TRACEABILITY.md`.

## Requirement Levels

- `MUST`: Required for the current release or MVP.
- `SHOULD`: Important, but can be deferred if needed.
- `COULD`: Useful future enhancement.
- `WON'T`: Explicitly out of scope for the current release or MVP.

## Requirement Identifiers

- Functional requirements use the prefix `FR-`, non-functional `NFR-`.
- Acceptance criteria carry sub-identifiers (for example, `FR-001-AC-1`).
- IDs are stable and never reused.

## Product Summary

Lantern lets an animal control officer find out whether an animal on the road shoulder carries a pet microchip, without walking up to it in traffic. The officer throws or sets down a small rover, drives it to the animal, and the rover sweeps a reader coil across the body. The chip number appears on the officer's phone so the owner can be found through a registry.

Target users: animal control officers and shelter staff. Current release goal (v0.1): a printable, testable hardware prototype and a bench-tested reader.

## Functional Requirements

### Mobility

**FR-001** `MUST` drive to an animal on a road shoulder under remote control.

- Acceptance criteria:
  - `FR-001-AC-1`: the rover drives forward, reverses, and turns on grass, gravel, and asphalt at walking pace.
  - `FR-001-AC-2`: the model's wheels hold the body at least 10 mm off the ground, and they clear the motor screw heads (checked in CAD).

**FR-002** `SHOULD` survive being tossed underhand about 3 m onto grass.

- Acceptance criteria:
  - `FR-002-AC-1`: after 10 tosses, no part is cracked and it still drives.

**FR-003** `SHOULD` work whichever way it lands.

- Level: `SHOULD`
- Acceptance criteria:
  - `FR-003-AC-1`: the paddle lies flat on the ground both as built and after the robot flips (checked in CAD).
  - `FR-003-AC-2`: after landing tail up, driving swings the tail over and the robot reads a test chip.

### Chip reading

**FR-004** `MUST` read an ISO 11784/11785 FDX-B 134.2 kHz microchip and report its 15-digit number.

- Acceptance criteria:
  - `FR-004-AC-1`: the reader returns the correct number for every test chip in a 10-chip set.

**FR-005** `MUST` hold the reader coil flat against the animal, far from the motors.

- Acceptance criteria:
  - `FR-005-AC-1`: with the rover level, the paddle hinge sits within 10 mm of the ground and the paddle clears the wheels (checked in CAD).
  - `FR-005-AC-2`: the paddle hinge is at least 80 mm behind the axle (placeholder floor until the bench test sets one).

**FR-006** `MUST` read a chip through tissue at the paddle's working distance.

- Acceptance criteria:
  - `FR-006-AC-1`: the bench test reads a test chip through a water bag or meat with the coil in a printed paddle, motors running; the distance is recorded.

**FR-007** `SHOULD` sweep the paddle across the animal automatically and stop the motors during each read.

### Transport

**FR-012** `MUST` travel in a washable hard case in the vehicle.

- Level: `MUST`
- Acceptance criteria:
  - `FR-012-AC-1`: the robot fits a hard case with a closed-cell foam insert and no fabric; the case and insert survive a bleach wash.

### Officer interface

**FR-008** `MUST` show the chip number on the officer's phone.

**FR-009** `SHOULD` show a live camera view so the officer can drive and identify the animal.

**FR-010** `COULD` look the chip up through a universal registry lookup and show the result.

**FR-011** `MUST` report a failed read as "no ISO chip found", never as "no chip" or "not a pet".

- Level: `MUST`
- Rationale: the v0.1 reader reads ISO FDX-B only; some US pets carry 125 kHz chips (project plan, risk R-2).
- Acceptance criteria:
  - `FR-011-AC-1`: the officer interface shows that wording after a sweep with no read.

## Non-Functional Requirements

### Security and privacy

**NFR-001** `MUST` keep the robot's control link private to the officer's device.

- Acceptance criteria:
  - `NFR-001-AC-1`: the rover only accepts commands from a paired device.

**NFR-002** `MUST` not store owner data on the robot.

### Reliability

**NFR-003** `MUST` stop the motors if the control link drops for more than 1 second.

### Hygiene and materials

**NFR-004** `MUST` have a cleanable paddle with no open crevices on the contact face.

- Acceptance criteria:
  - `NFR-004-AC-1`: the coil lead channels leave through the paddle's front edge and never break through a contact face (checked in CAD).
  - `NFR-004-AC-2`: a printed, bonded paddle has closed contact faces and filled lead exits (inspection).

**NFR-007** `MUST` use only materials that survive repeated cleaning with the disinfectants agencies use (dilute bleach, quaternary ammonium, accelerated hydrogen peroxide), and never PLA.

- Level: `MUST`
- Acceptance criteria:
  - `NFR-007-AC-1`: every printed part for field use is ASA or TPU (or a tougher engineering material) per the drawing set; PETG only for bench prototypes.
  - `NFR-007-AC-2`: bench test B-006 coupons show no cracking, softening, or loss of bond after a week in each disinfectant.

### Environment

**NFR-008** `MUST` keep working on wet, muddy ground.

- Level: `MUST`
- Acceptance criteria:
  - `NFR-008-AC-1`: drives 5 m and back on wet mud, and the hinge still swings freely afterward (bench test B-007).

### Testability

**NFR-005** `MUST` have automated checks that every printable part renders as a closed solid and that the drawings match the model revision.

- Acceptance criteria:
  - `NFR-005-AC-1`: `bash tests/test_cad.sh` passes in CI.

### Maintainability

**NFR-006** `MUST` keep all geometry in one parametric source, with drawings generated from it.

## Explicit Non-Goals

- `WON'T` fly (see ADR-0002).
- `WON'T` operate in live traffic lanes.
- `WON'T` identify species or breed automatically in v0.1.

## Acceptance Criteria Summary

- [ ] All `MUST` requirements have verifying tests and are marked `Verified` in `docs/REQUIREMENTS_TRACEABILITY.md`.
- [ ] Bench test results recorded in `docs/TEST_PLAN.md`.

## Traceability

See `docs/REQUIREMENTS_TRACEABILITY.md`.
