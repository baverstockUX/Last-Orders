# Icon critique, round 8 (senior art critic)

Date: 2026-12-08. Scored against `design/art/art-bible.md` 4.1 (palette), 4.3 (semantic colours), 7 (HUD
visuals, icons, the d20) and Appendix A. 8 means shippable. Earlier rounds: `icons-round1.md` to
`icons-round7.md`.

## Method

- Looked at the 1x and 4x contact sheets, `before_after_round7_round8_4x.png`, the relic, emblem and wager
  close-ups, the HUD relic slot close-up, every changed `items/` crop (enlarged a further 3x, so 12x),
  the 1280 x 720 stakes panel, the stakes list glyph close-up (4x), the four stakes detail crops and the
  Fumbler HUD badge at real size and at 4x, in `production/qa/evidence/scorecard/round8/icons/`.
- **Verified the change list myself.** A pixel diff of the round 7 and round 8 1x contact sheets (397
  pixels, 15 clusters) lands only inside: Loose Cobble (24 and 16), Quake Gauntlet (24 and 16), the
  Fumbler emblem (`boot`, 16 and 12) and four wager glyphs (Champion Escort, Cold Hearths, Lean Purses,
  The House's Cut). Seven items, ten sprites, as `changed_items.txt` says. Nothing else moved; every
  other item keeps its round 7 score.
- Mapped every pixel of every changed sprite to its 4.1 palette ID with PIL, and read the wager glyph
  source grids in `src/meta/stakes/stakes_icons.gd`. All changed pixels are on palette, binary alpha.
  `relic_icons_check.txt`: all 12 relics at both sizes still pass (0 off-palette, 0 partial alpha, 0
  non-Ink edges, at most 8 colours).
- Scored the changed items fresh, from the pictures, before rereading the fixer's notes.

## Scores

Criteria: R = readability at size, S = silhouette, P = palette and colour meaning, C = consistency with the
approved set, Ch = charm. Overall is the mean of the five. Changed this round: marked *.

| Item | R | S | P | C | Ch | Overall | Round 7 |
|:-|:-:|:-:|:-:|:-:|:-:|:-:|:-:|
| Apprentice's Slip | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Berserker's Knot | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Blood-Ink Quill | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Brawler's Tankard | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Counting Board | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Gilded Tooth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Hollow Hourglass | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Iron Kettle Helm | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Loose Cobble * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Moneylender's Scale | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Quake Gauntlet * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Warden's Buckler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Gambler | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bruiser | 8 | 8 | 9 | 8 | 7 | **8.0** | 8.0 |
| Emblem: The Spellwright | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Fumbler * | 7 | 8 | 9 | 8 | 7 | 7.8 | 7.4 |
| Emblem: The Purse | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Emblem: The Bulwark | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD build badge | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Set-rule card | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Tier-up flourish | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Mara's Bar Towel | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Brenna's Whetstone | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Ysolde's Bone Die | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Pip's Bent Lockpick | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Tobin's Tuning Fork | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Keepsake: Hal's Cinder Mitt | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Bond pips | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Travel light | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| HUD keepsake locket | 9 | 8 | 8 | 9 | 8 | **8.4** | 8.4 |
| Wager: Champions | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Boss Forms | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Champion Escort * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |
| Wager: Thick Hides | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Dear Merchants | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Cold Hearths * | 7 | 7 | 8 | 8 | 8 | 7.6 | 7.6 |
| Wager: Thin Broth | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: Lean Purses * | 7 | 7 | 8 | 8 | 6 | 7.2 | 7.8 |
| Wager: Ill Omen | 8 | 8 | 8 | 8 | 8 | **8.0** | 8.0 |
| Wager: The House's Cut * | 8 | 8 | 8 | 8 | 8 | **8.0** | 7.8 |

**37 of 40 items score 8 or above (round 7: 33). Mean 7.99 (round 7: 7.97).**

| Group | Items | Mean | At 8+ |
|:-|:-:|:-:|:-:|
| Relics | 12 | 8.00 | 12 |
| Build emblems | 6 | 7.97 | 5 |
| HUD badge, set-rule card, flourish | 3 | 8.13 | 3 |
| Keepsakes, pips, Travel light, locket | 9 | 8.04 | 9 |
| Wager glyphs | 10 | 7.88 | 8 |

No criterion is below 6. One criterion sits at 6 (Lean Purses charm), so the set as a whole does not yet
meet the ship rule's spirit for that glyph.

## Overall

Four clean finishes, one partial, one standstill and one regression.

- **Loose Cobble ships.** The eye pixel is gone; the crack is a 2 px N4 diagonal at the dome's right
  shoulder ((13,9), (14,10) at 16 px), and the coin is a 3 x 2 F5 disc with an F6 glint tucked under the
  stone's bottom edge, its top row replacing the outline. At 1x and in the HUD relic slot it reads as a
  mossy cobble with a coin under it. The pigeon is gone.
- **Quake Gauntlet ships.** The 16 px cuff is one band (N7 over N5); the fingers are three lobes with Ink
  between them only 2 px tall and rounded Ink ends; at 1x it is an armoured fist, no longer a visor. The
  24 px fingertips are now 2 px wide with staggered lengths, which gives the fist weight.
- **Champion Escort ships.** Each shield is 3 px of fill inside its own Ink (columns 0 and 4, 7 and 11 of
  the 12 px grid), with a 1 px point at row 10. On the oak row and on Soot it reads as a banner with two
  guards. Minor: the glyph uses 9 colours with Ink (F1, F2, F3, F5, F6, N5, N6, N7, N1); the 8-colour cap
  in section 7 is written for 16 px HUD icons, so I do not mark it down, but the single F3 pixel at
  (2,1) could be F2 to bring it to 8.
- **The House's Cut ships.** Ink on the outer curve at columns 0 and 11, Honey rim, 2 px Gold: it now
  sits on the oak row like its siblings. Minor, not blocking: the Dark oak handle above the gap is short
  and sits where a stalk would, so at 1x it can read as a halved orange. A handle 1 px longer to the
  upper right would settle it.
- **The Fumbler is better (7.4 to 7.8) but not there.** The 16 px is now a proper point-up hexagon with
  an N7 left facet, an N6 central face, an N5 right facet and N5/N4 lower facets, and the Soot "1" is
  visible at 4x. Three faults remain: the crack runs under the numeral's foot, not through it (the bible
  wants the crack "across the face and through the numeral"); the numeral is 4 px tall, not the 5 asked
  for; and the 12 px is a grey disc with one straight 45 degree Ink line, which reads as a pill or a
  "no entry" sign. In the HUD badge at real size it reads as a grey stone marked "1/". The in-game GLANCE
  die beside it in `fumbler_hud_badge.png` shows what it should echo.
