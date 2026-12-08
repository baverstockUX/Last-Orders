# Critic A (art director lens): Tidal Choirmaster splash figure, round 5

Asset: `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` (128 x 120), over
`ui_splash-tidal-choirmaster_backdrop_384x96.png`.
Rubric: art bible Appendix A, read with 4.1, 4.5, 4.6, 5.3, 5.4 and 8.2. Still asset, so criterion 9 is not scored and
the overall is the mean of nine.

Viewed: the figure over its backdrop at 4x, the wave band (rows 60 to 119) at 4x, the left crest and the near hand at 6x,
`sheet_tidal_r4_r5_1x_3x.png`, `ingame_entrance_tidal_choirmaster.png`, and a 3x set row of Tidal, Drowned, Bellwether,
Cellar Warden and Croupier's Champion. Metrics taken from `metrics.md` round 5.

## Summary

Everything above the wave is the passed Drowned card and still holds: pipe crown, bone skull with Ember eyes, teal
hood and weed, red Veteran throat. Round 5 is a clear improvement on round 4: the 1 px wave clusters are gone (42 to 2),
the C4/C3 banding no longer runs in lockstep, the tube closes to the face and the foot row is open like the siblings.
What keeps it under the bar is the read of the wave itself. At 1x and on the in-game banner it reads as a low,
rounded mound of dark blue water, closer to rolling hills than to a wave rising behind and around the boss. C3 is
47 percent of the wave and sits as one flat mid plane, the foam lips are short, and the only true curl (left) is small
and dark inside. It is correct and clean, but it does not yet carry "Tidal" with the same authority the pipe crown
carries "Choirmaster".

## Criteria

| # | Criterion | Score | Notes |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | 0 off-palette; water on the master Stone and night ramp (C1 deep water, C6 water glints, as 4.1 assigns), teal T as the single accent. Shadows cool, foam light. Ramp order respected. |
| 2 | Silhouette and readability | 7 | Crown dominant at 1x and 50 percent. The wave adds a broad low mass but its top edge is a soft rolling line; nothing in the silhouette says "rising" or "breaking" apart from the small left curl. |
| 3 | Scale, grid and technical fit | 8 | 128 x 120, binary alpha, naming correct, bbox 0,2,127,118, bottom row open as on both siblings. |
| 4 | Outline and line quality | 8 | Ink outline clean, curve steps consistent on the crest and swells, selective interior lines in C1. No doubled corners seen at 6x. |
| 5 | Pixel cleanliness | 8 | 0 orphans; 2 deliberate 1 px C1 separators; no AI artefacts. Single-pixel count (128) is within what the passed cards carry. |
| 6 | Light, form and material | 7 | Top key holds; swells have lit backs and C6 over C5 caps. But the C3 field is too large and too even, so the water reads as one matte plane rather than moving water; foam caps are 3 px runs that vanish at 1x. Water does not read as a different material from the stone it resembles. |
| 7 | Value hierarchy in context | 7 | The face is still the first stop, which is right. The wave sits low (43 percent of rows 72 to 117 under 1.5:1, against 35 to 37 percent for the passed siblings), so the lower third of the card goes muddy over the teal band and on the in-game banner. |
| 8 | Style and set consistency | 7 | Above the wave it is the passed card. The wave is drawn in broader, flatter planes than the cope folds and the siblings' drapery, so it looks like a second hand. The near claw and baton survive but the swell under them crowds the sleeve at near-equal value. |
| 10 | Originality and world fit | 8 | A drowned choirmaster raised on a tide is a good Act 2 Veteran beat and the wave is the right tell. No IP resemblance, no text. |

**Overall: 7.6** (68 / 9). No criterion below 6; five at 7. Does not ship under the 8.0 rule.

## Ranked fixes

1. **Make the wave rise and break.** Lift the left crest 4 to 6 px and push it into a clear curling tube whose lip hooks
   towards the boss, with an unbroken 2 px C6 over C5 foam line along the whole crest, not 3 px caps. Give the swell
   tops one diagonal line of action rising left to right (low at the right edge, high at the left curl) instead of
   three rounded humps at similar heights. This is the one change that moves criteria 2, 6 and 10 together.
2. **Break up the C3 field.** Cut C3 from about 47 percent of the wave towards 30 to 35 percent: widen the C4 lit backs
   on each swell where the top key hits, and let C2 take the faces under them, so each swell reads as lit back plus
   shadowed face (3 tones plus highlight per 4.6) rather than a flat mid. Keep the offsets varied so the round 4
   banding does not return.
3. **Separate the near swell from the sleeve and claw.** Where the right swell meets the teal sleeve under the hand,
   the C3 and T3 sit at nearly the same value. Put a C1 gap or a short foam spill between them so the claw and baton
   read as held above the water, matching how the Bellwether's bell stands clear of its cope.
4. **Spray, sparingly.** One or two 2 x 2 C6 spray clusters off the top of the left curl, inside the 2 px cluster rule,
   would give the wave motion at 1x without adding noise.
5. **Lift the lower third's value slightly.** After fixes 1 and 2, recheck rows 72 to 117 under 1.5:1 against the
   backdrop median; aim to land within a few points of the passed siblings (35 to 37 percent).

Recheck after the next build at 1x on the in-game banner first: if the wave reads as a wave there, the card passes on
my lens.
