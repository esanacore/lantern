# ChipBot v0.1 hardware

A small throwable two-wheel rover for checking roadside animals for a pet microchip without the officer walking into traffic. The reader coil sits in a hinged paddle on the tail. The robot backs up to the animal, the paddle rides up onto it, and the robot sweeps it across the shoulders a few times while the reader listens.

Status: concept geometry, not printed or tested yet. Expect to tune fits after the first prints.

![side view](../docs/images/assembly_side.png)

## Why it looks like this

- **Ground robot, not a drone.** Pet chips are 134.2 kHz passive tags, and realistic read range is a few inches. Something has to physically touch the animal anyway, and a ground robot keeps it out of FAA rules.
- **Two wheels and a tail, not self-balancing.** It sits still when stopped, which is what the reader needs, and it survives being tossed.
- **The coil is far from the motors.** The hinge is about 90 mm behind the axle, so the coil center ends up around 140 mm away. Motors and metal near the coil kill read range.
- **Hinged paddle.** It lies flat on the ground and follows the animal's body instead of digging in. Both ends have ski chamfers.

## Parts

All parts are in `chipbot.scad`. Build the STLs with `bash scripts/build_stl.sh` (or `.\scripts\build_stl.ps1`); they land in `build/stl/`. Dimensioned drawings are in `drawings/`.

| Part | Qty | Material | Orientation | Notes |
|---|---|---|---|---|
| wheel | 2 | TPU 95A | inner face down | D-shaft press fit, tune `shaft_fit` |
| body_tube | 1 | PETG | standing | 52 mm OD, 130 mm long |
| end_cap | 2 | PETG | flange down | holds one N20, aux hole for switch or charge port |
| tail_collar | 1 | PETG | standing | slides to the middle of the tube |
| tail_boom | 1 | PETG (or TPU for more give) | flat | zip-tie slots for the coil leads |
| coil_paddle | 1 | PETG | flat | coil groove open on top, 1.2 mm skin underneath |

Suggested settings: 0.2 mm layers, 4 walls, 30% gyroid. For the TPU wheels use 3 walls and slow down.

## Bill of materials (electronics and hardware)

| Item | Qty | Notes |
|---|---|---|
| N20 gearmotor, 6 V, about 100 to 300 RPM, 3 mm D-shaft at least 9 mm long | 2 | lower RPM gives more torque on grass |
| DRV8833 dual motor driver | 1 | |
| ESP32-C3 SuperMini (or similar small ESP32) | 1 | Wi-Fi or ESP-NOW link to the officer's phone or handheld |
| WL-134 FDX-B 134.2 kHz reader module with its coil | 1 | serial output with the chip ID |
| 1S LiPo, about 1000 mAh, plus TP4056 USB-C charger board | 1 | must fit within about 80 mm of free tube length |
| Small slide switch | 1 | goes in a cap aux hole |
| Small camera (ESP32-CAM or an FPV cam), optional for v0.1 | 1 | for the visual ID part later |
| M1.6 x 3 screws | 4 | motor to cap |
| M3 x 12 screws and nuts | 2 | boom to collar |
| M3 x 30 **nylon** screw and nylon nut | 1 | hinge pin. Nylon so there is no metal near the coil. |
| M3 set screw | 1 | collar to tube |

## Assembly

1. Screw each N20 into an end cap from the inside with two M1.6 screws.
2. Wire motors, driver, ESP32, reader module, battery, and switch. Electronics go in the middle of the tube.
3. Slide the tail collar onto the middle of the tube, line the tab up with the coil lead hole, and lock it with the set screw.
4. Press the caps into the tube. Add a drop of CA once everything works.
5. Press the wheels onto the shafts.
6. Lay the coil in the paddle groove, run the leads out the side channel, and pot it with epoxy or hot glue.
7. Bolt the boom to the collar tab, pin the paddle on with the nylon screw, and zip-tie the leads along the boom into the tube.

Keep the coil leads twisted. At 134 kHz a short twisted run like this should not throw off the tuning much, but verify on the bench.

## Tuning knobs

| Parameter | What it changes |
|---|---|
| `coil_od`, `coil_groove_w` | match these to the actual coil you get |
| `coil_floor` | plastic between the coil and the animal. Thinner means more range, less durability |
| `tail_angle` | boom angle. Boom length recalculates automatically to keep the paddle flat |
| `wheel_d` | bigger wheels handle rougher shoulders, boom length follows |
| `fit`, `shaft_fit` | print clearances |

## Bench test before the full build

1. Put the WL-134 on an ESP32 and read FDX-B test chips in free air. Record the max distance.
2. Repeat through a water bag or raw meat to simulate tissue.
3. Repeat with the coil in a printed paddle.
4. Repeat with a running N20 motor at the real distance to check for interference.

Those numbers decide the final coil size and how many sweeps the robot should do.

## Known gaps for v0.2

- If it lands upside down after a throw, the tail points up. Needs a self-righting tail or a firmware flip-and-drive routine.
- No weather sealing yet.
- Paddle needs a cleaning and disinfection plan, since it touches dead animals.
- Chip lookup flow (AAHA universal lookup) is not built yet.

## Render

```
openscad -o build/stl/wheel.stl -D 'part="wheel"' hardware/chipbot.scad
```

Parts: `wheel`, `body_tube`, `end_cap`, `tail_collar`, `tail_boom`, `coil_paddle`, `assembly`, `exploded`.

When you change geometry, bump `model_rev` at the top of `chipbot.scad` and regenerate the drawings:

```
python3 hardware/drawings/make_drawings.py
```

`tests/test_cad.sh` fails if the drawings fall behind the model.
