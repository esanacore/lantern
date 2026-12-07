# Session: Repository setup and ChipBot v0.1 CAD

- **Date:** 2026-12-07
- **Agent:** Claude (claude-opus-5-5)
- **Branch / PR:** main, initial commits
- **Topics:** repository setup, constitution bootstrap, chipbot, openscad, drawing set, plate, microchip reader, rfid, coil paddle, naming
- **Related:** ADR-0002, ADR-0003, ADR-0004, FR-001 to FR-010

## Request

Eric wanted to add pet microchip scanning to the Overwatch animal control work: something an officer can deploy from the roadside to check roadkill and tell wildlife from somebody's pet, since you often cannot tell visually. He asked for a printable design, then a new repository set up with his usual constitution submodule and a good project name.

## Context

- Pet chips are passive 134.2 kHz FDX-B tags that read from a few inches, so long-range scanning from a drone is not realistic.
- Eric wants to avoid FAA Part 107 issues and get something in front of animal control officers to keep them out of traffic.
- He floated a self-balancing single-axle robot; the session recommended a throwable two-wheel robot with a tail instead.
- His bench gear is not set up, so the bench test was deferred and CAD came first.
- Naming: the subject is grim (checking dead animals), so cheerful names felt wrong. Candidates were Vigil, Closure, Lantern, Homeward, Chipper, roadside-id. Eric chose Lantern.

## Decisions

- Ground rover, not a drone or self-balancer (Eric, on the agent's recommendation). ADR-0002.
- Coil in a hinged tail paddle about 140 mm from the motors, ski chamfers so reversing rides it onto the animal (agent proposal, pending bench test). ADR-0003.
- One parametric OpenSCAD file, drawings and STLs generated from it (agent). ADR-0004.
- Repository name Lantern (Eric).
- License Apache-2.0, following Eric's stated lean for projects others will see (agent applied; Eric to confirm, CERN-OHL is the hardware-specific alternative).

## Discoveries

- OpenSCAD 2021.01 has no Manifold backend; generating the drawing set takes about two minutes with CGAL.
- The session's GitHub access could not create a new repository, so the repo was built locally and handed over for Eric to create on GitHub.

## Outcome

- Bootstrapped the constitution (submodule pinned at upstream main), filled requirements, traceability, test plan, architecture, operations, ADRs 0002 to 0004, TODO, CHANGELOG, demo page, wiki home.
- Added `hardware/chipbot.scad`, STL build scripts (bash, PowerShell), `hardware/drawings/make_drawings.py` (7 sheets, PDF, plate), and `tests/test_cad.sh`.
- `bash tests/test_cad.sh`: all checks pass. Nothing printed or bench tested.

## Open Questions

- Real read range through tissue with motors nearby (bench tests B-001 to B-003).
- Actual WL-134 coil size; the model assumes 60 mm.
- Self-righting after a throw.
- License choice confirmation.
