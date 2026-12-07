# Critic B: Hedge Witch and weapon icons, round 3

Reviewer: Critic B (player-facing, pixel-art background; judges how art reads in play).
Date: 2026-12-07. Standard: `design/art/art-bible.md` (4.1 to 4.6, 5.1, 5.4, 5.5, 8.2, Appendix A),
the shipped Newcomer (`assets/art/sprites/newcomer/`) and the five existing 24x24 weapon icons.
Ship bar: overall 8.0 or better, no criterion below 6.

What I looked at: every source strip and icon PNG (own palette/alpha/bounding-box pass against the
32-colour master palette), my own 8x and 4x crops of idle, run, attack 1 and heavy beside the
Newcomer idle, and the evidence in `hedge_witch/` (contact sheet 4x, Act 1 in-game lineup 3x, Act 1
scene 1x, silhouette 1x/50%) and `icons/` (lineup 1x and 8x, new-icons 12x, cards 1x and 3x).
`sprite.json` frame timings read against the 5.5 table.

## Automated facts (my own pass)

| Asset | Palette | Alpha | Size / anchor | Notes |
|:-|:-|:-|:-|:-|
| Hedge Witch, 15 strips | 0 off-palette, master only, 19 to 21 colours | binary | 128 x 80 cells, anchor (64, 79); body about 47 to 48 px, hood tip to feet | Timings match 5.5 exactly for all 15 animations (cast 80/120/150, death last frame 400) |
| Chain flail | 0 off-palette, 8 colours | binary | 24 x 24 | No N8 pixel |
| Rapier | 0 off-palette, 8 colours | binary | 24 x 24 | N8 tip, W6 guard |
| Butcher's cleaver | 0 off-palette, 8 colours | binary | 24 x 24 | No N8 pixel |

## 1. Hedge Witch

| # | Criterion | Score | Note |
|:-|:-|:-:|:-|
| 1 | Palette discipline | 8.5 | Master palette only, ramps in order, Straw W6 player rim, lantern F5/F6 as emissive. Arcane A1 to A3 dress ties to the Wits stat colour, which is good meaning. Lichen L3 is the healing/success semantic and here works as the cloak highlight on a lot of pixels; it costs a little semantic clarity. |
| 2 | Silhouette and readability | 9 | The best silhouette of the player set: curled hood point, long staff, hanging lantern. Unmistakable at 1x and at 50%, and nothing like the Newcomer's. The attack and roll poses read from the shape alone. |
| 3 | Scale, grid and technical fit | 9 | Body height matches the Newcomer, same cell and anchor, feet on the bottom row in every frame, binary alpha, naming correct. |
| 4 | Outline and line quality | 8.5 | Clean Ink outline, no doubled corners. The long 1 px staff keeps steady stair steps across diagonals. Selective interior lines on the cloak are tidy. |
| 5 | Pixel cleanliness | 8.5 | No orphans or AI artefacts. The satchel is a dark W1/W2 lump at 1x and does not read as a satchel. The A3 highlight on the dress is a thin streak, not a cluster. |
| 6 | Light, form and material | 8.5 | Top key light holds, full rim, and cloth, wood, skin and lantern metal read as different materials. The dress is flat apart from that one streak. |
| 7 | Value hierarchy in context | 8 | The lantern is the first thing the eye finds, which is right for the player. The purple dress is mid-dark and leans on the rim against Act 1's dark arches. The moss-green cloak shares a hue family with Act 1 mould and the Mould Caster beside her in the scene. She still separates because of the Straw rim and the lantern, but she is no longer the "only Steel-and-Honey figure" that 5.3 relies on. |
| 8 | Style and set consistency | 8.5 | Same proportions, outline weight and detail level as the Newcomer, and a little more finished. Clearly the same game. |
| 9 | Animation | 8 | Counts and timings are exact. Each melee swing has one smear frame, and the heavy has a Candle flash on frame 3 and ground sparks on impact. The cloak trails on run and dash. Weight is the soft spot: the staff is a 1 to 2 px line, and the torso barely changes between anticipation and strike on attacks 1 and 2, so hits read as quick flicks rather than heavy blows. The lantern hangs rigid in idle and run, with no swing or lag, which is a missed follow-through. |
| 10 | Originality and world fit | 8 | The lantern staff and herb satchel fit a tavern-and-cellar world and carry the warm light the bible gives the player. A green pointed hood is a very familiar fantasy archetype, but the curl and the lantern make her this game's own. Worth unlocking: yes. |
| | **Overall (mean of 10)** | **8.45** | **Ships.** No criterion below 8. |

