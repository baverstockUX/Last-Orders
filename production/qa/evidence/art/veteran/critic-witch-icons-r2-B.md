# Critic B, round 2: Hedge Witch and three weapon icons

Reviewer: Critic B (player-facing read, pixel-art background)
Date: 2026-12-07
Standard: `design/art/art-bible.md` (3, 4.1 to 4.6, 5.1 to 5.5, 8.2 to 8.4, Appendix A), shipped
Newcomer (`assets/art/sprites/newcomer/`), shipped weapon icons (`assets/art/icons/weapons/`).
Not read: check.md, revision, selfreview, other critic files.

## What I looked at

- All 15 witch strips in `assets/art/sprites/hedge_witch/` and `sprite.json`, compared with the Newcomer's.
- Evidence: contact sheets 1x and 4x, every 4x strip, `scene_act1_1x`, `scene_tavern_1x`,
  `lineup_act1-ingame_3x`, `silhouette_1x_50pct`; the icon lineups at 1x and 8x, cards at 1x and 3x.
- My own checks, a throwaway script in /tmp: palette membership, alpha values, outer-edge colour,
  isolated pixels, bounding boxes per frame, body height, pixel changes from frame to frame
  in the loops, and the run's foot contacts.

## Measured facts

| Check | Hedge Witch | Newcomer (reference) |
|:-|:-|:-|
| Off-palette pixels | 0 in all 15 strips (master 32 only, no accent ramp) | 0 |
| Alpha | 0 and 255 only | same |
| Canvas, anchor, timings | 128 x 80, anchor (64, 79); all 15 `frame_ms` arrays identical to the Newcomer's | |
| Body height (idle, hood crown to sole) | 48 px exactly (rows 32 to 79); the staff and lantern go up to row 18 | 47 px |
| Outer edge not Ink | 0 in locomotion; the non-Ink edges in the attacks are Candle smears | same pattern |
| Isolated single pixels per strip | 0 to 12 | 24 to 139 |
| Idle: pixels changed per frame | 139, 39, 139, 39, 37, 37 (the body below row 47 never moves) | 287 to 434 |
| Fall loop: pixels changed per frame | 144 | 801 |

Icons: all three are 24 x 24, use only the master palette, have binary alpha and follow the
naming rule. The rapier and flail have a full Ink outer edge. The cleaver has 6 non-Ink edge
pixels, all round its hanging hole.

---

## 1. Hedge Witch

### Criterion scores

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette | 8.5 | Moss L1 to L3 on the cloak, Arcane A1 to A3 on the robe (Wits colour, so the colour carries meaning), oak W1 to W4 on the staff, Straw W6 rim, Gold and Spark only in the lantern. No accent ramp. |
| 2 | Silhouette | 8.0 | The staff with its hanging lantern is a dominant trait that no one else in the cast has, and it holds at 50%. In solid Ink the back-curled hood tip disappears into a rounded lump, so the hood adds nothing to the silhouette. |
| 3 | Scale and technical | 9.0 | Exact 48 px body, canvas, anchor, names and timings; binary alpha; no mixels. |
| 4 | Outline | 8.5 | Clean Ink outer line; interior lines in each material's darkest tone; curves step evenly. |
| 5 | Cleanliness | 8.5 | Cleaner than the Newcomer. Clusters are deliberate; I found no leftover AI artefacts. |
| 6 | Light and form | 8.0 | Top key and a full Straw rim. The cloak and robe each have 3 tones plus a highlight. The staff has only 2 tones (W4 and W2) plus the rim, so the main weapon is the flattest material on the figure. |
| 7 | Value in context | 8.0 | Reads in both scenes. The lantern pulls the eye first, which is right. In Act 1 the green and purple masses sit only a step or two above the dark brick, and the rim alone separates her, while the Newcomer has a bright scarf to help. Next to the olive Mould Caster she stays distinct because of the purple and the staff. |
| 8 | Set consistency | 8.5 | Same proportions, detail density and rendering as the Newcomer. Clearly the same hand. |
| 9 | Animation | 7.5 | Counts and timings are exact. The smears are clear, and the heavy flashes Candle on frame 3. But the idle and fall loops are close to static, and two light attacks are weak on anticipation and body commitment (see the table below). |
| 10 | Originality and world fit | 8.0 | A hedge witch with a lantern fits a tavern roguelite. The lantern going dark in the last death frame is a real story beat. A pointed green hood is a well-worn fantasy shorthand, but the purple robe and the lantern keep it her own. |

