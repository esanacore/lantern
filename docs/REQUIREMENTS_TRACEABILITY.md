# Requirements Traceability Matrix

Links each requirement in `docs/PRODUCT_REQUIREMENTS.md` to the tests that verify it. Update it in the same change that adds, modifies, or verifies a requirement. Test IDs `T-0xx` are in `tests/test_cad.sh`; `B-0xx` are manual bench tests in `docs/TEST_PLAN.md`.

## Functional Requirements

| Requirement ID | Level | Description | Acceptance Criteria | Verifying Tests | Status |
| --- | --- | --- | --- | --- | --- |
| FR-001 | MUST | Drive to the animal under remote control | FR-001-AC-1 field drive; FR-001-AC-2 wheels clear the body | T-002 (AC-2); none for AC-1, GAP-001 | In Progress |
| FR-002 | SHOULD | Survive an underhand toss | FR-002-AC-1 10 tosses | none, GAP-002 | Not Started |
| FR-003 | SHOULD | Works whichever way it lands | FR-003-AC-1 flat both ways in CAD; FR-003-AC-2 field flip | T-008 (AC-1); toss test (AC-2), GAP-002 | In Progress |
| FR-004 | MUST | Read FDX-B chips and report the number | FR-004-AC-1 10-chip set | B-001 (planned), GAP-003 | Not Started |
| FR-005 | MUST | Coil flat on the animal, far from motors | FR-005-AC-1 hinge height and wheel clearance; FR-005-AC-2 80 mm floor | T-002, T-003 | Verified (in CAD) |
| FR-006 | MUST | Read through tissue with motors running | FR-006-AC-1 bench distance | B-002, B-003 (planned), GAP-003 | Not Started |
| FR-007 | SHOULD | Automatic sweep, motors off while reading | n/a | none | Not Started |
| FR-008 | MUST | Chip number on the officer's phone | n/a | none, GAP-004 | Not Started |
| FR-009 | SHOULD | Live camera view | n/a | none | Not Started |
| FR-010 | COULD | Registry lookup | n/a | none | Not Started |
| FR-011 | MUST | Failed read says "no ISO chip found" | FR-011-AC-1 wording in the UI | none, GAP-006 | Not Started |
| FR-012 | MUST | Washable hard carry case | FR-012-AC-1 fits, no fabric, survives bleach | none, GAP-007 | Not Started |

## Non-Functional Requirements

| Requirement ID | Level | Description | Acceptance Criteria | Verifying Tests | Status |
| --- | --- | --- | --- | --- | --- |
| NFR-001 | MUST | Private control link | NFR-001-AC-1 paired device only | none, GAP-004 | Not Started |
| NFR-002 | MUST | No owner data on the robot | n/a | none, GAP-004 | Not Started |
| NFR-003 | MUST | Motor stop on link loss | n/a | none, GAP-004 | Not Started |
| NFR-004 | MUST | Cleanable paddle | n/a | design review | Not Started |
| NFR-005 | MUST | CAD renders and drawings match the model | NFR-005-AC-1 test suite passes | T-001, T-004, T-005 | Verified |
| NFR-006 | MUST | Single parametric geometry source | n/a | T-004 (drawings regenerate from it) | Verified |
| NFR-007 | MUST | Bleach-safe materials, no PLA | NFR-007-AC-1 materials on drawings; NFR-007-AC-2 soak test | drawing review (AC-1); B-006 (AC-2), GAP-008 | In Progress |
| NFR-008 | MUST | Works on wet mud | NFR-008-AC-1 mud drive | B-007, GAP-008 | Not Started |

## Coverage Summary

| Metric | Count |
| --- | --- |
| Total requirements | 20 |
| Verified | 3 |
| In progress | 3 |
| Not started | 14 |
| Requirements without a verifying test (gaps) | 16 |
