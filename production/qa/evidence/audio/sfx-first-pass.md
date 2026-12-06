# Sound effects, first pass (2026-12-06)

81 one-shot files in `assets/audio/sfx/oneshots/` (README there), 94 new SFX
cues in `data/audio.json`. Generated with ElevenLabs Sound Effects v3, three
or four takes per sound, the kept takes trimmed and levelled by
`tools/audio/sfx_process.py`. Prompts: `tools/audio/sfx_prompts.json`.

## What plays where

The game already named most of its cues (`swing_<weapon>`, `hit_<weapon>`,
`death_<enemy>`, `boss_intro_<boss>`, `cast_<spell>`, the UI and dice cues);
they were silent because no file existed. Cues now fall back from specific to
generic (`death_rat_swarm` plays `death`), so one entry covers every enemy or
weapon until one gets its own sound. New hooks in code:

| Hook | Cue |
|---|---|
| Player runs on the floor (every 26 px, `balance.audio.footsteps.stride_px`) | `player_step` |
| Player dies | `player_death` |
| Enemy takes damage and survives | `hurt_<enemy>` (bosses and elites pitched down) |
| Kill coins reach the player | `coins_kill` |
| Level-up or boss relic panel opens | `levelup_<kind>` |

## Desktop run (autoplay, one night to the Act 1 boss, dummy audio driver)

A temporary log line in `play_sfx` (removed before commit) counted every
request: 233 footsteps, 79 sword hits, 38 swings, 25 player hurts, jumps,
double jumps, rolls, air dashes, landings, hazards, crit and fumble stings,
coins, chest, level up (`levelup_perk`, `levelup_training`), the boss
relic (`levelup_boss_relic` to `levelup_boss`), boss intro, boss phase,
player death and the UI. Unresolved on purpose: enemy attack tells
(`tell_*`), dialogue blips (`blip_*`), `boss_dazed`, `cast_start`. No script
errors.

## Web build (debug export, headless Chromium, autoplay for 150 s)

Every `AudioBufferSourceNode.start` was logged and an AnalyserNode tapped the
output:

| Measure | Value |
|---|---|
| One-shot plays | 606 |
| Different buffers played | 52 |
| playbackRate range (pitch variation) | 0.61 to 1.10, 183 distinct values |
| Output RMS peak | 0.29 |
| Boot | data errors = 0 |

So the files ship in the pack, play through Godot's web sample playback on
the `SFX` bus from `default_bus_layout.tres`, and `pitch_scale` reaches the
browser (0.61 is a boss hurt at base pitch 0.68 with jitter). No bus was
added at run time and no bus effect is relied on.

Screenshot: `sfx_web_boss_fight.png` (the web build in the Cellar Warden
fight while the log above was recorded).

## Not done in this pass

- Nobody has listened to the takes yet: they were picked by level, length and
  waveform. The audition page (linked in the PR) plays every file so weak
  ones can be swapped.
- Enemy attack tells, dialogue blips and per-enemy voices are still silent or
  shared.
