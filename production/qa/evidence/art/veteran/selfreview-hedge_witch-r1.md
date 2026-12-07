# Hedge Witch sprite set: self-review (round 1)

**This is not an independent critic verdict.** The session that built the set had no Agent tool, so it could not start the two Opus critics the brief asks for. The scores below are the builder's own reading against `design/art/art-bible.md` Appendix A. They are likely to be generous. Run the two critics before this set ships.

Inputs reviewed: `hedge_witch/contact_4x.png`, `hedge_witch/strips/*_4x.png`, `hedge_witch/gif/*_4x.gif`, `hedge_witch/lineup_tavern_3x.png`, `hedge_witch/lineup_act1_3x.png`, `hedge_witch/lineup_act1-ingame_3x.png`, `hedge_witch/silhouette_1x_50pct.png`, `hedge_witch/check.md`.

## Automated observations (check.md)

- 72 frames, 15 animations. Counts, frame_ms, fps and loop flags match `newcomer/sprite.json` exactly. Cell is 128 x 80 and the anchor is (64, 79).
- 0 off-palette pixels (master 32 only, per the hero rule) and 0 semi-alpha pixels.
- The lowest opaque row is 79 (Ink) in every frame, like the Newcomer's. No content is cut by the cell edge.
- 58 one-pixel clusters across all 72 frames. All are protected lantern-core, spark or effect pixels. The Newcomer averages 13 per frame.
- Standing height is 49 px including the outline (hood peak at row 31). The Newcomer is 47. With the staff crook it is 56.

## Scores (builder's estimate)

| # | Criterion | Score | Note |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.5 | Master only. Moss cloak L1/L2/L3, plum dress A1/A2/A3 (the Wits colour), skin W3 to W5, oak W1 to W4, iron N2 to N5. The lantern is emissive F5/F6. The cast flare uses Straw/Candle with A3 sparks (a player-owned effect, round, no red). |
| 2 | Silhouette and readability | 8 | Dominant trait: a staff taller than she is, with a lantern hanging from the crook, plus a hood peak that flops back. Clearly different from the Newcomer's V and scarf at 1x and 50%. Risk: hooded and green could recall the Mould Caster. Mitigated by the upright pose, the Straw rim, the plum dress and the staff. |
| 3 | Scale, grid, technical | 8.5 | Exact canvas, anchor, naming and binary alpha. Standing height is 49 against the bible's 48. |
| 4 | Outline and line quality | 7.5 | Clean Ink outline and selective interior lines (L1 folds, A1 skirt line). Some curve steps on the cloak hem are irregular. |
| 5 | Pixel cleanliness | 8 | No orphans outside the protected emissive pixels, and no AI artefacts (the set is code-drawn). |
| 6 | Light, form and material | 7.5 | Consistent top key, a W6 rim on the hood, cloak and crook, and distinct materials. The cloak is fairly flat (mostly L2), and the face is small (about 6 px) with little modelling. |
| 7 | Value hierarchy | 8 | Pops on both the tavern and Act 1 backgrounds (see the lineups). The lantern draws the eye, and the face is the second accent. |
| 8 | Style and set consistency | 7.5 | Same proportions, outline and rim language as the Newcomer. Her rendering is simpler and more graphic than his painted-then-pixelized look. |
| 9 | Animation | 7.5 | Exact counts and timings. Anticipation and one smear per swing. The hood tail, cloak hem and lantern give follow-through, and the heavy flashes Candle on frame 3. Weaknesses: the roll's ball frames (2 to 5) are a stylised cloak ball, the death topple (frame 7) is the busiest frame, and the idle breath is a single 1 px bob. |
| 10 | Originality and world fit | 8.5 | A lantern on a crook (a carried warm light, bible 4.6 rule 4), a herb satchel and a herb charm tied under the crook. In death the lantern lies on its side and gutters out on the held last frame. Nothing resembles existing IP. |

Overall about **8.0** by the builder's estimate. No criterion is below 6. This needs independent confirmation.

## Fixes made during the build (iterations before this file)

- The face was hidden by the hood. The opening was widened and the face lightened.
- The legs read as a gliding robe. The skirt was shortened to mid-calf and given taller W ramp boots, and the run stride was widened.
- The roll ball was redrawn bigger (r 11) with the staff level through it.
- In heavy, the lantern was clipped by the floor on impact. It now lies on the floor.
- In hurt, the lantern hung over the face. The crook now stays forward.
- The death lying frames were redrawn as a draped body with the staff and lantern ahead.
- Single pixels were merged, cut-off cloth is clipped to the floor line, and the height was trimmed from 51 to 49.

## Known remaining weaknesses, if critics mark it down

1. Death frame 7 (the rigged topple at 34 degrees) is busy. A hand-drawn in-between would be cleaner.
2. The cloak mass is mostly one tone. A second fold, or an L3 lit plane on the shoulder, would add form.
3. The ball frames of the roll could show a face or hand in more frames to keep her identity.
