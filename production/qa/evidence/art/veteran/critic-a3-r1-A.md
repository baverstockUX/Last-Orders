# Critic A, round 1: chip_golem, loan_shark, rat_king

Critic A (art direction). Scored against `design/art/art-bible.md` sections 3, 4, 5 and Appendix A, the roles in `veterans-and-classes.md` rule 1 and `enemies.md`, and the shipped siblings `debt_collector`, `croupiers_champion` (Act 3) and `cellar_warden` (Act 1 boss). I did not read check.md, the self-reviews or other critics' files. Measuring scripts are in `/tmp/critic_a3/`.

## Scores

| # | Criterion | chip_golem | loan_shark | rat_king |
|:-|:-|:-:|:-:|:-:|
| 1 | Palette discipline | 6.5 | 6 | 7 |
| 2 | Silhouette and readability | 7 | 7.5 | 8 |
| 3 | Scale, grid and technical fit | 7 | 7 | 7.5 |
| 4 | Outline and line quality | 7.5 | 7.5 | 7 |
| 5 | Pixel cleanliness | 6 | 6.5 | 7 |
| 6 | Light, form and material | 6.5 | 6 | 7 |
| 7 | Value hierarchy in context | 6.5 | 7.5 | 7 |
| 8 | Style and set consistency | 6 | 6.5 | 7.5 |
| 9 | Animation | 7.5 | 6.5 | 7 |
| 10 | Originality and world fit | 7.5 | 7 | 6.5 |
| | **Overall (mean)** | **6.8** | **6.8** | **7.2** |
| | Ship (8.0, no criterion below 6) | No | No | No |

None of the three ships this round. None has a criterion below 6, so they all go back for clean-up, not a redesign.

## What I measured

| Check | chip_golem | loan_shark | rat_king |
|:-|:-|:-|:-|
| Off-palette pixels | 0 | 0 | 0 |
| Alpha values | 0 and 255 only | 0 and 255 only | 0 and 255 only |
| Groups used | N, W, F + accent V | N, W, F, C, L + accent V | N, W, F + accent M |
| Cell, anchor | 128 x 80, (64, 79) | 128 x 80, (64, 79) | 320 x 224, (160, 223) |
| Standing height (idle) | 58 to 59 px | 56 to 57 px | 126 to 129 px (spec 128) |
| Outer edge in Ink N1 | 99 to 100% | 100% | 95 to 96% (whiskers are Pewter, no outline) |
| Isolated pixels (no same-colour 4-neighbour), share of opaque pixels | 5 to 10% | 4.5 to 6.5% | 2.8 to 3.3% |
| Same measure on siblings | debt_collector 3 to 6% | debt_collector 3 to 6% | croupiers_champion 2.6 to 3.4%, cellar_warden about 1% |
| Rim colour (first non-Ink pixel from the top) | V6, correct | V6, correct | M6, 2 px on 103 of 112 head and shoulder columns, correct |
| Frame counts and ms | match the enemy baseline exactly | match, but death f5 and f6 are identical (0 px differ) and f3 to f4 differ by 142 px | match the boss baseline exactly |
| Tell | 2 Candle frames, then held pose, 560 ms, F3 glint present | same, 560 ms, F3 glint on the hook | same, 620 ms |

Two notes on scale. (a) The 5.1 table has no row for these two Act 3 normals. They stand 57 to 59 px, above the grunt band (40 to 52) and below elites (64 to 80), and they use a 128 x 80 cell where the table gives 96 x 80 for grunts. The body boxes in `enemies.json` ([44, 60] and [34, 56]) match the art, and the attack reach needs the wider cell, so I am not failing it. The bible needs a row added, though, and I capped criterion 3 at 7 until it has one. (b) The Rat King's pending sheet is P2 only (dismounted). `enemies.md` puts P1 on a throne, so a throne state (or a throne prop that the P1 anims sit on) is still owed before this boss is complete. `enemies.json` still points `rat_king` at the procedural fallback.

---

## chip_golem "Chip Stack" (6.8)

The concept is right for the Vault. The notched chip edges are a good, readable casino detail, and the death that collapses into a pile with the head on top tells a small story. The problems are noise and temperature: it reads as a hot red-and-grey striped mass, the loudest object in the room, louder than the elite beside it.

