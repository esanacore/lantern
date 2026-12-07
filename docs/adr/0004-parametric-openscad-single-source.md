# ADR: One parametric OpenSCAD file as the single source of geometry

Status: Accepted

Date: 2026-12-07

## Relationships

- Extends: none
- Supersedes: none
- Related: ADR-0003

## Context

The hardware will change a lot while the bench tests and first prints happen. The constitution requires a drawing set generated from the CAD, and Eric prints on his own machines.

## Decision

Keep every printable part in `hardware/chipbot.scad`, driven by named parameters. Derived values (boom length, hinge position) are computed and echoed by the model. A `model_rev` string is bumped whenever geometry changes. STLs, drawing sheets, the PDF, and the plate are all generated from that file by scripts; generated STLs are not committed.

## Consequences

- Text-based CAD diffs cleanly and is reviewable in pull requests.
- Anyone can rebuild the parts with free tools on Windows, macOS, or Linux.
- OpenSCAD 2021.01 (the version in Ubuntu) uses the slower CGAL renderer; the drawing script takes a couple of minutes.
- Organic shapes are harder in OpenSCAD than in a feature-based CAD tool. Revisit if that starts to hurt.

## Alternatives Considered

- **FreeCAD or Fusion 360.** Better for complex shapes, but binary or cloud-tied files, and harder to diff and script.
- **CadQuery or build123d.** Scriptable Python CAD; a good option later if OpenSCAD limits bite.
