# Prologue art, round 6: Critic B (art direction and player experience)

Rubric: art bible Appendix A. Criterion 9 (animation) applies only to the traveller. Overall is the mean of the criteria scored. Ship rule: 8.0 or better overall, no criterion under 6, palette check passed.

The round 3 to 5 decisions still apply: the coin is two full-screen stills, rain is drawn at runtime, the road is layered, the wet road is a hard cut, the stills get no runtime tint, runtime point lights are allowed, and the arrival traveller is about 35 px with a 4-frame walk.

This round re-scores the three items still at FIX with me (inn, coin-b, arrival traveller), glances at coin-a and props, and confirms the round 5 ships did not regress.

## Method

I judged each item at 1x first, then 2x, then 3x to 8x crops cut from the shipped files in `assets/art/scenes/prologue/`. I re-ran `tools/check.py` on all 29 shipped files, re-measured every count in the two changes logs with PIL against the master palette in `tools/pal.py`, dumped traveller frame 0 as a palette map, and diffed the round 6 road composites against round 5.

## Claims checked

| Claim (source) | How I checked | Result |
|:-|:-|:-|
| Palette, alpha, trio, orphans, all files | `check.py` on every shipped PNG | **Holds.** 0 off-palette, binary alpha, no F5/F6/N8 trio, 0 orphans in all 29. |
| Door and door-open unchanged | md5 of shipped files and of the round 5 and round 6 evidence | **Holds.** Door `6914ba01...` (also equal to the r4 backup); door-open `ee9b6b53...`; evidence md5s identical between rounds. Both grass strips still equal the r4 backup. |
| Road composites changed only by the props lane | PIL diff, round 5 vs round 6 evidence | **Holds.** Dry: 67 px, all in x 170 to 187, y 283 to 292 (the shrine ribbon). Wet: 260 px, all in x 474 to 513, y 313 to 320 (the glint). Nothing else moved. |
| Wet composite now includes the glint under the far light | Read of `road-wet_2x.png` | **Holds.** Glint centre at screen x 494; far-light window x 482 to 504 (centre 493). My round 5 process ask is met. |
| Purse counts N1 83, W4 57, W3 122, W2 28, W1 18, W5 4 (inn-coin) | Box x 372 to 397, y 264 to 275 | **Holds** exactly. |
| Floor N5 884 to 522, N6 114 to 111 in x 150 to 330, y 250 to 300 (inn-coin) | Same box | **Near.** I get N5 534, N6 125 with the box edges inclusive; the direction and size of the change hold. |
| coin-b differs from coin-a in 49,355 px, none outside the mask (inn-coin) | PIL diff | **Holds.** 49,355 px, bbox x 0 to 362, y 0 to 267. |
| coin-b greys in x 0 to 200, y 115 to 225: N5 and N6 to 0 (inn-coin) | Census | **Near.** N5 0, N4 0, N6 3: a 3 px run at x 184 to 186, y 225, on the box's bottom edge beside the trail. Not visible at 1x. |
| Traveller heights 34, 34, 35, 34, idle 34; feet row 47 (traveller-props) | Alpha rows per frame | **Holds.** Tops 14, 14, 13, 14, 14. |
| No W6 on the back edge from row 19 to 31; W5 25 px a frame | Palette dump, all 5 frames | **Holds.** W6 rows 15 to 16 (to 18 on passing) and 32 to 39 only; W5 25 in every frame. Frame 0 dump: W5 wrap rows 22 to 23, W4 row 24, tail W5/W4/W3 rows 24 to 31, last two rows (30, 31) outside the outline; C3 tunic column rows 25 to 32. |
| Ribbon: "Wine F2 over Maroon F1" (traveller-props) | Art bible 4.1 | **Naming slip.** F1 is Wine and F2 is Blood; there is no Maroon. The pixels are fine; the log's names are not. |

## Summary

| # | Item | 1 Pal | 2 Sil | 3 Tech | 4 Line | 5 Clean | 6 Light | 7 Value | 8 Style | 9 Anim | 10 World | Overall | R5 | Verdict | Beat lands? |
|:-|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-|
| 1 | Inn | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 7.89 | **SHIP** | Yes. The purse is now slack and empty, and its cord ends on the Newcomer's sleeve. |
| 2a | Coin-a | 8 | 9 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **8.11** | 8.11 | **SHIP** (held) | Yes. |
| 2b | Coin-b | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 7.89 | **SHIP** | Yes. The wall is a wall of hung cloaks now; the empty chair and die face carry the frame. |
| 3 | Door, closed | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 8.11 | **SHIP** (byte-identical) | Yes. |
| 4 | Door, open | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 9 | **8.11** | 8.11 | **SHIP** (byte-identical) | Yes. |
| 5 | Road, dry | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 8 | **8.00** | 8.00 | **SHIP** (layers unchanged; only the shrine moved) | Yes. |
| 6 | Road, wet (with glint) | 8 | 8 | 8 | 8 | 7 | 8 | 8 | 8 | - | 9 | **8.00** | 8.00 | **SHIP** (condition stands) | Yes, and now shown in the evidence itself. |
| 7 | Props | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | - | 8 | **8.00** | 8.00 | **SHIP** (held) | Yes. The ribbon is a red bow, no longer a drip. |
| 8 | Arrival traveller | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | **8.00** | 7.70 | **SHIP** (at the bar) | Yes. A grey pilgrim with a Honey scarf and a glimpse of blue walks to the door. |

**Everything ships with me this round.** No criterion anywhere is under 7. Four items sit at exactly 8.00 (road dry, road wet, props, traveller), so any further polish must not take anything away.

---

## 1. Inn: 7.89 → 8.11, SHIP

