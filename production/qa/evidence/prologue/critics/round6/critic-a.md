# Prologue art, round 6: critic A

Scored against `design/art/art-bible.md` Appendix A (with the section 2 prologue rows and 4.1 to 4.6), with the same standing decisions as rounds 3 to 5. Ship rule: overall 8.0 or better, no criterion below 6. This round re-scores only what had not shipped with me (inn, coin-a, props, arrival traveller), re-checks coin-b after critic B's fixes, and confirms that the round 5 ships did not regress. Coordinates are 1x pixels in the shipped file unless marked otherwise.

**Method.** Every image judged at 1x first, then my own nearest-neighbour crops at 3x to 10x (inn purse, floor and scarf; coin-a hand and trail; coin-b wall and trail, round 5 against round 6; shrine sprite and its place in the road composite; traveller strip). Claims re-measured with PIL and `tools/check.py`. Scratch crops in `/tmp/ca6/` (not retained).

## Summary

| # | Item | R5 | P | S | T | O | C | L | V | St | An | Or | R6 overall | Lowest | Verdict | Beat lands? |
|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|:-|
| 1 | inn | 7.9 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** | Yes: the purse is now one slack, creased pouch with its mouth open to camera and the cord running to the Newcomer's own cuff. |
| 2a | coin-a | 7.8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** | Yes: the knuckle blots are gone; the hand pushes the tankard coin with no holes or bruises. |
| 2b | coin-b | 8.0 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** (holds) | Yes, and slightly cleaner: no stray greys, cloaks now hang from collars. |
| 3 | door (closed) | 8.0 | | | | | | | | | | | **8.0** | 7 | **SHIP** (confirmed) | Byte-identical. |
| 4 | door-open | 8.1 | | | | | | | | | | | **8.1** | 8 | **SHIP** (confirmed) | Byte-identical. |
| 5 | road (dry composite) | 8.0 | | | | | | | | | | | **8.0** | 8 | **SHIP** (confirmed) | Only the shrine ribbon changed (see props). |
| 6 | road-wet (composite) | 8.0 | | | | | | | | | | | **8.0** | 8 | **SHIP** (confirmed, condition met in the evidence) | The glint is now in the composite, exactly where specified. |
| 7 | props | 7.9 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | n/a | 8 | **8.0** | 8 | **SHIP** | Yes: the blood read is gone at every scale. The bow has a new, milder zoom-only read (see 7). |
| 8 | arrival traveller | 7.7 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | 8 | **8.0** | 8 | **SHIP** | Yes: a small hooded figure with a Honey scarf across the shoulders and a hint of Steel tunic, walking to the lit door. |

Key: P palette, S silhouette, T technical, O outline, C cleanliness, L light, V value, St style, An animation, Or originality.

**All nine items now ship with me; nothing is below 7 and only the closed door carries a 7 (originality, unchanged since round 4).** Every top fix I asked for in round 5 landed. Four items sit exactly on the bar, so the optional notes below are worth a later polish pass, but none is a blocker.

## Regression checks (measured)

| Check | Result |
|:-|:-|
| door, door-open | **Identical.** Shipped md5 `6914ba01...` (door) and `ee9b6b53...` (door-open); round 5 and round 6 evidence `_1x.png` files identical too. |
| road (dry) composite | **Only the ribbon changed.** 67 px differ from round 5, bbox x 170 to 188, y 283 to 293, inside the shrine (placed at x 160). Every road layer, grass, cart, tree, signpost and waymark passes check.py as before. |
| road-wet composite | **Only the glint added.** 260 px differ from round 5, bbox x 474 to 514, y 313 to 321: the 40 x 8 glint with its bottom row on y 320, as specified. `tools/composite.py` now places it (line 42). My round 5 condition is met in the evidence; it still needs a retained in-game screenshot once the scene is wired. |
| coin-b against round 5 | 3,528 px differ, bbox x 11 to 274, y 16 to 237 (cloaks, wainscot, strays, trail start). Greys in x 0 to 200, y 115 to 225: N5 0, N6 0 (only Ink, Char, Dark oak, Oak, a little Shadow and Umbra seam). |
| Palette, alpha | All 28 shipped files: alpha binary, 0 off-palette, no trio, 0 orphans, at most one accent ramp (check.py). |
| Inn purse box (x 372 to 397, y 264 to 275) | **Holds** exactly: W3 122, N1 83, W4 57, W2 28, W1 18, W5 4. |
| Traveller heights | **Holds**: 34, 34, 35, 34 (tops 14, 14, 13, 14), bottom row 47. W5 25 per frame; C3 8 per frame plus C4 lights. |