Fixes to reach 8, in priority order:

1. **Fix the Spark/Gold semantics on the fists (crit. 1, 7).** 1463 px of Spark F6 and 475 px of Gold F5 sit in the fist stacks and the foot caps. F5 and F6 are the crit and elite-rim colours (4.3), and on a normal enemy they read as "elite" or "crit". Recolour the fist and foot chips to the Velvet ramp (V3 to V5) with Bone N7 notches. Keep one F5 chip at most, as a single "high-value chip" accent on the head.
2. **Cool the body: Velvet carries the mass, Ember carries the accents (crit. 1, 8).** At the moment the Ember ramp (F1, F2, F4: about 18 000 px) outweighs Velvet (about 8 500 px). Act 3 is "gold key, cold velvet shadows". Swap the red chip rows to V2/V3/V4, keep the Pewter rows, and drop F4 Flame to the chip top-lights on the leading arm only. That puts the golem in the same colour family as the Debt Collector and the Champion.
3. **Kill the banding and cut the stripe frequency (crit. 5, 6, 8).** Every chip row alternates colour, and the fists use 1 px diagonal stripes of F2/F4/F5/F6, which is banding by the 8.2 definition. Merge chips into stacks of 2 or 3 same-coloured chips with a single N1/V1 seam between stacks: 5 or 6 bands on the torso instead of 10. Fists become two 3 px chip faces each, not 7 thin lines. This alone should halve the isolated-pixel count (target under 4%, matching the Debt Collector).
4. **Give the torso a form shadow (crit. 6).** Each chip is lit as a capsule, but the body as a whole has no volume. Darken the lowest 2 chip rows of the torso and the inner (rear) arm by one ramp step. Put the darkest chips under the head, where the "chin" would be. Keep the V6 rim on the top and outer edges only. There are 15 px of underside rim on the idle frame now; remove them.
5. **Silhouette (crit. 2).** At 50% it is a generic gorilla golem. Tilt the stacks: offset each torso chip 1 px alternately left and right on the outer edges, so the silhouette has the wobbly stepped edge of a chip stack rather than a smooth slab. Give the head stack a 2 px lean towards the player.
6. **Animation (crit. 9).** Idle f0 to f1 changes 233 px and f1 to f2 changes 1856 px: a two-pose toggle, not breathing. Make the chips settle in sequence, top stack first, then torso, then fists, 1 px each across the 4 frames. The attack smear is V5/V6 pink while the Loan Shark's is Candle. Pick one smear colour for Act 3 normals (Candle N8 with a V6 edge) and use it on both.
7. **Cleanliness (crit. 5).** Debris chips in attack f2/f3 and death f3/f4 are 1 x 2 and 2 x 1 specks. Make every flying chip at least 2 x 3 with an Ink outline, or drop it.

## loan_shark "Loan Shark" (6.8)

The silhouette is strong: shark head, dorsal fin, hook in the forward hand, ledger tucked behind. The tell is textbook (two Candle frames, hook raised, F3 glint on the hook). It loses its points on colour meaning, materials and stiff motion.

Fixes to reach 8, in priority order:

