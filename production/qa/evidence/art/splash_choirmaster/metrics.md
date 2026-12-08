# Drowned Choirmaster splash figures: v2 look (2026-12-07)

Source: `assets/art/_wip/polish_b/splash/choirmaster.py` (rewritten), built with
`python3 assets/art/_wip/polish_b/splash/build.py --only=drowned_choirmaster --only=tidal_choirmaster --only=bellwether`,
then reimported with Godot 4.7.2 `--headless --import` (exit 0).

## Files

| Card | Figure | Size | Colours (old to new) | Off-palette | Alpha | Orphan px (old to new) | Opaque px (old to new) |
|:-|:-|:-|:-|:-|:-|:-|:-|
| drowned_choirmaster | `assets/art/ui/splash/ui_splash-drowned-choirmaster_figure_128x120.png` | 128 x 120 | 24 to 15 | 0 | binary (0/255) | 12 to 23 | 9995 to 8838 |
| tidal_choirmaster | `assets/art/ui/splash/ui_splash-tidal-choirmaster_figure_128x120.png` | 128 x 120 | 26 to 23 | 0 | binary (0/255) | 14 to 27 | 9995 to 8838 |
| bellwether | `assets/art/ui/splash/ui_splash-bellwether_figure_128x120.png` | 128 x 120 | 30 to 20 | 0 | binary (0/255) | 11 to 18 | 10156 to 8874 |

Palette check: master 32 plus the Drowned Teal ramp T only (`kit.check_palette(fig, "T")`, asserted by build.py).
For reference, the Cellar Warden and Croupier's Champion figures carry 24 and 35 orphan pixels.

New colours per figure:
- drowned_choirmaster: F3 N1 N2 N3 N4 N5 N6 N7 N8 T1 T2 T3 T4 T5 T6
- tidal_choirmaster: adds C1 to C6 (the wave) and F1 F2 (Veteran throat)
- bellwether: adds W1 to W3 (bell handle) and F1 F2 (Veteran throat)

The old cards' Frost C skin, Moss L weed beard and starred robe are gone; the face is now Bone and Pewter (N4 to N7),
the weed is teal (T2 to T4) as on the sprite.

## Unchanged

All 25 other PNGs in `assets/art/ui/splash/` (every backdrop, including the three Choirmaster backdrops, and every
other figure) have the same md5 before and after the build. build.py also refreshed its own family sheet,
`production/qa/evidence/polish-b/p6-art/splash/sheet_drowned_choirmaster_4x.png`.

## What changed in the drawing

- Pipe crown: seven grey metal pipes (N4 to N7) fanned behind the hood from a root under the chin, uneven lengths,
  each with a T4 to T6 top lip and an N2 mouth notch with an N7 lip under it; the centre pipe breaks out of the card.
- Skull: Bone and Pewter planes, sunken N5 hollows under the cheekbones, Ink sockets each holding a 2 x 2 F3 eye,
  a dark nasal notch, a wide open Ink mouth with a broken row of N7 teeth and two N6 stubs, four teal weed strands.
- Hood and cope: rounded teal hood with a slight peak and a T6 boss rim 2 px on the head, falling into a bell cope
  open on a grey linen under-robe lit at the chest.
- Near arm: a teal bell sleeve and a bone claw (knuckles, dark finger gaps, hooked tips) raising a thin
  N5 to N8 baton out to the right; the Bellwether holds a larger grey hand bell there instead (15 percent bigger
  than the old one, which the polish-B notes marked as too small).
- Veteran treatment kept: Tidal has the same rising wave; both Veterans keep the extra shadow plane on the far
  jaw and the red throat behind the note.
- Same rig and rules as the set: kit.Bust, top-left key, same shadow cut (1.0, 0.62, 160), rim T6 at
  rim_y 84 / rim_side_y 50, 1 px Ink outline.

## Evidence

