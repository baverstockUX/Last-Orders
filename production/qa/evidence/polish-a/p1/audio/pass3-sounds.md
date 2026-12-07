# Pass 3 sounds: dice moments, stingers and transitions (2026-12-07)

Generated with ElevenLabs Sound Effects v3 on the flow "Last Orders SFX pass 3
(dice moments, stingers, transitions)" (flow id dR9kwmNRrMfqavEhBwhR,
prompt_influence 0.6), processed by
`python3 tools/audio/sfx_process.py <out> <work dir> tools/audio/sfx_pass3_pick.json`.
Prompts and generation ids: `tools/audio/sfx_prompts.json` (entries with
`"pass": 3`). Cue entries: `data/audio.json`.

**Not listened to.** The takes were picked from measurements only (length,
onset, level, spectral centre, envelope). Every file needs a listen before
it ships; the two most doubtful are marked.

| Cue | File length | Takes made | Kept | Why, and doubts |
|---|---|---|---|---|
| `nat20` (and `nat20_combat`, 6 dB lower) | 1.32 s | 4 | take 3 | Longest ring, bright (centre near 8.8 kHz) |
| `nat1` (and `nat1_combat`) | 0.77 s | 4 | take 2 | Snap with the most low end; all four takes are short (0.1 to 0.25 s of sound) |
| `moment_last_kill` | 1.39 s | 4 | take 2 | The only take whose ring arrives mid-file; the other three were still rising when the file ended |
| `moment_death` | 2.93 s | 2 | take 2 | Louder, longer decay. The breath cannot be confirmed from numbers |
| `moment_boss_card` | 1.54 s | 2 | take 2 | Heavier (90% of energy under 200 Hz) |
| `moment_levelup` | 1.13 s | 2 | take 2 | Longer shimmer |
| `stinger_victory` | 3.35 s | 2 | take 2 | No clipping in the raw take |
| `stinger_defeat` | 3.44 s | 2 | take 2 | Longer phrase. The closing bell cannot be confirmed from numbers |
| `transition_iris` | 0.48 s | 2 | take 1 | Low thud (centre 580 Hz) |
| `transition_page` | 0.41 s | 2 | take 1 | **Doubtful.** Raw take was very quiet (peak -30 dBFS) and is raised about 25 dB; take 2 was cut off mid-flick |
| `transition_shutter` | 0.45 s | 2 | take 2 | Immediate onset |
| `transition_ember` | 0.48 s | 2 | take 1 | Fuller whoosh |
| `transition_stairs` | 0.48 s | 2 | both | **Doubtful.** Each take was one footstep, not three, so the file is a sequence: step, step 2, step at 0, 0.13 and 0.26 s, each 2 dB lower |

Web safety: every cue plays on the `SFX` bus of `default_bus_layout.tres`;
nothing adds a bus or a bus effect. The stinger duck is a volume change on
the music players (`AudioDirector.play_stinger`).
