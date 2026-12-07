# Session: Bill of materials and project plan

- **Date:** 2026-12-07
- **Agent:** Claude (claude-opus-5-5)
- **Branch / PR:** main, local (GitHub repository not created yet)
- **Topics:** bom, bill of materials, project plan, power architecture, wl-134, 9 V supply, risk register, decision points, fcc, 125 kHz chips
- **Related:** 2026-12-07-repo-setup-and-chipbot-cad.md, FR-011, ADR-0003

## Request

Eric asked to keep fleshing out the bill of materials and the overall project plan, and to make sure the repository fully follows his engineering constitution with it installed as a submodule. He also confirmed keeping the Apache-2.0 license.

## Context

- The constitution submodule was already installed in the first session; this session kept every constitution artifact current.
- Eric wants current prices and part numbers, with listing errors and compatibility gotchas flagged.

## Decisions

- `hardware/bom.csv` is the single source for bought parts; `BOM.md` tables and totals and the assembly sheet's parts list are generated from it (agent).
- Power plan changed from 1S plus TP4056 to a 2S LiPo for motors and logic plus a separate 9 V supply for the reader (agent, from the WL-134 datasheet).
- Added FR-011: a failed read must say "no ISO chip found" (agent, from risk R-2).
- Recommended a phone web page served by the ESP32 over its own access point instead of an app (agent proposal in the plan, not yet decided).
- Kept Apache-2.0 (Eric).

## Discoveries

- WL-134 datasheet: 9 V supply at about 140 mA, switching supplies reduce range, 5 V TTL TX at 9600 8N2, XOR checksum frame, 580 µH antenna, quoted 18 cm on 2 x 12 mm glass chips with a 97 x 97 mm antenna. The v0.1 paddle assumes a 60 mm coil, so coil size is now decision D-2.
- WL-134 reads ISO FDX-B only. Some US pets carry 125 kHz chips, so a miss is not proof of no chip (risk R-2).
- The ESP32-C3 SuperMini is not an FCC-certified module (risk R-5).
- A 25.9 in long-wand multi-frequency scanner exists at USD 499; the plan treats a wand on a pole as the baseline to beat (decision D-1).
- A 2026 Virginia case of an unscanned dog on I-81 shows highway crews are a second likely user group.

## Outcome

- Added `hardware/bom.csv`, `hardware/BOM.md`, `docs/PROJECT_PLAN.md`, `scripts/bom_report.py`, `scripts/part_mass.py`; tests T-006 and T-007; bench tests B-004 and B-005; regenerated the drawing set.
- Prototype parts about USD 271 for all lines, about USD 191 without optional lines; about USD 120 from prices checked today.
- `bash tests/test_cad.sh`: all pass. A mutation check (an extra CSV line) made T-006 and T-007 fail as intended.

## Open Questions

- Estimated prices (WL-134, test chips, ESP32-C3, 9 V Li-ion, charger) need checking at order time.
- Decisions D-1 to D-5 wait on bench and field data.

## Corrections

- 2026-12-07: The license was not kept. Eric decided by voice to switch the hardware to CERN-OHL; see `2026-12-07-v0-2-flip-mud-license.md`.
