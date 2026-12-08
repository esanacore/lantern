# ChipBot v0.2 bill of materials

Everything needed to build one ChipBot v0.2 prototype, run the bench tests, and carry it in a vehicle.

- **Bought parts** live in [`bom.csv`](bom.csv), the single source. The tables and totals below are generated from it by `python3 scripts/bom_report.py`; `tests/test_cad.sh` fails if they drift.
- **Printed parts** come from `hardware/chipbot.scad`. Masses come from `python3 scripts/part_mass.py`.
- **Prices**: "verified" means read off the seller's page on the date shown. "estimate" means typical marketplace pricing that has not been checked against a live listing yet, so treat it as a budget number and check before ordering.

## Printed parts

| Part | Drawing | Qty | Material | Solid volume each | Solid mass, all |
| --- | --- | --- | --- | --- | --- |
| Wheel (closed, paddle tread) | LAN-110 | 2 | TPU 95A | 254.0 cm³ | 615 g |
| Body tube | LAN-120 | 1 | ASA | 48.5 cm³ | 52 g |
| End cap | LAN-130 | 2 | ASA | 11.2 cm³ | 24 g |
| Tail collar (clevis) | LAN-140 | 1 | ASA | 13.1 cm³ | 14 g |
| Tail boom | LAN-150 | 1 | ASA | 6.9 cm³ | 7 g |
| Coil paddle half | LAN-160 | 2 | ASA | 18.9 cm³ | 41 g |

Solid mass is an upper bound. The ASA parts at 4 walls and 30% gyroid come out around 50 to 70% of it (about 85 g). The closed TPU wheels at 3 walls and 10 to 15% gyroid come out around 30 to 40% (about 200 g for the pair). Closed wheels are heavier than the v0.1 spoked ones but have nowhere for mud to pack.

### Materials policy

ASA for the body parts and TPU 95A for the wheels. ASA holds up to sun, heat in a parked vehicle, and bleach; it needs an enclosed printer. PETG is fine for quick bench prototypes but softens around 70 to 80 °C, which a closed trunk in summer can reach. No PLA anywhere. Bench test B-006 confirms the bleach resistance of what we actually print.

## Bought parts

<!-- GENERATED:BOM START (scripts/bom_report.py) -->

### Reader

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-01 | 134.2 kHz FDX-B reader module with antenna coil | WL-134 | 1 | $42.00 | $42.00 | estimate, 2026-12-07 | Needs 9 V at about 140 mA; TX is 5 V TTL 9600 8N2; stock antenna 580 uH |
| B-02 | ISO FDX-B test microchips 2.12 x 12 mm (20 pack) | generic ISO 11784/11785 | 1 | $25.00 | $25.00 | estimate, 2026-12-07 | Standard pet chip size; use for B-001 to B-003 |
| B-03 | ISO FDX-B mini microchips 1.4 x 8 mm (20 pack) | generic ISO 11784/11785 | 1 | $34.98 | $34.98 | verified, 2026-11-27 | Worst case: small chips read shorter |

### Drive

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-04 | Micro metal gearmotor 150:1 MP 6 V (N20 size) | Pololu 2368 | 2 | $23.95 | $47.90 | verified, 2026-12-07 | 150 rpm, 1.3 kg-cm stall (extrapolated), and 0.67 A stall at 6 V; 9 mm D-shaft; generic N20 150 rpm is a cheaper alternate |
| B-05 | Dual motor driver carrier | Pololu 2130 (DRV8833) | 1 | $10.95 | $10.95 | verified, 2026-12-07 | 2.7 to 10.8 V; 1.2 A per channel continuous |

### Control

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-06 | ESP32-C3 SuperMini dev board | ESP32-C3 SuperMini | 1 | $5.00 | $5.00 | estimate, 2026-12-07 | Prototype only; bare-chip board is not FCC certified (see PROJECT_PLAN risks) |