- `sheet_old_new_1x_3x.png`: old (git HEAD) and new cards at 1x, each old/new pair at 3x, and the set row
  (Cellar Warden, Croupier's Champion, new Drowned Choirmaster) at 1x and 3x.
- `ingame_entrance_drowned_choirmaster.png`, `ingame_entrance_tidal_choirmaster.png`, `ingame_entrance_bellwether.png`:
  the boss entrance in `a2_boss_choir_basin`, captured with
  `/tmp/shot.sh <name> a2_boss_choir_basin 2 3.1 [--boss-form=tidal_choirmaster | --boss-form=bellwether]`.

## Self-review at 3x

- Reads as the sprite: pipe crown, skull with red eyes, teeth and weed, teal hood, linen chest, baton.
- The head is smaller in the card than the Warden's or Champion's (about 24 px wide against 30 or more) because
  the pipe crown needs the room above it; the crown carries the silhouette instead.
- The Bellwether's claw on the bell handle is small; the bell itself reads clearly.
- Backdrops left as they were: the teal band sits behind the grey pipes and bone face without clashing.

# Round 2 (2026-12-07)

Source: `assets/art/_wip/polish_b/splash/choirmaster.py` (round 1 source backed up to `/tmp/sp2/choirmaster_r1.py`,
round 1 PNGs to `/tmp/sp2/r1_png/`). Built with the same `build.py --only=...` call, reimported with Godot 4.7.2
`--headless --import` (exit 0).

## Files

| Card | Colours (r1 to r2) | Off-palette | Alpha | Orphan px (r1 to r2) | Opaque px (r1 to r2) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| drowned_choirmaster | 15 to 15 | 0 | binary (0/255) | 23 to 3 | 8838 to 9679 | 1,2,127,118 |
| tidal_choirmaster | 23 to 21 | 0 | binary (0/255) | 27 to 3 | 8838 to 9679 | 1,2,127,118 |
| bellwether | 20 to 20 | 0 | binary (0/255) | 18 to 3 | 8874 to 9587 | 1,2,125,118 |

Colours: Drowned F3 N1 to N8 T1 to T6; Tidal adds C1 to C6 (the wave) and drops F1 F2 (throat now T2 and T3);
Bellwether adds W1 to W3 (handle) and keeps the F1 F2 throat. The three remaining orphans per card are Ink or Ember
pixels, which the last clean-up pass leaves alone; that pass (`_merge_orphans`) gives any other pixel that shares its
colour with none of its 8 neighbours the colour of its 4 neighbours. Bbox (x1, y1) is exclusive (PIL).

Unchanged: the other 25 PNGs in `assets/art/ui/splash/` have the same md5 before and after the build (every backdrop
and every other figure); only the three Choirmaster figures changed.

## Grey split (share of non-Ink N pixels per region, Drowned card)

| Region | N2 | N3 | N4 | N5 | N6 | N7 | N8 |
|:-|:-|:-|:-|:-|:-|:-|:-|
| Skull (x 58 to 75, y 44 to 69) | 4 | | | 22 | 25 | 34 | 16 |
| Pipes (rows 0 to 39) | | 6 | 21 | 42 | 31 | | |
| Chest linen (x 58 to 75, y 92 to 115) | | 37 | 59 | 4 | | | |

The skull is the only N7 and N8 mass (N5 is the jaw and mouth shadow); pipes sit one step down and carry teal lips;
the linen sits two steps below the pipes. On the Tidal card the wave covers most of the chest region.

## What changed

- Three greys for three materials. Skull ramp N5 to N8 cut light (N7 main, N8 on brow and cheekbones, N6 hollows).
  Pipes N3 to N6, shaded as tubes in straight bands that follow each pipe (N6 lit stripe, N5 body, N4 shadow,
  N3 core) so no band breaks into single pixels, with T4 to T6 verdigris lips and two 2 px T3 runs under each lip.
  Linen N3 to N5, one soft lit plane at the upper chest, no vertical fold ridges.
- Likeness: the pipes are an upright organ bank (7 pipes, leans of -19 to +17 degrees, tallest at the centre,
  uneven tops) instead of the radial fan; long teal weed hair (four 2 to 3 px strands, T2 to T4, T1 line) hangs
  from under the hood either side of the face to the chest; the face is longer and narrower (face scale 0.66 x 0.86
  against 0.72 x 0.76) with a deeper jaw cut; the hood opening was lengthened to match.
- Baton: 2 px Bone N7 with a Candle N8 tip, on a 4 px Ink core so it is outlined in Ink along its whole length,
  including where it passes the pipes; lowered to 45 degrees so it clears the right-hand pipe.
- Clean-up: pipe mouth notches are a 2 px Ink slot with a 1 px N6 lower lip; the far cope is three long vertical
  folds (ridges with grooves between, smoothed) instead of the round clusters; the base claw has 2 px finger gaps
  and three 2 x 3 hooked tips.
- Near sleeve lifted one step on all three cards (T2 to T5 instead of T1 to T5) so it stands off the backdrop's
  dark half.
- Tidal: crest line, a C4 lit face and C2 swell over C1 depth; three flat stepped crest caps (N8 top, C6 ledge, C5
  edge) with a 2 px C3 shadow band under each, placed on the swell's tops; long C3 swell lines; the card's foot row
  under the wave is Ink; no orphans in the wave; throat in T2 and T3.
- Bellwether: bell in N4 to N7 with an N8 specular stripe, an N4 shoulder band with two 2 px T4 verdigris runs,
  a T6 act rim on its lit shoulder and the lip's top-left, an N2 mouth and an N3 to N5 clapper; held by a bone claw
  (three fingers, each a 2 px N8 and N7 knuckle and an N6 and N5 finger bone, Ink round and between, the dark oak
  handle showing between fingers); bell moved 4 px right and 6 px down (hand at 105, 72).
- Rig unchanged: kit.Bust, top-left key, same shadow cut, rim T6 at rim_y 84 / rim_side_y 50, 1 px Ink outline.

## Evidence

- `sheet_old_r1_r2_1x_3x.png`: per card old (git HEAD), round 1 and round 2 on the card's own backdrop at 1x, then
  the same at 3x, plus the set row (Cellar Warden, Croupier's Champion, Drowned Choirmaster round 2). The round 1
  sheet `sheet_old_new_1x_3x.png` is kept as it was.
- `ingame_entrance_*.png`: recaptured after the reimport with the same `/tmp/shot.sh` calls.

## Self-review (3x and 1x)

- 1x: the face is now the lightest block on every card and the first read after the red eyes; the pipe bank reads
  as an organ, closer to the sprite's silhouette; the baton is the brightest line on the base and Tidal cards.
- 3x: pipe bands are clean diagonal steps; the far cope reads as three folds; the Bellwether claw reads as a knuckled
  fist round the handle, small but legible at 1x as a pale knot.
- Open: the head is still smaller than the Warden's or Champion's (about 21 px wide); the chest lit plane is
  subtle (N5 is 4 percent of the chest) because the brief caps linen at N5; the right-hand pipe still sits behind the
  Bellwether's handle and claw, though the bell itself now hangs clear of it below the shoulder line.

# Round 3 (2026-12-08)

Source: `assets/art/_wip/polish_b/splash/choirmaster.py` (round 2 source backed up to `/tmp/sp3/choirmaster_r2.py`,
round 2 PNGs to `/tmp/sp3/r2_png/`). Built with the same `build.py --only=...` call, reimported with Godot 4.7.2
`--headless --import` (exit 0). build.py also refreshed its family sheet
`production/qa/evidence/polish-b/p6-art/splash/sheet_drowned_choirmaster_4x.png`, as in earlier rounds.

## Files

| Card | Colours (r2 to r3) | Off-palette | Alpha | Orphan px (r2 to r3) | Opaque px (r2 to r3) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| drowned_choirmaster | 15 to 15 | 0 | binary (0/255) | 3 to 0 | 9679 to 9886 | 1,2,127,118 |
| tidal_choirmaster | 21 to 23 | 0 | binary (0/255) | 3 to 0 | 9679 to 10423 | 0,2,127,118 |
| bellwether | 20 to 20 | 0 | binary (0/255) | 3 to 0 | 9587 to 9797 | 1,2,125,118 |

Colours: Drowned F3 N1 to N8 T1 to T6; Tidal adds C1 to C6 (the wave) and F1 F2 again (the red Veteran throat is
back); Bellwether adds W1 to W3 (handle) and F1 F2. Palette check: master 32 plus T only (asserted by build.py).
Bbox (x1, y1) is exclusive (PIL); Tidal now starts at x 0 because the wave's crest reaches the far edge.

Orphans (8-neighbour, `kit.orphans`): none on any card. Correction to round 2: its three remaining orphans were
not all Ink or Ember. Two were Ink, at (52, 70) and (76, 73) (the old hood opening's edge beside the face); the third
was a T2 pixel, at (18, 117) on Drowned and Bellwether (the cut row of the far cope) and at (119, 99) on Tidal (the
near cope's edge). The round 3 hood opening, cope folds and bounce edge leave none of the three.

Silhouette: closed Ink above the cut row on all three (no non-Ink edge pixel above row 117); Tidal's foot row is Ink.

Unchanged: the other 25 PNGs in `assets/art/ui/splash/` have the same md5 before and after (every backdrop and
every other figure); only the three Choirmaster figures changed.

## Head

| Measure | Round 2 | Round 3 |
|:-|:-|:-|
| Skull, widest bone run (row) | about 21 px | 27 px (row 45, x 53 to 79) |
| Face at the eye row | 17 px (row 55) | 26 px (row 52, x 53 to 78, hair over both cheek edges) |
| Eyes (2 x 2 F3) | rows 55 to 56, x 60 to 61 and 71 to 72 | rows 52 to 53, x 59 to 60 and 73 to 74 |
| Skull rows | 39 to 83 (with weed) | 36 to 71 (bone) |

Face scale 0.92 x 0.90 (was 0.66 x 0.86), centre raised 2 px; the eyes sit 3 px higher. The hood is about 4 px wider
each side (radius 28 against 24) and rises to a pointed peak at row 12 under the centre pipe, as on the sprite. The
pipes themselves are unchanged; the larger hood covers more of their lower lengths, which is where the room came from.

## Contrast (inner ring, as critic B: step through the Ink to the first lit pixel, WCAG ratio)

| Card | Median r2 to r3 | Share under 1.5 r2 to r3 | Left third | Middle third | Right third |
|:-|:-|:-|:-|:-|:-|
| drowned_choirmaster | 5.03 to 5.03 | 0.21 to 0.12 | 5.63/0.12 | 2.30/0.11 | 3.50/0.13 |
| tidal_choirmaster | 5.03 to 5.03 | 0.24 to 0.13 | 6.49/0.11 | 1.75/0.00 | 3.50/0.17 |
| bellwether | 3.50 to 3.50 | 0.24 to 0.16 | 5.63/0.12 | 2.30/0.11 | 2.80/0.22 |

Thirds are median / share under 1.5 (my PIL pass; my round 2 Tidal middle third reads 1.75/0.49 by this method, where
critic B measured 1.17/0.57). The Tidal middle third's foot is now C3 (no pixel under 1.5).

## Chest linen (share of N3 / N4 / N5, x 56 to 79, y 78 to 115, Drowned)

Round 2: 43 / 48 / 9. Round 3: 22 / 23 / 56. N5 is the lit plane under the chin and the robe's lower front; N3 is
the shadow the hood, hair and weed cast down and to the right, plus one crease between the two lit planes.

## What changed

- Head (all cards): larger skull, raised, in a taller pointed hood. Mouth simplified to one Ink shape with four
  2 x 2 N7 teeth along its top and a 4 x 3 throat (N2 on Drowned, F1 with an F2 pair on both Veterans).
- Cope and sleeve: broad planes (T2 to T4, no fold relief in the height field) with long hard folds drawn on top:
  three on the far cope and two on the near cope, each a 2 px lit ridge (T5, T4 on the near side) and a 2 px T2
  shadow band with a T1 core low down, tapering to a point at the shoulder. The sleeve is a bell sleeve (shoulder to
  wrist, cuff hanging below the hand) with a lit top plane, a 2 px shadow band underneath, one long fold and a dark
  cuff mouth. A 2 px T6 rim runs along the shoulders and sleeve top, unbroken where pipes pass behind (every column
  x 7 to 43 and 88 to 118 carries 2 px; the steep outer flanks below row 100 and the columns against the hood do not).
  A 1 px T3 bounce edge runs down the near cope's outer edge under the shadow cut (Drowned right third: share
  under 1.5 was 0.21 in round 2, 0.13 now).
- Linen: flat N4 body, an N5 plane under the chin and on the lower front, the hood and hair's cast shadow in N3.
- Tidal: the crest climbs diagonally from row 106 at the near edge to row 81 at the far side and breaks there in one
  large curling crest (a 3 px lip, N8 and C6 on top, C5 body, C3 underside, a C1 tube beneath, the face rising into
  it in C3 and C4); a lit face (C5 line, C4 band) along the whole crest; five swell lines of different lengths and
  angles; the foot rows lifted to C3 from the far edge to x 91; the red throat restored.
- Bellwether: the claw is a 12 x 9 pixel grip: three vertical finger bones (N8 knuckles on top, N7 to N5 down the
  bone, hooked tips) with vertical Ink gaps, and a thumb crossing in front from the sleeve side; no horizontal bands.
  The two T4 verdigris ticks on the bell are gone. The bell's lip is N6 and N7, its mouth N4, its shoulder band N5
  and its body's darkest tone N5 (each a step up), so under the card's shadow cut the mouth reads N3 instead of
  falling to Ink; the N8 specular stripe is 3 px wide (was 2).
- Rig unchanged: kit.Bust, top-left key, shadow cut (1.0, 0.62, 160), rim T6 at rim_y 84 / rim_side_y 50, Ink outline.

## Evidence

- `sheet_r2_r3_1x_3x.png`: per card round 2 and round 3 on the card's own backdrop at 1x, then the set row
  (Cellar Warden, Croupier's Champion, Drowned, Tidal and Bellwether round 3); the same again at 3x. Earlier sheets
  are kept as they were.
- `ingame_entrance_*.png`: recaptured after the reimport with the same `/tmp/shot.sh` calls.

## Self-review (3x and 1x)

- 1x: in the set row the skull now carries about the same weight as the Champion's face; the eyes are still the
  first read and the face the lightest block. The pointed hood under the centre pipe matches the sprite's outline.
- 3x: the cope reads as long hard folds rather than rounded clusters; the shoulder rim is continuous; the linen has a
  lit chest and a shadow under the hair. The Tidal crest reads as a breaking wave at the far side, with the water
  climbing towards it; the Bellwether's grip reads as fingers round the handle.
- Open: the hood opening (T1) is now a wide dark ring round the face; the Tidal wave covers the lower half of the
  linen and cope, so the shared cope and linen fixes show less on that card; the near cope's T3 bounce edge is
  1 px and may read as a thin second outline at 3x.

# Round 4 (2026-12-08): Tidal wave only

Source: `assets/art/_wip/polish_b/splash/choirmaster.py`, Tidal wave functions only (`SURF`, `SWELLS`, `_surf`,
`_curl_parts`, `_wave_mask`, `_wave_paint`; the old `_crest` is gone) plus a round 4 note in the module docstring.
Round 3 source and all 28 splash PNGs backed up to `/tmp/sp4/`. Built with `build.py --only=tidal_choirmaster`, then once more with all three Choirmaster ids so the family sheet `production/qa/evidence/polish-b/p6-art/splash/sheet_drowned_choirmaster_4x.png` keeps its three cards (Drowned and Bellwether rebuilt byte-identical),
reimported with Godot 4.7.2 `--headless --import` (exit 0).

## Files

| Card | Colours (r3 to r4) | Off-palette | Alpha | Orphan px | Opaque px (r3 to r4) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| tidal_choirmaster | 23 to 23 | 0 | binary (0/255) | 0 | 10423 to 10322 | 0,2,127,118 |

Palette: master 32 plus T, with the wave in master C1 to C6 as before (asserted by build.py). Red throat kept
(F1 10 px, F2 2 px). Silhouette: no non-Ink edge pixel above row 117; the foot row is Ink.

Unchanged: the other 27 PNGs in `assets/art/ui/splash/` have the same md5 before and after, including
`ui_splash-drowned-choirmaster_figure_128x120.png`, `ui_splash-bellwether_figure_128x120.png` and the Tidal
backdrop. Building the Drowned and Bellwether variants from the round 4 source gives pixel-identical images.

## Wave tone shares (percent of the figure's opaque pixels)

| Tone | Round 3 | Round 4 |
|:-|:-|:-|
| C1 | 4.0 | 7.6 |
| C2 | 17.7 | 9.2 |
| C3 | 4.9 | 7.3 |
| C4 | 2.5 | 2.6 |
| C5 | 1.8 | 1.5 |
| C6 | 0.5 | 0.5 |

No wave tone is above 10 percent. Largest tones on the figure now: T3 12.3 (the cope, as on Drowned), Ink 11.3,
C2 9.2.

## Shape

| Measure | Round 3 | Round 4 |
|:-|:-|:-|
| Top edge | one straight diagonal, row 81 to 106 | three swells: crest x 0 to 38, swell at x 64 (row 90), swell at x 101 (row 98) |
| Main crest (lip top to tube floor) | 1 to 2 px hook | rows 73 to 89 (16 px), x 0 to 37, curling right towards the figure |
| Troughs | none | x 45 (row 98), x 87 (row 104) |
| First wave row, x 118 / 122 | 105 / 106 | 110 / 113 (5 to 7 px lower; about 8 at the card's edge) |

## What changed

- Surface: a smooth curve through turning points (`SURF`) instead of a straight line: a short back rising to the
  main crest on the far side, a concave face falling to the first trough, then two lower rolling swells stepping
  down to the near edge, each with a steeper forward face than back.
- Curl: a thick lip thrown forward over the face and hanging down at x 36, an N8 top line over C6 foam (2 px), a
  C5 body and a C3 underside; a C1 tube between the lip and the face; the face under the curl lit through the
  water (C5 edge, C4 band, C3 below).
- Volume, in bands that follow each swell: a lit back and crown (C4 edge, C3 band 5 px deep), the forward face
  falling into a C1 trough band, a C2 body, one curved 2 px C3 swell line on each back, deep C1 below a smoothed
  contour (so the bands flatten with depth), and a low foreground swell along the foot (C4 edge, C3 body).
- Foam: the straight 1 px dashes are gone; each lower crest carries a 2 px foam cap (C6 over C5) tipping forward,
  with a 2 px C1 notch under the tip.
- Near end lowered, so the near cope and its folds, the whole sleeve and cuff, the claw and the linen from the
  chin to about row 90 show above the water.
- Mask holes filled, so no Ink speck can form between the lip and the tube.

## Evidence

- `sheet_tidal_r3_r4_1x_3x.png`: Tidal round 3 and round 4, Drowned and Bellwether (passed, unchanged) on their
  shipped backdrops at 1x, then the four at 3x.
- `ingame_entrance_tidal_choirmaster.png`: recaptured after the reimport (`/tmp/shot.sh tidal_entrance
  a2_boss_choir_basin 2 3.1 --boss-form=tidal_choirmaster`). The foot is now the C3 foreground swell (86 of 124
  px on row 116; C2 under the card's shadow cut), a step lighter than the panel's dark base, so the card no
  longer sinks into it.

## Self-review (3x and 1x)

- 3x: the far crest reads as a breaking wave curling towards the figure, with a white lip, a dark tube and a lit
  face; the two lower swells read as rolling water with foam caps; each swell has a lit back and a dark face.
  The near cope, sleeve and claw are clear of the water.
- 1x: the top edge reads as swells, not a slab; the curl's pale lip is the wave's first read and the face still
  leads the card. The wave is lighter overall than round 3 and does not merge with the panel base in game.
- Open: the near swell sits wholly under the card's shadow cut, so its lit back and foam cap read one step darker
  (C2 and C4) than the far swells; the curl's hanging tip (C6) touches the sleeve-side cope's T6 rim at x 37 with
  no Ink between them; the water stays in the C ramp (navy), which critic B noted reads cooler than the teal
  figure.

# Round 5 (2026-12-08): Tidal wave only

Source: `assets/art/_wip/polish_b/splash/choirmaster.py`, Tidal wave code only (`SURF`, `SWELLS`, new `SEGS` and
`CHOP`, `_chop_top`, `_curl_parts`, `_wave_paint`, new `_wave_finish`; the Ink foot row is gone) plus a round 5
note in the module docstring. Round 4 source and all 28 splash PNGs backed up to `/tmp/sp5/`. Built with
`build.py --only=drowned_choirmaster --only=tidal_choirmaster --only=bellwether`, so the family sheet
`production/qa/evidence/polish-b/p6-art/splash/sheet_drowned_choirmaster_4x.png` keeps all three cards
(1600 x 1584). Reimported with Godot 4.7.2 `--headless --import` (exit 0).

## Files

| Card | Colours (r4 to r5) | Off-palette | Alpha | Orphan px | Opaque px | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| tidal_choirmaster | 23 to 23 | 0 | binary (0/255) | 0 | 10322 to 10322 | 0,2,127,118 |

Red throat kept (F1 10 px, F2 2 px). Outline: no non-Ink edge pixel above row 117; row 117 is now open (125 wave
pixels, Ink only at the two side corners), as on both passed siblings.

Unchanged: the other 27 PNGs in `assets/art/ui/splash/` have the same md5 as the `/tmp/sp5/` backups, including
`ui_splash-drowned-choirmaster_figure_128x120.png`, `ui_splash-bellwether_figure_128x120.png` and the Tidal
backdrop. Building all three variants from the round 5 source gives pixel-identical images to the files on disk.

## Wave tone shares

| Tone | R4, % of figure | R5, % of figure | R5, % of wave | Contrast vs backdrop median |
|:-|:-|:-|:-|:-|
| C1 | 7.6 | 5.4 | 17.5 | 1.17 |
| C2 | 9.2 | 6.9 | 22.5 | 1.12 |
| C3 | 7.3 | 14.4 | 47.1 | 1.75 |
| C4 | 2.6 | 1.2 | 3.8 | 3.19 |
| C5 | 1.5 | 2.0 | 6.4 | |
| C6 | 0.5 | 0.8 | 2.7 | |
| Wave total | 28.7 (2961 px) | 30.6 (3161 px) | | |

The wave grew by 200 px: the tube now closes down to the face (no cope shows between them) and row 117 is wave,
not Ink.

## Contrast (non-Ink pixels under 1.5:1 against the Tidal backdrop's median, critic B's method)

| Measure | R4 | R5 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|:-|
| Wave pixels under 1.5:1 | 58.7 % | 40.0 % | | |
| Figure, all rows | 38.4 % | 32.6 % | 28.5 % | 27.7 % |
| Figure, rows 72 to 117 | 54.3 % | 43.4 % | 36.5 % | 35.2 % |

## Banding and clusters

| Measure | R4 | R5 |
|:-|:-|:-|
| C4/C3 to C3/C2 offset, most common | 3 px in 53 of 73 columns | 3 px in 15 of 54 (2 px: 10, 4 px: 8, 5 px: 4) |
| C3/C2 to C2/C1 offset, most common | tracked the crest at 12 to 15 px | 8 px in 20 of 71 (6 and 7 px: 12 each) |
| Wave 1 px clusters | 42 | 2 (the two C1 separation pixels at (32,76) and (33,77)) |
| Single px, whole figure (no same-colour 4-neighbour) | 175 | 128 |
| Pale wave pixels (C4 to C6) touching T5 or T6 | 8 | 0 |

## What changed

- Lower swells: each has a lit back (C4 edge, 2 px high on the upper back, over a C3 band 2 px deep in the
  trough rising to 4 px near the crest) and a foam cap of C6 over C5 (middle swell x 60 to 68, rows 90 to 92;
  near swell x 93 to 101, rows 97 to 99) spilling 3 px forward down the face over a C1 notch. Faces fall into a C1
  band 5 px deep under the cap, 2 px in the trough.
- Near swell: crest moved from x 101 (row 98) to x 97 (row 97); its C6 core is above the card's shadow cut. The
  near water (its back band, cap, the C3 line along its face, and the chop) is painted one step up where the cut
  falls, so it renders at full value while the cut still darkens the near swell's body and face.
- Far crest: its back is one lit C3 plane whose foot is a straight diagonal (row 96 at x 24 to row 102 at the
  card's edge), not a copy of the surface; the face under the curl is lit deepest at x 25, thinning to both ends.
- Foreground: the flat ribbon is now a chop of two low humps (x 10 to 31 and x 58 to 81, top row 106, base 110),
  each rising in 1, 2, 3 px steps and falling 3, 2, 1, with broken C4 foam on the tops and a C2 wedge on each
  forward face widening to the foot; a 1 to 3 px C1 trough runs along the chop's top, following the chop, not
  the crest.
- Curl: the N8 top line is now C6; N8 is kept on 3 px at the crest's peak (x 21 to 22, rows 73 to 74). A C1
  pixel parts the lip from the cope's T6 rim at (32,76) and (33,77), and the tube is closed down to the face, so
  the T6 rim no longer shows at x 26 to 32, rows 89 to 92.
- Clean-up: a post-render pass merges any wave pixel with no same-colour 4-neighbour into its wave neighbours
  (the two separation pixels are kept). Row 117 is left open.

## Evidence

- `sheet_tidal_r4_r5_1x_3x.png`: Tidal round 4, Tidal round 5, Drowned and Bellwether (passed, unchanged) on
  their shipped backdrops at 1x, then the four at 3x.
- `ingame_entrance_tidal_choirmaster.png`: recaptured after the reimport (`/tmp/shot.sh tidal_entrance
  a2_boss_choir_basin 2 3.1 --boss-form=tidal_choirmaster`).

## Self-review (3x and 1x)

- 3x: the far crest still curls towards the figure with a pale C6 lip, a dark tube and a lit face, and the N8
  peak is a 3 px glint, below the face in size and value. The two lower swells now read as water: each has a
  clear pale cap that tips forward and a lit back, and the near cap sits clear of the cut. The chop at the foot
  reads as two rolling humps with lit backs and shaded fronts, not a stratum. The lip is parted from the T6 rim
  by a dark pixel.
- 1x: the face and eyes still lead, then the curl lip and the two caps. The wave is about one step lighter
  overall than round 4, close to the cope's value, and in the entrance banner the card's foot is a mid blue
  chop that stays off the panel's dark base.
- Open: C4 fell from 2.6 to 1.2 percent of the figure (the lit edges are 1 to 2 px and the old C4 chop edge is
  now C3), so the swells' rims are thinner than round 4's; the near swell's face and body stay dark under the
  cut, as the card's lighting asks; the far crest's lit back is a broad flat C3 plane, which reads as one surface
  rather than modelled water at 3x.

# Round 6 (2026-12-08): Tidal wave only

Source: `assets/art/_wip/polish_b/splash/choirmaster.py`, Tidal wave code only (new `FACE`, `BUMPS`, `RIDGES`,
`SPRAY`, `_pchip`, `_top`; `_curl_parts`, `_wave_mask` and `_wave_paint` rewritten; `SURF`, `SWELLS`, `SEGS`,
`CHOP`, `_surf` and `_chop_top` removed; `_wave_finish` unchanged) plus a round 6 note in the module docstring.
Round 5 source and all 28 splash PNGs backed up to `/tmp/sp6/`. Built with
`build.py --only=drowned_choirmaster --only=tidal_choirmaster --only=bellwether`; reimported with Godot 4.7.2
`--headless --import` (exit 0).

## Files

| Card | Colours | Off-palette | Alpha | Orphan px | Opaque px (r5 to r6) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| tidal_choirmaster | 23 | 0 | binary (0/255) | 0 | 10322 to 10484 | 0,2,127,118 |

Red throat kept (F1 10 px, F2 2 px; eyes F3 8 px). Outline: Ink closed; the only non-Ink edge pixels are the 125 on
row 117 (C2 88, C1 25, C3 12), open as on both passed siblings. Single pixels (no same-colour 4-neighbour), whole
figure: 128 to 114. Wave 1 px clusters: 1, the deliberate C1 separator at (38,76) between the lip and the cope's T6
rim.

Unchanged: md5 of all 27 other PNGs in `assets/art/ui/splash/` matches `/tmp/sp6/md5_before.txt`, including the
Drowned and Bellwether figures and the Tidal backdrop. Only `ui_splash-tidal-choirmaster_figure_128x120.png` changed.

## Wave tone shares

| Tone | R5, % of wave | R6, % of wave | R6 px | Contrast vs backdrop median (critic B's luminance method) |
|:-|:-|:-|:-|:-|
| C1 | 17.5 | 9.7 | 330 | 1.08 |
| C2 | 22.5 | 21.4 | 726 | 1.42 |
| C3 | 47.1 | 35.3 | 1198 | 2.21 |
| C4 | 3.8 | 21.2 | 718 | 4.02 |
| C5 | 6.4 | 7.0 | 236 | 7.62 |
| C6 | 2.7 | 5.3 | 181 | 12.9 |
| Wave total | 3161 px, 30.6 % of figure | 3389 px, 32.3 % of figure | | |

## Contrast (non-Ink pixels under 1.5:1 against the backdrop's median luminance, critic B's method)

| Measure | R5 | R6 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|:-|
| Wave pixels under 1.5:1 | 40.0 % | 31.2 % | | |
| Figure, all rows | 29.1 % | 26.1 % | 23.3 % | 19.6 % |
| Figure, rows 72 to 117 | 42.3 % | 37.2 % | 32.3 % | 25.4 % |

## Banding

| Measure (first transition per column, going down) | R5 | R6 |
|:-|:-|:-|
| C4/C3 to C3/C2 offset, most common | 3 px in 15 of 54 | 3 px in 21 of 50 (42 %); then 41 px 8, 1 px 6, 2 px 5 |
| C3/C2 to C2/C1 offset, most common | 8 px in 20 of 71 | 2 px in 6 of 19; 4 and 5 px 5 each, 3 px 3 |

No offset holds in half the columns. Band widths drift along the face (two summed sines), and the ridges are not
parallel to the crest: they fan out from under the curl.

## Shape

| Measure | R5 | R6 |
|:-|:-|:-|
| Crest peak (N8) | row 73 | row 67 (6 px higher), x 19 to 21 |
| Top edge | three rounded humps (crest x 12, swells x 64 and x 97) | one rising line: row 109 at x 125, 104 at x 100, 97 at x 66, then up the lip's outer face to row 67 at x 20 |
| Foam | 3 px caps on two swells, C6 on the lip | unbroken C6 over C5 along the whole crest, x 2 to 125 (the C1 separator at x 37 to 38 apart), and round the lip's outer face |
| Water top under the claw (x 100) | row 97 | row 104; the cuff ends near row 95, with cope and the foam line between |
| Foreground | two-hump chop with a C1 trough at rows 106 to 107 | no chop; the trough line is gone |

## What changed

- One body of water: the face's crest line rises from the near edge (row 109) to the far side, steepest under the
  curl, with two small swells riding it (x 70, 2 px; x 99, 1.6 px), each a gentle back and a short front.
- Curl: lifted 6 px; a thick lip climbs from the back to its peak at x 20 and is thrown towards the figure, hooking
  down onto the face at x 40 over a closed C1 tube. Lip: C6 on its top two rows and round its outer face, C5 body,
  C4 underside, N8 on 3 px at the peak. The tube's floor is lit C4 where the face rises into it.
- Face: four swell ridges fan out from under the tube to the foot, each a lit C4 back 1 to 4 px over a C2 face 2 to
  5 px, on a C3 body; a lit C4 band 2 to 5 px under the foam line; deep C2 and a C1 pocket only at the foot under
  the curl. Under the card's shadow cut, the crest foam is drawn after the cut and the top 8 rows of the near face are
  painted one step up, so the near crest keeps its light.
- Spray: two 2 x 2 C6 clusters off the curl at (42,67) and (46,71), on the hood's dark T1 shadow.

## Evidence

- `sheet_tidal_r5_r6_1x_3x.png`: Tidal round 5, Tidal round 6, Drowned and Bellwether (passed, unchanged) on their
  shipped backdrops at 1x, then the four at 3x.
- `ingame_entrance_tidal_choirmaster.png`: recaptured after the reimport (`/tmp/shot.sh tidal_entrance
  a2_boss_choir_basin 2 3.1 --boss-form=tidal_choirmaster`).

## Self-review (3x and 1x)

- 1x and in-game banner: the wave now reads as a single wave curling over towards the boss, not hills: the pale
  lip and the dark tube are the wave's first read, and the foam line draws one diagonal from the near corner up
  into the curl. The face and red eyes still lead; the crown still dominates the silhouette.
- 3x: the ridges read as water drawn up the face into the tube; each has a lit back and a shadowed face. The claw,
  baton and cuff stand clear of the water with cope between.
- Open: the tube is a large flat C1 oval (about 22 x 16 px) with no inner modelling apart from its lit floor; the
  foot row is mostly C2 and C1 (the siblings' foot is cope teal); rows 72 to 117 under 1.5:1 is 37.2 %, still above
  the passed pair; the spray clusters are small at 1x.

# Round 7 (2026-12-08): Tidal wave only

Source: `assets/art/_wip/polish_b/splash/choirmaster.py`, Tidal wave code only (`BUMPS`, `RIDGES`, `SPRAY` changed,
`BREAK` added; `_curl_parts`, `_top` and `_wave_paint` reworked; in `_wave_finish` the 4-single merge now breaks ties
in a fixed order, so the build is the same on every run) plus a round 7 note in the module docstring. Round 6 source
and all 28 splash PNGs backed up to `/tmp/sp7/`. Built with
`build.py --only=drowned_choirmaster --only=tidal_choirmaster --only=bellwether`; reimported with Godot 4.7.2
`--headless --import` (exit 0).

## Files

| Card | Colours | Off-palette | Alpha | Orphan px | Opaque px (r6 to r7) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| tidal_choirmaster | 23 | 0 | binary (0/255) | 0 | 10484 to 10483 | 0,2,127,118 |

Red throat kept (F1 10 px, F2 2 px; eyes F3 8 px). Outline: Ink closed; the only non-Ink edge pixels are the 125 on
row 117 (C3 100, C2 16, C1 9), open as on both passed siblings. Single pixels (no same-colour 4-neighbour), whole
figure: 114 to 115. Wave 1 px clusters: 2, the C1 separators at (36,74) and (37,75) where the hook's outer face meets
the cope's T6 rim (diagonal pair, not orphans).

Unchanged: md5 of all 27 other PNGs in `assets/art/ui/splash/` matches `/tmp/sp7/md5_before.txt`, including the
Drowned and Bellwether figures and the Tidal backdrop. Only `ui_splash-tidal-choirmaster_figure_128x120.png` changed.

## Wave tone shares

| Tone | R6, % of wave | R7, % of wave | R7 px | Contrast vs backdrop median |
|:-|:-|:-|:-|:-|
| C1 | 9.7 | 5.6 | 187 | 1.08 |
| C2 | 21.4 | 15.6 | 521 | 1.42 |
| C3 | 35.3 | 51.6 | 1727 | 2.21 |
| C4 | 21.2 | 16.9 | 567 | 4.02 |
| C5 | 7.0 | 5.7 | 192 | 7.62 |
| C6 | 5.3 | 4.6 | 155 | 12.9 |
| Wave total | 3389 px, 32.3 % of figure | 3349 px, 31.9 % of figure | | |

## Contrast (non-Ink pixels under 1.5:1 against the backdrop's median luminance, critic B's method)

| Measure | R6 | R7 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|:-|
| Wave pixels under 1.5:1 | 31.2 % | 21.1 % | | |
| Figure, all rows | 26.1 % | 22.6 % | 23.3 % | 19.6 % |
| Figure, rows 72 to 117 | 37.2 % | 30.7 % | 32.3 % | 25.4 % |

Foot rows 111 to 117 (x 1 to 126): r6 C1 53, C2 445, C3 231, C4 146; r7 C1 20, C2 152, C3 614, C4 89. The C2 and C1
left are the one dark pocket under the curl (x 1 to 25) and the near ridge's dark face where it reaches the foot.

## Curl

| Measure | R6 | R7 |
|:-|:-|:-|
| Lip thickness | about 6 to 7 px at the peak, 3 px at the tip, even all round | 4 to 5 px at the back and peak, 3 px on the hook, 2 px near the tip (row 81), 1 px at its end (row 82) |
| Tip | closed ring onto the face, C6 down the outer face to the landing | hooks down and stops at row 82; breaks onto the face as three short clusters (C6 2 x 2 at x 38 row 84, C5 2 x 1 at x 35 row 87, C6 2 x 1 at x 38 row 88) with C3 and C1 between |
| Lip inner edge | C4 underside, pale C5 and C6 down the hook's inner side | C4 lip edge, then a C3 row in the hollow, all round the inside |
| Hollow | flat C1 oval, 277 C1 px in x 0 to 44, rows 64 to 95, with a lit C4 floor | C2 back wall 3 to 5 px under the lip on the upper back, thinning to the front; C1 only in the lower front pocket, 167 px (60 % of r6); floor turns under in a C2 band 2 to 3 px, no lit floor |
| Curl's back (x 1 to 27, rows 84 to 110) | C3 624, C4 41, C2 35 | C3 546, C4 92 (a lit band 3 to 6 px under the C5 rim, widening downwards), C2 75 (where it turns under the hollow) |

## Ridges and foam line

| Measure | R6 | R7 |
|:-|:-|:-|
| Ridges | four long 1 px streaks, 8 to 20 px runs | three short swells, 25 to 29 px long, slopes 0.41, 0.27 and 0.46, lit back 2 px tall at its widest and 1 px at the tapered ends, dark faces up to 3, 5 and 4 px |
| Lit back height, per column (C4 directly over C2) | | 2 px in 54 columns, 1 px in 21 |
| Dark face depth under the lit back, per column | | 1 px 7, 2 px 12, 3 px 23, 4 px 17, 5 px 16 (no depth in a third of the columns) |
| C4-over-C2 run lengths along each ridge | | 2 px 17, 3 px 7, 4 px 5 |
| Foam line step runs, x 40 to 125 | 1, 1, 1, 2, 3, 3, 3, 3, 4, 10, 2, 2, 2, 4, 5, 13, 3, 2, 5, 7, 7, 3 | 1, 2, 2, 3, 3, 3, 3, 5, 5, 5, 3, 3, 4, 4, 7, 7, 5, 5, 6, 7, 3 (no shelf over 7) |
| Spray | two 2 x 2 C6 clusters | one 3 x 2 C6 cluster at (42,67) |

Banding (first transition per column going down, critic B's tally): C4/C3 to C3/C2 now falls only in the curl, 1 px
in 15 of 31 columns: this is the lip's C4 edge over the hollow's C3 row asked for in fix 1. On the face the ridges go
C4 straight to C2, so the old 3 px offset between lit backs and dark faces is gone. C3/C2 to C2/C1, 3 px in 14 of 33:
the hollow's back wall.

## What changed

- Curl: lip tapered from 4 to 5 px at its back to 2 px at the tip; the tip hooks down and breaks onto the face as short
  clusters, so the hollow is open at its lower front rather than ringed. Lip inner edge C4 then C3; C2 back wall under
  the lip; C1 kept to the lower front pocket; the hollow's floor turns under in C2 instead of a lit C4 floor.
- Curl's back: lit C4 band under the C5 rim, widening downwards; C2 where the water turns under towards the hollow.
- Face: three chunkier ridges (2 px lit backs over dark faces of different depths and slopes), the right-hand one
  carried to the card's foot (x 95, row 117); body C3 down to the foot (painted a step up under the card's shadow cut), one
  dark C2 and C1 pocket under the curl.
- Swells eased into the foam line as low smooth bumps (1.0 and 0.7 px); one 3 x 2 spray cluster.

## Evidence

- `sheet_tidal_r6_r7_1x_3x.png`: Tidal round 6, Tidal round 7, Drowned and Bellwether (passed, unchanged) on their
  shipped backdrops at 1x, then the four at 3x.
- `ingame_entrance_tidal_choirmaster.png`: recaptured after the reimport (`/tmp/shot.sh tidal_entrance
  a2_boss_choir_basin 2 3.1 --boss-form=tidal_choirmaster`).

## Self-review (3x, 1x and in-game banner)

- 1x and banner: still one wave rising and curling over the boss; the face, red eyes and crown lead, the wave second.
  The curl reads as a hollow under a thinning lip rather than a pale ring round a dark mouth, so it no longer rhymes
  with the organ pipe tops. The lower card is a lighter mid-blue and holds against the banner's dark panel.
- 3x: the lip thins from the back to the tip and stops short of the face; the back wall and the C2 floor give the
  hollow depth; the ridges read as three separate swells with lit tops and shadowed faces rather than combed streaks.
- Open: the curl's back is still mostly C3 below row 96 (R3 crosses it); the lit band on the back runs straight down
  the left edge for about 10 rows; the hook's outer face keeps two C1 separator pixels against the cope rim (r6 had one).

# Round 8 (2026-12-08): Tidal wave only

Source: `assets/art/_wip/polish_b/splash/choirmaster.py`, Tidal wave code only (`BUMPS` and `RIDGES` removed; `SWELLS`,
`TROUGH`, `CAPS` and `_curve` added; `BREAK`, `_top`, `_wave_mask` and `_wave_paint` reworked) plus a round 8 note in
the module docstring. Round 7 source and all 28 splash PNGs backed up to `/tmp/sp8/`. Built with
`build.py --only=drowned_choirmaster --only=tidal_choirmaster --only=bellwether`; reimported with Godot 4.7.2
`--headless --import` (exit 0; the same six Unicode NUL warnings as round 7).

## Files

| Card | Colours | Off-palette | Alpha | Orphan px | Opaque px (r7 to r8) | Bbox |
|:-|:-|:-|:-|:-|:-|:-|
| tidal_choirmaster | 23 | 0 | binary (0/255) | 0 | 10483 to 10442 | 1,2,127,118 |

The wave now starts at column 2 with its Ink in column 1, as on both passed siblings (column 0 is empty; the 41 px
drop is that column). Red throat kept (F1 10 px, F2 2 px; eyes F3 8 px). Outline: Ink closed; the only non-Ink edge
pixels are the 124 on row 117 (C3 88, C2 23, C4 13), open as on the siblings. Single pixels (no same-colour
4-neighbour), whole figure: 115 to 115. Wave 1 px clusters: 2, the same C1 separators at (36,74) and (37,75).

Unchanged: md5 of all 27 other PNGs in `assets/art/ui/splash/` matches `/tmp/sp8/md5_before.txt`, including the
Drowned and Bellwether figures and the Tidal backdrop. Only `ui_splash-tidal-choirmaster_figure_128x120.png` changed.
A second build after the docstring edit gave the same md5.

## Wave tone shares

| Tone | R7, % of wave | R8, % of wave | R8 px | Contrast vs backdrop median |
|:-|:-|:-|:-|:-|
| C1 | 5.6 | 5.1 | 167 | 1.08 |
| C2 | 15.6 | 15.8 | 520 | 1.42 |
| C3 | 51.6 | 40.3 | 1323 | 2.21 |
| C4 | 16.9 | 30.2 | 990 | 4.02 |
| C5 | 5.7 | 5.9 | 193 | 7.62 |
| C6 | 4.6 | 2.7 | 90 | 12.9 |
| Wave total | 3349 px, 31.9 % of figure | 3283 px, 31.4 % of figure | | |

By region (C3 / C4 / C2 px, r7 to r8): curl's back x 1 to 27, rows 84 to 110: 546/92/75 to 463/202/25; lower middle
x 25 to 80, rows 96 to 117: 800/180/150 to 468/436/227.

## Contrast (non-Ink pixels under 1.5:1 against the backdrop's median luminance, critic B's method)

| Measure | R7 | R8 | Drowned (passed) | Bellwether (passed) |
|:-|:-|:-|:-|:-|
| Wave pixels under 1.5:1 | 21.1 % | 20.9 % | | |
| Figure, all rows | 22.6 % | 22.6 % | 23.3 % | 19.6 % |
| Figure, rows 72 to 117 | 30.7 % | 30.6 % | 32.3 % | 25.4 % |

The trough's new C2 is paid for by a smaller foot pocket (C1 at the foot 20 to 0 px; C2 only in x 2 to 15) and 1 px
swell faces instead of the 3 to 5 px ridge faces.

## Swells, trough and back band

| Measure | R7 | R8 |
|:-|:-|:-|
| Swells | three short ridges, 25 to 29 px, straight | two long curves, about 104 and 117 px, from the near edge (x 126 and the foot at x 124) sweeping up and left, steepening into the curl; the upper one ends under the hollow's floor at (25,91), the lower one at the curl's back at (12,91) |
| Swell build | lit back 1 to 2 px over a dark face 3 to 5 px | lit C4 back 3 and 4 px at full width, tapering at both ends; one C5 crest of 3 px on each (about (81,106) and (65,109)); 1 px C2 face |
| Trough | none | a C2 lens under the lower swell's face, x 30 to 70, up to 5 px deep at x 50 (rows about 107 to 112), following its curve |
| Curl's back band | C4 x 1 to 6, rows 81 to 95, straight down the edge; C3 below | carried on below row 96 as a curve (about 62 px): C4 at x 2 to 6 on row 95, x 6 to 11 on row 103, x 21 to 35 on row 110 and x 31 to 47 on row 114, ending at the foot near x 50; 4 to 5 px deep; a 2 px C5 crest at (19,109); a 1 px C2 face along its lower half over the foot pocket |

## Crest line, tip and curl top

| Measure | R7 | R8 |
|:-|:-|:-|
| Crest line step runs, x 40 to 125 | 1, 2, 2, 3, 3, 3, 3, 5, 5, 5, 3, 3, 4, 4, 7, 7, 5, 5, 6, 7, 3 | 1, 2, 2, 3, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 6, 7, 7, 7, 3 (never shortens; the last 3 is the canvas edge) |
| Crest line tones | C6 over C5 the whole length | C5 top row over the C4 band, with three broken C6 caps at x 54 to 63, 80 to 89 and 106 to 113: clusters of 2 and 3 px, each on one step, a 1 px C5 gap between, C5 under each cluster |
| Tip | three clusters (C6 2 x 2, C5 2 x 1, C6 2 x 1) with C3 and C1 between | one splash 3 px wide and 4 tall at x 37 to 39, rows 84 to 87: C6 over a C5 underside; the hollow stays open below it |
| C3 row under the lip (rows 70 to 76) | continuous, 1 px, all round the inside | 16 px, in pairs of columns; C4 straight to C2 in the columns between, so the tones no longer stack as five rings |

## What changed

- Face: the three short ridges replaced by two long curved swells sweeping up and left into the curl, each a lit C4
  back with a 3 px C5 crest over a 1 px C2 face; a broad C2 trough under the lower swell; the curl's lit back band
  carried on round the bottom of the curl, bending right to the foot.
- Crest line: no bumps, so the steps only lengthen from the curl to the near edge; C5 with three broken C6 foam caps
  instead of an even C6 over C5 hem; the lit C4 band under it 2 to 3 px.
- Curl: the tip lands as one foam splash; the C3 row under the lip drops out in alternate column pairs.
- Left margin: wave from column 2, Ink in column 1.

## Evidence

- `sheet_tidal_r7_r8_1x_3x.png`: Tidal round 7, Tidal round 8, Drowned and Bellwether (passed, unchanged) on their
  shipped backdrops at 1x, then the four at 3x.
- `ingame_entrance_tidal_choirmaster.png`: recaptured after the reimport (`/tmp/shot.sh tidal_entrance
  a2_boss_choir_basin 2 3.1 --boss-form=tidal_choirmaster`).

## Self-review (3x, 1x and in-game banner)

- 1x and banner: one wave rising into the curl over the boss; the face, red eyes and crown still lead and the wave is
  second. The body now reads as water running up into the curl: the long lit swells and the trough carry the eye from
  the near edge up and left into the hollow, so it no longer reads as a draped sheet. The tip splash shows as one pale
  mark at the curl's front in the banner.
- 3x: the swells are distinct curves of different lengths and spacing, not a comb; the back band bends with the curl
  instead of running down the edge; the crest line is one even slope with three broken caps.
- Open: the curl's interior under the hollow (x 8 to 30, rows 86 to 96) is still a C3 patch, now bounded by the back
  band and the upper swell's end; the upper swell fades out in short 2 px stubs near (31,91); the C3 pairs under the
  lip show as a short dash at 4x and up; the lower-card contrast margin is 0.1 point under round 7.
