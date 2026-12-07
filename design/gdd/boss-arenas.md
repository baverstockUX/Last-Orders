# Boss Arenas

> **Status**: Draft (2026-12-07, thread "Deepen boss fights and Act 2 boss")
> **Owner**: game-designer, level-designer
> **Depends on**: `enemies.md` (Bosses), `rooms-and-floors.md` (Hazards), `d20-resolution.md`, `combat.md`

## 1. Overview

Every boss room gets arena mechanics: props the player can use against the boss, and a room that changes when the boss changes phase. Each of the three boss rooms has one **tool** (something the player strikes to turn on the boss) and one **phase change** (the room itself shifts when the boss crosses a phase threshold). Both bosses that share a room share its mechanics, so the Rat King fights in the Warden's cellar with the same casks, and the Lantern-Keeper rings the same bells as the Choirmaster. Numbers live in `data/balance/arenas.json`; a room opts in with `"arena": "<id>"` in `data/rooms.json`.

## 2. Player Fantasy

"I used the room." A boss fight should feel like a duel in a place, not on a flat stage: you notice the cask swinging over the Warden's head, bait him under it, and drop it on him. The room answers the boss too: when the Choirmaster loses his temper the basin floods, and the fight climbs onto the ledges. Aesthetics (MDA): Challenge and Discovery. House Rule 2 still holds: every arena change is announced before it bites.

## 3. Detailed Rules

**R1 Tools are the player's.** A tool is triggered only by a player hit (melee, spell or thrown). Enemy attacks never trigger it. A tool that lands on the boss deals its boss damage and forces a Daze (`enemies.md` F6 state) for its daze time, even inside the normal 10 s Daze immunity, but never during PHASE_SHIFT, INTRO or DEAD. The Daze from a tool does not restart the F6 immunity timer.

