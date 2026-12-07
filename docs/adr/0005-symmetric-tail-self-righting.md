# ADR: Symmetric tail and two-face paddle so the robot works whichever way it lands

Status: Proposed

Date: 2026-12-07

## Relationships

- Extends: ADR-0003
- Supersedes: none
- Related: ADR-0002

## Promotion Criteria

- Toss test (FR-002, FR-003): after 10 underhand tosses onto grass, the robot recovers and reads a test chip every time, whichever way it landed.
- Mud test (NFR-008): drives and recovers on wet, muddy ground without the hinge jamming.
- Eric reviews the results.

## Context

A thrown robot lands at random. In v0.1 the tail was offset to one side of the axle and the coil sat under a thin skin on one face of the paddle, so landing the "wrong" way left the paddle on its thick face and tilted. Eric wants a mechanism that works in real conditions, including wet, muddy ground after rain, not one that only works on the bench.

Two ideas were discussed:

1. **A free-pivoting tail** that swings around the body tube so gravity drops it onto whichever side is down.
2. **A rigid, symmetric tail** that relies on the motors' reaction torque.

The free pivot does not work. On a two-wheel robot the motors are mounted in the body, and the tail is the only thing that stops the body from spinning instead of the wheels. With a free tail, driving the motors would mostly rotate the body tube in place.

## Decision

Keep the tail rigidly fixed to the body, and make the robot a mirror image of itself front to back:

- The boom sits in a clevis on the collar, on a plane through the axle, so the tail geometry is symmetric.
- The paddle is built from two identical halves with the coil in the middle and the same 1.2 mm skin on both faces, so it reads from either face.
- The hinge lets the paddle swing to either angle.

When the robot lands with the tail up, driving the motors swings the body and tail over the top (reaction torque) until the tail lands on the other side, where it sits exactly like the as-built pose, only facing the other way. The officer then drives in whichever direction puts the paddle onto the animal. Test T-008 checks in CAD that the paddle lies flat in both poses.

For mud: the hinge runs loose on purpose (0.8 mm clearance, 3.6 mm hole for a 3 mm pin), the wheels are closed with few, tall paddle lugs that end short of the faces so mud sheds sideways, and every material is bleach washable.

## Consequences

- No extra parts, springs, or actuators.
- "Forward" changes after a flip. Firmware needs an orientation reading (an IMU, or the tail-side camera planned for later) so the controls stay intuitive.
- A camera fixed to the body would point at the sky after a flip; any camera should ride on the tail collar, looking along the tail.
- Closed wheels are heavier (about 200 g printed for the pair).
- The paddle halves are bonded, so the coil cannot be swapped without printing a new paddle.

## Alternatives Considered

- **Free-pivot tail.** Rejected: the body would spin instead of the wheels.
- **Spring-loaded self-righting tail.** More parts to jam in mud, and still needs a symmetric paddle.
- **Coils on both faces with firmware switching.** Two coils, more wiring, and the same mechanical asymmetry problem.