- **Cold Hearths: done to the letter, same score.** The mouth is Ink and Soot, the log lies on the
  hearth stone, the ash is two separate Frost pixels and the opening's top corners are rounded. But the
  outer shape is still a flush rectangle (the Bone mantel is exactly as wide as the Ash columns) with a
  thin grey 2 px diagonal rising from its top-right corner. That is a television with an antenna, and at
  real size in the stakes list it is the first thing I saw. The glass is gone; the set is not.
- **Lean Purses went down (7.8 to 7.2).** The fixes were applied as written and made two new misreads.
  The outline added round the ruffle leaves two symmetric Ink pixels on Tan at row 1 (grid (3,1) and
  (6,1)), with the Honey tie ends beside them: a pair of eyes with ears, over a Honey "beak" band. And
  the full-width Dark oak fold line plus the 1 px pinch below it cut the body into stacked tiers, so the
  silhouette is a tiered brown cone. At 4x on Soot it is an owl; at 1x it is a brown bell or pile. The
  emptiness the fixes were after does not read either.

## Fixes (every item under 8)

Coordinates: emblems in the `items/` crop grid (the 4x crop divided by 4, 0-based from top-left); wager
glyphs in the 12 x 12 source grid of `StakesIcons.ICONS` (column, row), before the outline is added.

