# Drowned Choirmaster v2, round 3: critic A

Art-director lens. Scored against `design/art/art-bible.md` Appendix A, with sections 4, 5.1, 5.3 to 5.5 and 8.2.
Looked at: the 17 strips in `assets/art/sprites/drowned_choirmaster/` (idle_p1, idle and idle_p3 f0 at 1x and 3x on the
Act 2 teal; every held tell frame; attack f0 to f3; baton wave and crescendo slam active frames; hurt; death f1, f3, f5,
f7, f9; phase shift f4; hem and head at 4x to 5x), `metrics.md`, and the shipped Cellar Warden and Croupier's Champion
idles side by side at 1x and the Warden's head at the same zoom. Earlier critiques were not used for scoring.

## Scores

| # | Criterion | Score | Notes |
|:-|:-|-:|:-|
| 1 | Palette discipline | 8.0 | 0 off-palette, binary alpha, one accent ramp (T). F3 eyes (2 px each) and F3/F6 glint as 4.3 asks; Act 2 rims in T6/C6. Deviation: the tell's full Candle flash lasts one frame (f0, 60 to 80 ms); 4.3 asks for two. The generic attack smear is pale teal with no F3 rim, so it reads as neutral rather than hostile. |
| 2 | Silhouette and readability | 8.0 | Organ-pipe crown, flared cloak and hood read at 1x and at 50%; tells are distinct (lowest pair 31.8%, every tell 34 to 43% off idle) and the Candle flash frame is an unmistakable shape. The baton is a 1 px line and nearly vanishes at 50%, so the weapon side of the pose is weak. |
| 3 | Scale, grid and technical fit | 7.5 | Cell 320 x 224, anchor (160, 223), naming and sprite.json consistent. Figure 175 (idle) and 178 (idle_p1) against a 176 spec: within 2 px but not exact. No clipped borders. |
| 4 | Outline and line quality | 7.5 | Clean 1 px Ink outer outline, selective interior lines, hem scallops step evenly. The cloak's folds are long, evenly spaced parallel lines that verge on banding, and the pipe tops have small jaggies. |
| 5 | Pixel cleanliness | 7.0 | Isolated pixels 0.5 to 1.0% per strip, near the Warden's 0.76%. At 4x, though, the cloak folds and surplice carry 1 px dash ticks that read as noise, and the floor ripples leave lone 1 to 2 px specks beside the hem. |
| 6 | Light, form and material | 7.0 | Top key is consistent and the cloak has a proper 3 to 4 tone teal ramp. The surplice, cassock and mask are close to flat (two tones each, little shadow under the hood or under the arms), so cloth reads as cut paper beside the cloak. The head and shoulder rim reads as 1 px on most of the hood at 4x; 4.6.3 asks bosses for 2 px of the act colour. |
| 7 | Value hierarchy in context | 8.0 | 91 to 93% of edge pixels at 3:1 or better on the Act 2 background, median edge 6.4 to 7.0; the eye goes to the pale mask and red eyes first. Body median against background is only about 3.1:1, so the dark cassock sinks a little. |
| 8 | Style and set consistency | 7.5 | Same flat-cluster, chunky-outline hand as the Warden and the Champion, and the scale relationship is right. Detail is finer than the siblings in places (1 px baton, 1 px ticks, thin weed strands) where the Warden uses bold 3 px clusters. |
| 9 | Animation | 7.5 | Idle 8 x 120 ms, move 6 x 100, hurt 2 x 80, every special tell 660 to 1220 ms (500 minimum met), one smear on the generic attack, death sinks into the water and leaves the pipes (good follow-through). Against that: the mid-phase idle's outline change is 6.9% per step, under the 8 to 12% target, so it looks stiffer than idle_p1 and idle_p3; attack recovery frames run to 100 to 180 ms against the 60 to 80 ms baseline; Candle flash one frame not two. |
| 10 | Originality and world fit | 8.5 | Organ-pipe crown, choir surplice, weed for hair, a singing mask and a death that sinks below the waterline leaving only the pipes: it belongs to the Cistern and its choir loft and tells its own story. No resemblance to existing IP noticed. |

## Overall

Mean **7.7** (7.65). Lowest criterion 7.0, so the floor of 6 is met; the 8.0 bar is not.

**Verdict: does not ship.** It is close, and the silhouette, tells and world fit are already at the bar; what holds it
back is surface finish and form on the non-teal materials.

## Top three fixes

1. **Form on surplice, cassock and mask, and a 2 px boss rim.** Give each a 3 tones plus highlight ramp under the top
   key: shadow under the hood across the mask's upper third, under each arm and down the surplice's centre fold, fold
   shadows on the cassock. Thicken the T6 rim to 2 px on the hood and both shoulders (4.6.3).
2. **Clean the surface noise.** Remove or merge the 1 px dash ticks in the cloak folds and surplice into 2 px clusters,
   vary the length and spacing of the cloak's parallel fold lines so they stop banding, and drop the lone ripple specks
   beside the hem.
3. **Tell and timing conformity, and a readable baton.** Hold the full Candle flash across f0 and f1 of every tell
   (4.3), bring attack frames into 60 to 80 ms (put any longer recovery in a separate hold, or record the exception),
   raise the mid-phase idle's cloak sway to 8% or more per step, and widen the baton to 2 px so the weapon reads at 1x and 50%.
