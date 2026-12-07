# ChipBot v0.1 bill of materials

Everything needed to build one ChipBot v0.1 prototype and run the bench tests.

- **Bought parts** live in [`bom.csv`](bom.csv), the single source. The tables and totals below are generated from it by `python3 scripts/bom_report.py`; `tests/test_cad.sh` fails if they drift.
- **Printed parts** come from `hardware/chipbot.scad`. Masses come from `python3 scripts/part_mass.py`.
- **Prices**: "verified" means read off the seller's page on the date shown. "estimate" means typical marketplace pricing that has not been checked against a live listing yet, so treat it as a budget number and check before ordering.

## Printed parts

| Part | Drawing | Qty | Material | Solid volume each | Solid mass, all |
| --- | --- | --- | --- | --- | --- |
| Wheel | LAN-110 | 2 | TPU 95A | 74.8 cm³ | 181 g |
| Body tube | LAN-120 | 1 | PETG | 48.5 cm³ | 62 g |
| End cap | LAN-130 | 2 | PETG | 11.2 cm³ | 28 g |
| Tail collar | LAN-140 | 1 | PETG | 13.0 cm³ | 17 g |
| Tail boom | LAN-150 | 1 | PETG | 5.8 cm³ | 7 g |
| Coil paddle | LAN-160 | 1 | PETG | 28.0 cm³ | 36 g |

Solid mass is an upper bound. With 4 walls and 30% gyroid, expect roughly 50 to 70% of it, so about 200 g of plastic. The wheels are the heaviest parts; lighter spokes are on the TODO list if throwing shows it matters.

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
| B-04 | Micro metal gearmotor 150:1 MP 6 V (N20 size) | Pololu 2368 | 2 | $23.95 | $47.90 | verified, 2026-12-07 | 150 rpm and 0.67 A stall at 6 V; 9 mm D-shaft; generic N20 150 rpm is a cheaper alternate |
| B-05 | Dual motor driver carrier | Pololu 2130 (DRV8833) | 1 | $10.95 | $10.95 | verified, 2026-12-07 | 2.7 to 10.8 V; 1.2 A per channel continuous |

### Control

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-06 | ESP32-C3 SuperMini dev board | ESP32-C3 SuperMini | 1 | $5.00 | $5.00 | estimate, 2026-12-07 | Prototype only; bare-chip board is not FCC certified (see PROJECT_PLAN risks) |

### Power

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-07 | 2S 7.4 V 1000 mAh LiPo | SparkFun PRT-11855 | 1 | $16.95 | $16.95 | verified, 2026-12-07 | 70 x 35 x 18 mm fits the tube; no protection circuit; JST-XH balance lead |
| B-08 | 5 V 500 mA step-down regulator for the ESP32 | Pololu 2843 (D24V5F5) | 1 | $8.95 | $8.95 | verified, 2026-12-07 | 5.1 to 36 V in; 13 x 10 x 3 mm |
| B-09 | Reader supply: 9 V battery for the bench (alkaline) | generic 9 V alkaline | 2 | $2.50 | $5.00 | estimate, 2026-12-07 | Datasheet baseline; switching supplies reduce read range |
| B-10 | Reader supply candidate: USB-C rechargeable 9 V Li-ion (2 pack) | Paleblue Voyager 9V or similar | 1 | $25.00 | $25.00 | estimate, 2026-12-07 | Contains a boost converter; bench test B-004 checks it does not cut read range |
| B-11 | 2S balance charger (skip if you own one) | generic 2S JST-XH balance charger | 1 | $20.00 | $20.00 | estimate, 2026-12-07 | Required: the 2S pack cannot use a 1S USB charger |
| B-12 | Slide or toggle power switch | generic SPDT mini toggle | 1 | $1.00 | $1.00 | estimate, 2026-12-07 | Fits the 7 mm cap aux hole |

### Wiring

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-13 | Level-shift resistors for reader TX (10 k and 20 k) | generic 1/4 W | 2 | $0.10 | $0.20 | estimate, 2026-12-07 | 5 V TX into 3.3 V ESP32 RX |
| B-14 | 26 AWG silicone wire and heat shrink | generic | 1 | $8.00 | $8.00 | estimate, 2026-12-07 | Twisted pair for the coil leads |

