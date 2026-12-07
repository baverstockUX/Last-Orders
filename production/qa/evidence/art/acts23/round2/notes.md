# Acts 2 and 3, round 2 (polish round 3): evidence notes

Everything here was made by the code in `assets/art/_wip/acts23/` (backgrounds: `build_bg_r3.py`
on `geo.py`; sprites: `enemies/*.py` on `pix.py` and `rig.py`, built by `common.py`; this folder:
`evidence_r3.py`; numbers: `metrics_r3.py`). No ElevenLabs generations were used (0 credits).
The brief named this `round2/` folder (the art's second round); the shared round 3 notes say
`round3/`, so the lead may want to move it.

## What to look at first

| File | Shows |
|:-|:-|
| `ingame/*.png` | 1x captures of every enemy in a real Act 2 or Act 3 room against its background |
| `before_after/act3_far_centre_before_after_3x.png` | Act 3 far: H4 gone (F4 flame bases), one vault door and one chandelier per 320 px period, coin hoards as stacked coins |
| `before_after/act2_value_separation_before_after_1x.png`, `act3_value_separation_before_after_1x.png` | elites and bosses against their rooms, round 1 and now (raw layers) |
| `before_after/<enemy>_death_before_after_1x.png` (and 2x) | the five elite and boss deaths, with per-frame heights in the label |
| `before_after/<enemy>_idle_before_after.png` | all eight sprites, idle frame 0 |
| `backgrounds/` | all four layers at 1x, far + mid composites, each far tiled twice (seam check) |
| `lineup_act2_1x.png`, `lineup_act3_1x.png` (and 3x) | the full casts on their rooms |
| `<enemy>/contact_1x.png`, `contact_4x.png`, `*_4x.gif`, `check.md` | every strip of every sprite set |
| `eel_exposure_trial_3x.png` | the Eel at 61, 37, 33 and 31 px above the water (see decisions) |
| `metrics.md` | contrast, heights, frame-to-frame change and background census |

## In-game shots

Taken with `-- --route=combat_room --room=<id> --act=N --kind=fight|elite|boss --seed=3
--room-shot=<png> --room-seconds=5|9` at 640 x 360 after a fresh `--import` (the rooms read the
imported textures, so a rebuilt strip needs an import before a capture).

- **The HUD reads "Act 1, row 3" on these debug routes** for fights and elites (the debug route
  does not set the run's act for the HUD). The backdrops, ambience and enemies are Act 2 and 3.
  Not fixed here: HUD code is outside this lane.
- **Hollow Cantor in its own room.** No authored room spawns it: `a2_elite_cantor_gallery` authors
  `siren_matron`, and the Tale `drowned_choir` asks for `elite_overrides.act2_first =
  hollow_cantor` through `TaleRules.elite_override`, which has no caller. The two Cantor shots
  use a harness kept outside the repo (`/tmp/acts23_r3/harness/cantor_room.gd`, run with
  `-s`): it boots the project normally, waits for GameData, swaps `siren_matron` for
  `hollow_cantor` in the in-memory copy of `a2_elite_cantor_gallery`, and lets the normal route
  build the room. Nothing in the repo was changed for it.
- Act 2 and Act 3 rooms still use the warm oak platforms (orange plank tops with candles) from
  the room tiles; out of this lane's scope.

## Decisions

- **Smear:** one smear frame per swing, on attack frame 1 (bible 5.5, critic A item 6), for
  Thrall, Siren, Cantor, Choirmaster, Collector and Champion; none on frame 0.
- **Tell glints:** size 2 (3 x 3 core) on the normal enemies (Thrall claw, Eel lure), 5 x 5 plus on
  the elites (Siren, Cantor, Collector), 3 x 3 core with 2 px arms on the bosses (Choirmaster
  baton, Champion rake); Ink ring and an N8 hot centre.
- **Eel exposure kept at about 62 px.** Lowered to the bible's 24 to 32 px the S-curve (section
  3's dominant trait) collapses into a head on a stump (`eel_exposure_trial_3x.png`). Critic B
  asked for the 5.1 amendment instead; the lead is asked to amend 5.1 (see the report). The
  held windup frames now carry one-pixel ripple rings, and the move strip has six distinct frames.
- **Cantor scale:** 80 px hood tip to hem (scaled 0.905), inside the elite band.
- **Choirmaster:** 176 px to the top of the collar arch (the arch lowered).
- **Collector float:** boots on the anchor row in every non-death frame.
- **Death end heights** (end pose / standing): Siren 35/80 (44%), Cantor 30/79 (38%),
  Choirmaster 76/176 (43%), Champion 63/163 (39%), Collector 24/77 (31%), Thrall 18/48 (38%).
  The Collector ends flat on his back with his knees up and his hat rolled clear: a lying body
  of his build is 24 px without propping him up, which meets critic A's "about 25 px" but is
  under the brief's 35% floor; I did not pad it. No death strip holds a duplicate tail frame
  except the Eel's (it has sunk; frames 5 and 6 differ only by the last ripple).

## Measurements (observations, not verdicts)

Body against background, median relative luminance of the non-Ink body against the far + mid
layers behind it at three stage positions (the critics' method, raw layers):

| enemy | round 1 (critic A) | now |
|:-|-:|-:|
| Siren Matron | 1.27:1 | 3.23:1 |
| Hollow Cantor | 1.15:1 | 2.12:1 |
| Drowned Choirmaster | 1.22:1 | 2.10:1 |
| Debt Collector | 1.04:1 | 2.46:1 |
| Croupier's Champion | 1.07:1 | 2.46:1 |
| Drowned Thrall | 2.6:1 | 2.17:1 |
| Eel Lurker | 2.0:1 | 2.16:1 |
| Choir Wisp | 5.8:1 | 7.02:1 |
| (shipped) Barrel Brute | 2.5:1 | 2.58:1 |

The Thrall's figure dropped because his legs are now a step darker than his arms (critic A's
nice-to-have, so the dragging arm stops reading as a third leg); he still clears 2:1.

Palette: every sprite strip is on the master palette plus its act ramp, alpha 0 or 255, no
frame touches its cell's edge, and no Act 2 sprite has a W, H or warm F pixel (F3 eyes and
glints and the F5 elite rim are the tell and rim colours). Backgrounds: Act 3 far has no H4
(the nine pixels are now F4 flame bases); above the N4 cap only light sources remain (Act 2 far:
wisp lights and the T4 to T6 glows; Act 3 far: F4 to F6 candle flames); both mid layers sit
wholly under the cap; Act 2 has only the T ramp, Act 3 only V.