**R2 Tools re-arm.** A spent tool re-arms after its `rearm_s`, and immediately on every boss phase change. A re-arming tool shows its progress (a cask lowering on its rope, a bell's glow returning).

**R3 Phase changes are announced.** A phase change starts on the boss's PHASE_SHIFT (1.5 s, invulnerable, clears projectiles). Its tell plays for the whole shift; it bites only after the shift ends.

**Act 1, the Warden's Cellar (`cellar`; Cellar Warden and Rat King)**
- *Tool, Hanging Casks*: two casks hang on ropes from the vault, over the floor at about one third and two thirds of the arena. A hit on the rope or cradle starts a 0.6 s creak (floor shadow grows), then the cask drops and bursts: boss 70 damage and 2.0 s Daze; player 18 (Finesse D 8 save for half); other enemies 30. Re-arms after 18 s.
- *Phase change, the Shelf Gives Way* (boss enters P2): the centre high shelf creaks and sheds dust for the 1.5 s shift, then falls. Anyone under it when it lands: player 20 (Finesse save half), boss 90 and 2.5 s Daze, other enemies 40. The shelf is gone for the rest of the fight: one fewer high perch from Lockdown and Rat Tide, two side shelves remain.

**Act 2, the Choir Basin (`basin`; Drowned Choirmaster and Lantern-Keeper)**
- *Tool, Drowned Bells*: two bells hang under the side ledges. A hit tolls the bell: a ring expands to 220 px over 0.35 s. Within it every Choir Wisp is dispelled (`no_xp`), and the boss, if inside, is Dazed 1.5 s and loses any special it is telling (Final Verse, Banked Fire). Bell damage to the boss: 30. Under the Lantern-Keeper a toll also swings his lantern low for 2.0 s. Re-arms after 16 s (the bell's verdigris glow refills).
- *Phase change, the Rising Tide*: the basin floor floods a step per phase. P1 dry but for the channel. P2 shallow (water line 12 px, wading speed × 0.8). P3 deep (24 px, wading × 0.65). Ledges and platforms stay dry. The water rises over the 1.5 s shift with a rumble. The Lantern-Keeper counts each broken chain as a phase.
- *The Pulpit* (Choirmaster only, P1): he conducts from a stone pulpit just in front of his spawn (pulpit.offset_px towards the room centre, so it never hides his torso). It blocks nothing; when P1 ends it cracks and topples into the water (cosmetic, with a splash and shake), which sells his descent.

**Act 3, the Champion's Ring (`ring`; Croupier's Champion and the Croupier)**
- *Tool, Loaded Dice*: two hip-high dice blocks (32 px, two tiles, so a 48 px hero can jump onto them) stand on the floor at about one third and two thirds. They are solid: they block the player, enemies and enemy projectiles (Deal cards, Dice Imp bursts). A charge or dash attack that runs into one (the Champion's Cut) ends there: the die shatters and the boss is stunned 1.2 s and takes 40. A die takes 3 player hits to break. Broken dice re-form on every phase change.
- *Phase change, Chip Rain* (boss enters P3, "All In"): every 7 s a stack of chips falls from the gallery on a marked spot (0.9 s tell: a hazard ring on the floor, Ember red rim with tick marks per the art bible 4.3), alternating between the player's and the boss's position. Player 24 (Finesse D 12 save for half), boss 50 and 1.5 s Daze. The fall position is chosen at the start of the tell, so moving out of the ring always avoids it.

## 4. Formulas

- **F1 Tool damage to the boss** is a flat number per tool, not scaled by player power, and sits between 1.5% and 4% of the boss's HP per use, so tools are a reward for reading the room, not a damage race: cask 70 / 1230 = 5.7% Warden (Act 1 is the teaching room), bell 30 / 2300 = 1.3%, die 40 / 3900 = 1.0%, shelf 90 / 1230 = 7.3% (once a fight).
- **F2 Player damage from arena hazards** uses `rooms-and-floors.md` F6 (DMG_mult per act; DC = D + dc_per_act x (act - 1)).
- **F3 Daze uptime from tools** is at most `daze_s / rearm_s` per tool: cask 2.0 / 18 = 11%, bell 1.5 / 16 = 9%, chip rain 1.5 / 14 = 11% (every other drop).

## 5. Edge Cases

- A tool lands on the boss during PHASE_SHIFT or INTRO: damage is discarded, no Daze (R1).
- A tool kills the boss: counts as a normal kill (Last Kill moment plays).
- The shelf falls on the player while standing on it: the player drops with it and takes no fall damage beyond the shelf's 20.
- The Lantern-Keeper's damage clamp applies to tool damage (only the glowing chain takes it).
- A die re-forms where the player stands: it waits until the cell is clear.
- Tale variants and boss forms keep the arena unchanged.
- The debug arena and room previews show the props without a boss: tools work, phase changes never start.

## 6. Dependencies

| System | Direction | Interface |
|-|-|-|
| `enemies.md` | Reads | `EnemyBody.phase_changed`, `EnemyBrain.daze`, `is_boss`, the Choir Wisp id |
| `rooms-and-floors.md` | Extends | Room field `arena`; reuses Hazard rules and saves |
| `d20-resolution.md` | Uses | Saves for player damage |
| `combat.md` | Uses | Player hitboxes hit tool hurtboxes (team neutral) |
| `audio-sfx` | Uses | Cues `arena_cask_drop`, `arena_shelf_fall`, `arena_bell_toll`, `arena_tide_rise`, `arena_die_break`, `arena_chip_drop` |

## 7. Tuning Knobs

All in `data/balance/arenas.json`: per tool `boss_damage`, `daze_s`, `player_damage`, `save_stat`, `save_d`, `enemy_damage`, `warning_s`, `rearm_s`; bell `radius_px`; tide `levels_px` and `speed_mult`; dice `hits`, `stun_s`; chip rain `every_s`, `tell_s`; pulpit `offset_px`. The boss-room counter-tint `boss_lift` (0 to 1, how far the boss figure is lifted back from the room tint towards its own colours) lives per act in `data/balance/rooms.json` ambience. Safe ranges: rearm 10 to 30 s, daze 1 to 3 s, boss damage 1% to 8% boss HP.

## 8. Acceptance Criteria

1. Each boss room spawns its arena props; non-boss rooms spawn none (unit test on `ArenaRules` and the room data).
2. A player hit on a cask drops it after `warning_s`; a boss under it takes `boss_damage` and enters DAZED (unit test with a stub boss).
3. A tool never Dazes a boss in PHASE_SHIFT, INTRO or DEAD (unit test).
4. Tools re-arm after `rearm_s` and on phase change (unit test).
5. The basin water level matches the phase (unit test) and slows wading (integration through `water_zone`).
6. A toll inside the radius dispels Choir Wisps and cancels a telling special (unit test).
7. Retained screenshots of all three arenas in each phase in `production/qa/evidence/arenas/`.
