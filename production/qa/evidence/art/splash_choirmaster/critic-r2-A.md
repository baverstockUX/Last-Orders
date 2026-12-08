# Critic A (art director lens): Choirmaster splash figures, round 2

Date: 2026-12-07. Rubric: `design/art/art-bible.md` Appendix A, read with 4.5, 4.6, 5.3, 5.4 and 8.2.
Still assets, so criterion 9 is not scored and the overall is the mean of the other nine.
Ship rule: overall 8.0 or better, no criterion below 6.

## What I looked at

- The three r2 figures composited on their own backdrops at 1x, 2x and 4x (nearest), plus close crops of the
  skull, baton claw, wave, bell and far cope at 5x to 6x (scratch in `/tmp/sp2a`).
- The set row at 2x: Cellar Warden, Croupier's Champion, Croupier, then the three Choirmaster cards.
- `ingame_entrance_bellwether.png` (banner over `a2_boss_choir_basin`) and the sprite contact sheet
  `production/qa/evidence/art/choirmaster_v2/contact_sheet_2x.png`.
- `metrics.md` round 2 (palette check passed, binary alpha, 3 Ink or Ember orphans per card). Cleanliness below
  is judged by eye, not by that count.
- One measurement of my own: the far cope's main teal (35,120,122) against the backdrop teal band behind it
  (15,48,54) is about 2.7:1. The Ink outline carries the edge, but the mass itself sits close to the band.

## Shared verdict

Round 2 is a real step. All three cards now read as the in-game sprite at 1x: organ-pipe crown, teal hood,
pale skull with Ember eyes, teal weed hair, grey linen and baton. The face is the lightest block and the eyes are
the first read, which is right. Pipe tubes are clean straight bands with verdigris lips, the baton is outlined
along its whole length, and the palette is disciplined (master plus T, with one purposeful extra ramp per
variant). Against the shipped siblings the cards sit close, but not yet level, for three shared reasons:

1. **Head presence.** The skull is about 21 px wide against 30 px or more on the Warden, Champion and Croupier.
   In the set row the Choirmaster is the only card whose face is a small element inside its costume.
2. **Cope mass.** The far cope (left) and the near sleeve are built from rounded fold blobs that step softly into
   each other. Next to the Champion's crisp coat planes they read as slightly pillowed and less deliberate, and
   the mid teal sits close in value to the backdrop's teal band.
3. **Flat linen.** The grey under-robe is one near-flat panel; the lit plane (N5, 4 percent of the chest) does not
   read at 1x, so the centre of the card is a dead grey column under the face.

None of these is below 7; each is what keeps the card just under 8.

## Drowned Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Master plus T only; three greys for three materials in order; F3 eyes as the semantic enemy tell. |
| 2 | Silhouette and readability | 8.5 | Organ crown is unmistakable as a black shape at 1x and in the banner; the baton is thin but clear. |
| 3 | Scale, grid and technical fit | 8 | Correct canvas, binary alpha, bbox matches siblings, no mixels seen. |
| 4 | Outline and line quality | 7.5 | Clean Ink outline on pipes, hood and baton; cope and sleeve edges wobble in uneven runs. |
| 5 | Pixel cleanliness | 7.5 | No stray marks by eye; the mouth and teeth area is busy at 4x and cope folds are soft rounded clusters. |
| 6 | Light, form and material | 7.5 | Top key consistent; skull and pipe tubes convincing; cope pillowed; linen flat. |
| 7 | Value hierarchy in context | 7.5 | Eyes then face first, correct; cope mass close to the backdrop band (about 2.7:1). |
| 8 | Style and set consistency | 7.5 | Same rig and outline as the set; head noticeably smaller than every sibling. |
| 10 | Originality and world fit | 8.5 | Drowned organ-choir is specific to the Choir Basin and Act 2; nothing derivative. |

**Overall: 7.83 (does not ship; no criterion below 6).**

Ranked fixes:

1. Enlarge the skull to about 26 to 28 px wide (shorten the centre three pipes or drop the pipe roots 3 to 4 px
   to make room), keeping the long jaw. This alone closes most of the set gap.
