# Session Log

One summary per working session: what was asked, the context the conversation
established, the decisions and their reasoning, what was learned, and what
shipped. Commits and the changelog record *what changed*; this log records
*why*, so a later agent or person can find it instead of rediscovering it.

**Before starting work**, read the newest rows below, then search the log for
the task's topic and read the summaries that match:

```bash
bash constitution/scripts/find_sessions.sh <keyword> [<keyword>...]
```

The scripts are bash and the commands are the same on every platform: Linux
and macOS run them as written; on Windows, run them from Git Bash or WSL.

**Before completing non-trivial work**, copy `TEMPLATE.md` to `YYYY-MM-DD-<slug>.md`, fill
it in, and rebuild the table below with
`bash constitution/scripts/build_session_index.sh .` (it is generated from the entries; do not
edit rows by hand). Summaries are append-only:
correct a mistake with a dated note, and record a change of direction in a
new summary that links the old one. A summary is not a transcript and never
carries secrets, credentials, personal data, or customer data.

`bash constitution/scripts/check_session_summaries.sh .` checks the format and
that every summary is listed here.

## Index

Newest first.

| Date | Session | Topics |
| --- | --- | --- |
| 2026-12-07 | [Bill of materials and project plan](2026-12-07-bom-and-project-plan.md) | bom, bill of materials, project plan, power architecture, wl-134, 9 V supply, risk register, decision points, fcc, 125 kHz chips |
| 2026-12-07 | [Full repository review and model 0.2.1 fixes](2026-12-07-full-repo-review.md) | review, ultrareview, model 0.2.1, lead channel, contact face, screw head relief, wheel hub, negative tests, test_negative, bom validation, fuse, low-voltage stop, electronics fit, aux hole, torque check, self-righting, resting on end |
| 2026-12-07 | [Rendered visuals for the README and demo](2026-12-07-rendered-visuals.md) | visuals, renders, three.js, playwright, readme, demo page, turntable gif, exploded view, images |
| 2026-12-07 | [Repository setup and ChipBot v0.1 CAD](2026-12-07-repo-setup-and-chipbot-cad.md) | repository setup, constitution bootstrap, chipbot, openscad, drawing set, plate, microchip reader, rfid, coil paddle, naming |
| 2026-12-07 | [ChipBot v0.2 (lands either way, mud, cleaning) and hardware license](2026-12-07-v0-2-flip-mud-license.md) | self-righting, flip, symmetric tail, clevis, paddle halves, mud, wheels, hinge, bleach, cleaning, carry case, materials, pla, license, cern-ohl |