**Overall: 8.25. Passes** (bar 8.0, nothing below 6). It reads as a different person from the
Newcomer at 1x, and the lantern-raise cast makes her feel worth unlocking.

### Per animation group

| Group | Score | Read at 1x mid-fight |
|:-|:-:|:-|
| Idle (6) | **7.0** | Stiff. Only the hood bobs, in 2 of 6 frames, and the lantern swings. The cloak and robe never move. Next to the breathing Newcomer she looks paused. |
| Run (8) | 8.0 | The cloak streams nicely and the staff held forward gives drive. Stride contact is similar to the Newcomer's. Legs are mostly hidden, which is acceptable for a robed figure. |
| Jump, double jump, land, air dash | 8.0 | Clear arcs and a good flat cloak in the dash. The baked Straw ring on the double jump is extra next to the Newcomer, but it is player-owned, round and fine. |
| Fall (2) | **7.0** | 144 changed pixels per frame against 801 for the Newcomer. The cloak should be flapping and isn't, so a long fall reads as a held still. |
| Roll (6) | 8.5 | Frames 2 to 5 make a tight green ball, as specified, and read instantly. |
| Light attacks 1 to 3 | **7.5** | Attack 2 is good (low sweep, then a rising smear). Attack 1: the torso hardly changes across all 4 frames, so the swing looks like the staff moving by itself and has no weight. Attack 3: frame 1 already holds the staff level and forward, so the lunge has no wind-back, and the thrust lands without the 2 to 4 px exaggerated anticipation the bible asks for. |
| Heavy (8) | 8.5 | The best clip: raise, Candle flash, a big overhead crescent, a ground slam with sparks and a forward lean, then recovery. Weighty. |
| Cast (3) | 8.5 | The lantern rises and an Arcane sparkle ring blooms. It is the most appealing frame in the set and says "Wits caster" in one look. |
| Hurt (3) | 8.0 | Full Candle flash, then a clear knockback hunch. |
| Death (10) | 8.5 | Kneels on the staff, falls forward, lies flat, lantern goes out. Good story and good timing. |

### Fixes (in priority order)

1. **Idle: add breathing to the body.** On frames 2 to 4, lift the shoulders and hood by 1 px and
   lift the robe hem's front fold by 1 px. Drift the cloak tail 1 px behind her, out of phase
   with the hood. Target about 250 or more changed pixels per frame, the Newcomer's range.
2. **Attack 3: make anticipation frame 1 a wind-back.** Pull the staff back so the lantern end
   is near her chest, put her weight on the back foot (hips 2 to 3 px back) and lower the hood
   1 px. The lunge on frame 2 then covers 4 to 6 px more distance and actually lands.
3. **Attack 1: make the body commit.** On frame 1, rotate the shoulders and hood back 2 px. On
   the smear frame, drop the hips 1 to 2 px and lean the torso into the swing. On frames 3 and
   4, let the cloak swing forward and then settle (follow-through).
4. **Fall loop: animate the cloak.** Alternate the cloak tail and hood point between an up flap
   and a down flap (3 to 5 px of movement), and lift the lantern 1 px against the fall.
5. **Staff material:** add a W3 mid-tone between W4 and W2 along the shaft, so the weapon gets
   the 3-tones-plus-highlight rule like the cloth.
6. (Optional, for criterion 2.) Make the hood tip stand up and back by 2 to 3 px instead of
   curling down onto the hood, so the hood's point survives in solid silhouette at 50%.

---

## 2. Weapon icons (24 x 24)

### Criterion scores (still assets: overall is the mean of the 9 criteria other than animation)

