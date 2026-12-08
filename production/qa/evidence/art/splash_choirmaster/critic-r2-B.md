# Critic B (technical artist), round 2: Choirmaster splash figures (2026-12-07)

Rubric: `design/art/art-bible.md` Appendix A, with 4 (palette, 4.5 value), 5 (5.3, 5.4) and 8.2 (pixel rules).
Still assets, so the overall is the mean of criteria 1 to 8 and 10. Ship rule: 8.0 or better, nothing below 6.
Judged against the shipped cards in `assets/art/ui/splash/` (Cellar Warden, Croupier's Champion, Gilded King,
Lantern Keeper, Iron Warden, Plague King, Rat King), not an ideal. Scripts and composites: `/tmp/sp2b/`
(`m.py`, `m2.py`, `c.py`, `sheet3x.png`, `detail.png`, `sprite_vs_card.png`).

## Measurements (my own PIL pass)

Composite as in `moment_splash.gd`: figure at the card's left edge, bottoms aligned, so figure row y sits on
backdrop row y minus 24. Contrast is WCAG luminance ratio. "Outline CR" compares the Ink outline pixel with the
backdrop pixel outside it; "inner-ring CR" steps through the Ink (up to 3 px) to the first lit pixel, which is what
the eye separates from the backdrop.

| Figure | Alpha | Colours | Off palette | Opaque px | Bbox (PIL) | Orphans (8-nbr) | Singletons (4-nbr) | Edge Ink share | Outline CR median / under 1.5 | Inner-ring CR median / p25 / under 1.5 |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Drowned Choirmaster | 0/255 | 15 | 0 | 9679 | 1,2,127,118 | 3 | 100 | 0.85 (1.00 above the cut row) | 1.40 / 0.60 | 5.03 / 1.61 / 0.21 |
| Tidal Choirmaster | 0/255 | 21 | 0 | 9679 | 1,2,127,118 | 3 | 110 | 1.00 | 1.40 / 0.64 | 5.03 / 1.55 / 0.25 |
| Bellwether | 0/255 | 20 | 0 | 9587 | 1,2,125,118 | 3 | 107 | 0.84 (1.00 above the cut row) | 1.29 / 0.65 | 3.50 / 1.61 / 0.24 |
| Cellar Warden (ref) | 0/255 | 22 | 5 (M) | 11081 | 0,13,126,118 | 24 | 183 | 0.68 | 1.91 / 0.36 | 2.06 / 1.20 / 0.43 |
| Croupier's Champion (ref) | 0/255 | 22 | 6 (V) | 8056 | 0,2,128,118 | 35 | 216 | 0.81 | 1.19 / 0.74 | 1.76 / 1.19 / 0.37 |
| Gilded King (ref) | 0/255 | 18 | 0 | 9451 | 0,2,122,118 | 25 | 140 | 0.79 | 1.55 / 0.46 | 2.65 / 1.66 / 0.18 |
| Lantern Keeper (ref) | 0/255 | 23 | 0 | 10313 | 0,0,118,118 | 26 | 224 | 0.87 | 1.40 / 0.65 | 1.57 / 1.17 / 0.49 |

Palette by ID: Drowned F3 N1 to N8 T1 to T6. Tidal adds C1 to C6, no F1 or F2. Bellwether adds W1 to W3 and F1 F2.
Every colour is in the 32 master colours or the Drowned Teal ramp T (4.2); T is the only accent ramp on each card.

Other checks:
- Non-Ink silhouette edge: none above row 117 on any of the three. On Drowned and Bellwether the only non-Ink edge is
  the bottom cut row (T1 80 px, N5 28 px and a few T2 to T4 and N3), the same open cut the siblings leave. Tidal's
  foot row under the wave is Ink, so it is closed all round. Siblings carry 6 to 51 non-Ink edge pixels above the cut.