### Power

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-07 | 2S 7.4 V 1000 mAh LiPo | SparkFun PRT-11855 | 1 | $16.95 | $16.95 | verified, 2026-12-07 | 70 x 35 x 18 mm; fits the 47 mm bore on its own but not beside the 9 V battery (see Fit in BOM.md); no protection circuit; 25C; Deans discharge plug and JST-XH balance lead |
| B-08 | 5 V 500 mA step-down regulator for the ESP32 | Pololu 2843 (D24V5F5) | 1 | $8.95 | $8.95 | verified, 2026-12-07 | 5.1 to 36 V in; 13 x 10 x 3 mm; no reverse-voltage protection |
| B-09 | Reader supply: 9 V battery for the bench (alkaline) | generic 9 V alkaline | 2 | $2.50 | $5.00 | estimate, 2026-12-07 | Datasheet baseline; switching supplies reduce read range |
| B-10 | Reader supply candidate: USB-C rechargeable 9 V Li-ion (2 pack) | Paleblue Voyager 9V or similar | 1 | $25.00 | $25.00 | estimate, 2026-12-07 | Contains a boost converter; bench test B-004 checks it does not cut read range |
| B-11 | 2S balance charger (skip if you own one) | generic 2S JST-XH balance charger | 1 | $20.00 | $20.00 | estimate, 2026-12-07 | Required: the 2S pack cannot use a 1S USB charger |
| B-12 | Power switch, DPDT (one pole per battery) | generic DPDT mini toggle or slide | 1 | $1.00 | $1.00 | estimate, 2026-12-07 | Switches the 2S pack and the 9 V battery together; mounting spot is open because the v0.2 cap aux hole sits behind the closed wheel |
| B-25 | Inline fuse holder with 3 A fuse for the 2S pack | generic mini blade or 5 x 20 mm | 1 | $3.00 | $3.00 | estimate, 2026-12-07 | The pack has no protection circuit and can push tens of amps into a short; fuse it right at the pack lead |