1. **Re-suit him in the Act 3 language (crit. 1, 8).** The suit is the Moss ramp, with 1650 px of Lichen L3, which the bible reserves for healing, success ticks and poison (4.3). On a hostile in the Vault, a green figure says "poison" or "friendly". Recolour the suit to the Velvet ramp (V2 to V5), or to Umbra/Dusk pinstripe with V4 lapels, so it sits in the same tailoring family as the Debt Collector and the Champion. If design wants green kept as a money pun, use the darkest Moss (L1, L2) only, with no L3, and say so in the spec.
2. **Cut the materials to 4 and flatten the mottling (crit. 5, 6).** I count suit, shark skin, ledger, hook, shirt, tie and shoes, against a cap of 4 (5.4). Make the shirt and teeth one Bone material, make the shoes and hook one Ash/Pewter iron material, and keep the tie at 2 px of F2. The suit shading is camouflage-like blotches of L1/L2/L3 that look like quantiser residue. Repaint it as 3 tones plus a highlight: light on the shoulder tops and the top of the forearm, mid on the chest, darkest under the arm and on the rear leg. The current lit patch on the back hip contradicts the top key.
3. **Bring the walk and idle to life (crit. 9).** Idle f0 and f1 are almost identical (162 px differ), and in the move cycle the torso and head do not move while the legs shuffle (bbox stays at x41 to 95 in every frame). Add a 1 px head and torso bob on the passing frames (2 and 5), a 1 px fin lag, and let the hook swing 1 to 2 px against the step. Death f5 and f6 are pixel-identical and f3 to f4 is near-identical. Use those two frames for a settle: the fin tips over and the hook drops out of the hand.
4. **Use the ledger (crit. 10, 9).** The move is called `ledger_jab`, but the attack strip is a hook slash and the ledger never moves. If the shared attack strip must serve both moves, make frame 2 a forward jab with the ledger corner (spine first, 3 px lunge) and keep the hook for the windup glint, so each prop has a job. As drawn, the ledger is set dressing on his back.
5. **Teeth and eye (crit. 2, 5).** The teeth are a row of single Candle pixels on Ink. Group them into 2 px teeth with 1 px gaps so they survive 1x. Make the F3 eye 2 px (1 x 2), as on the other Act 3 normals.
6. **Technical (crit. 3).** Same canvas note as the Chip Stack. Remove the duplicate death frame, or retime f6 to absorb it.

## rat_king (Act 1 boss, P2 dismounted, pending) (7.2)

This is the closest of the three. The scale is exactly right (128 px), the boss rim is the correct 2 px M6, and it sits beside the Cellar Warden with the same large-cluster rendering. The crown topple in death is a nice beat. It falls short on material rendering in the cape and feet, on the missing Plague Cough read, and on a generic storybook design.

Fixes to reach 8, in priority order:

1. **Render the cape as cloth, not a hole (crit. 6, 7).** The lower half of the cape is a flat Soot N2 block (about 42 000 px of N2 across the sheet). Against the dark cellar arches it reads as a void. Run the cape F1 to F2 to F3 top to bottom of the folds: 3 or 4 long vertical fold highlights in F2 from the ermine down, F1 in the fold troughs, and N2 only in the last 4 to 6 px above the hem. The current diagonal stair runs on the back edge should step in consistent 3-2-1 runs.
2. **Feet and hands should be rat, not wood (crit. 6, 10).** The hind feet are Tan/Honey planks with Bone tips and read as clogs. Draw splayed toes (3 toes of 2 px each in W4/W5 with an N1 gap) and put a pink-tan heel pad under the ankle. Give the sceptre hand 2 px knuckles. Fix the white bar along the mouth line: at 1x it reads as a cigarette. Make it the incisors: 2 x 3 px of W5/N7 at the snout tip, and close the lip line in N4.
3. **Give him one story detail, and a Plague Cough read (crit. 10, 9).** As drawn he is a generic fairy-tale crowned rat. Tie him to the cellars and to the folklore: a crown cut from a bottle cap or a pewter tankard rim, a cork or bung-mallet sceptre, and two or three smaller rat tails knotted into his own near the root (the true "rat king"). For the Plague Cough tell in `enemies.md` (cheeks swell, green glow), either add a 2-frame cheek-swell overlay using M4/M5 as emissive, or note in the spec that the cough tell is VFX-only, so a critic does not expect it in the sheet.
4. **Outline the whiskers or shorten them (crit. 4).** 34 px of Pewter whisker sit outside the Ink outline on every frame. That is the 4 to 5% of the edge that misses the rule. Either keep 2 whiskers of 4 px with an Ink pixel at the root, or accept them as a documented exception like hair.
5. **Use the Act 1 accent beyond the rim (crit. 1).** Only 360 px of M5 are used besides the M6 rim. Put M3/M4 mould staining on the cape hem and the tail tip, so he belongs to the Cellars and not to a generic castle.
6. **Complete the boss (crit. 3).** Promote `sprite.pending.json` only together with the P1 throne state, or with an agreed note that P1 reuses the P2 sheet on a throne prop. Then point `data/enemies.json` at the sprite.

## Cross-asset note

Act 3 normals now have two smear colours (pink V5/V6 on the Chip Stack, Candle on the Loan Shark). Pick one and record it in 5.5, and add a 5.1 row for 56 to 60 px "heavy normals" on a 128 x 80 cell, so both normals have a spec to be measured against.