2. Redraw the far cope and near sleeve as two or three long directional folds with hard 2 px shadow bands
   (T1 to T3) and lit ridges (T4 and T5), no rounded blob ends; run the 2 px T6 boss rim unbroken along the
   shoulders (4.6 rule 3) so the cope separates from the backdrop band.
3. Give the linen a readable plane: N5 lit top under the chin, N4 body, an N3 cast shadow from the hair and hood
   falling across it.
4. Simplify the mouth: one Ink mouth shape with three or four clear 2 px teeth instead of the broken row.

## Tidal Choirmaster (rising wave)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7.5 | Frost C for the water is a second accent ramp beside T; justified semantically, but it is two. |
| 2 | Silhouette and readability | 8 | Base silhouette plus a water line; the wave changes the bottom edge but not the outline much. |
| 3 | Scale, grid and technical fit | 8 | As base; Ink foot row under the wave is tidy. |
| 4 | Outline and line quality | 7.5 | Wave top is a clean stepped curve; shared cope wobble. |
| 5 | Pixel cleanliness | 7.5 | Wave free of noise; crest caps are tiny 1 to 2 px ledges that read as specks at 1x. |
| 6 | Light, form and material | 7.5 | C4 lit face over C2 swell reads as water; swell lines are regular and banded. |
| 7 | Value hierarchy in context | 7.5 | Wave sits correctly under the face; adds little focal pull. |
| 8 | Style and set consistency | 7.5 | Shared head size issue. |
| 10 | Originality and world fit | 8.5 | The wave tells the Veteran story; the teal throat loses the red Veteran tell the base mouth now shares. |

**Overall: 7.72 (does not ship; no criterion below 6).**

Ranked fixes:

1. Make the wave *rise*: a diagonal swell climbing from low right to high left (to about y 80 on the far side),
   with one large curling crest (3 to 4 px cap, C6 and N8 lip, C3 shadow under) instead of a regular sine band.
   At 1x it currently reads as a water strip at the foot of the card, not a surge.
2. Break the parallel swell lines into two or three lengths at different angles so they stop banding.
3. Shared fixes 1 to 3 from the Drowned card.
4. Optional: restore an F1 or F2 throat pixel pair so the Veteran tell survives at 1x.

## Bellwether (hand bell)

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 7.5 | W for the oak handle plus T; bell greys in order with an N8 stripe. Two small T4 ticks on the lip read as noise. |
| 2 | Silhouette and readability | 8.5 | The bell is the strongest secondary shape in the whole set; reads at 1x and in the banner. |
| 3 | Scale, grid and technical fit | 8 | As base; bell sits inside the canvas with clear margin. |
| 4 | Outline and line quality | 7.5 | Bell outline crisp and symmetric; shared cope wobble. |
| 5 | Pixel cleanliness | 7 | The claw on the handle reads at 4x as a banded knob or spool (horizontal stripes), not fingers. |
| 6 | Light, form and material | 8 | Bell metal is the most convincing material on any of the three; T6 rim on its lit shoulder. |
| 7 | Value hierarchy in context | 8 | Face first, bell second, as it should be; the bell clears the right pipe. |
| 8 | Style and set consistency | 8 | Holding a prop at the right matches the Champion's cards and the Croupier's die. |
| 10 | Originality and world fit | 8.5 | Bell-ringer variant fits the Choir Basin's hanging bell in the room. |

**Overall: 7.89 (does not ship; no criterion below 6).** Closest of the three.

Ranked fixes:

1. Redraw the claw on the handle as a gripping hand: three vertical finger bones curling round the handle from
   behind, a thumb crossing in front, N8 knuckles on the top edge, vertical Ink gaps. Kill the horizontal bands.
2. Join the two T4 verdigris ticks on the bell lip into one 3 to 4 px run, or remove them.
3. Shared fixes 1 and 2 from the Drowned card (head size, cope folds and rim). Fix 1 there would push this card
   over 8 on its own.

## Summary

| Card | Overall | Lowest | Ships |
|:-|:-|:-|:-|
| Drowned Choirmaster | 7.83 | 7.5 | No |
| Tidal Choirmaster | 7.72 | 7.5 | No |
| Bellwether | 7.89 | 7 | No |

All three are within 0.3 of the line. The shared head-size and cope fixes are the highest leverage change,
because they lift criteria 6, 7 and 8 on every card at once.
