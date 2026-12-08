# Session: ChipBot v0.2 (lands either way, mud, cleaning) and hardware license

- **Date:** 2026-12-07
- **Agent:** Claude (claude-opus-5-5)
- **Branch / PR:** main, local (GitHub repository not created yet)
- **Topics:** self-righting, flip, symmetric tail, clevis, paddle halves, mud, wheels, hinge, bleach, cleaning, carry case, materials, pla, license, cern-ohl
- **Related:** ADR-0005, ADR-0003, FR-003, FR-012, NFR-007, NFR-008, 2026-12-07-bom-and-project-plan.md

## Request

Eric decided several things by voice while driving: switch the hardware to CERN-OHL; make the robot reliable when it lands upside down, including on wet, muddy ground after rain, with no clever mechanism that fails in the real world; carry it in a case in the trunk that can be washed out and bleached; avoid PLA everywhere in favor of engineering materials. He also repeated the request to keep the BOM, plan, and constitution compliance current.

## Context

- During the voice call, a free-pivoting tail was suggested and Eric agreed to it. This session found that it would not work (see Decisions).
- Eric's reliability bar: it has to work in real conditions, not just be a neat mechanism.
- Agencies may disinfect with bleach.

## Decisions

- Hardware design files under CERN-OHL-S-2.0; software and docs stay Apache-2.0 (Eric chose CERN-OHL; the agent chose the strongly reciprocal variant and the split). Alternative noted: CERN-OHL-P if he wants permissive.
- Rejected the free-pivot tail: on a two-wheel robot the tail is what stops the body from spinning, so a free tail would let the body spin instead of the wheels. Chose a rigid, symmetric tail plus a two-face paddle, so driving after a bad landing swings the tail over and the robot sits as a mirror image of itself (agent, ADR-0005, Proposed until the toss and mud tests).
- Closed TPU wheels with 14 tall paddle lugs; hinge clearance 0.8 mm (agent, for mud).
- PEEK hinge screw instead of nylon, since nylon degrades with bleach (agent).
- Hard IP65 case with closed-cell PE foam, no fabric (Eric wanted the case; agent chose the materials).
- PETG and TPU only, never PLA (Eric).

## Discoveries

- The assembled robot is about 249 x 202 x 109 mm, so the case interior needs at least 260 x 215 x 120 mm.
- Closed wheels raise printed mass to about 200 g for the pair; total robot about 455 g.
- Pick-and-pluck foam in common hard cases is open-cell and soaks up fluids; it has to be replaced.

## Outcome

- Model 0.2.0, regenerated drawing set and plate, new README images including the flipped pose.
- Test T-008 checks the paddle lies flat in both poses; a mutation (wrong hinge angle) made it fail as intended. `bash tests/test_cad.sh` passes.
- BOM now 24 lines, about USD 336 all in, about USD 196 without optional lines.
- New requirements FR-012, NFR-007, NFR-008; FR-003 raised to SHOULD; bench tests B-006 and B-007; plan updated (D-5 decided, R-10 and R-11 added).

## Open Questions

- Does the reaction-torque flip work in practice with this mass and tail length? The toss test decides.
- TPU and epoxy bleach resistance needs the B-006 soak to confirm.
- Exact case model: confirm the Apache 3800 interior fits before buying.

## Corrections

- 2026-12-07: Pushed to github.com/esanacore/lantern after Eric created it. CI flagged 16 requirements with no verifying test; added a defined test case (F-, FW-, SEC-, I-) for each in docs/TEST_PLAN.md and traced to them. Requirements stay Not Started until those tests actually run.
- 2026-12-07: Body material changed from PETG to ASA after a voice discussion (Eric agreed): ASA holds up to UV, heat in a parked vehicle, and bleach. TPU stays for the wheels; PETG is only for bench prototypes. Requires an enclosed printer.
