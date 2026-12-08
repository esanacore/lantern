# Requirements Traceability Matrix

Links each requirement in `docs/PRODUCT_REQUIREMENTS.md` to the tests that verify it. Update it in the same change that adds, modifies, or verifies a requirement. Test IDs `T-0xx` are automated (`tests/test_cad.sh`; T-006 and T-007 guard the BOM and are not tied to a requirement); `B-0xx` bench tests and the `F-`, `FW-`, `SEC-`, and `I-` cases are defined in `docs/TEST_PLAN.md`. The Verifying Tests column names the test case that verifies each requirement; the Status column says whether it has passed yet. A requirement is only `Verified` once its tests have run and passed. Unrun tests are tracked in the Coverage Gap Log in `docs/TEST_PLAN.md`.

## Functional Requirements

| Requirement ID | Level | Description | Acceptance Criteria | Verifying Tests | Status |
| --- | --- | --- | --- | --- | --- |
| FR-001 | MUST | Drive to the animal under remote control | FR-001-AC-1 field drive; FR-001-AC-2 ground clearance and wheel to cap fit | T-002, T-011 (AC-2); F-001 (AC-1) | In Progress |
| FR-002 | SHOULD | Survive an underhand toss | FR-002-AC-1 10 tosses | F-002 | Not Started |
| FR-003 | SHOULD | Works whichever way it lands | FR-003-AC-1 flat both ways in CAD; FR-003-AC-2 field flip | T-008 (AC-1); F-002 (AC-2) | In Progress |
| FR-004 | MUST | Read FDX-B chips and report the number | FR-004-AC-1 10-chip set | B-001 | Not Started |
| FR-005 | MUST | Coil flat on the animal, far from motors | FR-005-AC-1 hinge height and wheel clearance; FR-005-AC-2 80 mm floor | T-002, T-008 (AC-1); T-003 (AC-2) | Verified (in CAD) |
| FR-006 | MUST | Read through tissue with motors running | FR-006-AC-1 bench distance | B-002, B-003 | Not Started |
| FR-007 | SHOULD | Automatic sweep, motors off while reading | n/a | FW-001 | Not Started |
| FR-008 | MUST | Chip number on the officer's phone | n/a | FW-002 | Not Started |
| FR-009 | SHOULD | Live camera view | n/a | FW-003 | Not Started |
| FR-010 | COULD | Registry lookup | n/a | FW-004 | Not Started |
| FR-011 | MUST | Failed read says "no ISO chip found" | FR-011-AC-1 wording in the UI | FW-005 | Not Started |
| FR-012 | MUST | Washable hard carry case | FR-012-AC-1 fits, no fabric, survives bleach | I-001 | Not Started |

## Non-Functional Requirements

| Requirement ID | Level | Description | Acceptance Criteria | Verifying Tests | Status |
| --- | --- | --- | --- | --- | --- |
| NFR-001 | MUST | Private control link | NFR-001-AC-1 paired device only | SEC-001 | Not Started |
| NFR-002 | MUST | No owner data on the robot | n/a | SEC-002 | Not Started |
| NFR-003 | MUST | Motor stop on link loss | n/a | FW-006 | Not Started |
| NFR-004 | MUST | Cleanable paddle | NFR-004-AC-1 lead channels leave through the edge; NFR-004-AC-2 printed paddle inspection | T-009 (AC-1); I-002 (AC-2) | In Progress |
| NFR-005 | MUST | CAD renders and drawings match the model | NFR-005-AC-1 test suite passes | T-001, T-004, T-005, T-010, T-012 | Verified |
| NFR-006 | MUST | Single parametric geometry source | n/a | T-004 (drawings regenerate from it), T-013 (renders regenerate from it) | Verified |
| NFR-007 | MUST | Bleach-safe materials, no PLA | NFR-007-AC-1 materials on drawings; NFR-007-AC-2 soak test | I-003 (AC-1); B-006 (AC-2) | In Progress |
| NFR-008 | MUST | Works on wet mud | NFR-008-AC-1 mud drive | B-007 | Not Started |

## Coverage Summary

| Metric | Count |
| --- | --- |
| Total requirements | 20 |
| Verified | 3 |
| In progress | 4 |
| Not started | 13 |
| Requirements without a defined verifying test | 0 |
| Requirements whose tests have not run yet | 17 |