| # | Criterion | Chain flail | Rapier | Cleaver |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette | 8.0 | 8.5 | 8.5 |
| 2 | Silhouette / 1x recognition | 8.0 | 8.0 | 9.0 |
| 3 | Scale and technical | 9.0 | 9.0 | 9.0 |
| 4 | Outline | 7.5 | 8.0 | 7.5 |
| 5 | Cleanliness | 7.0 | 8.0 | 8.5 |
| 6 | Light and form | 8.0 | 7.5 | 8.0 |
| 7 | Value in context (cards, 3 backgrounds) | 8.0 | 8.0 | 8.5 |
| 8 | Set consistency | 8.5 | 8.0 | 8.5 |
| 10 | Originality and world fit | 8.0 | 8.0 | 8.5 |
| | **Overall** | **8.0 (passes at the bar exactly)** | **8.1 (passes)** | **8.4 (passes)** |

### Notes and fixes

**Chain flail (8.0).** At 1x it reads as a flail: a spiked ball, a break, then a handle. Weak points:
- The chain is a run of single-pixel N7 and N6 links, each boxed in Ink (17 isolated pixels).
  At 1x it shimmers as dotted noise rather than reading as links. Fix: draw 3 alternating
  links, each 2 x 2 or 2 x 3 (N6 body with an N7 top-left pixel), sharing Ink between them, with
  no gap between the ball and the chain.
- The handle is a 1 px-wide, roughly 5 px stub. That is thinner and shorter than the grips on
  the shortsword and warhammer, so the flail looks unheld. Fix: make the grip 2 px wide and
  about 7 px long, in W4 and W2, with a W5 wrap band and an N6 ferrule where the chain meets it.
- Spike tips are single N7 pixels. Keep 4 to 5 of them and make the rest 2-pixel tips, so the
  ball's outline steps evenly.

**Rapier (8.1).** The swept knuckle-bow tells it apart from the spear at 1x. Weak points:
- The blade is 2 tones (N7 and N6) with one N8 tip pixel, and the guard is a single row of W5
  boxed by Ink. Fix: put an N8 glint run of 2 to 3 px along the blade's upper edge at the
  ricasso. Shade the bow's lower curve W4 and its upper curve W6, so it reads as round brass.
- The quillon at roughly (9, 9) to (10, 11) is a lone W6 and W5 pair. Make it a 2 x 2 cluster
  or remove it.
- The bow's bottom bar is drawn as Ink, W5, Ink stacked rows, which reads heavy at 1x. Let the
  bottom row be W3 (selective outline on the inside) instead of a second Ink line.

**Cleaver (8.4).** The most readable icon in the set. The block blade with a hanging hole says
"butcher" at once. Weak points:
- The hanging hole's edge is outlined unevenly. Its top and left sides are open N6 and its
  lower right is Ink (the 6 non-Ink edge pixels). Under top light the inner upper rim should
  be shadow (N4) and the inner lower rim lit (N7). Fix: ring the hole with 1 px of N4 on top and
  left and 1 px of N7 on the bottom and right, keeping the hole 2 x 2 transparent.
- The broad flat N6 face is a large single-tone area. Add a faint N7 scuff cluster of 2 to 3 px
  near the spine.

### Out of scope, flagged

The shipped `icon_weapon-oak-staff_24x24.png` shows a staff topped with a glowing orb. The Hedge
Witch's staff carries a hanging lantern on a crook. If the oak staff is her weapon, a player will
not match the icon to the sprite. Recommend redrawing that icon with the crook and lantern
(Gold F5 glass, Spark F6 core) in a later pass. This does not affect the scores above.

---

## Summary

| Asset | Overall | Lowest criterion | Verdict |
|:-|:-:|:-|:-|
| Hedge Witch | 8.25 | Animation 7.5 (idle 7.0, fall 7.0, light attacks 7.5) | Ship; fixes 1 to 3 recommended before release |
| Chain flail icon | 8.0 | Cleanliness 7.0 | Ships at the bar; chain fix recommended |
| Rapier icon | 8.1 | Light and form 7.5 | Ship |
| Cleaver icon | 8.4 | Outline 7.5 | Ship |
