# Operations

Lantern has no deployed service. "Operations" here means building, using, and cleaning the robot.

## Deployment

- **Environments**: bench (indoors), field trial (closed area), field use (road shoulder, with agency approval).
- **Deployment Procedure**: build parts with `scripts/build_stl.sh`, assemble per `hardware/README.md`, flash firmware (not written yet).
- **Approvals / Gates**: no field use on public roads until the agency has a written policy for it.
- **Rollback**: not applicable.

## Monitoring & Observability

- **Logs**: firmware serial log (planned).
- **Metrics**: none.
- **Alerts**: none.

## Safe Operations

- Use only on the shoulder, never in a live lane. The officer stays behind the vehicle or a barrier.
- Treat the paddle as contaminated after every use. Wear gloves, clean, and disinfect it before storing.
- Charge LiPo batteries in a fire-safe bag; do not use a puffed battery.
- **Backup/Restore**: not applicable.
- **Stateful Changes**: none.

## Incident Response

1. Stop the robot and recover it if safe.
2. Note what happened, where, and the robot's state.
3. For anything involving people, traffic, or damage, write a postmortem from `constitution/templates/docs/INCIDENT_POSTMORTEM.md` into `docs/incidents/` and add the fixes to `TODO.md`.
