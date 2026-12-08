# Lane 6D, painted effects (plan item 6.5): self-review notes

12 sprite-sheet effects in `assets/art/vfx/`, built by `assets/art/_wip/polish_b/vfx/build_vfx.py`:
hit sparks (normal, frost), ground dust (land, kick, step), puffs (dust, fumble, candle) and bursts
(arcane cast, flame impact, ember hurt, heal). 4 to 6 frames, 3 tones, master palette only, no
outline, hard alpha; an effect ends by breaking up, never by fading. Switch:
`combat.fx.style` "painted" or "code" (debug: `--fx-style=code`).

Files here: `sheet_vfx_all_4x.png` / `_1x.png` (every frame of every strip);
`strip_fight_painted_frames0-5.png` (each effect held on frames 0 to 5 in a real Act 1 fight, taken
with `--route=combat_room --act=1 --kind=fight --seed=3 --fx-demo=1.0 --fx-demo-frame=N`);
`strip_fight_code_compare.png` (the old code-drawn effects in the same spot); `ingame/` (the full
captures, plus Act 2 and Act 3 rooms).

## Round 1
- First sheet: spark tongues and bursts held up; dust lobes that "bit" open became rings (doughnuts).
  Bites moved to the lee edge so a lobe opens into a crescent.
- Hurt burst's last frames used Blood F2 and vanished on dark walls; they now stay Ember red.

## Round 2 (in engine)
- Dust direction was mirrored against the code version (dust is thrown away from the way the mover
  goes); fixed and tested.
- Sparks and spell bursts draw on the overlay layer with the numbers so the act tint does not dull
  them; dust and puffs stay in the world and take the tint, as dust should.
- Under Reduce flashing a spark skips its flash frame.

## Round 3
- Checked in Act 1, 2 and 3 rooms: sparks and bursts read on all three; dust is quiet in Act 3 but
  present. Loose particles thrown with a painted spark cut from 6 to 3 (the sheet has its own shards).

## Honest scores (out of 10)
| Effect | Score | Note |
|:-|:-|:-|
| hit spark (normal, frost) | 7.5 | Strong directional shape, snappy 5 frames |
| dust land / kick | 7 | Reads as rolling dust; last two frames are sparse |
| dust step | 6.5 | Tiny by design; not wired to footsteps yet (needs one call in player_body) |
| puffs (dust, fumble, candle) | 6.5 | Lobes are a little uniform |
| burst arcane (cast) | 7.5 | Star to ring to sparks |
| burst flame (impact) | 7 | Crown reads; shards are small |
| burst ember (hurt) | 7 | As flame |
| burst heal | 7 | Plus signs lift off, shape-backed as the bible asks |

Not replaced: rings (Frost Nova, Ward, double jump), the crit starburst (already a strip), the
natural 20 and 1 moments, loose particles.

## Revision round (after critic R1)

- Hit spark: a smear frame added (frame 1, one stretched blade through the contact); 6 frames.
- Frost spark: its own shape, a hexagonal crystal that cracks into a fan of angular two-tone shards.
- Dusts: flat base on the floor line, wider than tall, a lit lip on the top edge; one frame cut (5); the last
  frames are the same rolls shrinking in place, not scattered specks.
- Puffs: lopsided and rising, never a ring; 5 frames. Fumble: lifted one value step (N7/N6/N5) and it sags
  instead of rising; checked on Act 3 purple (`ingame/fight_painted_act3_frame2.png`, `_frame3.png`).
- Arcane burst: star, two turning crescents, three orbiting motes with tails; no closed ring or cross-hair.
- Flame burst: eight rays of different lengths and uneven angles.
- Ember (hurt) burst: orange core, no white, no wine; sparks drift up.
- Heal burst: three leaves rising on a breath; no plus signs.
- Run dust wired: `player_body.gd` `_tick_steps` calls `fx.step_dust` on each footfall when
  `balance.combat.fx.painted.run_dust` is true (tests: `painted_fx_test.gd`, `integration/player/run_dust_test.gd`).
- Captures now use `--shot-delay=7` (the room loads later than before).

| Effect | New score |
|:-|:-|
| hit spark normal / frost | 8 / 7.5 |
| dust land / kick / step | 7 / 7 / 6.5 |
| puff dust / candle / fumble | 7 / 7 / 7 |
| burst arcane | 7 (frame 2 is still the weakest) |
| burst flame / ember | 7.5 / 7 |
| burst heal | 7.5 |

## Revision round 2 (after critic R2)

- Dusts and puffs redrawn with a new `_billow` painter: a flat light scalloped mass with thin curl lines only where
  one roll laps another (no lit lip and no dark foot, which is what read as pebbles), a darker trailing tone, bites
  that hollow it from behind into open crescents, then 2 px wisps. Frame 0 of the ground dusts is a skid along the
  floor. Same sizes and frame counts, so no data change.
- Three colourways and three shapes: dust puff, round, Bone (N7/N6/N5); candle puff, a tall warm lick that becomes a
  leaning column of smoke (F6/W6/W5; the critic suggested Hearthlight H5, but shared effects are master palette only,
  bible 4.1, and the test enforces it); fumble puff, a cold slump (C5/C4/N5) that sags into three drips and runs out
  downwards.
- Heal burst: the leaves are gone; five small "+" motes (3 and 5 px, white heart, Lichen arms) lift off a breath at
  the feet at different paces with short stems below, shrink and wink out.
- Ember (hurt) burst is now a hard X of two crossed cuts that lets go and leaves square embers climbing; the flame
  burst keeps its round crown of rays. They no longer share a silhouette.
- Crit starburst: `sheet_vfx_all_*.png` now carries its strip (third row; it is the older hand-made
  `vfx_hit-spark_crit_strip07.png`, not built by this script), and `--fx-demo` plays a crit as well, so the fight
  captures show it (right of each frame). `strip_fight_painted_frames0-5.png` now holds frames 0 to 6 (the crit has
  seven); `ingame/fight_painted_frame6.png` added.

| Effect | New score |
|:-|:-|
| hit spark normal / frost / crit | 8 / 8 / 8 |
| dust land / kick / step | 7.5 / 7.5 / 7 |
| puff dust / candle / fumble | 7.5 / 7.5 / 7 |
| burst arcane | 7 (unchanged) |
| burst flame / ember | 7.5 / 7.5 |
| burst heal | 7.5 |

## Revision round 4 (after critic-r3; targeted fixes only)
- Fumble puff frame 3: three separate drips and a torn scrap, no joining bar (was an "M").
- Candle puff frame 3: four solid knots of smoke, staggered and shrinking (was a "?").
- Flame burst frame 2: the core is a 4 x 4 block with its corners off.
- Crit spark: now built by `build_vfx.py` (`crit_spark`), same 48 x 48 x 7 strip name. Eight tapered rays (3 to 4 px
  at the root, a point at the tip) of eight different lengths; frames 4 to 6 stay one crown of shortening streaks.
- Heal burst: motes are 5 and 7 px with a white cross heart, a 2 px bright ground band in the first two frames, and
  an Ink edge round every lit shape.
- Sheets, the ten painted in-game frames and `strip_fight_painted_frames0-5.png` rebuilt.
