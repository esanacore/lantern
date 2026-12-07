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

### Session: 2026-12-07
- **Accomplishments**: Repository created locally with the constitution submodule; ChipBot v0.1 CAD, STL build scripts, generated drawing set and plate, CAD tests, requirements, ADRs 0002 to 0004, demo page. Second session: full BOM (CSV source, generated BOM.md), project plan with gates, decisions, and risks, BOM consistency tests. Third session: CAD v0.2 (lands either way, mud wheels, two-face paddle), carry case and cleaning plan, no-PLA materials rule, hardware license switched to CERN-OHL-S-2.0.
- **Verification Run**: `bash tests/test_cad.sh` all pass; constitution compliance, drawings, demo, session, and next-steps checks run (see the session summary).
- **Known Blockers**: The GitHub repository does not exist yet; the agent session could not create it. No hardware on hand for bench tests.
- **Context Hints**: `docs/sessions/` (three summaries from 2026-12-07), `docs/adr/0002` to `0005`, `docs/PROJECT_PLAN.md`, `hardware/BOM.md`.

#### Next Steps

**Human action required:** steps 1, 3, 4, 5.

1. [ ] **HUMAN** — Create the empty GitHub repository `esanacore/lantern`
   - **Why a human:** the agent's GitHub access cannot create repositories.
   - **Done when:** the repository exists with no README, license, or .gitignore (so the first push is clean), private or public as you prefer.
2. [ ] **AGENT** — Push `main` to the new repository and confirm CI runs.
3. [ ] **HUMAN** — Order the Phase 1 parts from `hardware/BOM.md` (at least B-01, B-02, B-04, B-07, B-09, B-17); confirm the estimated prices while ordering.
   - **Why a human:** purchasing.
   - **Done when:** parts are in hand.
4. [ ] **HUMAN** — Run bench tests B-001 to B-006 in `docs/TEST_PLAN.md` and record the results; they settle decisions D-1 to D-3 in `docs/PROJECT_PLAN.md` and the material choices.
   - **Why a human:** needs the hardware and a tissue stand-in on your bench.
   - **Done when:** the Result column has distances.
5. [ ] **HUMAN** — Print one of each part, check fits, and note what was tight or loose.
   - **Why a human:** your printers.
   - **Done when:** fit notes are back so `fit`, `shaft_fit`, and `coil_od` can be tuned.
6. [ ] **AGENT** _(suggestion)_ — Start firmware v0: drive over Wi-Fi with motor stop on link loss, then the UART reader.

## Handoff Template

Copy the structure above for the next handoff; only the latest is kept.