- Inner-ring contrast by thirds of the card (median / share under 1.5): Drowned L 5.63/0.22, M 2.30/0.15,
  R 3.50/0.22. Tidal M drops to 1.17/0.57 (the C1 and C2 wave body meeting the dark backdrop). Bellwether R is
  2.80/0.28 (bell shoulder and mouth on the backdrop's dark half), still above every sibling's median.
- Head size: face (skull, cheek to cheek at the eye row 55) is 17 px wide, x 58 to 74; eyes 2 x 2 F3 at
  x 60 to 61 and 71 to 72, row 55. By the same read the Warden's face is about 22 px and the Champion's about 28 px,
  with their eyes at rows 45 to 50. The Choirmaster head is roughly 60 to 75 percent of the siblings' and sits
  5 to 10 px lower; the pipe bank above it carries the top of the frame.
- Framing: same bbox top (row 2) and bottom (row 117) as Champion, Gilded King and Rat King; right edge breaks
  the card on Drowned and Tidal (x 126), Bellwether stops at x 124.
- Ink 2 x 2 blocks: 120 to 125 per card (baton core, sockets, mouth, pipe slots), inside the siblings' range
  (28 to 580). No doubled outline corners seen at 3x.

### metrics.md verified

Confirmed: colour counts (15, 21, 20), off-palette 0, binary alpha, opaque counts, bboxes, 3 orphans per card,
Tidal dropping F1 F2, Bellwether keeping them, other 25 PNGs not re-checked by md5 (out of scope).
One correction: metrics.md says the three remaining orphans are "Ink or Ember pixels". Two are Ink, at (52, 70) and
(76, 73), but the third is a T2 pixel: (18, 117) on Drowned and Bellwether, (119, 99) on Tidal. All three are on
or beside Ink lines or the cut row and invisible at 1x; the automatic orphan recolour pass does not account for them.
The r1-B contrast numbers (median 3.49 and so on) are not comparable with my outline CR: r1-B's method differs.

## Visual read (3x sheet, 1x and 50 percent row, idle sprite beside the card, in-game entrance)

- Likeness to `boss_drowned-choirmaster_idle_strip08.png`: pipe bank behind the hood, skull with red eyes and
  teeth, long teal weed hair either side of the face, grey linen front, Bone baton in a bone claw: all present
  and in the sprite's colours. The sprite's hood is taller and more pointed; the card's is rounder. Acceptable for
  a bust.
- The organ bank is the strongest silhouette in the set at 1x and 50 percent.
- Pipes read as metal tubes with verdigris lips; skull is the lightest block and the first read after the eyes;
  linen is darker and flat (N5 is a small share of the chest), which keeps it under the face.
- Tidal: the wave now has depth (C2 swell, C3 swell lines, C4 face) and flat stepped caps; it still reads as a
  waterline band with three bumps across the lower quarter rather than a wave that is rising.
- Bellwether: the bell reads as cast metal (N8 specular stripe, N4 shoulder band, verdigris runs, T6 rim) and the
  claw now reads as a pale knot holding a dark oak handle. Clear in the in-game entrance at screen size.

## Drowned Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | 15 colours, master neutrals plus T only; F3 used only for the eyes; T6 act rim |
| 2 | Silhouette and readability | 8.5 | Organ bank and hood unmistakable at 1x and 50 percent |
| 3 | Scale, grid and technical fit | 8.5 | Correct canvas, binary alpha, set framing (rows 2 to 117) |
| 4 | Outline and line quality | 8.0 | Closed Ink above the cut; clean pipe slots and baton; far cope folds now long and stepped |
| 5 | Pixel cleanliness | 8.5 | 3 orphans against 24 to 41 on siblings; no visible noise at 3x |
| 6 | Light, form and material | 8.0 | Skull, pipe metal and linen are three distinct greys under one top-left key; linen lit plane is faint |
| 7 | Value hierarchy in context | 8.5 | Inner-ring median 5.03:1, the best in the set; face is the brightest block |
| 8 | Style and set consistency | 7.5 | Rig, rim and framing match; head 60 to 75 percent of siblings' and set lower |
| 10 | Originality and world fit | 8.5 | Organ-pipe crown and weed hair belong to the Choir Basin |
| | **Overall** | **8.3** | Ships |

Optional fix: enlarge the skull by 2 to 3 px in width (face about 20 px) and raise it 2 to 3 px, trimming the
centre pipe's root to make room, so the head matches the siblings' weight.

## Tidal Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Wave in master C, figure in T: legal, two cold blue-green families side by side; throat now T2 and T3 |
| 2 | Silhouette and readability | 8.5 | Wave adds the form's state to the shared silhouette |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned |
| 4 | Outline and line quality | 8.5 | Silhouette edge 100 percent Ink, foot row included; r1's open wave edge is fixed |
| 5 | Pixel cleanliness | 8.0 | 3 orphans; wave orphan-free; crest caps flat and stepped |
| 6 | Light, form and material | 8.0 | Water now has crest, lit face, swell and depth bands |
| 7 | Value hierarchy in context | 8.0 | Overall 5.03:1, but the wave body meets the backdrop at 1.17:1 in the middle third |
| 8 | Style and set consistency | 7.5 | Head as Drowned; the wave reads as a waterline band more than a rising wave |
| 10 | Originality and world fit | 8.5 | Clear Tidal variant without redrawing the boss |
| | **Overall** | **8.2** | Ships |

Optional fix: give the wave one taller curl on the near (right) side rising past the sleeve, so it reads as
rising water rather than a level band; lift the swell's lower edge one step (C2 to C3) where it meets the backdrop.

## Bellwether

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | T plus W1 to W3 handle and F1 F2 throat: legal and purposeful |
| 2 | Silhouette and readability | 8.5 | Bell breaks the right side and is now visibly held; reads at in-game size |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned |
| 4 | Outline and line quality | 8.0 | Closed Ink above the cut; claw knuckles and handle cleanly separated |
| 5 | Pixel cleanliness | 8.5 | 3 orphans; claw built from 2 px clusters |
| 6 | Light, form and material | 8.0 | Bell reads as cast metal in four tones plus specular; shares its greys with the pipes |
| 7 | Value hierarchy in context | 8.0 | Inner-ring median 3.50:1 (lowest of the three, still above every sibling); right third 2.80:1 |
| 8 | Style and set consistency | 7.5 | Head as Drowned |
| 10 | Originality and world fit | 8.5 | The hand bell now reads as rung, not floating |
| | **Overall** | **8.2** | Ships |

Optional fix: the shared head size (as Drowned). Second, lift the bell's mouth and lower shoulder edge one step
where they meet the backdrop's dark half, or push the N8 stripe one pixel wider, to raise the right third.

## Verdict

All three ship under this critic: 8.3, 8.2, 8.2, no criterion below 7.5. No ranked fixes are required; the fixes
above are optional, and the one shared across the set is the head size (criterion 8).
