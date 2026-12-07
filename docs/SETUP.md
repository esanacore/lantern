# Workstation Setup

How to set up a machine to build the parts, regenerate the drawings, and run the tests.

## IDE Setup

This project follows Eric's Engineering Constitution. After cloning, run `git submodule update --init --recursive` so the `constitution/` submodule is present. See `docs/HELP.md` and `constitution/INTEGRATION.md`.

## Supported Platforms

- Windows: Windows 11, PowerShell 7 for the STL build; Git Bash or WSL for the drawing generator and tests.
- macOS: macOS 14+ with Homebrew bash 4+.
- Linux: Ubuntu 22.04+.

CI runs on Ubuntu.

## Prerequisites

- OpenSCAD 2021.01 or newer
- Python 3.10+ (drawing generator only, standard library)
- rsvg-convert (drawing PDF only)
- Git 2.x

<details>
<summary>Windows (PowerShell)</summary>

```powershell
winget install --id OpenSCAD.OpenSCAD -e
winget install --id Python.Python.3.12 -e
winget install --id Git.Git -e
```

For `rsvg-convert`, use WSL (`sudo apt install librsvg2-bin`) or skip the PDF with `--no-pdf`.

</details>

<details>
<summary>macOS (zsh)</summary>

```bash
brew install --cask openscad
brew install python librsvg bash git
```

</details>

<details>
<summary>Linux (bash)</summary>

```bash
sudo apt install openscad python3 librsvg2-bin git
```

</details>

## Verify Prerequisites

```bash
openscad --version && python3 --version && rsvg-convert --version && git submodule status
```

## Installation

```bash
git clone --recurse-submodules https://github.com/esanacore/lantern.git
cd lantern
```

## First Run

```bash
bash scripts/build_stl.sh          # STLs into build/stl/
bash tests/test_cad.sh             # CAD checks
```

```powershell
.\scripts\build_stl.ps1            # Windows
```

## Environment Variables

None.
