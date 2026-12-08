# Lantern

Lantern is a small throwable rover that checks animals on the road shoulder for a pet microchip, so an animal control officer does not have to walk into traffic to find out whether an animal is somebody's pet. The first robot is ChipBot: two wheels, a body tube (not sealed yet), and a hinged paddle on its tail that carries a 134.2 kHz reader coil against the animal.

## Getting started

Install OpenSCAD, clone with submodules, and build the parts. Full steps per platform are in `docs/SETUP.md`.

## How it works

An ESP32 drives two N20 gearmotors and reads a WL-134 FDX-B module over serial. The officer drives from a phone, reverses the paddle onto the animal, and the chip number comes back to the phone. Firmware and the app are not written yet. See `docs/ARCHITECTURE.md`.

## Where things live

- `hardware/` the model, build notes, and drawing generator
- `docs/drawings/` the plate and links to every drawing sheet
- `docs/adr/` why it is a ground rover, why the coil sits in the tail, why one OpenSCAD file
- `tests/` the CAD checks

## See also

- `docs/HELP.md` common questions
- `docs/OPERATIONS.md` using and cleaning the robot safely
- `TODO.md` what is next
