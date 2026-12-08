# Session: Rendered visuals for the README and demo

- **Date:** 2026-12-07
- **Agent:** Claude (claude-opus-5-5)
- **Branch / PR:** main (pushed directly at Eric's request)
- **Topics:** visuals, renders, three.js, playwright, readme, demo page, turntable gif, exploded view, images
- **Related:** NFR-006, T-013, 2026-12-07-full-repo-review.md

## Request

Eric asked for major improvements to the visuals and to push them to main.

## Context

- The README showed flat OpenSCAD preview screenshots, and the demo page drew the robot as a circle and a line.
- The constitution requires the demo page to be self-contained (inline scripts and styles); local images are allowed.

## Decisions

- Render from the CAD model, never by hand: OpenSCAD exports each part in each pose, three.js renders in headless Chromium with soft shadows, Pillow captions and crops, FFmpeg makes the turntable GIF (agent).
- A warm paper background on every image so they read in GitHub light and dark themes (agent).
- Safety orange body parts in the renders, called out as a suggestion for roadside visibility, not a spec (agent).
- `docs/images/renders.json` stamps the model revision; test T-013 fails when the renders fall behind the model, with two negative cases (agent).

## Discoveries

- Headless Chromium's software WebGL (SwiftShader) renders shadows fine; the full set takes about 2.5 minutes, most of it OpenSCAD exports (cached on reruns when the model has not changed).

## Outcome

- New images: hero, turntable GIF, both resting poses, labeled exploded view, parts gallery, and a transparent side render for the demo. Old OpenSCAD screenshots removed.
- README leads with the hero and turntable; the demo page was redesigned around the renders with a phone panel and light and dark themes, checked by screenshot in both.
- OTS inventory gained three.js, Playwright, Node.js, Pillow, and FFmpeg.

## Corrections

- 2026-12-07: Eric opened demo.html downloaded on its own and the images were broken, because they were relative links to docs/images/. The renders are now embedded as data URIs by scripts/render/inline_demo.py (run by the render script), and T-013 checks they are current.

## Open Questions

- Body color for the real build: orange is only a suggestion.
