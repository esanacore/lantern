# Architecture

How Lantern is wired and organized. Today it is hardware only; firmware and the officer app are planned.

## System Overview

A two-wheel throwable rover (ChipBot) carries a 134.2 kHz microchip reader coil in a hinged paddle on its tail. An ESP32 drives two N20 gearmotors, talks to a WL-134 reader module over serial, and links to the officer's phone over Wi-Fi or ESP-NOW. The phone shows the chip number and, later, a camera view and a registry lookup. Owner data stays with the registry and the officer's agency, never on the robot.

## Component Diagram

```mermaid
flowchart LR
    subgraph Rover[ChipBot rover]
        ESP[ESP32-C3] --> DRV[DRV8833 driver] --> M[2x N20 motors]
        ESP <-- UART --> RDR[WL-134 reader]
        RDR --- COIL[Coil in tail paddle]
        BAT[2S LiPo 7.4 V] --> FUSE[Fuse and switch] --> DRV
        FUSE --> BUCK[5 V buck] --> ESP
        FUSE -. sense divider .-> ESP
        B9[9 V battery] --> RDR
        CAM[Camera, planned] -.-> ESP
    end
    COIL -. "134.2 kHz, a few inches" .- CHIP[Pet microchip]
    PHONE[Officer's phone, planned] <-- "Wi-Fi / ESP-NOW" --> ESP
    PHONE -. planned .-> REG[Registry lookup]
```

## Power

Two isolated supplies: a 2S LiPo runs the motors (through the DRV8833) and the ESP32 (through a 5 V buck), and a separate 9 V battery runs the reader so motor and switching noise stay off it. The reader's 5 V TX line reaches the 3.3 V ESP32 through a resistor divider (10 k in series, 20 k to ground). The pack has no protection circuit, so it gets an inline fuse, and the ESP32 watches its voltage through a second divider. Details and the reasoning are in `hardware/BOM.md`.

## Data Flow

1. The officer drives the rover from the phone to the animal.
2. The rover reverses so the paddle rides onto the animal, stops its motors, and the reader listens.
3. On a read, the ESP32 sends the 15-digit chip number to the phone.
4. The officer looks the number up through a registry. The robot never stores owner data.

## Key Technologies

- **Hardware CAD**: OpenSCAD (one parametric file), Python drawing generator, rsvg-convert for the PDF.
- **Electronics (planned)**: ESP32-C3, DRV8833, WL-134 FDX-B reader, N20 gearmotors.
- **Firmware (planned)**: not chosen yet (Arduino or ESP-IDF).
- **App (planned)**: not chosen yet.

## Repository Structure

- `hardware/`: the model, hardware README, drawing generator and sheets.
- `scripts/`: STL build scripts, BOM report, part mass.
- `tests/`: automated CAD checks and their negative cases.
- `docs/`: requirements, ADRs, drawings, sessions.
- `constitution/`: Eric's Engineering Constitution (submodule).

## Layer Boundaries

No software layers yet. Declare them here when firmware or app code lands.
