# Command Reference

| Command | What it does |
| --- | --- |
| `bash scripts/build_stl.sh` | Build every printable part into `build/stl/` |
| `.\scripts\build_stl.ps1` | Same, from PowerShell |
| `openscad -o out.stl -D 'part="wheel"' hardware/chipbot.scad` | Build one part (`wheel`, `body_tube`, `end_cap`, `tail_collar`, `tail_boom`, `paddle_half`, `assembly`, `assembly_flipped`, `exploded`) |
| `python3 hardware/drawings/make_drawings.py` | Regenerate the drawing sheets, PDF, and plate from the model |
| `python3 hardware/drawings/make_drawings.py --no-pdf` | Same, without rsvg-convert |
| `node scripts/render/render_images.mjs` | Render the README and demo images from the model (run `npm install` in `scripts/render` first; needs Pillow and ffmpeg) |
| `bash tests/test_cad.sh` | Run the full suite: CAD checks, then the negative cases |
| `bash tests/test_cad.sh --only T-004,T-006` | Run a subset |
| `bash tests/test_negative.sh` | Run only the negative cases |
| `python3 scripts/bom_report.py` | Regenerate the tables in `hardware/BOM.md` from `hardware/bom.csv` (`--check` to compare only) |
| `python3 scripts/part_mass.py` | Solid volume and mass of each printed part (after `build_stl.sh`) |
| `bash constitution/scripts/check_compliance.sh .` | Constitution compliance report |
| `bash constitution/scripts/check_drawings.sh .` | Check the plate and drawing set links |
