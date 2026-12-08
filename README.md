# Lantern

<p align="center"><img src="docs/images/hero.png" alt="ChipBot rendering: two black mud-tread wheels, an orange body tube, and a dark tail boom ending in a yellow hinged coil paddle" width="760"></p>

<!-- CONSTITUTION_START -->
[![Eric's Engineering Constitution](https://img.shields.io/badge/Eric's%20Engineering%20Constitution-Adopted-blue)](https://github.com/esanacore/engineering-constitution)
<!-- CONSTITUTION_END -->

Lantern is a small throwable rover that lets an animal control officer check an animal on the side of the road for a pet microchip without walking into traffic. The officer tosses it toward the animal and drives it over. A reader coil in a hinged paddle on its tail slides across the animal's shoulders, and the chip number comes back to the officer's phone. A chipped animal is somebody's pet, and its family can be told.

It is part of the Overwatch animal control work. The first robot is called ChipBot.

<p align="center"><img src="docs/images/turntable.gif" alt="ChipBot turning on a turntable" width="560"></p>

It is designed to work whichever way it lands. The tail is symmetric about the axle and the coil paddle reads from both faces, so a bad throw still leaves the paddle flat on the ground:

![ChipBot resting both ways: tail behind with the paddle flat on one face, and tail in front with the paddle flat on its other face](docs/images/poses.png)

<details>
<summary>Exploded view and the six printed parts</summary>

![Exploded view of ChipBot with every part labeled](docs/images/exploded.png)

![The six printed parts with their materials](docs/images/parts.png)

</details>

Every image here is rendered from the CAD model by `scripts/render/render_images.mjs`, so it always shows the current design. The orange is a suggestion: a high-visibility color makes the robot easy to spot on a road shoulder.

## Current Capabilities

- Parametric OpenSCAD model of ChipBot v0.2: closed mud wheels, body tube, end caps, clevis tail collar, tail boom, and a two-face coil paddle printed as two identical halves (`hardware/chipbot.scad`).
- Designed to work whichever way it lands. The paddle pose is checked in CAD both ways up (ADR-0005); whether the tail really swings over is for the toss test.
- One command builds printable STLs for every part.
- A dimensioned drawing set and the plate are generated from the model, never drawn by hand.
- A bill of materials with part numbers and prices, generated from one CSV, and a phased project plan with decision points and a risk register.
- Automated checks: every part renders as a closed solid, the paddle lies flat in both poses with closed contact faces, the wheels clear the motor screws, the drawings match the model revision, and the BOM and parts list stay in sync. Each check has a negative case that proves it can fail.

Not built yet: firmware, the phone app, the chip lookup, and any physical prototype. See `TODO.md`.

## Why a rover and not a drone

Pet microchips are passive 134.2 kHz ISO FDX-B tags. A reader has to be within a few inches of the chip, so something has to physically touch the animal. A ground robot does that without FAA Part 107 questions, and it can sit still while it reads. See `docs/adr/0002-ground-rover-not-drone.md`.

## Quick Start

**Supported platforms:** Windows 11 (PowerShell 7), Ubuntu 22.04+, and macOS 14+ for the CAD and scripts. CI runs on Ubuntu.

You need [OpenSCAD](https://openscad.org) 2021.01 or newer. To regenerate the drawings you also need Python 3 and `rsvg-convert`.

```bash
git clone --recurse-submodules https://github.com/esanacore/lantern.git
cd lantern
```

<details>
<summary>Windows (PowerShell)</summary>

```powershell
winget install --id OpenSCAD.OpenSCAD -e
.\scripts\build_stl.ps1
```

The drawing generator and the tests are bash and Python; run them from Git Bash or WSL.

</details>

<details>
<summary>macOS (zsh)</summary>

```bash
brew install --cask openscad
brew install librsvg bash
bash scripts/build_stl.sh
```

</details>

<details>
<summary>Linux (bash)</summary>

```bash
sudo apt install openscad librsvg2-bin python3
bash scripts/build_stl.sh
```

</details>

STLs land in `build/stl/`. Print settings and the bill of materials are in `hardware/README.md`.

## Run

Open the model and pick a part from the `part` variable at the top, or render one from the command line:

```bash
openscad -o build/stl/wheel.stl -D 'part="wheel"' hardware/chipbot.scad
```

Regenerate the drawing set and the plate after any change to the model:

```bash
python3 hardware/drawings/make_drawings.py
```

Regenerate the README and demo renders (needs Node 18+, Python with Pillow, and ffmpeg; first run `npm install` in `scripts/render`):

```bash
node scripts/render/render_images.mjs
```

## Test

Same on every platform (Git Bash or WSL on Windows):

```bash
bash tests/test_cad.sh
```

## Demo

Open [`demo.html`](demo.html) for a one-page walkthrough of how the robot is meant to work.

## Project Structure

<details>
<summary>Full project structure</summary>

```text
lantern/
├── hardware/
│   ├── chipbot.scad        ← the whole robot, parametric, one file
│   ├── README.md           ← print settings, assembly
│   ├── BOM.md, bom.csv     ← bill of materials (CSV is the source)
│   └── drawings/           ← drawing generator, sheets, PDF
├── scripts/                ← STL build, BOM report, part mass
├── tests/                  ← automated CAD checks and their negative cases
├── docs/                   ← requirements, ADRs, architecture, drawings, sessions
├── wiki/                   ← wiki landing page
└── constitution/           ← Eric's Engineering Constitution (git submodule)
```

</details>

```mermaid
flowchart LR
    Officer[Officer's phone] <-- Wi-Fi / ESP-NOW --> ESP[ESP32 on the rover]
    ESP --> Motors[2x N20 motors]
    ESP <-- serial --> Reader[WL-134 reader]
    Reader --- Coil[Coil in tail paddle]
    Coil -. a few inches .- Chip[Pet microchip]
    Officer --> Lookup[Chip registry lookup]
```

## Drawings

The plate and the full drawing set are in [`docs/drawings/`](docs/drawings/README.md).

## Documentation

- Setup, per platform: `docs/SETUP.md`
- Project plan (phases, decisions, risks, budget): `docs/PROJECT_PLAN.md`
- Bill of materials: `hardware/BOM.md`
- Hardware build: `hardware/README.md`
- Roadmap: `TODO.md`
- Changelog: `CHANGELOG.md`
- Architecture: `docs/ARCHITECTURE.md`
- Architecture decisions: `docs/adr/`
- Product requirements: `docs/PRODUCT_REQUIREMENTS.md`
- MVP backlog: `docs/MVP_BACKLOG.md`

## Safety and legal notes

- The rover is meant for the road shoulder, never a live lane. Each agency sets its own policy.
- A missed read never proves there is no chip. The reader only sees ISO FDX-B chips, chips migrate, and range is short. The interface must say "no ISO chip found".
- The paddle touches dead animals. It needs a cleaning and disinfection plan before field use.
- Chip numbers link to owner records through registries. The app should only show what the officer is allowed to see.
- Prototype only. The radio board and the reader are not FCC certified, and the 2S LiPo has no built-in protection (see `docs/PROJECT_PLAN.md`, risks).

## License

Hardware design files are under CERN-OHL-S-2.0 (strongly reciprocal open hardware). Software and documentation are under Apache-2.0. See `LICENSE.md` for which files are which.

## Contributing

Before completing work:

- Update tests.
- Update documentation, including the per-platform instructions above for every platform the change touches.
- Regenerate the drawings when the model changes.
- Update TODO.md.
- Update CHANGELOG.md for user-facing changes.
- Review security impact.
