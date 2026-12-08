# ADR: Ground rover instead of a drone for chip reading

Status: Accepted

Date: 2026-12-07

## Relationships

- Extends: none
- Supersedes: none
- Related: ADR-0003, ADR-0004

## Context

The goal is to find out whether an animal on the side of the road is a chipped pet, without an officer walking into traffic. The first idea was a small drone launched from the vehicle.

Pet microchips are passive ISO 11784/11785 FDX-B tags at 134.2 kHz. They are powered by near-field magnetic coupling, which falls off very steeply with distance. Handheld readers work at a few inches, and the best large-coil readers reach roughly a foot in ideal conditions. Nothing reads one from altitude. Chips also migrate in the body, and a vehicle strike can move or damage them.

## Decision

Use a small ground rover that carries the reader coil to the animal and sweeps it across the body. Rule out flying for v0.

We also ruled out a self-balancing (two-wheel inverted pendulum) chassis and chose a two-wheel throwable layout with a trailing tail, the same layout as commercial throwable police robots.

## Consequences

- No FAA Part 107 questions for the robot itself. Agencies still need a policy for using it on road shoulders.
- The robot has to cope with gravel, grass, curbs, and ditches. Wheel size and tread matter.
- A two-wheel robot with a tail sits still when stopped, which the reader needs, and survives being thrown.
- If it lands upside down the tail points up. Self-righting is open work. (Update, 2026-12-07: ADR-0005 proposes the answer.)

## Alternatives Considered

- **Drone with a reader.** Cannot read from a useful height; would have to land or lower a tethered coil, adding Part 107 and low-altitude-over-road issues.
- **Self-balancing robot.** Must work constantly to stay upright, falls on slips or low battery, and cannot hold still well while reading.
- **Reader on an extension pole.** Cheapest and already exists. Still the recommended baseline to compare against; the rover only wins where walking up to the animal is actually dangerous.
