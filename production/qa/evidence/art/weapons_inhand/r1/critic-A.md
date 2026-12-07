# Critic A: Newcomer in-hand weapon strips (r1)

Scope: `char_newcomer_{rapier,cleaver,chain-flail}-{attack1,attack2,attack3,heavy}_stripNN.png`, scored
against the art bible's Appendix A, sections 3, 4.1, 4.6, 5.4, 5.5 and 8.2.
Evidence viewed: `<weapon>_4x.png`, `<weapon>_act1_2x.png`, `check.md`, the three 24x24 icons, the
shipped Shortsword strips (row above each new strip in the 4x sheets), a 1x read of
`rapier-heavy`, `cleaver-attack1` and `chain-flail-heavy`, and `sprite.json` `weapon_anims`.
Frame indices are 0-based throughout.

Ship rule (Appendix A): overall 8.0 or better, no criterion below 6, palette check passed.

| Weapon | Overall | Lowest criterion | Ships? |
|:-|:-|:-|:-|
| Rapier | **7.2** | Animation 6 | No (overall) |
| Butcher's Cleaver | **7.0** | Style 6, Animation 6 | No (overall) |
| Chain Flail | **5.9** | Silhouette 5, Light 5, Value 5, Animation 5 | No (overall and criteria below 6) |

## Shared findings (all three weapons)

- **Automated checks pass.** Off-palette 0, alpha binary {0,255}, 16 or 17 colours, canvas 128 x 80,
  names follow 8.4 (`stripNN` matches frame count). Frame counts and `frame_ms` match 5.5 and the
  Shortsword exactly.
- **Timing is cloned from the Shortsword, which contradicts the gameplay intent.** 5.5 says other
  weapon sets take "frame counts set to each weapon's tuned windows". The rapier's "fast" thrusts run
  290 ms / 440 ms like the sword; the cleaver's "heavy" chops are equally fast. Whether the windows
  change is the game-designer's call; flag it, but the art currently gives no difference in tempo.
- **Body reuse.** Cleaver and Chain Flail reuse the Shortsword body poses frame for frame, and also
  reuse the Shortsword's Candle crescent smear at the sword's radius. The smear therefore describes a
  20 px blade, not the weapon now in the hand.
- **Attack 3 of Cleaver and Chain Flail reuses the Shortsword *heavy* frames 4 to 7** (crescent,
  crouch, recovery) rather than the Shortsword attack_3 lunge. The result is that attack_3 and the back
  half of heavy are the same animation for those weapons.
- **Heavy hold frame.** Code holds index 2 for heavy, but the bible's active frames are 3 and 4
  (60, 60) and the smear sits on index 4 for Cleaver and Flail. Holding index 2 shows the weapon
  overhead during the hit. This is inherited from the Shortsword, but it matters more for the Flail's
  "both sides" spin (see below). Confirm with gameplay which index is held.
- **Bottom edge.** The y=79 row is the feet, so edge counts are not conclusive. Visually, nothing is
  clipped on the left, right or top. Items to verify on the bottom row: cleaver heavy frame 0 (head
  lowered beside the rear foot), chain_flail heavy frame 0 and attack_2 frame 0 (ball resting at foot
  level). A weapon touching y=79 is acceptable only if it is meant to rest on the ground.

## Rapier

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette discipline | 8 |
| 2 | Silhouette and readability | 7 |
| 3 | Scale, grid and technical fit | 8 |
| 4 | Outline and line quality | 7 |
| 5 | Pixel cleanliness | 7 |
| 6 | Light, form and material | 7 |
| 7 | Value hierarchy in context | 8 |
| 8 | Style and set consistency | 7 |
| 9 | Animation | 6 |
| 10 | Originality and world fit | 7 |
| | **Overall (mean)** | **7.2** |

Strengths: the only set with a newly drawn body: a convincing fencing stance with the scarf trailing.
The blade reads clearly as a long thin light line over Act 1 (best value contrast of the three).
Reach reaches about x=115 in the cell without clipping. No sword remnants seen; the blade is always
in the leading hand.

Issues and fixes:
- **C9 / C2: attacks 1, 2 and 3 are near-duplicates.** Frames 0 to 2 of attack_1, attack_2 and
  attack_3 share the same trailing-blade anticipation and the same horizontal thrust at chest height;
  only the recovery frame differs (attack_2 frame 3 and attack_3 frame 4 raise the blade). Give each a
  different line: attack_1 high-line thrust (tip at shoulder height, about y=38), attack_2 low-line
  thrust (tip at hip height, about y=52, blade angled slightly down), attack_3 a deeper step-in thrust
  with the front foot advanced 4 px more. Change frame 0 for each so the anticipation differs too
  (attack_2 frame 0: blade drawn back high near the ear rather than trailing low).
