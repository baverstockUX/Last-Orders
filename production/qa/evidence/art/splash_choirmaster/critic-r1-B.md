# Critic B (technical artist), round 1: Choirmaster splash figures

Date: 2026-12-07. Rubric: art bible Appendix A, with 4.1, 4.2, 4.5, 4.6, 5.1 to 5.4 and 8.2.
Still assets, so the overall is the mean of criteria 1 to 8 and 10. Ship rule: 8.0 or better, nothing below 6.
Calibration: the shipped Cellar Warden and Croupier's Champion cards (plus the rest of `assets/art/ui/splash/`),
not an ideal. Scratch scripts in `/tmp/spb` only.

## Measurements (my own, PIL)

| Figure | Canvas | Alpha | Colours | Off master | Opaque px | Bbox (x0,y0,x1,y1) | Edge px Ink N1 | Orphans | Edge contrast vs backdrop (median / p25 / share under 1.5:1) |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| Drowned Choirmaster | 128 x 120 | 0/255 | 15 | 6 (T1 to T6) | 8838 | 1,3,125,117 | 540/664 (0.81) | 23 | 3.49 / 1.68 / 0.17 |
| Tidal Choirmaster | 128 x 120 | 0/255 | 23 | 6 (T1 to T6) | 8838 | 1,3,125,117 | 540/664 (0.81) | 27 | 4.02 / 1.68 / 0.18 |
| Bellwether | 128 x 120 | 0/255 | 20 | 6 (T1 to T6) | 8874 | 1,3,124,117 | 459/581 (0.79) | 18 | 2.70 / 1.68 / 0.21 |
| Cellar Warden (ref) | 128 x 120 | 0/255 | 22 | 5 (M) | 11081 | 0,13,125,117 | 0.68 | 24 | 1.68 / 1.17 / 0.44 |
| Croupier's Champion (ref) | 128 x 120 | 0/255 | 22 | 6 (V) | 8056 | 0,2,127,117 | 0.81 | 35 | 1.68 / 1.11 / 0.49 |

Method notes: off master = colours outside the 32 in 4.1; all six on each card are exactly the Drowned Teal ramp T
(4.2), so each card is master plus one accent ramp, as the palette lock allows. Orphan = opaque pixel sharing its
colour with none of its 8 neighbours. Edge contrast = WCAG luminance ratio between the figure colour 2 px inside each
outline pixel and the backdrop pixel just outside it, with the figure placed on its own backdrop as in my composite.
Other cards range 24 to 41 orphans and 0.68 to 0.88 Ink edge share.

Checks against `metrics.md`: canvas, binary alpha, colour counts (15, 23, 20), zero off-palette beyond T, opaque
counts (8838, 8838, 8874) and orphan counts (23, 27, 18) all reproduce exactly. The head-width claim (about 24 px
against 30 or more) also holds: the skull is 22 to 24 px wide, the Champion's face about 33 px. The eyes are two
2 x 2 Ember red F3 blocks at rows 54 to 55 on all three cards.