Remaining fixes (none block the ship; ranked by in-play value):
1. Let the lantern swing: lag it 1 frame on run, attack recovery and land (1 to 2 px of travel). It is the cheapest way to add weight and appeal.
2. Push the attack 1 and 2 anticipation frames: drop the shoulder or twist the torso 2 to 3 px back (5.4 asks for 2 to 4 px of exaggeration), so the strike lands with weight.
3. Give the satchel one W4/W5 flap highlight or a strap line so it reads as a bag at 1x.
4. Replace some L3 cloak highlight with L2 plus W6 rim, so Lichen stays mainly a heal colour. Optionally add one more A3 cluster (2 px or more) on the dress fold to give it volume.
5. Playtest note: check her against Act 1 mould enemies in a crowded room. If she blends, the runtime warm light should do the separating, not a repaint.

## 2. Weapon icons (24 x 24, still: overall is the mean of nine)

| # | Criterion | Chain flail | Rapier | Butcher's cleaver |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 8 | 8.5 | 8 |
| 2 | Silhouette and readability | 8.5 | 7 | 9 |
| 3 | Scale, grid and technical fit | 9 | 9 | 9 |
| 4 | Outline and line quality | 8 | 8 | 8.5 |
| 5 | Pixel cleanliness | 7.5 | 8 | 8.5 |
| 6 | Light, form and material | 7.5 | 7.5 | 7.5 |
| 7 | Value hierarchy in context | 8 | 7 | 8.5 |
| 8 | Style and set consistency | 8 | 8 | 8 |
| 9 | Animation | n/a | n/a | n/a |
| 10 | Originality and world fit | 8 | 8 | 8.5 |
| | **Overall** | **8.06** | **7.83** | **8.39** |
| | **Verdict** | Ships (marginal) | **Does not ship** | Ships |

**Chain flail: 8.06, ships.** The spiked ball is unmistakable at 1x on every background and card.
At 1x the chain links are hollow grey loops that turn into a noisy cluster, and the ball is a flat
mid grey with no top highlight, unlike the shortsword and spear, which carry an N8 glint.
Fixes: give the ball a 2 px N7/N8 highlight at the top left with an N5 underside. Simplify the
chain to 2 or 3 solid links in alternating N6/N5 instead of open rings.

**Rapier: 7.83, does not ship.** In the 8x and 12x views it is a well-drawn rapier, but at 1x it
fails the "recognisable at 1x" test. The 1 px blade almost disappears on the Straw card
(N6/N7 on W6). The swept hilt is thin W4/W5 lines that read as a tangle or a hook. The grey pommel
is the heaviest mass in the icon, so the eye goes to the wrong end. In the 1x lineup it sits too
close to the spear, another long thin diagonal.
Fixes, in order:
1. Make the hilt the identifier. Use a solid 2 px W5/W6 knuckle bow and a clear cross-quillon, so the swept hilt reads as one shape at 1x.
2. Shrink the pommel to 2 x 2 and darken it to N5, so it stops leading the eye.
3. Add a 2 px-wide ricasso or forte for the first 4 to 5 px of blade above the guard, tapering to 1 px. Keep the N8 tip glint, and give the blade an N5 shadow side so it holds value on the Straw card.

**Butcher's cleaver: 8.39, ships.** It is the clearest of the three: the rectangular blade with its
hanging hole says "cleaver" at 1x, and it suits the tavern-kitchen world. Its weakness is form.
The blade is a large flat N6 field with only an N7 edge line and almost no N5 spine shadow, so it
reads as a sheet rather than heavy steel.
Fixes: add an N5 band along the spine (top-left edge) and one N8 glint on the cutting edge. Keep
the hole. Optional: add one W2 rivet pair on the wooden grip.

**Set note (not scored against these three):** the shipped warhammer icon reads as a hatchet, with
a flat grey block on a stick. At 1x it and the cleaver are the two "grey block on a diagonal handle"
icons. The cleaver's hole separates them, but whoever owns the warhammer should know that the set
now has two close silhouettes.

## Summary

| Asset | Overall | Lowest criterion | Ship |
|:-|:-:|:-|:-|
| Hedge Witch | 8.45 | 8 (value in context, animation, originality) | Yes |
| Chain flail | 8.06 | 7.5 (cleanliness, light) | Yes, marginal |
| Rapier | 7.83 | 7 (silhouette, value in context) | No |
| Butcher's cleaver | 8.39 | 7.5 (light and form) | Yes |
