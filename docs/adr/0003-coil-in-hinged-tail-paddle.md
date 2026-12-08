# ADR: Reader coil in a hinged tail paddle, far from the motors

Status: Proposed

Date: 2026-12-07

## Relationships

- Extends: ADR-0002
- Supersedes: none
- Related: ADR-0004, ADR-0005 (v0.2 makes the paddle two-faced and the tail symmetric)

## Promotion Criteria

- Bench test: WL-134 module reads FDX-B test chips through a tissue stand-in (water bag or meat) with the coil in a printed paddle. Record the distance.
- Bench test: read distance with an N20 motor running at the real spacing, compared with motors off.
- Eric reviews the results and accepts or revises the layout.

## Context

134.2 kHz readers lose range near motors, metal, and switching noise. The coil also has to lie flat against fur at varying body shapes, and the robot has to get it there by driving, not by flying.

## Decision

Put the coil in a flat paddle at the end of a tail boom, hinged with a nylon pin so the paddle lies flat on the ground and follows the animal's body. The paddle has ski chamfers on both ends so reversing slides it up onto the animal. The boom length is computed in the model so the hinge sits just above the ground, which puts it about 90 mm behind the axle and the coil centre about 140 mm from the motors. Firmware should stop the motors during each read.

The reader module stays in the body tube; the coil leads run along the boom as a twisted pair.

Update, 2026-12-07 (v0.2): the hinge pin is now a PEEK screw, not nylon (bleach). With the symmetric tail of ADR-0005 the hinge sits about 108 mm behind the axle and the coil centre about 154 mm behind it, roughly 170 mm from each motor.

## Consequences

- Read range is limited by the 1.2 mm plastic skin under the coil (parameter `coil_floor` in v0.1, `coil_skin` from v0.2).
- The paddle touches dead animals and needs a cleaning plan.
- Lead length may shift the coil tuning slightly; the bench test checks this.

## Alternatives Considered

- **Coil under the body.** Too close to the motors and too high off the ground.
- **Coil on a winch or arm.** More parts and more to break when thrown.
- **Reader module on the paddle.** Keeps leads short but puts electronics where fluids are and adds weight at the end of the boom.
