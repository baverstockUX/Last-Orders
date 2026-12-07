# Pass 4 sounds: enemy tell families, boss daze, cast start, heartbeat, XP mote (2026-12-07)

Generated with ElevenLabs Sound Effects v3 on the flow "SFX pass 4 (enemy
tells and HUD ticks)" (flow id ObJKBhmpzjJC30608EMT, prompt_influence 0.6,
two takes per prompt, 20 generations, none re-run), processed by
`python3 tools/audio/sfx_process.py <out> <work dir> tools/audio/sfx_pass4_pick.json`.
Prompts and generation ids: `tools/audio/sfx_prompts.json` (entries with
`"pass": 4`). Cue entries: `data/audio.json`.

**Not listened to.** The takes were picked from measurements only (length,
onset, level, spectral centre, envelope). Every file needs a listen before
it ships; the doubtful ones are marked.

| File | Length | Kept | Why, and doubts |
|---|---|---|---|
| `tell_fam_vermin` (2) | 0.37, 0.34 s | both | Bright (centre 6 to 7.6 kHz); take 2 first, it rises and stops cleanly |
| `tell_fam_brute` (2) | 0.45 s | both | Most energy under 200 Hz. Take 2 was quiet in the raw file and is raised about 5 dB more than take 1 |
| `tell_fam_ranged` | 0.33 s | take 1 | **Doubtful.** Take 2 was nearly silent (peak -17 dBFS, no clear onset) and was dropped; take 1 is a 0.2 s event, a creak cannot be confirmed from numbers |
| `tell_fam_caster` (2) | 0.48, 0.46 s | both | Airy (centre 8 to 10 kHz), both swell to a late peak. Slightly over the 0.4 s asked for |
| `tell_fam_gambling` | 0.39 s | take 1 | Take 2 touched 0 dBFS in the raw file (possible clipping) and was dropped |
| `tell_fam_boss` (2) | 0.55, 0.58 s | both | Loudest of the six by design. **Doubtful:** only 4 to 7% of the energy is under 200 Hz, so it may read less heavy than asked; longer than the others on purpose |
| `boss_dazed` | 0.97 s | take 1 | Take 2 peaked above full scale in the raw file. The wobble cannot be confirmed from numbers |
| `cast_start` | 0.48 s | take 1 | Rises to a peak at 0.31 s, the shape of an inhale; take 2 touched 0 dBFS |
| `low_hp_heartbeat` | 0.53 s | take 1 | All energy under 200 Hz (centre 160 Hz), one strong pulse with a faint second. **Doubtful:** both raw takes peaked just above full scale, so listen for distortion; laptop speakers will barely reproduce it |
| `xp_mote` | 0.25 s | take 1 | Earliest peak (0.06 s), shortest; centre 4.5 kHz |

## Cues

- `tell_<enemy>` for the 21 enemies that had none, each pointing at its
  family's file with its own `pitch`, `min_interval_s` 0.35 (bosses 0.5) and
  `volume_db` -6 (caster -7, bosses -4, elites 1 dB up). The files are
  levelled 4 to 5 dB under the bespoke pass 2 tells.
  - vermin: `rat_swarm`, `eel_lurker`, `tallow_moth`
  - brute: `cellar_grunt`, `cinder_guest`, `drowned_thrall`, `barrel_brute`
  - ranged: `cellar_archer`
  - caster: `mould_caster`, `choir_wisp`, `siren_matron`, `hollow_cantor`
  - gambling hall: `card_knight`, `dice_imp`, `debt_collector`
  - boss: `cellar_warden`, `rat_king`, `drowned_choirmaster`,
    `lantern_keeper`, `croupiers_champion`, `croupier`
- `tallow_moth` was silent on purpose in pass 2 (its `wax_drip` release cue
  carries the attack). It now has the vermin wind-up 4 dB lower; delete the
  `tell_tallow_moth` line in `data/audio.json` to make it silent again (and
  exempt it in `tests/unit/audio/tell_cues_test.gd`).
- `boss_dazed`, `cast_start`, `low_hp_heartbeat`, `xp_mote`: one entry each.
  `xp_mote` has `pitch_jitter` 0.1 and `min_interval_s` 0.07; the HUD plays
  it at most once a frame as motes land.

Web safety: every cue plays on the `SFX` bus of `default_bus_layout.tres`;
nothing adds a bus or a bus effect, and pitch is `pitch_scale` on the player.
