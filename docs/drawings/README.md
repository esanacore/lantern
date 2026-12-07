# Drawings

The project's plate: ChipBot's parts drawn apart along their assembly axes, in the manner of an antique patent drawing. The standard is in `constitution/DOCUMENTATION.md`, "Drawings".

![Plate: the Lantern rover drawn in the manner of an antique patent plate](plate.svg)

A decorative plate. It is not a patent or a patent application.

## Key

| No. | Part |
| --- | --- |
| 10 | Body tube, holds the electronics and battery |
| 12 | End cap, holds one N20 gearmotor (one each side) |
| 14 | Wheel, TPU, pressed onto the motor's D-shaft (one each side) |
| 16 | Tail collar, clamps to the tube and holds the boom in a clevis |
| 18 | Tail boom, runs back and down to the hinge |
| 20 | Coil paddle, two bonded halves with the reader coil between them, hinged so either face lies on the animal |

Bought parts (motors, electronics, screws, the coil itself) are not drawn on the plate.

## How it is made

`plate.svg` is generated, not drawn by hand. `hardware/drawings/make_drawings.py` projects each part of the exploded model with OpenSCAD and inks it into the plate template. It loads no fonts, images, or scripts from the network.

```bash
python3 hardware/drawings/make_drawings.py
bash constitution/scripts/check_drawings.sh .
```

## Drawing set

Generated from `hardware/chipbot.scad` by `hardware/drawings/make_drawings.py` (same command as above). Every view is an OpenSCAD projection of the model, overall sizes are measured from those projections, and feature sizes are the model parameters printed on each sheet. Status: prototype, unreleased. Values are model values, not inspection limits; no tolerances have been measured. `tests/test_cad.sh` (T-004) fails if any sheet falls behind the model's `model_rev`.

| Sheet | Part |
| --- | --- |
| [LAN-100](../../hardware/drawings/sheets/LAN-100.svg) | General assembly, exploded, with parts list and assembly notes |
| [LAN-110](../../hardware/drawings/sheets/LAN-110.svg) | Wheel |
| [LAN-120](../../hardware/drawings/sheets/LAN-120.svg) | Body tube |
| [LAN-130](../../hardware/drawings/sheets/LAN-130.svg) | End cap |
| [LAN-140](../../hardware/drawings/sheets/LAN-140.svg) | Tail collar |
| [LAN-150](../../hardware/drawings/sheets/LAN-150.svg) | Tail boom |
| [LAN-160](../../hardware/drawings/sheets/LAN-160.svg) | Coil paddle half (print 2) |
| [PDF, all sheets](../../hardware/drawings/lantern-drawing-set.pdf) | For printing |

There is one variant, so there is no dimension table across variants.