### Emblems

**The Fumbler (7.8).**
- 16 px: shift the 5 px crack 1 px left so it runs (12,8), (11,9), (10,10), (9,11), (8,12); its (10,10)
  pixel then lands on the numeral's foot, which is the single pixel of overlap. Extend it 1 px at each
  end, (13,7) and (7,13), so it runs from the upper-right facet to the lower-left facet.
- 16 px: make the numeral 5 px tall: Soot at (10,6) as well as (10,7) to (10,9), flag at (9,7). Keep
  it on N6 only.
- 12 px: replace the straight slash (10,6) to (6,10) with a jagged 4 px crack that stops inside the face:
  (9,5), (9,6), (8,7), (8,8). Then give it three tones so it reads as faceted, not a pill: columns 10 and
  11, rows 6 to 10, N5 (the right facet); keep the N7 line on the upper left; N6 for the rest.
- Recheck the HUD badge afterwards at real size: it should read as a cracked die, not a stone or "1/".

### Wager glyphs

**Cold Hearths (7.6).** Make it a fireplace, not a box with an antenna.
- Delete the smoke wisp: (10,0), (9,1), (10,2). A cold hearth has no smoke; if you want a cue for cold,
  put one more C5 ash pixel on the hearth stone instead.
- Narrow the stone columns and the opening by 1 px on each side (columns 2 to 9 from row 4 down) and keep
  the Bone mantel at columns 1 to 10, so it overhangs by 1 px each side with Ink under its ends. A shelf
  that sticks out is the mark of a mantelpiece; a flush top is a bezel.
- Break the Ash columns with one N4 mortar pixel each, at (2,6) and (9,8) (staggered, never a pair), so
  they read as stone, not a plastic frame.
- Keep the hearth stone (row 10) full width, columns 1 to 10, so the base also steps out past the
  columns.

**Lean Purses (7.2).** Remove the face and the tiers.
- Ruffle: fill it solid, with no gaps for the outline to fall into. Row 0 `....edc.....`, row 1
  `...eddcc....`. One tie end only, up and right, as a single W5 pixel at (8,1); never two.
- Cord: row 2 `...eeee.....` stays.
- Body: drop the full-width W2 fold line (row 5) and the pinch (row 6). Draw one slack bag, widest low:
  row 3 `...eddc.....`, row 4 `..eddddc....`, row 5 `.edddddc....`, row 6 `.eddddddc...`, row 7
  `.eddddbdc...`, row 8 `.dccccccc...`. The single `b` pixel at (6,7) is a crease, not a line.
- Emptiness: keep the falling coin (9 to 10, 9 to 10) as it is; it carries "lean" on its own. A bag
  that is short and wide at the base looks sagged; it does not need folds.

## Ships this round

- Relics: all twelve (Loose Cobble and Quake Gauntlet new).
- Emblems: the Gambler, the Bruiser, the Spellwright, the Purse, the Bulwark.
- HUD: the build badge, the set-rule card, the tier-up flourish.
- Keepsakes: all six, the bond pips, Travel light, the HUD keepsake locket.
- Wagers: Champions, Boss Forms, Champion Escort (new), Thick Hides, Dear Merchants, Thin Broth, Ill
  Omen, The House's Cut (new).

Minor notes still open (not blocking): the Whetstone saddle streak, the Spellwright 2 px page line, the
Tankard drip, the second flourish frame, the set-rule time-out capture, the Ill Omen drip, the Escort F3
pixel (9 colours), the House's Cut handle reading as a stalk.

## Top fixes, in priority order

1. **Lean Purses**: remove the two Ink "eyes" in the ruffle and the tiered fold; one slack bag.
2. **Cold Hearths**: delete the smoke wisp and let the mantel overhang the columns (undo the TV).
3. **The Fumbler**: crack through the numeral, 5 px numeral, a jagged crack and a right facet at 12 px.
