# Bundled fonts

Noto Serif is bundled rather than pulled from the system so a render produces the same
glyphs everywhere, works offline, and does not fail on a machine where the font is missing.
It also carries full Vietnamese coverage (U+1EA0–U+1EF9), which many default serif faces drop.

| File | Family | Version | Source |
| --- | --- | --- | --- |
| `NotoSerif-Regular.ttf` | Noto Serif Regular | 2.004 | [google/get/noto](http://www.google.com/get/noto/) |
| `NotoSerif-Bold.ttf` | Noto Serif Bold | 2.004 | [google/get/noto](http://www.google.com/get/noto/) |

Licensed under the SIL Open Font License 1.1 — see `OFL.txt`, whose copyright line matches
the notice embedded in these binaries. The OFL permits redistribution as part of a larger
work; it does not permit selling the fonts on their own.

Copy both files into `videos/<slug>/assets/fonts/` when scaffolding a video. `DESIGN.md`
loads them through `@font-face` with a `unicode-range` — see `references/design-contract.md`.
