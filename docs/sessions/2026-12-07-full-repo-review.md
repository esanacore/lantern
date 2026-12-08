# Session: Full repository review and model 0.2.1 fixes

- **Date:** 2026-12-07
- **Agent:** Claude Code (claude-fable-5-2, review subagent)
- **Branch / PR:** review/full-repo-review, not pushed by this session
- **Topics:** review, ultrareview, model 0.2.1, lead channel, contact face, screw head relief, wheel hub, negative tests, test_negative, bom validation, fuse, low-voltage stop, electronics fit, aux hole, torque check, self-righting, resting on end
- **Related:** ADR-0005, ADR-0003, NFR-004, FR-001, FR-003, FR-005, 2026-12-07-v0-2-flip-mud-license.md, 2026-12-07-bom-and-project-plan.md

## Request

Eric asked for a deep, skeptical review of the whole repository as it stands, with small clear defects fixed on the spot and larger or judgment-call items written up for him. No push and no pull request from this session.

## Context

- Hardware is CAD only. Nothing is printed, wired, or bench tested, so every finding comes from reading, rendering, and measuring the model, and from seller pages.
- The design decisions from the earlier sessions (ground rover, rigid symmetric tail, closed TPU wheels, separate 9 V reader supply, washable case) were taken as given unless there was a concrete technical reason.
- Seller specs checked on the day: Pololu 2368 (1.3 kg-cm and 0.67 A stall at 6 V, 9 mm shaft), Pololu 2130 (10.8 V, 1.2 A, reverse protected), Pololu 2843 (5.1 V minimum in, no reverse protection), SparkFun PRT-11855 (70 x 35 x 18 mm, 25C, no protection circuit, Deans plug). The WL-134 board size could not be confirmed.

## Decisions

- Fixed in the model (agent, clear defects): the coil lead channels broke through both paddle contact faces, so they now taper to 1.2 mm and leave through the front edge; the wheel gets a 1.2 mm relief so it clears the M1.6 screw heads. Model revision 0.2.1.
- Wheel print orientation changed to hub face up so the relief and shaft hole do not need bridging (agent).
- Added pack protection to the BOM as estimates: inline fuse, sense divider for a firmware low-voltage stop, pack connector, 9 V snap, DPDT switch (agent). Rejected leaving them for later: the pack has no protection circuit and sits in a closed plastic tube that gets thrown.
- Not changed, left for Eric: tube size and reader supply (the two batteries do not fit), where the switch and charge port go, the wheel hub, a key for the tail collar, domed wheel faces. Each is a redesign or a judgment call and is in `TODO.md` and the risk table.
- The collar key was considered and dropped for now: a keyed collar tears the tube wall on a hard tail hit, a slipping one acts as a clutch. Worth deciding after the toss test.
- Tests: every check gets a negative case, run as T-012 inside the declared suite (agent, per the constitution's rule on governance tooling).

## Discoveries

- The cap aux hole from v0.1 sits 1.2 mm behind the closed v0.2 wheel, so it cannot hold a switch or charge port.
- Clear bore between the motors is about 80 mm of the 130 mm tube. The 2S pack fits alone; the pack and a 9 V battery need a 47.5 mm bore side by side (the tube is 47.2 mm) or 125 mm end to end.
- Swing-over torque: about 0.07 N m needed against about 0.25 N m of stall torque, but grip needs a friction coefficient near 0.3, which is marginal on wet grass and mud.
- The hinge swings about 120 degrees each way before the paddle touches the boom.
- The robot is statically stable standing on one wheel face. The symmetric tail does nothing for that pose.
- Wheel hub: about 5 mm of a 3 mm shaft in TPU carries a 110 mm wheel and the landing load.
- The boom knuckle starts 5 mm off the bed and the wheel lug ends 2 mm off it, so both need supports.
- A bash `read` with fewer names than fields puts the leftovers in the last name. The control case in the negative suite caught that in the new tests.
- `make_drawings.py` left a temp folder in `/tmp` for every OpenSCAD call.

## Outcome

- Three commits on `review/full-repo-review` plus this summary and the handoff: model 0.2.1 with regenerated drawings and BOM; tests T-009 to T-012 with `tests/test_negative.sh`; docs brought in line.
- `bash tests/test_cad.sh` passes, including 25 negative cases. The new T-009 and T-011 were also run against the 0.2.0 model and failed as they should.
- README images in `docs/images/` were not regenerated. The changes are on the hub face and the paddle's front edge and do not show at that scale.

## Open Questions

- Which way to solve the electronics fit: longer tube, fatter tube, or no 9 V battery (D-3).
- Is 1.2 mm of exit height enough for the real coil leads? Measure the WL-134 coil.
- Does the swing-over work on wet ground, and does the robot ever come to rest on end? The toss and mud tests decide.
- Proposed for `docs/MEMORY.md`, waiting on Eric: "Every check in tests/test_cad.sh needs a negative case in tests/test_negative.sh" and "Regenerate drawings after any change to hardware/bom.csv, since the assembly sheet lists bought parts".