- **C9: heavy is not a lunge.** Heavy frames 2 to 4 have the same front-foot position and tip reach
  (about x=115) as the light thrusts. A lunge needs the front foot forward a further 8 to 10 px, the
  rear leg straight, the torso dropped 3 to 4 px and the tip pushed to about x=124. Frames 0 and 1
  should exaggerate the coil (5.4: anticipation 2 to 4 px): pull the hand back behind the hip and the
  head back.
- **C5 / C4: the thrust smear is three parallel 1 px speed lines** (attack_1 frame 1, attack_2 frame
  1, attack_3 frame 1, heavy frame 2). At 1x they read as a three-tined fork or as banding (8.2: no
  parallel stair-step lines). Replace with one tapered Candle-to-Straw streak, 2 px thick at the
  tip end narrowing to 1 px, lying along and just behind the blade.
- **C6: hilt reads as a blob.** The icon's identity is the Gold swept guard with a curved knuckle bow
  and brown grip. In hand, the guard shows only as a small yellow cluster. Draw a 3 x 3 Gold F5 cup
  with a 1 px Spark F6 top highlight and a Dark oak W2 shadow under it, consistent every frame, so
  it matches the icon.
- **C6: heavy frame 2 should flash Candle** (5.5: "Weapon flashes Candle on frame 3", index 2) as the
  Cleaver's heavy does. Currently the rapier blade keeps its normal colour.
- **C9 (flag for gameplay): tempo.** "Four fast thrusts" with the Shortsword's 290 ms / 440 ms
  windows will feel identical. Ask the game-designer for rapier windows (for example 40, 60, 60, 60)
  and retime the strips. Also note only three light strips exist for a four-hit string; confirm
  attack_1 repeats as the fourth hit.

## Butcher's Cleaver

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette discipline | 8 |
| 2 | Silhouette and readability | 8 |
| 3 | Scale, grid and technical fit | 7 |
| 4 | Outline and line quality | 7 |
| 5 | Pixel cleanliness | 7 |
| 6 | Light, form and material | 7 |
| 7 | Value hierarchy in context | 7 |
| 8 | Style and set consistency | 6 |
| 9 | Animation | 6 |
| 10 | Originality and world fit | 7 |
| | **Overall (mean)** | **7.0** |

Strengths: the rectangular head and short handle read as the icon's cleaver at 1x; the hand grips the
handle in every frame; heavy frame 2 flashes Candle as 5.5 asks. One smear per swing.

Issues and fixes:
- **C8 / C5: the smear is the Shortsword's.** attack_1 frame 1, attack_2 frame 1, attack_3 frame 1 and
  heavy frame 4 use the sword's long thin crescent, sized for a 20 px blade, with the cleaver head sitting
  inside its lower end. Redraw the smear for a short, heavy weapon: a shorter radius (ending at the
  cleaver's head, about 14 px from the hand) and a thicker crescent (3 to 4 px at the widest), with a
  Pewter N6 trailing edge so it reads as a dense chop rather than a whip.
- **C9: attack_2 is an upswing, not a chop.** It inherits the Shortsword's rising arc (frame 0 low
  behind, frame 1 smear rising, frame 2 overhead). The held frame (index 1) therefore shows the
  cleaver moving upward. Reverse it: frame 0 cleaver raised behind the shoulder, frame 1 a downward
  diagonal smear ending in front of the front knee, frame 2 the head bitten into the floor line, frame 3
  recovery.
- **C9 / C8: attack_3 duplicates heavy.** attack_3 frames 1 to 3 are the same body as heavy frames 4
  to 6. Make attack_3 the biggest of the three light chops with its own pose: a two-handed overhead
  chop with a step forward, the front foot planted 6 px further, the body dropping 3 px on frame 2.
