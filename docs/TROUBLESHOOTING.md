# Troubleshooting

## Common Issues

### T-004 fails: drawing is behind the model revision

- **Symptoms**: `tests/test_cad.sh` reports a sheet or the plate is behind `model_rev`.
- **Cause**: `model_rev` in `hardware/chipbot.scad` was bumped without regenerating the drawings.
- **Fix**: run `python3 hardware/drawings/make_drawings.py` and commit the sheets, PDF, and plate.

### The drawing generator is slow

- **Symptoms**: `make_drawings.py` takes a few minutes.
- **Cause**: OpenSCAD 2021.01 uses the CGAL renderer for every projection.
- **Fix**: none needed. A newer OpenSCAD with the Manifold backend is much faster.

### Wheel will not press onto the motor shaft

- **Symptoms**: the D-shaft hole is too tight or too loose.
- **Cause**: printer and TPU variation.
- **Fix**: change `shaft_fit` in `hardware/chipbot.scad` (positive loosens), rebuild the wheel.

### Caps do not fit the tube

- **Fix**: adjust `fit` (per-side clearance) and rebuild both parts.

### T-006 fails: BOM.md is out of date or bom.csv is invalid

- **Symptoms**: `tests/test_cad.sh` reports T-006.
- **Cause**: `hardware/bom.csv` changed without regenerating, or a row is malformed (duplicate id, unknown `price_status`, a `|` in a field).
- **Fix**: run `python3 scripts/bom_report.py`; it names the bad row. Then regenerate the drawings so the assembly sheet's parts list matches (T-007).

## Environment Reset

```bash
rm -rf build && git submodule update --init --recursive
```
