# OTS Software Inventory

This inventory tracks every off-the-shelf (OTS) software component this project depends on: third-party libraries, frameworks, runtimes, databases, and any other software the project uses but did not develop. It answers, for each component: what it is, why we use it, how risky it is, how we verified it is fit for use, and how it stays current.

The structure follows the intent of the FDA's OTS software guidance and IEC 62304's SOUP (Software of Unknown Provenance) requirements, generalized for any repository — regulated or not. For most projects it is simply the auditable answer to "what third-party software are we shipping, and is anyone watching it?"

It is a living document. Update it in the same change that adds, removes, or upgrades a dependency.

Related documents:

- `SECURITY.md` (constitution) — dependency risk review expectations and threat-modeling triggers.
- `docs/TEST_PLAN.md` — where verification evidence (test suites exercising a component) is declared.

## Conventions

- **Component ID**: a stable identifier, `OTS-001`, `OTS-002`, ... Once assigned, an ID is never reused, even after the component is removed. When a component is removed, set its Status to `Removed` rather than deleting the row.
- **Name**: the component's name **exactly as it is declared in the dependency manifest** (`package.json`, `requirements.txt`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `Gemfile`, ...). The automated checker (`constitution/scripts/check_ots_inventory.sh`) matches manifest entries against this cell by exact value (case-insensitive), so a paraphrased or prettified name counts as undocumented.
- **License**: the SPDX identifier (`MIT`, `Apache-2.0`, `GPL-3.0-only`, ...) as declared by the supplier. Every real SOUP register carries it, and it is the column a legal or procurement review asks for first; a copyleft license in a component that ships in a proprietary product is a finding, not a footnote.
- **Risk**: `Low`, `Medium`, or `High`. A component is at least `Medium` when it sits in a trust-sensitive position — handling credentials, parsing untrusted input, or running with elevated privileges (see `SECURITY.md`'s "Threat Modeling Triggers").
- **Verification**: how fitness for use was established — for example, the project's own integration tests that exercise it, upstream test-suite maturity, vendor certification, or a manual validation record.
- **Anomaly Review**: known-issue posture — where known defects/CVEs for this component are tracked, and the date they were last reviewed.
- **Update Policy**: how the version moves — pinned exactly, pinned to a range, Dependabot/Renovate-managed, vendored, etc.
- **Status**: `Active`, `Evaluating`, or `Removed`.

## Managed Dependencies

None. The repository has no dependency manifest; the drawing generator uses only the Python standard library.

## System-Level OTS

| Component ID | Name | Version | Supplier / Maintainer | Purpose | License | Risk | Verification | Anomaly Review | Update Policy | Status |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| OTS-101 | OpenSCAD | 2021.01 or newer | OpenSCAD project | Renders the CAD model to STL and projections | GPL-2.0-or-later | Low | `tests/test_cad.sh` renders every part and checks it is closed | https://github.com/openscad/openscad/issues, last reviewed 2026-12-07 | Whatever the OS package manager ships | Active |
| OTS-102 | Python | 3.10 or newer | Python Software Foundation | Runs the drawing generator | PSF-2.0 | Low | Drawing generator runs in the test workflow | https://github.com/python/cpython/issues, last reviewed 2026-12-07 | OS package manager | Active |
| OTS-103 | rsvg-convert (librsvg) | 2.x | GNOME | Merges the sheets into the drawing PDF | LGPL-2.1-or-later | Low | PDF existence checked by T-005 | https://gitlab.gnome.org/GNOME/librsvg/-/issues, last reviewed 2026-12-07 | OS package manager | Active |
| OTS-104 | three.js | 0.170.0 (pinned in scripts/render/package.json) | three.js authors | Renders the README and demo images in a browser | MIT | Low | T-013 checks the renders exist and match the model revision; images reviewed by eye | https://github.com/mrdoob/three.js/issues, last reviewed 2026-12-07 | Bump deliberately and re-render | Active |
| OTS-105 | Playwright with Chromium | 1.63.0 (pinned in scripts/render/package.json) | Microsoft | Drives headless Chromium to render and screenshot the scenes | Apache-2.0 | Low | Render script fails on any page error | https://github.com/microsoft/playwright/issues, last reviewed 2026-12-07 | Bump with three.js | Active |
| OTS-106 | Node.js | 18 or newer | OpenJS Foundation | Runs the render script | MIT | Low | Render script runs end to end | https://github.com/nodejs/node/issues, last reviewed 2026-12-07 | OS package manager | Active |
| OTS-107 | Pillow | 10 or newer | Pillow contributors | Crops and captions the renders | MIT-CMU | Low | Render script runs end to end | https://github.com/python-pillow/Pillow/issues, last reviewed 2026-12-07 | pip | Active |
| OTS-108 | FFmpeg | 6 or newer | FFmpeg project | Turns the turntable frames into a GIF | LGPL-2.1-or-later (GPL builds also fine for this use) | Low | Render script checks it exits cleanly | https://trac.ffmpeg.org, last reviewed 2026-12-07 | OS package manager | Active |

Planned firmware dependencies (ESP32 toolchain, reader library) will be added here when they land.

## Review Cadence

- Review this inventory whenever a dependency is added, removed, or upgraded — in the **same change**, not a later documentation pass.
- Periodically (at least once per release), re-review the Anomaly Review column: check each `Medium`/`High` component's tracker for newly reported defects and CVEs, and refresh the last-reviewed dates.
- A dependency the checker reports as undocumented is a gap: add its row (or remove the dependency) before the change merges.