---

## 1. inn: SHIP (8.0)

The purse is no longer a bread roll. At 8x it is one low, sagging Tan lobe with three Oak crease steps, a gathered Ink neck and a dark open mouth with a Honey lip; at 1x it is a small flat pouch with a dark mouth, which is enough. The cord now runs to a Steel cuff at the table edge, so it belongs to the Newcomer (outline 7 to 8). The mid floor (x 150 to 330, y 250 to 300) now reads as worn boards in long runs; the grey below y 285 is the window's light patch and reads as light, not static.

Optional: the scarf tail (my round 5 item 1.3) is unchanged: four straight full-length stripes ending in a fringe. Stopping two troughs short and tapering the last 20 px would make it hang as cloth.

## 2a. coin-a: SHIP (8.0)

The knuckle blots are now thin 1 px Dark oak lines with small Honey lips; at 1x and 2x nothing reads as a hole or bruise (outline and cleanliness 7 to 8). The trail glints are joined.

Optional: the back of the hand is still a broad W4 plane with little W5 (round 5 item 2a.2, not in this round's brief). A 1 to 2 px Honey run along the knuckle ridge and the index finger would make it read as lit from above. The trail in coin-a remains thin in the hand's shadow; acceptable for a two-frame insert.

## 2b. coin-b: SHIP (8.0), holds

Critic B's fixes did not cost anything. The cloaks now hang from collars with a hood point and uneven hems; at 1x they read as two hooded cloaks on pegs, a touch narrow and bottle-shaped but no worse than round 5's cones. The stray grey flecks above the coin are gone, and the trail is a continuous dark smear for its first 20 px. The die face has a dark lower edge and reads as a raised pip.

## 3 to 6. door, door-open, road, road-wet: SHIP, confirmed

See regression checks. Scores carried from round 5.

## 7. props: SHIP (8.0)

The red tails no longer run down the stone, so the altar and blood read is gone at 1x, at 4x and in the composite (originality 7 to 8). The band stays as Wine over Maroon and now carries a knot with two short, forked tails.

Optional, and the one thing I would change next: at 4x and above, the bow's two loops with their 1 x 2 Ink holes side by side and Scarlet tops above them read as a little red face, almost a crab with eyes and legs. At 1x it is only a small red knot, so it does not block. Fill the Ink holes with Maroon F1 (or make each 1 x 1) and it is plain cloth. The dice cup (7.2) and the 7-stone ladder (7.3) are unchanged; both were already inside the 8s and remain the next polish targets.

## 8. arrival traveller: SHIP (8.0)

All three round 5 fixes landed. The Honey scarf is back as a shape: a 3-row band across neck and shoulder and a 3 px tail down the back, the clearest warm cloth on the figure at 1x and in the arrival composite, so he is the Newcomer again (style and originality 7 to 8). The Steel strip down the cloak opening reads as a tunic, not a badge. The walk now has a 1 px hem sway, a hood bob on the passing frame, a higher swing foot and the tail swinging against the step, so he walks rather than slides (animation 7 to 8).

Optional: at 6x the band sits so evenly across the shoulders that it can read as a yoke; one row of sag at its front end, where it crosses under the cowl, would make it a wrapped scarf.

---

## AI and procedural artefacts noted

- None new at play size. No legible text, watermark or signature anywhere.
- Shrine bow: a face or crab read at 4x and above (see 7). Not an artefact of generation, but the same class of accidental figure the Λ was.

## Process note

The road-wet composite now places the glint; my round 5 process note is closed. A retained screenshot from the running game is still needed before the prologue stories close (coding standards, "a parse check is not a run").