### Hardware

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-15 | M1.6 x 3 machine screw | generic | 4 | $0.20 | $0.80 | estimate, 2026-12-07 | Motor to end cap |
| B-16 | M3 x 12 screw and nut | generic | 2 | $0.20 | $0.40 | estimate, 2026-12-07 | Boom to collar |
| B-17 | M3 x 30 nylon screw and nylon nut | generic nylon 6/6 | 1 | $0.40 | $0.40 | estimate, 2026-12-07 | Hinge pin; nylon keeps metal away from the coil |
| B-18 | M3 set screw | generic | 1 | $0.20 | $0.20 | estimate, 2026-12-07 | Collar to tube |
| B-19 | Small zip ties | generic | 6 | $0.05 | $0.30 | estimate, 2026-12-07 | Coil leads along the boom |

### Consumable

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-20 | Potting epoxy (5 minute or marine) | generic | 1 | $8.00 | $8.00 | estimate, 2026-12-07 | Seals the coil in the paddle groove |

### Filament

| ID | Item | Part number | Qty | Unit | Ext | Price | Notes |
| --- | --- | --- | --- | --- | --- | --- | --- |
| B-21 | PETG for body parts (about 150 g solid) | generic PETG 1.75 mm | 1 | $4.00 | $4.00 | estimate, 2026-12-07 | Solid volume from scripts/part_mass.py |
| B-22 | TPU 95A for wheels (about 180 g solid) | generic TPU 95A 1.75 mm | 1 | $6.00 | $6.00 | estimate, 2026-12-07 | Solid volume from scripts/part_mass.py |

### Totals

| | USD |
| --- | --- |
| Verified prices | $119.73 |
| Estimated prices | $151.30 |
| **All lines** | **$271.03** |
| Of which optional (B-03, B-10, B-11) | $79.98 |

Shipping and tax are not included.

<!-- GENERATED:BOM END -->

## Power architecture (v0.1)

The WL-134 datasheet calls for a 9 V supply at about 140 mA and warns that DC-DC (switching) supplies reduce read range. That shapes the power plan:

| Rail | Source | Feeds | Why |
| --- | --- | --- | --- |
| 7.4 V nominal (6.0 to 8.4 V) | 2S LiPo (B-07) | DRV8833 and motors | Within the DRV8833's 10.8 V limit. Firmware caps motor PWM at about 70% so the 6 V motors see about 6 V average. |
| 5 V | D24V5F5 buck (B-08) from the 2S pack | ESP32-C3 5 V pin | The ESP32's own regulator makes 3.3 V. |
| 9 V | Separate 9 V battery (B-09 or B-10) | WL-134 only | Keeps the reader off the noisy motor rail. Bench test B-004 decides between alkaline and USB-C Li-ion. |

The reader's TX pin is 5 V TTL and the ESP32-C3 is a 3.3 V part, so a 10 k / 20 k divider (B-13) goes between them.

Rough budget: motors about 0.2 A each while driving, ESP32 about 0.1 A average with Wi-Fi peaks near 0.35 A. The 1000 mAh pack should give well over an hour of driving. The reader draws about 1.3 W from its own battery.

## Estimated robot mass

| Group | Mass |
| --- | --- |
| Printed parts | about 200 g |
| 2S LiPo | about 50 g |
| 9 V battery | about 45 g |
| Motors, boards, reader, wiring, screws | about 60 g |
| **Total** | **about 355 g** |

These are estimates; weigh the first build.

## Gotchas

- **Reader antenna size.** The WL-134's quoted range (about 18 cm on a 2 x 12 mm glass chip) is with a 97 x 97 mm square antenna. The v0.1 paddle groove assumes a 60 mm coil. A smaller coil reads shorter, so this is the first thing the bench test settles; see the project plan, decision D-2.
- **Coil inductance.** If you wind your own coil, match the stock antenna's 580 µH or the module will be off tune.
- **Motor shaft length.** The Pololu MP motors have a 9 mm shaft. After the 1.6 mm cap wall and 1.2 mm gap, the wheel hub engages about 6 mm. Generic N20 motors vary; buy ones with a shaft of at least 9 mm.
- **The 2S pack needs a balance charger.** The earlier draft listed a 1S LiPo and a TP4056 USB charger; the 2S pack replaced it because the reader and motors need more than 4.2 V.
- **Not FCC certified.** The ESP32-C3 SuperMini uses a bare chip, not a certified module. Fine for a prototype; a product needs a certified module (project plan, risk R-5).
- **Nylon near the coil.** Use the nylon hinge screw and keep steel screws and the battery out of the paddle.