Non-Ink edge pixels: Drowned and Bellwether: 84 T1 at the bottom cut and selective cope edges, about 26 N6/N7 on the
1 px baton and pipe lips (the Champion's rake does the same). Tidal: 110 Slate C2 and Deep C1 plus 2 Candle N8 on the
outer edge of the wave, which has no Ink outline where it meets the backdrop.

Visual: 1x row, 4x crops over each card's own backdrop, the idle sprite frame and the Bellwether in-game entrance
(`ingame_entrance_bellwether.png`). All three read as the in-game sprite: seven-pipe crown with teal lips, Bone and
Pewter skull, red eyes, teal weed beard, teal hood and cope over a grey linen robe. Key light is top-left on all three,
as on every sibling card (4.6 asks for top-centre; this is a set-wide convention, not a fault of these cards).

## Drowned Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.5 | 15 colours, master neutrals plus T; T6 act rim on the hood, F3 used only for eyes |
| 2 | Silhouette and readability | 8.5 | Pipe crown unmistakable at 1x and 50 percent |
| 3 | Scale, grid and technical fit | 8.5 | Correct canvas, binary alpha, bottom cut at row 117 as the set |
| 4 | Outline and line quality | 7.5 | Ink closure equal to siblings; left cope interior contours are lumpy rather than stepped |
| 5 | Pixel cleanliness | 7.5 | 23 orphans (siblings 24 to 41); blobby T2/T3 clusters on the far shoulder |
| 6 | Light, form and material | 7.5 | Metal, bone, cloth distinct; the far cope folds lean towards pillow shading |
| 7 | Value hierarchy in context | 8.0 | Best edge contrast in the set; the near sleeve (T1/T2) sinks into the dark right half of the backdrop |
| 8 | Style and set consistency | 8.0 | Framing and rig match; head about 25 percent smaller than siblings', the crown compensates |
| 10 | Originality and world fit | 8.5 | Organ-pipe crown and weed beard belong to the Choir Basin |
| | **Overall** | **8.1** | Ships |

## Tidal Choirmaster

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | Wave in master C ramp, figure in T: legal, but two cold blue-green families side by side |
| 2 | Silhouette and readability | 8.5 | Wave adds the form's state to the shared silhouette |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned |
| 4 | Outline and line quality | 7.0 | Wave's outer edge has no Ink (110 C1/C2 px and 2 N8 px on the silhouette edge) |
| 5 | Pixel cleanliness | 7.5 | 27 orphans, within siblings; foam caps are uniform round blobs |
| 6 | Light, form and material | 7.5 | Water has only a flat body plus crest line; no depth under the crest |
| 7 | Value hierarchy in context | 8.0 | Median 4.02:1; the crest pulls the eye slightly from the face |
| 8 | Style and set consistency | 7.5 | Flat band across the lower third reads as a waterline more than a rising wave; foam dots are more cartoon than the siblings' detail |
| 10 | Originality and world fit | 8.5 | Clear Tidal variant without redrawing the boss |
| | **Overall** | **8.1** | Ships (no criterion under 7) |

Optional fixes, ranked: (1) close the wave's outer edge with 1 px Ink N1 where it meets the backdrop; (2) break the
wave's top line into two or three crests with a C2 shadow band under each, and vary foam sizes so they sit on the crests.

## Bellwether

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8.0 | T plus W1 to W3 handle and F1/F2 throat: legal and purposeful |
| 2 | Silhouette and readability | 7.5 | Bell breaks the right edge well, but nothing visibly holds it: the claw on the handle does not read at 1x |
| 3 | Scale, grid and technical fit | 8.5 | As Drowned |
| 4 | Outline and line quality | 7.5 | Ink closure 0.79, in range; same lumpy far cope |
| 5 | Pixel cleanliness | 7.5 | 18 orphans, the cleanest of the three |
| 6 | Light, form and material | 7.5 | Bell is two greys and one highlight line; it reads as cloth-grey, not cast bronze or iron |
| 7 | Value hierarchy in context | 7.5 | Lowest median contrast of the three (2.70:1, 21 percent of edges under 1.5:1): grey bell and dark sleeve both sit on the dark right half |
| 8 | Style and set consistency | 8.0 | As Drowned |
| 10 | Originality and world fit | 8.0 | Hand bell is the right cue, weakened by the floating hold |
| | **Overall** | **7.8** | Does not ship |

Ranked fixes:
1. Draw the hand: a 5 to 6 px bone claw (N6/N7, Ink outlined, dark finger gaps) wrapped round the W2/W3 handle, with
   the T sleeve cuff leading into it, so the bell is held, not hovering.
2. Give the bell a 4-tone metal ramp (N4, N5, N6 plus N7 highlight) with a T6 act rim on its top-left shoulder and lip,
   and a darker mouth (N2) under the lip; this lifts its edge contrast off the dark backdrop.
3. Lift the near sleeve under the bell one step (T1 to T2, T2 to T3) on its upper edge, or add the 1 px T5 rim along
   the forearm, so sleeve and bell separate from the backdrop's dark half.
4. Shared with Drowned (optional): smooth the far cope's lumpy fold clusters into 2 or 3 long vertical folds as on the
   sprite.
