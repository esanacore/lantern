# Licensing

Lantern is open hardware with open-source software around it, so it uses two licenses. The full texts are in `LICENSES/`.

| What | License | SPDX |
| --- | --- | --- |
| Hardware design: `hardware/` (CAD source, BOM, drawing sheets and PDF), `docs/drawings/`, and any STL or other file built from them | CERN Open Hardware Licence v2, Strongly Reciprocal | `CERN-OHL-S-2.0` |
| Software: `scripts/`, `tests/`, `hardware/drawings/make_drawings.py`, future firmware and app code | Apache License 2.0 | `Apache-2.0` |
| Documentation everywhere else (`README.md`, `docs/`, `wiki/`, `demo.html`) | Apache License 2.0 | `Apache-2.0` |
| `constitution/` submodule | Its own license (Apache-2.0), see that repository | `Apache-2.0` |

What CERN-OHL-S means in practice: anyone can build, modify, and sell Lantern hardware, but if they distribute a modified design or products made from it, they have to share their modified design files under the same license. That keeps improvements open, which matters for a public-safety tool.

Files carry an `SPDX-License-Identifier` line where the format allows a comment.
