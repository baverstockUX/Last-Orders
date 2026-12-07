# One-shot sound effects (assets/audio/sfx/oneshots)

First pass of the game's sound effects, generated with ElevenLabs Sound
Effects v3 (December 2026), then trimmed, faded and levelled by
`tools/audio/sfx_process.py`. Cue ids, levels and variants live in
`data/audio.json` (one line per cue, bus `SFX`).

## How cues resolve

Game code names the most specific cue it knows and the data decides how far a
sound is shared. A cue with no entry drops its last `_word` until one matches
(`AudioCues.resolve_sfx`, `SfxPicker.resolve`):

| Game asks for | Plays |
|---|---|
| `swing_shortsword`, `swing_spear`, `swing_oak_staff` | `swing` |
| `swing_warhammer` | `swing_warhammer` (heavy whoosh) |
| `hit_<weapon>` | `hit` |
| `death_<enemy>` | `death`, bosses have their own `death_<boss>` |
| `hurt_<enemy>` | `hurt`; bosses and elites have deeper `hurt_<id>` entries |
| `boss_intro_<boss>`, `boss_phase_<boss>` | `boss_intro`, `boss_phase` |
| `cast_frost_nova` | `cast_frost` |
| `levelup_training`, `levelup_perk` | `levelup`; `levelup_boss_relic` plays `levelup_boss` |
| `arrow_tink`, `arrow_cut` | `arrow` |
| `swing_chain_flail`, `swing_rapier`, `swing_cleaver` | their own entries (chain whoosh, thin swish, thick chop) |
| `tell_<enemy>_<attack>` for the six Veteran Nights enemies | `tell_<enemy>` (one tell per enemy); `tell_keg_hound_bowl_over`, `tell_bilge_crab_shell_rush` and `tell_chip_golem_chip_wave` reuse the enemy's tell 14 to 16% lower; `tell_loan_shark_repo_hook` has its own chain whirl; the Tallow Moth's tell stays silent and its `wax_drip` release cue carries the attack |
| `hurt_keg_hound` | its own yelp; the other new enemies use `hurt` |
| `player_hurt_hedge_witch`, `player_death_hedge_witch` | ready for a class-aware hook; the player code fires plain `player_hurt` and `player_death` today |

Anything that resolves to nothing (the attack tells of the older enemies, `cast_start`,
dialogue blips) stays silent. To give one enemy or weapon its own sound, add
an entry with its full id: nothing in code changes.

## Entry fields for one-shots

- `variants`: more files; each play picks one, never the same file twice in a
  row.
- `pitch`: base pitch scale (bosses reuse the enemy hurt voice at 0.68, elites at 0.82).
- `pitch_jitter`: random pitch spread per play (0.06 is plus or minus 6%).
- `min_interval_s`: plays of the same cue closer together than this are
  dropped (stops a crowd of hits stacking into one loud spike).

## Files

| Group | Files |
|---|---|
| Movement | `footstep` (4), `jump` (3), `land` (3), `dash` (2) |
| Combat | `sword_swing` (4), `sword_heavy` (2), `hit_flesh` (4), `hit_crit`, `crit_sting`, `crit_ring` (hit plus sting), `fumble_sting`, `fumble_clunk` (thud plus sting), `player_hurt` (2), `player_death` |
| Enemies | `enemy_hurt` (4), `enemy_death` (4), `boss_intro`, `boss_death` |
| Magic | `spell_fire`, `spell_frost`, `spell_arcane`, `spell_fizzle`, `potion` |
| Dice | `dice_tumble`, `dice_land` (3), `dice_rattle`, `dice_knock` |
| Loot | `coins` (2), `pickup`, `chest_open`, `level_up`, `shop_bell`, `forge_buy`, `anvil_strike` |
| UI | `ui_move`, `ui_confirm`, `ui_back`, `ui_open`, `ui_denied`, `ui_success`, `ui_failure`, `map_move`, `event_open` |
| Veteran Nights enemies (pass 2) | `tell_keg_hound` (2), `hurt_keg_hound` (3), `death_keg_hound` (2), `wax_drip` (2), `death_tallow_moth` (2), `tell_bilge_crab` (2), `death_bilge_crab` (2), `tell_bell_ringer` (2), `death_bell_ringer` (2), `tell_chip_golem` (2), `death_chip_golem` (2), `tell_loan_shark` (2), `tell_loan_shark_repo_hook` (2), `death_loan_shark` (2), `net_lob` (2) |
| Veteran Nights stings and weapons (pass 2) | `champion_spawn`, `boss_form_reveal`, `swing_chain_flail` (3), `swing_rapier` (3), `swing_cleaver` (3) |
| Hedge Witch and legacy (pass 2) | `player_hurt_hedge_witch` (2), `player_death_hedge_witch`, `unlock_class`, `unlock_veteran`, `new_story_begin` |
| World | `door_slam`, `door_open`, `door_rattle`, `cellar_door`, `tavern_bell`, `thunder`, `wave_start`, `trap`, `hazard_*` (4), `fire_crackle` |

Prompts for every file are in `tools/audio/sfx_prompts.json`, so any sound can
be regenerated with a tweak. Pass 2 takes were processed with
`python3 tools/audio/sfx_process.py <out> <work dir> tools/audio/sfx_pass2_pick.json`.

## Format and levels

- Ogg Vorbis, stereo, 44.1 kHz, quality 5. Imported with `loop=false`.
- Leading silence trimmed (4 ms pre-roll), 3 ms fade in, 60 ms fade out.
- Levelled by the RMS of the audible part to a per-group target (impacts
  about -15 dBFS, UI about -24), with at most 4 dB of soft limiting and a
  -1 dBFS ceiling. Fine balance is `volume_db` in `data/audio.json`.
- Web build: every cue plays on the `SFX` bus declared in
  `default_bus_layout.tres`; nothing adds buses or bus effects at run time,
  and pitch variation uses `pitch_scale` on the player, which works on web.
