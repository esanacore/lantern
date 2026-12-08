# Agent Handoff

This document helps transition work between different AI agent sessions or different agents.

**Before starting your session**, check `docs/SESSION_PLAN.md` for the previous agent's planned work and resumption notes, and `docs/MEMORY.md` to load durable codebase learnings and user preferences. The session plan captures *intent before work*; this handoff captures *state after work*. Only the latest handoff lives here: the lasting record of each session — what was asked, decided, and learned — is its summary in `docs/sessions/`, which you search before planning and add to before completing.

## How to Handoff

When you are finishing a task or session, record the state here or in a dedicated `HANDOFF.md` file:

1. **Current Status**: What was achieved?
2. **Next Steps**: The Next Steps procedure from the end of your last push (see the constitution's `AI_WORKFLOW.md`, "Next Steps Procedure"): a numbered checklist in the order things should happen, every step tagged `HUMAN`, `AGENT`, or `AUTOMATED`, and every step only a person can do — hardware, credentials, UI-only settings, approvals — called out up front and described well enough to follow cold.
3. **Known Blockers**: What issues were encountered?
4. **Context Hints**: Are there specific files or discussions the next agent should read?

Replace the entry below at the end of every push; only the latest handoff is
kept. `constitution/scripts/check_next_steps.sh` checks the procedure's
format.

## Latest Handoff

### Session: 2026-12-07 (full repository review)
- **Accomplishments**: Reviewed the whole repository on branch `review/full-repo-review`. Model 0.2.1 fixes two CAD defects (lead channels through the paddle faces, wheel rubbing the motor screw heads). BOM gains a fuse, sense resistors, pack connector, 9 V snap, and a DPDT switch. Tests T-009 to T-012 added, with a negative suite that breaks a copy of the repository 25 ways. Docs corrected; ADR-0005 has a torque check; risks R-12 to R-15 and gaps GAP-009 to GAP-011 recorded.
- **Verification Run**: `bash tests/test_cad.sh` all pass, including T-012; constitution compliance, traceability, drawings, demo, README, secrets, OTS, session, and next-steps checks pass.
- **Known Blockers**: No hardware on hand. The v0.2 tube cannot hold both batteries, and there is nowhere to mount the switch, so do not print for a full build before step 2.
- **Context Hints**: `docs/sessions/2026-12-07-full-repo-review.md`, "Known gaps" in `hardware/README.md`, "Fit inside the tube" in `hardware/BOM.md`, the risk table in `docs/PROJECT_PLAN.md`, ADR-0005.

#### Next Steps

**Human action required:** steps 1, 2, 3, 4, 5.

1. [ ] **HUMAN** — Review the branch `review/full-repo-review` and merge it if you agree with the fixes.
   - **Why a human:** approval; the review changed geometry, the BOM, and print orientation.
   - **Done when:** the branch is merged or you have said what to change.
2. [ ] **HUMAN** — Decide how the electronics will fit: a longer tube, a fatter tube, or a reader supply that is not a 9 V battery (decision D-3, risk R-14), and where the power switch and charge port go.
   - **Why a human:** design judgment that changes the robot's size and the case.
   - **Done when:** the choice is written in `docs/PROJECT_PLAN.md` so CAD v0.3 can start.
3. [ ] **HUMAN** — Order the Phase 1 parts from `hardware/BOM.md` (at least B-01, B-02, B-04, B-07, B-09, B-17, B-25, B-26, B-27); confirm the estimated prices while ordering. Measure the WL-134 board and its coil leads when they arrive.
   - **Why a human:** purchasing and measuring.
   - **Done when:** parts are in hand and the board size and lead thickness are noted.
4. [ ] **HUMAN** — Run bench tests B-001 to B-006 in `docs/TEST_PLAN.md` and record the results; they settle decisions D-1 to D-3 and the material choices.
   - **Why a human:** needs the hardware and a tissue stand-in on your bench.
   - **Done when:** the Result column has distances.
5. [ ] **HUMAN** — Print one wheel, one end cap, the boom, and two paddle halves; check the wheel on a motor shaft (grip, wobble, screw head clearance) and bond a paddle.
   - **Why a human:** your printers.
   - **Done when:** fit notes are back so `fit`, `shaft_fit`, `coil_od`, and the hub design can be tuned.
6. [ ] **AGENT** _(suggestion)_ — CAD v0.3 once step 2 is decided: resize the tube, add the switch and charge port, add an electronics fit check to the tests.
7. [ ] **AGENT** _(suggestion)_ — Start firmware v0: drive over Wi-Fi with motor stop on link loss and a low-battery stop, then the UART reader.

## Handoff Template

Copy the structure above for the next handoff; only the latest is kept.
