# Title sounds, pass 5 (2026-12-07)

Generated with ElevenLabs Sound Effects v3 on the flow "SFX pass 5 (title
screen threat)" (flow id 9JXx235PF3S5iTlJKrZO, prompt_influence 0.6, two takes
per prompt, 8 generations, none re-run), processed by
`python3 tools/audio/sfx_process.py assets/audio/sfx/oneshots <work dir> tools/audio/sfx_pass5_pick.json`.
Prompts and generation ids: `tools/audio/sfx_prompts.json` (entries with
`"pass": 5`). Cue entries: `data/audio.json`.

**Not listened to.** Takes were picked from measurements only; every file
needs a listen before it ships.

| Cue and file | Length | Kept | Why, and doubts |
|---|---|---|---|
| `title_hatch_thud` | 0.76 s | take 1 | 76% of the energy under 200 Hz, one hit then a short tail. Take 2 peaked at -0.9 dBFS in the raw file and was dropped |
| `title_cellar_growl` (2) | 2.07, 2.01 s | both | 99 to 100% under 200 Hz (centre about 120 Hz), swells and fades. Laptop speakers will barely reproduce it |
| `title_rats` (2) | 0.93, 0.86 s | both | Bright (centre 8.5 kHz) and quiet in the raw files (peaks -13 to -15 dBFS), raised in processing; a squeak cannot be confirmed from numbers |
| `title_logo_strike` | 2.31 s | take 1 | Brighter of the two (centre 730 Hz), loudest at the start, tail to 2 s. The metallic ring cannot be confirmed from numbers |

Where they play: the thud on each jolt of the cellar doors and when they
slam after the glimpse; the growl 0.45 s after the first jolt of the big beat;
the rats as they come out; the logo strike with the lightning that cuts the
logo in (the storm's ordinary `thunder` still follows a second or two later).

Web safety: every cue is on the `SFX` bus; nothing adds a bus or an effect.
Browsers keep audio silent until the first press, so on the web the logo
strike is only heard if the player has already pressed.