**What improved.**
- **Purse (my 1.1).** At 8x it is one low Tan lobe, flat-topped, sagging into a gathered Ink neck, with Oak creases running back from the neck and the mouth turned up at the right. At 1x it is a small flat leather shape with a dark mouth: it reads as empty, not as a bread roll. W5 is down to 4 px. Silhouette goes to 8.
- **Cord (my 1.3).** The hand stub is gone. The Honey cord sags across the board to a Steel cuff with a Tan loop over it, so at 1x and 2x the purse plainly belongs to the Newcomer's sleeve. That is the beat.
- **Floor (my 1.2).** Between the tables the boards are now long grain runs in two or three wood tones; the fizz is gone at 1x. Cleanliness goes to 8.

**Polish (not blocking).** The window's light patch on the floor (about x 200 to 330, y 285 to 360) was left on purpose. At 1x it reads as cold light on the boards, but at 2x its N6 blotches are cloud-shaped and do not follow the grain. If anyone touches the inn again, stretch those blotches along the board direction (3 to 10 px long, 1 to 2 px tall).

## 2a. Coin-a: 8.11, SHIP (held)

The knuckle blots are gone. The new creases are 1 px Dark oak lines; at 1x they vanish, and at 2x the hand reads cleaner than in round 5. At 3x a few of them run at odd angles and look like hairline scratches rather than creases, so cleanliness stays at 7, but nothing fell. The hand's form is intact and the tankard relief is untouched. No change to my score.

## 2b. Coin-b: 7.89 → 8.11, SHIP

**What improved.**
- **Cloaks (my 2b.1).** Each now hangs from a peg by a gathered collar, with sloped shoulders, a Dusk light down one shoulder, Umbra folds spreading to the hem and uneven hems; the right one hangs 5 px lower. At 4x they are cloaks; at 1x they are two dark garments on pegs, not bells or lampshades. Style goes to 8.
- **Stray greys (my 2b.2).** Gone from the left table; the plank tones run through. Cleanliness goes to 8.
- **Trail (my 2b.3).** The first 20 px from the coin are one unbroken Umbra band with a joined Ash glint; beyond that it breaks as before. At 1x it is a short wet smear leading from the coin, no longer a dashed thread.
- **Wainscot joints** now vary (11 to 15 px); the rail's stepped top reads as perspective.

**Polish (not blocking).** The 3 px N6 run at x 184 to 186, y 225 is a leftover from the grey sweep's box edge; replace it with the board tone under it.

## 3 and 4. Door and door-open: SHIP (confirmed)

Both byte-identical to round 5 (shipped md5 and evidence md5). Nothing to add.

## 5 and 6. Roads: SHIP (confirmed)

The road layers did not regress: the only differences in the composites are the shrine ribbon (dry) and the glint (wet). **The wet composite now includes the glint**, centred at x 494 under the far-light window (centre x 493): one warm dash under one warm point, as intended. My round 5 condition still stands for the game: the glint is on the 1.0 road layer and the light on the 0.35 far layer, so the game must keep the glint within about 8 px of the light's screen x, or fade it, while the camera moves.

## 7. Props: 8.00, SHIP (held)

The ribbon is now a Blood band with a tied bow at the front (two loops with Ember red tops and Ink holes round a Wine knot) and two short tails going out sideways, one drooping and one lifting, each with a forked end. At 6x it is a bow; at 1x it is a small red knot with two flicks. **The blood-drip read is gone at every scale**, which was my concern. The waymarks, cup and candle are untouched. No criterion fell.

Note only: the bow's 2 px tops are F3 Ember red, which section 4.3 reserves for hostile tells. At this size it does no harm, but F2 alone with a single F3 pixel per loop would be the more disciplined choice.

## 8. Arrival traveller: 7.70 → 8.00, SHIP (at the bar)

**What improved.**
- **The scarf reads (my 8.1).** The back rim is now Ash from row 19 to 31, so the Honey wrap (two W5 rows over a Tan row across neck and shoulders) and the 3 px tail stand clear of the Straw rim. At 1x and 2x the warm band between hood and cloak is the clearest mark on the figure, and it ties him to the inn's Newcomer. World fit goes to 8.
- **Proportions (my 8.2).** The hood is 10 of 34 rows and the shoulders (rows 24 to 31) are now about 3 px wider than the hood, so the widest mass is the shoulders, not the head. At 1x he reads as a cloaked traveller, not a bell. The C3 tunic strip at the front opening shows the blue under the grey. Style goes to 8.
- **Follow-through (my 8.3).** The hem sways 1 px against the stride, the tail tip swings opposite, the crown rises on the passing frame, and the swing leg now lifts clearly. No boiling between frames in the dump. Animation goes to 8.

**Still weak (polish, not blocking).**
- The tail's last two rows break the back outline at rows 30 and 31 as a short horizontal Tan nub. At 6x, and once or twice at 2x, it can read as an elbow or a satchel corner rather than the end of a scarf. If touched again, angle those two rows down and back by 1 px so the tail ends in a diagonal, not a ledge.
- The down frame keeps the crown on row 14 to hold the 34 px floor; accepted, as the log explains.

---

## Cross-cutting notes

- **All items now ship with me.** Checks are clean: palette, alpha, trio and orphans on all 29 files, door and door-open byte-identical, road layers unchanged.
- **Log accuracy.** Two counts are a few pixels off from mine (floor N5/N6, coin-b's 3 N6 on the box edge), and the props log names F2 as Wine and F1 as Maroon; per 4.1, F1 is Wine and F2 is Blood. None of this changes a score.
- **One open condition, for the game, not the art:** keep the puddle glint under the far light under parallax.