### Wiring

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-13 | Level-shift resistors for reader TX (10 k and 20 k) | generic 1/4 W | 2 | $0.10 | $0.20 | estimate, 2026-12-07 | 5 V TX into 3.3 V ESP32 RX: 10 k in series from TX and 20 k from RX to ground (about 3.3 V at the pin) |
| B-14 | 26 AWG silicone wire and heat shrink | generic | 1 | $8.00 | $8.00 | estimate, 2026-12-07 | General wiring; the coil leads are a twisted pair and must be 1.2 mm or thinner where they leave the paddle edge (30 AWG silicone or the coil's own leads) |
| B-26 | Deans (T-plug) pigtail to mate with the 2S pack | generic Deans T-plug | 1 | $2.00 | $2.00 | estimate, 2026-12-07 | PRT-11855 has a Deans discharge plug; check the gender on the pack before ordering |
| B-27 | 9 V battery snap connector | generic | 1 | $1.00 | $1.00 | estimate, 2026-12-07 | Reader supply lead |
| B-28 | Battery sense resistors (100 k and 33 k) | generic 1/4 W | 2 | $0.10 | $0.20 | estimate, 2026-12-07 | Divides the 2S pack voltage for an ESP32 ADC pin (8.4 V reads about 2.1 V) so firmware can stop driving near 3.3 V per cell; the pack has no cutoff of its own |

### Hardware

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-15 | M1.6 x 3 machine screw | generic | 4 | $0.20 | $0.80 | estimate, 2026-12-07 | Motor to end cap from the outside face; pan or cheese head no taller than 1.6 mm so the wheel relief clears it |
| B-16 | M3 x 16 screw and nut | generic | 2 | $0.20 | $0.40 | estimate, 2026-12-07 | Boom through the collar clevis |
| B-17 | M3 x 35 PEEK screw and PEEK nut | generic PEEK | 1 | $3.50 | $3.50 | estimate, 2026-12-07 | Hinge pin; PEEK is non-metallic and bleach resistant (nylon is not) |
| B-18 | M3 set screw | generic | 1 | $0.20 | $0.20 | estimate, 2026-12-07 | Collar to tube |
| B-19 | Small zip ties | generic | 6 | $0.05 | $0.30 | estimate, 2026-12-07 | Coil leads along the boom; nylon ages with bleach so treat as replaceable |

### Consumable

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-20 | Epoxy (5 minute or marine) | generic | 1 | $8.00 | $8.00 | estimate, 2026-12-07 | Bonds the two paddle halves and pots the coil between them |

### Filament

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-21 | ASA for body parts (about 140 g solid) | generic ASA 1.75 mm | 1 | $4.00 | $4.00 | estimate, 2026-12-07 | Solid volume from scripts/part_mass.py; never PLA |
| B-22 | TPU 95A for closed wheels (about 615 g solid, about 200 g printed) | generic TPU 95A 1.75 mm | 1 | $8.00 | $8.00 | estimate, 2026-12-07 | Closed wheels at 3 walls and 10 to 15% gyroid; check the TPU is rated for dilute bleach (B-006) |

### Transport

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-23 | Weatherproof hard case, interior at least 260 x 215 x 120 mm | Apache 3800 (Harbor Freight) or Pelican 1450 class | 1 | $40.00 | $40.00 | verified, 2026-11-29 | IP65; confirm interior size fits the 249 x 202 x 109 mm robot; shell is bleach safe |
| B-24 | Closed-cell polyethylene foam sheet for the case insert | generic PE foam (Minicel or similar) 1 in | 1 | $20.00 | $20.00 | estimate, 2026-12-07 | Replaces the open-cell pluck foam, which soaks up fluids; washable and bleach safe |

### Totals

| | USD |
| --- | --- |
| Verified prices | $159.73 |
| Estimated prices | $182.60 |
| **All lines** | **$342.33** |
| Of which optional (B-03, B-10, B-11, B-23, B-24) | $139.98 |

Shipping and tax are not included.

<!-- GENERATED:BOM END -->

## Power architecture

The WL-134 datasheet calls for a 9 V supply at about 140 mA and warns that DC-DC (switching) supplies reduce read range. That shapes the power plan:

| Rail | Source | Feeds | Why |
| --- | --- | --- | --- |
| 7.4 V nominal (6.0 to 8.4 V) | 2S LiPo (B-07) through the fuse (B-25) and switch (B-12) | DRV8833 and motors | Within the DRV8833's 10.8 V limit. Firmware caps motor PWM at about 70% so the 6 V motors see about 6 V average on a full pack. Stall is 0.67 A per motor at 6 V, under the driver's 1.2 A per channel. |
| 5 V | D24V5F5 buck (B-08) from the 2S pack | ESP32-C3 5 V pin | The ESP32's own regulator makes 3.3 V. |
| 9 V | Separate 9 V battery (B-09 or B-10) through the switch's second pole | WL-134 only | Keeps the reader off the noisy motor rail. Bench test B-004 decides between alkaline and USB-C Li-ion. |

The reader's TX pin is 5 V TTL and the ESP32-C3 is a 3.3 V part, so a divider (B-13) goes between them: 10 k in series from TX, 20 k from the ESP32 RX pin to ground, which puts about 3.3 V on the pin. The two supplies share a ground through the reader's serial line.

Protection, because the pack has none of its own:

- **Fuse (B-25)** right at the pack lead. A 25C pack can push tens of amps into a short inside a closed plastic tube.
- **Low-voltage stop.** A 100 k / 33 k divider (B-28) lets the ESP32 read the pack voltage. Firmware should stop driving near 6.6 V (3.3 V per cell) and say so on the phone.
- **Polarity.** The DRV8833 carrier has reverse-voltage protection. The buck (B-08) does not, so use the keyed pack connector (B-26) and never bare leads.
- **Switch (B-12)** is DPDT so one throw turns off both batteries. Left on, the reader would flatten a 9 V alkaline in a few hours.

Rough budget, all estimates until measured: motors about 0.2 A each while driving, ESP32 about 0.1 A average with Wi-Fi peaks near 0.35 A. The 1000 mAh pack should give well over an hour of driving. The reader draws about 1.3 W from its own battery.

## Estimated robot mass

| Group | Mass |
| --- | --- |
| Printed parts | about 285 g |
| 2S LiPo | about 50 g |
| 9 V battery | about 45 g |
| Motors, boards, reader, wiring, screws | about 60 g |
| **Total** | **about 440 g** |

These are estimates; weigh the first build. If it throws badly, the wheel infill is the first place to save weight.

## Fit inside the tube (not solved yet)

Measured from the model: the bore is 47.2 mm and the tube is 130 mm long. Each motor reaches about 25 mm in from its end, which leaves about 80 mm of clear bore between the motors.

- The 2S pack (70 x 35 x 18 mm) fits that space on its own, with the small boards in the gaps above and below it.
- The 9 V battery (about 48 x 26 x 17 mm, plus its snap) does not fit with it. Side by side the two need a bore of about 47.5 mm with zero padding. End to end they are about 125 mm long.
- The WL-134 board size has not been checked against a real board.

So v0.2 cannot hold both batteries. The options are a longer or fatter tube, or a reader supply that is not a 9 V battery (decision D-3 in the project plan). This is tracked in `TODO.md`.

## Size and carry case

The assembled robot is about 249 x 202 x 109 mm (from the model). It rides in a weatherproof hard case (B-23) with a closed-cell polyethylene foam insert (B-24) in the trunk next to the officer's other gear. The case must be fully washable and bleach safe:

- Hard plastic shell, IP65 or better, no fabric anywhere.
- Closed-cell PE foam only. The pick-and-pluck foam these cases ship with is open-cell and soaks up fluids, so it gets thrown away.
- A charge port on the robot so it can be topped up without unpacking, planned for v0.3. It needs a new spot: the cap aux hole is behind the closed wheel. A 2S pack also needs a balance lead brought out, or a small 2S charger board inside.

## Cleaning

Robot and case are cleaned with soap and water, then a dilute bleach solution (the agency's usual disinfectant dilution), then a water rinse. Agencies use different disinfectants, so bench test B-006 soaks ASA, PETG, TPU, PEEK, the epoxy, and the case foam for a week each in dilute bleach, a quaternary ammonium product, and accelerated hydrogen peroxide before any field use. The body is not yet sealed against immersion, so wipe it, do not dunk it, until the v0.3 gaskets exist.

## Gotchas

- **Reader antenna size.** The WL-134's quoted range (about 18 cm on a 2 x 12 mm glass chip) is with a 97 x 97 mm square antenna. The paddle groove assumes a 60 mm coil. A smaller coil reads shorter, so this is the first thing the bench test settles; see the project plan, decision D-2.
- **Coil inductance.** If you wind your own coil, match the stock antenna's 580 µH or the module will be off tune.
- **Motor shaft length.** The Pololu MP motors have a 9 mm shaft. After the 1.6 mm cap wall, the 1.2 mm gap, and the 1.2 mm screw-head relief, about 5 mm of shaft is in the wheel hub. That is not much for a 110 mm wheel in soft TPU, and the shaft also takes the landing load. Generic N20 motors vary; buy ones with a shaft of at least 9 mm. Add a drop of CA to the D-flat if the wheels slip, and plan on a rigid hub if they still do.
- **The 2S pack needs a balance charger.** The earlier draft listed a 1S LiPo and a TP4056 USB charger; the 2S pack replaced it because the reader and motors need more than 4.2 V.
- **Not FCC certified.** The ESP32-C3 SuperMini uses a bare chip, not a certified module. Fine for a prototype; a product needs a certified module (project plan, risk R-5).
- **No metal near the coil, and no nylon where bleach goes.** The hinge pin is a PEEK screw (B-17): non-metallic and bleach resistant. Nylon would be fine for the coil but degrades with bleach.
- **Paddle halves.** The two halves are the same part. Print two, lay the coil in one, bond the other on top with epoxy. The lead channels exist on both sides so either half works on either side. They leave through the front edge, 1.2 mm tall, so the contact faces stay closed; fill both exits with epoxy.
