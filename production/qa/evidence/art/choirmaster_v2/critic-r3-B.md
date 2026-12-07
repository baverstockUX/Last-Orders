# Drowned Choirmaster v2, round 3: critic B (technical-artist and animation lens)

Judged on the current strips in `assets/art/sprites/drowned_choirmaster/` and the evidence in this folder, against art bible Appendix A, 4.3 to 4.6, 5.1, 5.4, 5.5 and 8.2. Calibrated against the shipped Cellar Warden and Croupier's Champion. Earlier critiques were read only as background.

## My own measurements (PIL, independent of metrics.md)

- Alpha: only 0 and 255 in all 17 strips (Warden and Champion the same).
- Colours: 20 in the whole set (Warden 16, Champion 22). metrics.md reports 0 off-palette and one accent ramp (T); I did not recheck palette membership.
- Isolated pixels (no same-colour 4-neighbour, Ink included): 0.53% to 1.00% per strip. Warden 0.76% to 1.06%, Champion 2.14% to 3.58%. Matches metrics.md.
- Anchor and contact: the lowest opaque row is 223 in every frame checked (idle, idle_p1, move, windup, attack, crescendo, hurt). The figure hovers on hem and ripples by design, so "feet planted" is read as "hem stays on the waterline", which it does.
- Move: frames 3 to 5 against 0 to 2 differ by 34 to 37%, so the second half is not a copy, though the ripple extents on the bottom row repeat every 3 frames.
- Heights from metrics.md: idle 173 to 176, idle_p1 176 to 178, spec 176. Within 3 px, not exact.
- Timing (sprite.json): idles 8 x 120 ms, exact. Special tells 660 to 1220 ms (bible: 500 or more). Hurt 2 x 80, exact. Attack active frames 60 to 90 ms, but recovery frames run to 120, 140 and 180 ms against the 60 to 80 ms enemy band.

## What I saw (1x in the Act 2 composite, 2x and 4x crops)

- The hood, organ-pipe crown and baton read at once at 1x, and the six tell poses are clearly different (lowest pair 31.8%). The windup's red starburst on the baton tip is legible at 1x.
- The attack has one clear smear frame (f1) with the body behind it moving, and f2 to f3 drop into a believable follow-through crouch.
- The undyed linen front is one flat grey slab with a single fold. At 1x it reads as an unshaded panel, the largest unlit area on the figure.
- The face mask, the linen and the pipes all sit in the same pale N greys, so three materials merge into one value band down the centre of the figure.
- The cope folds are many evenly spaced, 1 px dark vertical lines. They are tidy but mechanical, close to banding, and busier than the Warden's and Champion's broad flat value blocks.
- The hood rim reads as a 1 px T6 line; I could not find the 2 px act-colour rim on head and shoulders that 4.6.3 asks of bosses.
- Hands are pale mittens; the baton grip does not read at 2x.
- The idle_p3 crown of lichen fronds is a good phase-3 read but puts a large area of Lichen green on the head, the colour 4.3 reserves for heal and success.

## Scores

| # | Criterion | Score | Reason |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.0 | 0 off-palette, one accent ramp, cold Act 2 key kept, F3 eyes and glint correct. Held back by the Candle flash on one frame only (4.3 asks for 2) and the large Lichen crown in phase 3. |
| 2 | Silhouette and readability | 8.0 | Hood, pipe crown and baton obvious at 1x and at 50%; tells separate by 31.8% or more. Action not obvious from silhouette in every frame (idle against move), so not higher. |
| 3 | Scale, grid and technical fit | 8.0 | Canvas, anchor, naming, binary alpha and no border clipping all correct. Height 173 to 178 against 176, within 3 px rather than exact. |
| 4 | Outline and line quality | 7.0 | Clean 1 px Ink outline, selective interior lines. Cope fold lines are parallel and evenly spaced (close to banding under 8.2), and the 45 degree Ink steps on pipes and raised arms are uneven runs. |
| 5 | Pixel cleanliness | 8.0 | 0.53% to 1.00% isolated, as good as or better than the Warden; no noise or AI artefacts. Mitten hands keep it from 9. |
| 6 | Light, form and material | 6.5 | Top key is consistent and the cope has proper ramp steps, but the linen is flat (no 3 tones plus highlight), face, linen and pipes share one grey band, the boss 2 px rim is not there, and the figure carries more than the 4 materials 5.4 allows. |
| 7 | Value hierarchy in context | 8.0 | 88% to 93% of edge pixels at 3:1 or better against the Act 2 composite; it pops. The bright teal cope sits close to its own rim value, so the rim adds little. |
| 8 | Style and set consistency | 7.0 | Same game and proportions, but the detail density (thin fold striations, many small lines) drifts from the Warden's and Champion's broad flat value blocks. |
| 9 | Animation | 7.5 | Boss idle counts and timings exact, every special has its own tell over 500 ms, one smear per attack, hem stays on the waterline. Held back by: Candle flash 1 frame not 2, recovery frames 120 to 180 ms outside the 60 to 80 ms band, plain idle shape change 6.9% under the 8 to 12% target (it reads as a bob more than a breath). |
| 10 | Originality and world fit | 8.5 | A drowned choir leader with an organ-pipe crown, weed hair and sung-mark runes belongs to Act 2 and hints at its Tale; no resemblance to existing IP spotted, no text. |

**Overall: 7.7** (mean of 76.5 / 10). No criterion below 6.

**Verdict: does not ship.** Below the 8.0 bar; criterion 6 is the weakest.

## Top three fixes

1. **Material separation and rim (criterion 6, also 1 and 7).** Shade the linen in 3 tones plus a highlight from the top key (shadow under the cope overlap, under the arms and at the hem). Move the pipes onto the Steel C ramp and give the face its own value step, so face, linen and pipes stop sharing one grey band. Add the 2 px T6 rim on the hood crown and both shoulders (4.6.3) and keep the cope body a step below T6 so the rim reads. Cut to 4 materials (5.4) by merging cassock and linen or baton and pipe.
2. **Cope line work and detail density (criteria 4 and 8).** Replace the evenly spaced 1 px fold lines with 2 or 3 tapered folds per panel at uneven spacing, broken at the knee, and let flat value blocks carry the rest, as the Warden does. Even out the Ink stair runs on the pipes and raised arms to consistent 1, 2, 3 steps. Redraw the hands with a readable grip on the baton.
3. **Animation polish (criterion 9).** Put the Candle flash on frames 0 and 1 of every tell (4.3), bring attack recovery frames to 100 ms or under (or get gameplay sign-off on the longer recovery in sprite.json), and give the plain idle 8 to 12% shape change per step with cope and sleeve follow-through rather than a whole-body bob.
