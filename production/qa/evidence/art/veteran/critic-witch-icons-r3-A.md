# Critic A, round 3: Hedge Witch and weapon icons (flail, rapier, cleaver)

Scored against `design/art/art-bible.md` (sections 3, 4, 5, 8.2, Appendix A), calibrated against the shipped
Newcomer (`assets/art/sprites/newcomer/`) and the shipped weapon icons (shortsword, warhammer, twin daggers,
spear, oak staff). I did not read the check, revision, self-review or other critic files.

## Checks I ran myself

| Check | Hedge Witch (15 strips) | Flail / Rapier / Cleaver |
|:-|:-|:-|
| Canvas | 128 x 80 cells, strip widths = frames x 128 | 24 x 24 each |
| Alpha | binary (0/255) on every strip | binary |
| Palette | 0 off-palette pixels; master 32 only (no accent ramp) | 0 off-palette; master only |
| Outer outline | 0 non-Ink edge pixels on body frames; non-Ink edges only on Candle smears and cast/impact VFX (the Newcomer's attack strips do the same) | 0 non-Ink edge pixels |
| Height | hood top at y 33 to 34 in idle, feet on y 79: body 46 to 47 px (Newcomer 47 to 48) | n/a |
| Frame counts and ms | identical to the Newcomer's `sprite.json` on all 15 animations; anchor (64, 79) | n/a |
| Isolated same-colour pixels | 1 to 12 per strip (Newcomer 24 to 139) | flail 14, rapier 5, cleaver 5 (siblings 1 to 8) |
| Lantern secondary motion | lantern core moves 2 to 5 px across run frames and 1 to 2 px in idle, so it swings | n/a |

## 1. Hedge Witch (`assets/art/sprites/hedge_witch/`)

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.0 | Master palette only. Moss L1 to L3 cloak, Arcane A1 to A3 robe (the Wits colour, a good semantic tie), Straw W6 rim like the Newcomer, lantern F5/F6 used as an emissive. Lichen L3 as the cloak's light tone is large and borrows the heal/success semantic; keep it to the rim side. |
| 2 | Silhouette and readability | 8.0 | Crook staff with hanging lantern plus the hooked hood tip is distinct from the Newcomer's V and survives at 50%. In run and roll the diagonal staff crosses the body and merges with it. |
| 3 | Scale, grid and technical fit | 8.5 | Correct cell, anchor, naming, binary alpha, 46 to 47 px body, timings match. |
| 4 | Outline and line quality | 8.0 | Clean Ink outline, consistent staff stair-steps, selective interior lines on the robe. |
| 5 | Pixel cleanliness | 8.0 | Very few orphans, clusters of 2 or more, no AI artefacts seen. |
| 6 | Light, form and material | 7.5 | Top key and rim are consistent. The robe is mostly a flat A2 field with few A1 fold breaks, the face is nearly one tone, and the staff wood is mostly 2 tones, so cloth, wood and skin are less distinct than they could be. |
| 7 | Value in context | 8.0 | Pops in both the tavern and the Act 1 composites. The lantern takes the eye first, which suits the character. The lower cloak hem in L1 sinks into the Act 1 dark; the Ink outline holds it. |
| 8 | Style and set consistency | 8.0 | Same head scale, outline and rim as the Newcomer. She carries more mass and detail than the sparse Newcomer, but she reads as the same game. |
| 9 | Animation | 8.0 | Exact counts and timings. Smears on attacks 1, 2 and heavy, Candle flash on heavy frame 3, hurt frame 1 a full Candle flash, roll frames 2 to 5 a tight ball, lunge on attack 3, the lantern swings, cloak trails in the air dash. The idle is low-motion (two frames change about 40 px), so the cloak drift is weaker than the Newcomer's scarf drift. |
| 10 | Originality and world fit | 8.0 | The lantern on the crook ties her to the game's warm-light rule and to hedge craft; the satchel and purple robe fit the tavern cast. A green pointed hood on a staff-wielder is a familiar fantasy shorthand, and the hood should stay a hood, not a cap. |
| | **Overall (mean of 10)** | **8.0** | **Ships, right at the bar.** No criterion below 6. |

## 2. Weapon icons (`assets/art/icons/weapons/`)

| # | Criterion | Chain flail | Rapier | Butcher's cleaver |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8.0 | 8.0 | 8.0 |
| 2 | Silhouette and readability | 8.0 | 7.5 | 9.0 |
| 3 | Scale, grid and technical fit | 8.5 | 8.5 | 8.5 |
| 4 | Outline and line quality | 7.5 | 8.0 | 8.5 |
| 5 | Pixel cleanliness | 7.5 | 8.0 | 8.5 |
| 6 | Light, form and material | 8.0 | 7.5 | 7.5 |
| 7 | Value in context | 7.5 | 7.5 | 8.0 |
| 8 | Style and set consistency | 8.0 | 7.5 | 8.0 |
| 10 | Originality and world fit | 8.0 | 8.0 | 8.5 |
| | **Overall (mean of 9)** | **7.89** | **7.83** | **8.28** |
| | Verdict | Not yet (0.11 short) | Not yet (0.17 short) | **Ships** |

Notes:

- **Chain flail.** The spiked ball reads well at 1x, with a top-left lit sphere (N7 to N4) and a clear haft
  with a Honey grip band. The chain (rows 2 to 12) is the weak point: a link, then an Ink-filled ring and
  overlapping Ink runs (rows 6 to 8) make a knot. At 1x and on the parchment card it reads as a tangle, not as
  links.
- **Rapier.** The anatomy is correct: a thin blade, a Straw quillon, a 1 px knuckle bow running back to the
  pommel, and a dark grip. But the 3 x 3 grey pommel is the heaviest cluster in the icon and outweighs the swept
  hilt, which is the dominant trait. At 1x the bow becomes a faint curl. It is the lightest-weight icon in the
  set, lighter than the spear, and it fades on the parchment card.
- **Cleaver.** It reads at a glance, with a real see-through hanging hole and a clean diagonal outline. The
  N5/N7 bevel band reads as a ground edge, and the riveted handle is good. The blade is a large flat N6 field;
  one N5 shadow step along the lower spine would give it form.

## Remaining fixes

**Hedge Witch (ships; polish only, not blocking):**
1. Break the flat A2 robe with 2 or 3 A1 fold clusters under the belt and at the hem, and give the face one W3
   shadow step under the hood.
2. Push the idle cloak hem 1 px on frames 2 to 3 and 5 to 6, so the idle drift matches the Newcomer's scarf.
3. Reduce the L3 area on the cloak's shadow side so Lichen stays a rim/light accent.

**Chain flail (blocking):**
1. Redraw the chain as 3 or 4 alternating links (an open ring, then an edge-on bar) in one clear arc from the
   haft tip to the ball. Remove the Ink mass at rows 6 to 8 that welds the links together.
2. Leave at least 1 px of transparent gap between the chain arc and the ball outline, so the two shapes separate
   at 1x.

**Rapier (blocking):**
1. Shrink the pommel to 2 x 2 (or 2 x 3) and make the knuckle bow and the swept guard the brightest and largest
   cluster. A W5/W6 bow, 2 px where it curves, would let the cup and loop read at 1x.
2. Add one N8 glint at the blade root and keep N7 along the top edge, so the blade holds against the parchment
   card.
3. Optional: a 2 px ricasso for the first 3 to 4 px above the guard, to add visual weight without losing the
   thin-blade read.

**Cleaver (ships; optional):** add an N5 step along the inner spine to model the flat blade.
