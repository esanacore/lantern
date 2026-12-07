# Command Reference

| Command | What it does |
| --- | --- |
| `bash scripts/build_stl.sh` | Build every printable part into `build/stl/` |
| `.\scripts\build_stl.ps1` | Same, from PowerShell |
| `openscad -o out.stl -D 'part="wheel"' hardware/chipbot.scad` | Build one part (`wheel`, `body_tube`, `end_cap`, `tail_collar`, `tail_boom`, `paddle_half`, `assembly`, `assembly_flipped`, `exploded`) |
| `python3 hardware/drawings/make_drawings.py` | Regenerate the drawing sheets, PDF, and plate from the model |
| `python3 hardware/drawings/make_drawings.py --no-pdf` | Same, without rsvg-convert |
| `bash tests/test_cad.sh` | Run the CAD checks |
| `bash constitution/scripts/check_compliance.sh .` | Constitution compliance report |
| `bash constitution/scripts/check_drawings.sh .` | Check the plate and drawing set links |
