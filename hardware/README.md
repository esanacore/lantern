# ChipBot v0.2 hardware

A small throwable two-wheel rover for checking roadside animals for a pet microchip without the officer walking into traffic. The reader coil sits in a hinged paddle on the tail. The robot backs up to the animal, the paddle rides up onto it, and the robot sweeps it across the shoulders a few times while the reader listens.

Status: concept geometry, not printed or tested yet. Expect to tune fits after the first prints.

v0.2 works whichever way it lands: the tail is symmetric about the axle and the paddle reads from both faces (see `docs/adr/0005-symmetric-tail-self-righting.md`). Wheels are closed with paddle tread for mud, and every material is bleach washable. No PLA.

![side view](../docs/images/assembly_side.png)

## Why it looks like this

- **Ground robot, not a drone.** Pet chips are 134.2 kHz passive tags, and realistic read range is a few inches. Something has to physically touch the animal anyway, and a ground robot keeps it out of FAA rules.
- **Two wheels and a tail, not self-balancing.** It sits still when stopped, which is what the reader needs, and it survives being tossed.
- **The coil is far from the motors.** The hinge is about 108 mm behind the axle, so the coil center ends up about 154 mm behind it and roughly 170 mm from each motor. Motors and metal near the coil kill read range. Whether that is far enough is a bench question (B-003).
- **Hinged paddle.** It lies flat on the ground and follows the animal's body instead of digging in. Both ends have ski chamfers.

## Parts

All parts are in `chipbot.scad`. Build the STLs with `bash scripts/build_stl.sh` (or `.\scripts\build_stl.ps1`); they land in `build/stl/`. Dimensioned drawings are in `drawings/`.

| Part | Qty | Material | Orientation | Notes |
|---|---|---|---|---|
| wheel | 2 | TPU 95A | hub face up | closed wheel, 3 walls, 10 to 15% gyroid; D-shaft press fit, tune `shaft_fit`. Hub face up keeps the shaft hole and screw relief open on top. The lug ends start 2 mm off the bed, so support them |
| body_tube | 1 | ASA | standing | 52 mm OD, 130 mm long |
| end_cap | 2 | ASA | flange down | holds one N20. The 7 mm aux hole ends up behind the closed wheel, so in v0.2 it only passes a wire or an LED (see Known gaps) |
| tail_collar | 1 | ASA | standing | slides to the middle of the tube; clevis holds the boom centered |
| tail_boom | 1 | ASA | on its long edge | knuckle prints upright but starts 5 mm off the bed, so support the knuckle and neck; zip-tie slots for the coil leads |
| paddle_half | 2 | ASA | mating face down | identical halves; coil sits between them with 1.2 mm skin on each face; lead channels leave through the front edge |

Body parts are ASA: it handles sun, heat in a parked vehicle, and bleach. Print ASA in an enclosed printer with no part-cooling fan or a low one, 0.2 mm layers, 4 walls, 30% gyroid. PETG is fine for quick bench prototypes. The closed TPU wheels use 3 walls, 10 to 15% gyroid, printed slowly.

## Bill of materials

The full bill of materials, with part numbers, prices, the power plan, and gotchas, is in [`BOM.md`](BOM.md). Its source is [`bom.csv`](bom.csv).

## Assembly

1. Slide each N20 into its end cap from the inside and fasten it with two M1.6 x 3 screws from the outside face. Use pan or cheese heads no taller than 1.6 mm: the wheel has a 1.2 mm relief so it clears them.
2. Wire motors, driver, ESP32, buck regulator, reader module, both batteries, the fuse, and the switch per the power plan in `BOM.md`. Put the divider on the reader TX line: 10 k in series from TX, 20 k from the ESP32 RX pin to ground. Electronics go in the middle of the tube (see Known gaps: the two batteries do not both fit yet).
3. Slide the tail collar onto the middle of the tube, line the clevis up with the coil lead hole, and lock it with the set screw.
4. Press the caps into the tube. Add a drop of CA once everything works.
5. Press the wheels onto the shafts, relief side toward the cap. About 5 mm of shaft ends up in the hub.
6. Lay the coil in the groove of one paddle half, run the leads out one side channel, then epoxy the second half on top, knuckles lined up. Scuff the mating faces first, fill both lead exits with epoxy (the unused one too), and clamp until cured. The exit is 1.2 mm tall, so use thin leads there.
7. Bolt the boom into the collar clevis with 2x M3 x 16, pin the paddle on with the PEEK screw (snug, not tight: it must swing freely), and zip-tie the leads along the boom into the tube.

Keep the coil leads twisted. At 134 kHz a short twisted run like this should not throw off the tuning much, but verify on the bench.

## Tuning knobs

| Parameter | What it changes |
|---|---|
| `coil_od`, `coil_groove_w` | match these to the actual coil you get |
| `coil_skin` | plastic between the coil and the animal on each face. Thinner means more range, less durability |
| `tail_angle` | boom angle. Boom length recalculates automatically to keep the paddle flat both ways up |
| `hinge_gap` | hinge clearance; loose on purpose so mud does not jam it |
| `wheel_d` | bigger wheels handle rougher shoulders, boom length follows |
| `fit`, `shaft_fit` | print clearances |

## Bench test before the full build

1. Put the WL-134 on an ESP32 and read FDX-B test chips in free air. Record the max distance.
2. Repeat through a water bag or raw meat to simulate tissue.
3. Repeat with the coil in a printed paddle.
4. Repeat with a running N20 motor at the real distance to check for interference.

Those numbers decide the final coil size and how many sweeps the robot should do.

## Known gaps

- No gaskets yet, so wipe the body rather than rinsing it. The coil lead hole in the tube is open too.
- Nowhere to mount the power switch or a charge port. The cap aux hole from v0.1 now sits 1.2 mm behind the closed wheel.
- The 2S pack and a 9 V battery do not both fit in the tube. Side by side they need a bore of about 47.5 mm (the tube is 47.2 mm, with no padding), and end to end they are about 125 mm long with only about 80 mm free between the motors. The tube has to grow or the reader supply has to change (decision D-3).
- The wheels hang on 5 mm of a 3 mm shaft in soft TPU, and the motor shafts take the whole landing load. Expect to need a rigid hub or an outboard support after the first toss tests.
- The collar is held on the smooth tube by one set screw. It may turn when the tail takes a hit.
- It can come to rest on one wheel face, standing on end. Nothing in v0.2 gets it out of that pose.
- Cleaning procedure waits on the bleach soak test (B-006).
- Chip lookup flow (AAHA universal lookup) is not built yet.

## Render

```
openscad -o build/stl/wheel.stl -D 'part="wheel"' hardware/chipbot.scad
```

Parts: `wheel`, `body_tube`, `end_cap`, `tail_collar`, `tail_boom`, `paddle_half`, `assembly`, `assembly_flipped`, `exploded`. `paddle_full` shows the two halves bonded.

When you change geometry, bump `model_rev` at the top of `chipbot.scad` and regenerate the drawings:

```
python3 hardware/drawings/make_drawings.py
```

`tests/test_cad.sh` fails if the drawings fall behind the model.
