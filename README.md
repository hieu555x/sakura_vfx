# Sakuga VFX — Flutter clone

A Flutter clone of the [Sakuga VFX gallery](https://sakuga-vfx.vercel.app/gallery/)
(`finktheartist/sakuga-vfx`), reverse-engineered from the shipped web
components and rebuilt with Flutter's rendering stack.

## What's inside

- **The gallery page** — header, filter pills (All 31 / New in v2 19 /
  Classic 12 / Katakana SFX 38), both card sections, the interactive
  katakana SFX bar, and per-card actions (docs link, copy install, copy
  agent prompt) — matching the original layout, palette and typography.
- **31 anime-reactive controls** (`lib/controls/`) — every card is a live
  demo: squash-and-stretch springs, impact frames, bursts, smoke, debris
  cubes, dash smears, wind ribbons, and spoken result lines ("Clicked",
  "Dropped: …", "Rated: 5 / 5", …).
- **The SakugaFX layer** (`lib/fx/sakuga_fx.dart`) — the Flutter twin of
  the site's single fixed canvas: one global overlay that draws every
  effect in window coordinates, fed by spring physics (`Spring`,
  `SquashyController`) ported from the web core.
- **All 38 brushed katakana words** (`lib/fx/katakana_data.dart`) — the
  real Potrace vector paths extracted from the 30 shipped component
  scripts, rendered with an SVG path parser (`lib/fx/katakana.dart`),
  including solid / hollow / dotted styles.

## Evidence

Reverse-engineering artifacts (raw gallery HTML, all 30 component
scripts, the extracted word data, extraction script) are kept in
`../rea_evidence/`.
