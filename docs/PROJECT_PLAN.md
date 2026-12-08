# Lantern project plan

Last updated 2026-12-07. This is the overall plan from idea to a field-tested prototype. `TODO.md` holds the live task list, `docs/MVP_BACKLOG.md` the MVP checklist, and `docs/PRODUCT_REQUIREMENTS.md` the requirements. This document ties them together: phases, gates, decisions, risks, and budget.

## Where we are

| Phase | Status |
| --- | --- |
| 0. Foundation (repo, constitution, CAD v0.1 and v0.2, drawings, tests, BOM, plan) | Done |
| 1. Bench proof of the reader | **Next**, waiting on parts |
| 2. CAD v0.3 and first print | Not started |
| 3. Firmware v0 | Not started |
| 4. Officer interface | Not started |
| 5. Field trials | Not started |
| 6. Product path | Not started |

## Problem and goal

Dead or injured animals on road shoulders are often too damaged to identify by sight, and the people who clear them (animal control officers, highway crews) do not always scan for a microchip. Walking up to the animal on a live road is dangerous. Missed scans mean families never find out what happened to their pet; one Virginia case in 2026 led legislators to look at requiring scans ([Cardinal News](https://cardinalnews.org/2026/09/18/deceased-dog-whose-microchip-wasnt-checked-by-highway-crew-raises-questions-about-virginia-policies-laws/)).

**MVP goal:** an officer standing at their vehicle drives a printed ChipBot to a stand-in animal on grass, and a test chip's number shows on their phone.

**Users:** animal control officers first; highway maintenance crews are a likely second audience.

## What already exists (check before building more)

- **Long-wand scanners** already give a couple of feet of reach. Example: SmartTag Multi-Frequency Long Wand, 25.9 in, USD 499, reads 134.2 and 125 kHz ([idtag.com](https://idtag.com/product/smarttag-multi-frequency-long-wand-microchip-scanner/)). Add a telescoping pole and an officer can scan from several feet without kneeling.
- **Handheld universal scanners** are cheap and common.
- **No robot product** for this turned up in a quick search on 2026-12-07.

The honest baseline is "long wand plus pole". The rover only earns its place where walking up to the animal is the actual danger (median, narrow shoulder, high-speed road). Decision D-1 tests that before much more is built.

## Phases and gates

Each phase ends at a gate: the exit criteria have to be met, or the plan changes.

### Phase 1: Bench proof of the reader

Goal: know what the reader can really do before designing more robot around it.

- Order the parts in `hardware/BOM.md` (reader, test chips, one motor, batteries).
- Run bench tests B-001 to B-005 in `docs/TEST_PLAN.md`: free air, through a tissue stand-in, with a running motor nearby, on each 9 V supply option, and per coil size.
- Start the B-006 bleach soak early; it takes a week.
- Try the stock antenna and a 60 mm coil, so the paddle size can be chosen (D-2).

**Exit criteria:** reads all 10 standard test chips; a measured read distance through tissue with the coil in a printed paddle; decisions D-1, D-2, and D-3 recorded.

### Phase 2: CAD v0.3 and first print

CAD v0.2 (done) already made the robot work whichever way it lands and hardened it for mud (ADR-0005). Phase 2 is the next revision:

- Resize the paddle and coil groove from D-2.
- Gaskets on the end caps so the body can be rinsed.
- A reachable spot for the power switch and a charge port (the cap aux hole is behind the closed wheel).
- Make the electronics fit: the 2S pack and a 9 V battery do not both fit the v0.2 tube (R-14, D-3). Then add mounts for the pack, reader supply, buck, DRV8833, ESP32, reader board, and fuse.
- A wheel hub that holds on more than 5 mm of shaft in TPU, if the first prints slip or wobble (R-13).
- Print one of each part, fit check, tune `fit`, `shaft_fit`, `coil_od`.
- Weigh the robot.

**Exit criteria:** everything fits and assembles; drawings regenerated; mass recorded; the paddle halves bond cleanly around the coil.

### Phase 3: Firmware v0

- Drive both motors from a phone, PWM capped for the 6 V motors on 2S.
- Motor stop within 1 s of link loss (NFR-003).
- Parse the WL-134 frame (9600 8N2, XOR checksum) and send the chip number (FR-004, FR-008).
- Read routine: stop motors, listen, short sweep, repeat (FR-007).
- Unit tests for the frame parser and the failsafe run on the PC, not just on the board.

**Exit criteria:** bench robot reads a test chip in a bag and the number shows on the phone; firmware tests in CI.

### Phase 4: Officer interface

Recommended: the ESP32 hosts its own Wi-Fi access point and serves a small web page, so any phone works with no app install, no cloud, and no account. Drive pad, camera view later, chip number with a copy button and a link to a universal lookup.

**Exit criteria:** an officer who has never seen it can drive it and read a chip from the page with no instructions beyond one screen.

### Phase 5: Field trials

- Toss test with flip recovery, terrain test (grass, gravel, asphalt, curb, wet mud per B-007), and the end-to-end trial on a closed site with a stand-in animal.
- Carry it in the case in a vehicle for a few weeks of normal shifts; wash robot and case with bleach after each use.
- Compare against the long-wand baseline for time and officer exposure.
- Get feedback from at least one working animal control officer.

**Exit criteria:** all MUST requirements verified in `docs/REQUIREMENTS_TRACEABILITY.md`; officer feedback recorded.

### Carry and cleaning (runs alongside Phases 2 to 5)

The robot lives in a weatherproof hard case in the trunk, next to the catch pole and other gear, so a muddy robot never rides in the cab (FR-012). Everything that touches the animal or the case gets washed and bleached:

- Hard IP65 case, closed-cell polyethylene foam insert, no fabric (BOM B-23, B-24).
- Robot materials: ASA body parts and TPU wheels (PETG only for bench prototypes), PEEK hinge pin, epoxy-bonded paddle; never PLA (NFR-007).
- B-006 proves the materials survive bleach before field use.
- A one-page cleaning procedure goes in `docs/OPERATIONS.md` once B-006 passes.

### Phase 6: Product path (only if Phase 5 says it is worth it)

- Swap to an FCC-certified radio module (R-5), seal the enclosure, write the cleaning procedure, write an agency use policy template.
- Decide between an open-source kit, a Whisker & Wrench product, or both.

## Decision points

| ID | Decision | When | Inputs | Default if unclear |
| --- | --- | --- | --- | --- |
| D-1 | Is a rover worth it over a long wand on a pole? | End of Phase 1 | Measured read distance; how close a wand gets the officer to traffic | Keep going with the rover, but build the pole version first as the baseline |
| D-2 | Coil size: 60 mm in the current paddle, or a bigger paddle for the stock ~97 mm antenna | End of Phase 1 | B-002 and B-003 distances for both coils | Bigger paddle if it reads at least 50% farther |
| D-3 | Reader power: alkaline 9 V, USB-C Li-ion 9 V, or a filtered boost from the 2S pack | End of Phase 1 | B-004; and space, since a 9 V battery does not fit the v0.2 tube beside the 2S pack (R-14) | USB-C Li-ion if it matches alkaline within 10% |
| D-4 | Add 125 kHz (FDX-A, AVID) reading | Before Phase 5 | How common 125 kHz chips are in the target area; module options | Show "no ISO chip found", never "no chip" (R-2) |
| D-5 | Self-righting approach | Decided 2026-12-07 | Free-pivot tail would let the body spin instead of the wheels | Rigid, symmetric tail plus two-face paddle (ADR-0005); confirm with the toss test |

## Risks

| ID | Risk | Likelihood | Impact | Mitigation |
| --- | --- | --- | --- | --- |
| R-1 | Read range through fur and tissue is too short for a paddle | Medium | High | Phase 1 measures it before more is built; bigger coil (D-2); multiple sweeps |
| R-2 | The WL-134 reads only ISO FDX-B. Some US pets carry 125 kHz chips (FDX-A, encrypted AVID), so a miss is not proof of no chip | High | High | The UI must say "no ISO chip found", never "not a pet"; evaluate a multi-frequency reader (D-4) |
| R-3 | Chips migrate in the body or are damaged in a strike | Medium | Medium | Sweep across the shoulders and along the back, not one spot |
| R-4 | Traffic danger to the officer or other drivers | Low with policy | High | Shoulder only, never a live lane; officer stays behind the vehicle; agency policy template in Phase 6 |
| R-5 | Regulatory: the ESP32-C3 SuperMini is a bare chip, not an FCC-certified module, and the 134.2 kHz reader is also an intentional radiator | Certain for a product | High for selling, low for a prototype | Prototype only for now; certified module (for example ESP32-C3-MINI-1 based) and a compliance review before any sale or agency deployment |
| R-6 | Biohazard: the paddle touches dead animals | Certain | Medium | Smooth, sealed contact face; gloves; cleaning and disinfection procedure (NFR-004) |
| R-7 | LiPo damage from throwing, a short, or over-discharge (the pack has no protection circuit) | Medium | High | Pack padded inside the tube; inline fuse at the pack (B-25); firmware low-voltage stop from a sense divider (B-28); inspect after drops; charge in a fire-safe bag |
| R-8 | Lands upside down after a throw | High | Low after v0.2, if the swing-over works | Symmetric tail and two-face paddle (ADR-0005); T-008 checks the pose in CAD; the torque check in ADR-0005 says the motors have about 3x the torque needed but grip is marginal on slick ground; toss test F-002 and mud test B-007 confirm |
| R-10 | Mud jams the hinge or packs the wheels | Medium | Medium | Loose hinge clearance, closed wheels with tall paddle lugs, B-007 mud test |
| R-11 | Cleaning chemicals degrade parts | Medium | Medium | ASA, TPU, PEEK, epoxy only (PETG for bench prototypes); no PLA or nylon in wetted parts; B-006 soak test |
| R-9 | Owner privacy | Low | Medium | The robot never stores owner data; the chip number goes to a registry lookup that the officer is allowed to use (NFR-002) |
| R-12 | Comes to rest standing on one wheel face, or with the paddle folded under the boom, and cannot recover | Low to medium, unknown until tossed | Medium | Record the resting pose of every toss in F-002; if it happens, dome the outer wheel faces so it cannot balance on end, and add a hinge stop |
| R-13 | Wheels slip, wobble, or come off: 5 mm of a 3 mm D-shaft in soft TPU carries a 110 mm wheel, and the motor shafts and gearboxes take the landing load | High | High | First prints and F-002 will show it; fallback is a rigid printed or metal hub and an outboard support so the shaft only carries torque |
| R-14 | The electronics do not fit: the 2S pack and a 9 V battery cannot both go in the v0.2 tube | Certain for v0.2 | Medium | Settle the reader supply (D-3), then size the tube in CAD v0.3; a fit check in CAD before printing |
| R-15 | Tail collar turns on the tube when the tail takes a hit (one set screw on a smooth tube), twisting the coil leads | Medium | Low | Leave slack in the leads; watch in F-002; add a flat or key in v0.3 if it creeps |

Not legal advice: FAA Part 107 does not apply to a ground robot. FCC rules generally do not allow marketing or selling a radio device before it is authorized, with limited exceptions for development and demonstration. Check the current FCC rules before demoing to agencies as a product or selling kits.

## Budget

Prototype parts come to about USD 342 with every line in `hardware/BOM.md`, about USD 202 without the optional lines (mini chips, Li-ion 9 V, charger, carry case, foam). About USD 160 of the total is from prices checked on seller pages; the rest are estimates to confirm when ordering.

## How this plan stays current

- Each phase's work goes through the constitution workflow: session plan, tests with the change, TODO and CHANGELOG updates, a session summary, and a Next Steps procedure.
- When a gate passes or a decision is made, update the "Where we are" table and the decision row here in the same change, and record big decisions as ADRs.
- Bench results go in `docs/TEST_PLAN.md`; risks that change go in the table above.