- **C3 / C5: heavy frame 2 has an overlong shaft.** The Candle-flashed head sits about 18 px above the
  hand on a long stick, which is the Shortsword's blade length, not the cleaver's handle (about 6 to
  8 px in the icon's proportion). Shorten the handle so the head sits just above the fist; check the
  same in attack_2 frame 2 and attack_3 frame 0. If the stick is the old blade left under the head,
  remove it.
- **C6 / C7: head needs three tones and an edge.** At 2x over Act 1 the head reads as one mid grey
  that sits close to the brick values. Use Ash N5 body, Pewter N6 face, Bone N7 1 px cutting edge on the
  bottom of the blade, Straw W6 rim on the top edge (4.6 rule 3, "top of weapon"), Ink N1 outline.
- **C9 (flag for gameplay): weight.** Three heavy chops at the sword's 290 ms will not feel heavy.
  Propose a longer anticipation (frame 0 at about 90 ms) and a 1-frame hold on contact; the
  game-designer owns the windows.

## Chain Flail

| # | Criterion | Score |
|:-|:-|:-|
| 1 | Palette discipline | 7 |
| 2 | Silhouette and readability | 5 |
| 3 | Scale, grid and technical fit | 7 |
| 4 | Outline and line quality | 6 |
| 5 | Pixel cleanliness | 6 |
| 6 | Light, form and material | 5 |
| 7 | Value hierarchy in context | 5 |
| 8 | Style and set consistency | 6 |
| 9 | Animation | 5 |
| 10 | Originality and world fit | 7 |
| | **Overall (mean)** | **5.9** |

Issues and fixes:
- **C9 / 5.4: heavy has two smears.** heavy frame 2 has a grey spin ring and heavy frame 4 the
  Shortsword's Candle crescent. Keep one. Since the intent is an overhead spin that hits both sides,
  keep the spin and delete the frame 4 crescent; frame 4 should show the ball having completed the
  circle on the far side.
- **C2 / C9: the spin does not read as hitting both sides.** heavy frame 2's ring is a thin Pewter
  circle about head-width around the head. Make it a flattened ellipse that reaches past the body on
  both sides (about x=34 to x=94 at head height), 2 px thick, in the same Candle/Straw smear colours as
  the other smears (not Pewter), with the ball drawn on the ring at the front. If index 2 is the
  held hit frame, this is the frame the player sees for the whole active window, so it must carry
  the both-sides read on its own.
- **C7 / C6: the ball disappears over Act 1.** The ball is Soot/Umbra with 1 px spikes and no rim; in
  `chain_flail_act1_2x.png` it is a dark speck against dark brick. Use the icon's colours: Ash N5 body,
  Pewter N6 light, Bone N7 top highlight, Straw W6 1 px rim on the top (4.6 rule 3), Ink outline; make
  the ball at least 5 x 5 px with spikes as 2 px clusters (5.4: no single-pixel noise).
- **C2 / C4: the chain is invisible at 1x.** It is a broken dotted 1 px line (attack_1 frame 1,
  attack_2 frame 1, attack_3 frames 1 to 4). Draw it as an alternating 2-px link pattern in Pewter N6 /
  Ash N5 with no gaps, so the hand, chain and ball read as one connected object; show the brown
  W2/W3 handle from the icon in the fist in every frame.
- **C9 / C8: no flail physics.** The ball moves exactly where the sword tip was, with the Shortsword's
  arc radius, so attack_1 and attack_2 are not "wide arcs". A flail should lag the hand: frame 0 ball
  trailing low behind the rear foot, frame 1 a smear about 1.5 times the sword's radius, frame 2 the
  ball overshooting past the hand and frame 3 the chain swinging back (follow-through, the 10 column
  of C9). Also attack_3 exists although the design is a 2-hit string; confirm whether it is used,
  and if not, drop it from `weapon_anims` rather than ship a duplicate of heavy frames 4 to 7.
- **Remnant check, heavy frame 2:** inside the spin ring there is a light diagonal stroke rising from
  the hand, in the same place as the Shortsword heavy's Candle-flashed upright blade. If that is the
  chain, recolour it to match the chain elsewhere; if it is the old blade, remove it.
- **C1:** smear colours are inconsistent (Pewter ring, Candle crescent). Use one smear colour for all
  smears of this weapon.

## Remnant, clipping and hand-placement summary

| Weapon | Anim / frame | Finding |
|:-|:-|:-|
| Cleaver | attack_1 f1, attack_2 f1, attack_3 f1, heavy f4 | Shortsword smear reused at the sword's radius (remnant of old smear shape) |
| Cleaver | heavy f2 (also check attack_2 f2, attack_3 f0) | Shaft about 18 px between fist and head: old blade length or a leftover blade under the head |
| Chain Flail | attack_1 f1, attack_2 f1, attack_3 f1, heavy f4 | Shortsword smear reused; heavy f4 is a second smear |
| Chain Flail | heavy f2 | Light stroke inside the ring in the Shortsword blade's position: verify |
| Cleaver / Flail | heavy f0, flail attack_2 f0 | Weapon reaches the foot row; verify it does not touch y=79 unless intentionally grounded |
| Rapier | none | No remnants, no clipping, blade always in the leading hand |

No weapon was found outside the hand or clipped by the left, right or top cell edge.
