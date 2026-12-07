# Tavern Upgrades ("Fix Up the Place") and Trophies

> **Status**: Implemented (polish Iteration B, plan item 7.3)
> **Data**: `data/balance/tavern_upgrades.json` | **Code**: `src/meta/tavern_upgrades/`, `src/meta/tavern/panels/upgrades_panel.gd`, `upgrades_row.gd`
> **Art**: `assets/art/props/tavern/prop_upg-*`, `prop_trophy-*`, built by `assets/art/_wip/polish_b/tavern/props.py`
> **Depends on**: `meta-progression.md` (Embers, the renovation sink), `tavern-hub.md` (Mara, Hal, the room), `ledger.md` (bosses felled), `veterans-and-classes.md` (Veteran forms, new story), `feats.md` (Ember faucet)

## Overview

The Hollow Flagon starts the game a little tired: a plank over a storm-cracked window, dead sconces, a split roof beam dripping into a bucket on the floor, scuffed stools. Mara keeps a list of jobs, "Fix up the place", offered from her talk menu (and from Hal's, once he is home). Eleven jobs in three tiers each cost Embers and permanently change the room: the window mended, the sconces relit, cushioned bar stools, a rug by the hearth, the beam spliced, the bar waxed with a brass rail, a regulars' notice board, herbs and hams on the rails, a stool and tip jar for Tobin, a cat who sleeps by the fire, and bunting after the first won Hand. Separately, each boss felled hangs a trophy over the hearth, gilded once one of its Veteran forms has fallen. Trophies are earned below, never bought. Everything here is cosmetic: no job and no trophy changes a run.

## Player Fantasy

"This is my place now." Like the House Contractor in Hades or the Breach filling up in Enter the Gungeon, the hub records progress without a single number. The player comes up the cellar stairs and the room is warmer, busier and more theirs than the night before; the hearth wall reads as a record of every boss they have put down. Paying should feel like commissioning a job from friends: the camera turns to the spot, the Embers fly over, a few hammer taps and a puff of dust, and someone has something dry to say about it.

## Detailed Rules

1. **The list.** Each job has an id, a name, a tier, a price in Embers, a description (shown while it can be bought), a "done" line, a bark spoken as it goes up, a focus point in the room, optional `requires` (`{flag, op, value}` on the profile's flags) with a `locked_hint`, and the pieces drawn before and after it is bought. All of it is data; no job is named in code except the cat and the beam's drip, whose live parts the dressing animates.
2. **Tiers.** Tier 1 is open from the start. Tier 2 opens once 2 jobs are done, tier 3 once 5 are. A job in a closed tier is listed greyed with a padlock and "Mara has a list. N more jobs first."
3. **States.** Done; available (open and affordable); short (open, purse too small: "N Embers short"); tier-locked; requirement-locked (the bunting before the first won Hand shows its hint). Only an available job can be paid for.
4. **Paying.** Confirm on an available job spends its price (`ProfileData.spend_embers`) and marks it bought in one step, then the panel closes (the profile saves) and the room plays the moment: the camera holds on the job's focus point, Embers fly from the HUD purse to it (one mote per 15 Embers, 4 to 12), three hammer taps with dust puffs, the "after" pieces drop in with a small squash, the bark plays, and the list opens again. Under Reduce motion the camera cuts, no motes fly, and the pieces simply swap with the same sounds.
5. **Pieces.** A piece is a sprite placed at a room position on one of three layers: back (on the wall, under the old props), mid (over the old props, behind people) or front (over people). A piece may be live: `flame` (a relit sconce: an animated candle flame and a small warm light), `cat` (sleeps on a 4 frame loop and stretches every 14 to 26 seconds on the cosmetic stream), `drip` (a drop swells on the split beam, falls into the bucket and splashes, with a faint drip sound only while on screen, and a faint grey light where the storm shows through), `glint` (the tip jar catches the light). The room is two repeating 640 px wall tiles; jobs that belong to both halves (sconces, stools, bar rail, larder, bunting) place a piece on each.
6. **Trophies.** One mount per boss over the first hearth, in two columns of three. A trophy is earned when the Ledger records that boss felled, in any form. Its Veteran dress (gilt plaque and red rosette) is earned when any of that boss's Veteran forms (`balance.veteran.boss_forms`) is felled. Bosses with no Veteran forms only ever hang plain.
7. **Trophy ceremony.** On the first visit after a trophy (or its Veteran dress) is earned, it is held back from the wall; once arrival cards are done the camera turns to the hearth, the trophy drops onto its nail with a puff and a chime, a caption names it and Mara (or Tobin) says a line. Several waiting trophies go up one after another; at most 3 per visit get a ceremony, any more (an old save that felled many bosses before this feature) are simply already hanging. A boss first felled as a Veteran gets one ceremony, straight to the gilt plaque. Once the first trophy hangs, a soft hearth glow lights the chimney breast.
8. **Where it lives.** `ProfileData.tavern_upgrades`: `{"v": 1, "bought": [ids], "trophies_seen": [marks]}` where a mark is a boss id or `<boss>+veteran`. Trophy kills are read from the Ledger, not stored again.
9. **No power.** No job or trophy grants HP, damage, Embers, luck, prices or any run effect. The sconce lights and the trophy glow are looks only.

## Formulas

**Total price.** `P_total = sum(price_i) = 30 + 40 + 50 + 60 + 75 + 90 + 105 + 120 + 150 + 200 + 280 = 1,200`. This is the cosmetic renovation sink of `meta-progression.md` (Sink and faucet balance: "Tavern renovations 1,200, exhaustible, about run 21 at 200 per run"), so the exhaustible sinks stay at 3,120 and the Feats slate stays at 645 / 3,120 = 20.7% of them (`feats.md` Formulas), inside its 15% to 25% budget.

| Tier | Opens after | Jobs and prices | Tier total |
| --- | --- | --- | --- |
| 1 Patching up | 0 jobs | Window 30, Sconces 40, Stools 50, Rug 60 | 180 |
| 2 Making it a home | 2 jobs | Beam 75, Bar top 90, Board 105, Herbs and hams 120 | 390 |
| 3 Showing off | 5 jobs | Tobin's stool and jar 150, Cat 200, Bunting 280 (needs `hands_won >= 1`) | 630 |

**Price rule.** As for the forge, each price is about 0.4 to 1.2 times the Embers of one run at the stage it is likely bought, so most nights end within reach of something: tier 1 (30 to 60) against Act 1 and early Act 2 runs (16 to 81); tier 2 (75 to 120) against Act 2 boss runs (81); tier 3 (150 to 280) against Act 3 and victory runs (145 to 241). Bunting is the most expensive and is gated on the first win, the moment a 241 Ember victory lands.

**Competition with the forge.** The list does not undercut the forge's pacing: tier 1 costs 180 Embers, about one Act 2 run, and the forge core completes at about run 15 with or without it. A median player who buys the window and sconces early (70 Embers) pushes the core forge completion back by under one run (Act 2 runs earn 70 to 81), and every job is optional. With the Feats slate's 645 Embers arriving over the whole game, the full list is finished at about run 18 to 21, matching the renovation line of the sink table.

**Motes.** `motes = clamp(ceil(price / 15), 4, 12)`, as `FeatsMotes.count_for`.

**Retired forge renovations.** `data/forge.json` still lists eight "renovation" items under Brenna (Re-hung Sign ... Founder's Portrait Restored, also 1,200) that only set unlock flags and change nothing visible. This list replaces them as the renovation sink; they should be hidden or removed so the sink is not counted twice (owner: forge data, see Open Questions).

## Edge Cases

- **Old save.** No `tavern_upgrades` key: loads empty, nothing bought, the room shows its "before" state. Junk in the block (non-strings, duplicates) is repaired on first use. An id no longer in the data is kept but ignored.
- **New story.** `ProfileData.reset()` keeps the block, like the Ledger and feats: the tavern is the player's, not the story's, and the bosses really were felled. Only `wipe_all()` (delete everything) clears it.
- **Short purse or locked job.** Confirm is refused with the denied sound and the state line shakes (still under Reduce motion: no shake).
- **Embers cap.** Paying only ever lowers Embers; nothing here can exceed the cap.
- **Bunting before a win.** Listed, padlocked, with "Win a Hand." Once `hands_won >= 1` it is buyable even if the story was reset (flags reset with a new story, so a new story relocks unbought bunting until the next win; bought bunting stays).
- **Both forms of one boss.** Felled plain then as a Veteran: two ceremonies on separate visits (plain, then "gilded"). Felled as a Veteran first: one ceremony, gilt at once.
- **A boss with no mount** (a new boss added later): no trophy until a mount row is added; nothing breaks.
- **Debug demo.** Demo routes use an in-memory profile and never save.

## Dependencies

- `meta-progression.md`: Embers and the renovation sink; this list is that sink's content.
- `tavern-hub.md`: the room, Mara's and Hal's talk menus (service "Let's fix up the place", Hal: "What needs mending?"), the HUD purse the Embers fly from, the bark line and caption.
- `ledger.md`: `LedgerLog.foe_felled` per boss id and per Veteran form id.
- `veterans-and-classes.md`: `balance.veteran.boss_forms` names each boss's Veteran forms.
- `feats.md`: the other Ember faucet whose budget assumes a 1,200 renovation sink.
- `save-and-settings.md`: the new profile block (backward compatible).
- Audio: cues `upgrade_hammer_tap`, `upgrade_puff`, `upgrade_trophy`, `upgrade_drip` are aliases of existing sounds in `data/audio.json`; motes reuse `xp_mote` and `coins`.

## Tuning Knobs

All in `data/balance/tavern_upgrades.json`:

| Knob | Default | Range / effect |
| --- | --- | --- |
| `upgrades[].embers` | 30 to 280 | Prices; keep the total at the renovation sink |
| `tiers[].open_after` | 0, 2, 5 | Jobs before a tier opens |
| `upgrades[].requires` | bunting: `hands_won >= 1` | Any flag condition |
| `ui.motes_per_embers`, `motes_min`, `motes_max` | 15, 4, 12 | Ember motes per purchase |
| `ui.camera_glide_s`, `hold_s`, `hammer_taps`, `hammer_gap_s`, `pop_s`, `puff_*` | 0.35, 0.9, 3, 0.13, 0.22 | Purchase moment pacing |
| `ui.trophy_delay_s`, `trophy_hold_s`, `trophy_gap_s`, `trophy_caption_s`, `trophy_ceremony_max` | 1.2, 1.6, 0.5, 3.5, 3 | Trophy ceremony pacing |
| `scene.cat.stretch_every_s` | 14 to 26 s | How often the cat stretches |
| `scene.drip.every_s` | 1.7 s | Drip rate before the beam is mended |
| `scene.sconce_light`, `scene.trophy_light`, `scene.drip.light` | small | Looks-only lights |
| `upgrades[].before/after[].at`, `trophies.mounts[].at` | room px | Placement |

## Acceptance Criteria

1. A new profile sees the cracked window, dead sconces, the split beam dripping into a bucket, and an empty chimney breast; Mara's menu offers "Let's fix up the place".
2. The list shows 11 jobs under 3 tier headings with prices; tier 2 is padlocked until 2 jobs are done, tier 3 until 5.
3. Confirm on an affordable job spends exactly its price, marks it bought, closes the panel, plays the moment (camera, motes from the purse, taps, puff, pop, bark) and reopens the list; the piece stays after a reload.
4. Confirm on a job the purse cannot cover changes nothing and plays the denied sound.
5. Bunting cannot be bought before the first won Hand and says why.
6. A save without the block loads with nothing bought; `reset()` keeps the block; `wipe_all()` clears it.
7. Every job's pieces and every trophy have sprites that exist at their stated sizes, use the master palette plus at most one accent ramp, and have hard alpha (`tests/unit/tavern_upgrades/upgrades_data_test.gd`).
8. Prices total 1,200 Embers; no job or trophy has any run effect.
9. Felling a boss puts its trophy up with a ceremony on the next visit, once; felling a Veteran form gilds it, once.
10. With Reduce motion on, no camera glide, motes, pop or stretch play; the room still changes.
11. The panel works with keyboard, gamepad and mouse or touch, shows the "upgrades" key hints, and fits the screen at Text size 150% (the detail pane scrolls).

## Open Questions

- Hide or remove Brenna's eight flag-only forge renovations (`data/forge.json`, category `renovation`) now that this list is the renovation sink; until then the two sinks together are 2,400 Embers.
- Patron lines reacting to specific jobs (Pillar 3 asks each renovation to unlock a line): the barks cover the moment of purchase; standing dialogue lines are not written yet.
