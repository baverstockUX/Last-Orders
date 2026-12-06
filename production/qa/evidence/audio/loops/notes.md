# Music loops and song changes: evidence (2026-12-06)

Owner requests (Christian, 2026-12-06): every music track loops without a stop,
each loop flowing back into the song's start; Act 2 gets Drowned_Cellar for its
dungeon and The_Taverns_Last_Stand for its elites and boss; the elites track
plays in the Act 1 boss fight; Tobin gets a second song, chosen at random
against the first, at the same positional level, changing seamlessly; Act 3
stays as it is.

## Which cue plays where

| Where | Cue | File |
|---|---|---|
| Title | music_title | title.ogg |
| Tavern (Tobin, positional) | music_tavern / music_tavern_2, re-chosen each time a song comes round (cosmetic stream) | tavern_lute.ogg / tavern_lute_2.ogg, changing through tavern_lute_1to2.ogg / tavern_lute_2to1.ogg |
| Act 1 map, fights, events, merchant, hearth, treasure | music_act1 | cellar.ogg |
| Act 1 elites | music_elite_act1 | elites.ogg |
| Act 1 boss | music_boss_act1 | elites.ogg |
| Act 2 map, fights, events, merchant, hearth, treasure | music_act2 | drowned_cellar.ogg |
| Act 2 elites | music_elite_act2 | last_stand.ogg |
| Act 2 boss | music_boss_act2 | last_stand.ogg |
| Act 3 (unchanged) | music_act3, music_elite_act3, music_boss_act3 | cellar.ogg, elites.ogg, cellar.ogg |

Elite fights: `balance.audio.scene_music_by_kind.combat_room.elite` is now
`music_elite_act{act}`. `combat_room.gd` asks for the act music after the scene
change; the director now swaps that plain request for the scene's by-kind cue
(`AudioDirector.remap_request`), so the elite track is no longer overridden.

## How the files are built

`tools/audio/music_loops.py` bakes the join into each file: the song runs to a
late bar C that sits on the same bar position as the opening bar S and sounds
most like it, blends into the opening over X seconds, then carries a 1 s
**twin** (the same audio as the second before `loop_offset`). Desktop loops
natively at `loop_offset`; the web build splices inside the twin (below). Every
song file is -16 LUFS integrated (the transitions are cut from those), sample
peak at most -1.3 dBFS, Vorbis 128 kb/s at 48 kHz.

| Track | Cue | bpm | Join C (s) | Opening S (s) | Blend | loop_offset (s) | Length (s) | Loop (s) |
|---|---|---|---|---|---|---|---|---|
| title | music_title | 95 | 152.463 | 0.125 | hit, 2.5 s | 3.625 | 155.963 | 152.338 |
| tavern_lute | music_tavern | 177 | 173.482 | 0.100 | hit, 1.4 s | 2.500 | 175.882 | 173.382 |
| tavern_lute_2 | music_tavern_2 | 178 | 155.065 | 0.105 | hit, 1.4 s | 2.505 | 157.465 | 154.960 |
| cellar | music_act1 (and Act 3) | 95.3 | 151.447 | 0.145 | hit, 2.5 s | 3.645 | 154.947 | 151.302 |
| elites | music_elite_act1/3, music_boss_act1 | 127 | 181.330 | 0.090 | hit, 1.9 s | 2.900 | 184.140 | 181.240 |
| drowned_cellar | music_act2 | 128 | 171.285 | 1.900 (pre-roll 1.5) | equal power, 1.85 s | 2.895 | 172.280 | 169.385 |
| last_stand | music_elite_act2, music_boss_act2 | 129 | 154.812 | 2.010 (pre-roll 1.5) | equal power, 1.85 s | 3.360 | 156.162 | 152.802 |
| tavern_lute_1to2 | music_tavern_1to2 | | 156.2525 in song 1 | song 2 at 0.105 | hit, 1.4 s | none (3.4 s, plays once) | 3.400 | |
| tavern_lute_2to1 | music_tavern_2to1 | | 129.985 in song 2 | song 1 at 0.100 | hit, 1.4 s | none (3.4 s, plays once) | 3.400 | |

"hit": the opening comes in at full level after a 15 ms ramp under the song's
tail (for openings that start on a strong downbeat); "equal power": a
crossfade (for the Act 2 tracks, whose opening swells in). Song 1 leaves for
song 2 at 155.2525 s, song 2 for song 1 at 128.985 s
(`balance.audio.music_loop.exits`).

Before this change the files had no baked join: `loop_offset` jumped back to
46.6 s (title), 56.3 s (tavern), 53.4 s (cellar) and 119.5 s (elites), and the
web build, which ignores `loop_offset`, restarted each file from 0 after a gap.

Plots (one per file, `tools/audio/music_loop_plots.py`): the top row of each
looping track is the **before** (the old file's end, the web gap and the file
start again), then the **after** join (wave, 50 ms level of the loop as heard
against the song and the opening, onsets of both), then the wrap at the twin.
Transitions show the same join from one song into the other.

`seam_check.json` (`music_loops.py --check`): level step across the join,
onset and harmony match of the two sides, and `twin_match_db` (the end twin
against the audio before `loop_offset`: -15 to -47 dB, the Vorbis coding error,
so the two are the same audio to the codec's accuracy). `wrap_step` stays well
under the song's own `typical_step` (largest sample step), so the native wrap
adds no click.

| Track | Level step (dB) | Onset match | Harmony match | Twin match (dB) |
|---|---|---|---|---|
| title | -1.3 | 0.40 | 0.27 | -27.4 |
| tavern_lute | +1.1 | 0.19 | 0.61 | -29.1 |
| tavern_lute_2 | -0.2 | 0.32 | 0.55 | -46.9 |
| cellar | -1.9 | 0.11 | 0.26 | -15.6 |
| elites | -5.0 | 0.57 | 0.39 | -20.9 |
| drowned_cellar | -5.3 | 0.17 | 0.42 | -20.4 |
| last_stand | -8.1 | 0.07 | 0.50 | -18.0 |

The level steps on elites, drowned_cellar and last_stand are the songs
themselves: each ends at full strength and opens quietly, so the loop drops back
to the quiet opening. last_stand's -8 dB is the largest; see open issues.

## The web build

Godot 4.7.2's web export plays music as Web Audio samples. Measured here:

1. **The engine's own loop leaves a gap.** A looping sample ignores
   `loop_offset` and restarts from the start only after its `ended` event:
   1 to 11 ms of silence in headless Chromium at 0, 8 and 14 ms of main
   thread load per frame (`scripts/ended_gap_probe.html`, `.js`).
2. **Positions arrive a second late.** A new voice's
   `get_playback_position()` holds at its start for its first second (the
   position worklet's reset window, `index.audio.position.worklet.js`), then
   runs a second behind plus message delay. After a long frame the reports
   are seconds stale for a while. The first messages after a voice starts can
   still be the previous voice's count (the engine reuses its position
   worklets).
3. **2D players apply a volume change only at their next physics step**
   (`AudioStreamPlayer2D` sets its sample volumes in `_update_panning`, run in
   physics process once the mix count has moved), so stopping the old voice in
   the step that silenced it left Tobin's music unheard for a frame (160 ms at
   the 6 fps of headless Chromium, run 2 below).
4. **Registering a stream as a sample decodes the whole file on the main
   thread.** Tobin's songs and transitions are registered when the tavern
   loads (`PositionalMusic.hold`), so the stall falls in the load, not at a
   song change. It is still about 3 s of the tavern's load in headless
   Chromium (see open issues).

So the web build splices every loop itself (`src/audio/music_loop.gd`): in the
twin the second voice starts on the same audio, runs silent while its
alignment is checked (restarted when off by more than 6 ms, at most twice, and
only while another check, the fade and one more frame still fit in the twin),
then a 30 ms linear crossfade hands over and the old voice runs on silent for
0.2 s (and two frames at the least) before it stops. Positions come from
`src/audio/voice_clock.gd`: the wall clock from the end of the frame that
started the voice (a read earlier in that same frame gets the start), with
the engine's report (plus its one second lag) as a floor that the clock may
not run below by more than 50 ms. Reports in the voice's first second are
ignored. If the report has not moved 1.5 s after the start, the clock waits
there. Once the report moves, the clock watches it for a second, reading at
most 0.5 s past the best floor seen: if that floor comes within 0.5 s of the
wall clock, a long frame after the start only made the reports late and the
wall clock is kept; otherwise the browser held the audio back (until the
first click, or a slow first start at boot) and the clock takes the floor.
The clock moves down only when the report stands still for 0.5 s and three
reads running. Song changes always go through this splice, on desktop too.
Desktop loops with the engine (`managed: "web"`).

5. **Where the clock went wrong, and how that was found.** A diagnostic build
   logged each play, each frame's draw and every clock reading, and the
   recorder logged the Web Audio start of every voice; the two clocks differ
   by a fixed offset (0.395 s, the same to 5 ms for all five starts), which
   showed that every voice starts within a few ms of the end of the frame
   that started it, except the title at boot (0.9 s later: the engine's
   position worklet was still loading). Three faults followed. The clock
   stamped itself when its owner read it in the frame that started the
   voice, before that frame drew. After a 1.5 s stall right after Tobin's
   song started, the clock took the one stale report it saw over the
   (correct) wall clock and ran 160 to 215 ms behind, which in runs 5 and 6
   and in the first final run let the old voice reach its end before the
   splice (135 to 164 ms gaps, then the engine's restart from 0); the
   clock now watches the reports for a second before it trusts them over
   the wall clock. And one read after a long frame that still showed the
   old report counted as stopped audio. All three are fixed and covered by
   unit tests watched failing first; the third was found by reading the
   code, not seen in a run. A late start like the title's still leaves its clock on the
   report's floor, which is stale by about a frame (40 to 50 ms here).

## Web check

Release export, served locally, headless Chromium with
`--autoplay-policy=no-user-gesture-required`. `scripts/check2.js` records
the music voices on the audio thread (AudioWorklet taps on each music voice's
bus merger, after its own volume, and an RMS tap on the output) while the game
sits on the title for 165 s (across the title's first seam), then starts a
night, walks towards Tobin and stays 330 s in the tavern (across Tobin's
first pass, where the chooser keeps his song or changes to the other). `scripts/web_seams.py` finds every splice from the voices' start
calls, matches the recording before and after it against the files to measure
the **slip** (how far the heard song moved), and scans for digital silence.

Headless Chromium here ran the game at 3 to 18 frames a second, with frames of
up to 2 s while scenes load: far harsher than a player's browser.

### Final run (`web/`: release export with every fix)

| Splice | New voice in the twin at | Realigns | Slip | Gaps | Level before / after |
|---|---|---|---|---|---|
| title into itself (first loop after boot) | 0.459 s | 2 | -48.9 ms | none | -24.1 / -20.4 dB |
| tavern_lute into itself (Tobin's first pass; the chooser kept song 1) | 0.387 s | 1 | +0.18 ms | none | -21.4 / -19.3 dB |

- No digital silence anywhere while music played (513 s recorded, no
  chunks lost). Output level (RMS): title 0.062, tavern 0.044, both audible
  (the tavern one taken by Tobin).
- The title's -49 ms is the late start at boot (finding 5): its first voice
  began 0.9 s after the frame that started it, so its clock sits on the
  report's floor, stale by about a frame at 18 fps. Later title loops start
  from voices that began on time; not measured here (a second title loop
  needs another 152 s). In a player's browser the title is held until the
  first click, which the clock handles the same way, with reports a frame
  stale at 60 fps (about 17 ms at most).
- After Tobin's crossfade the old voice reached its file end during its
  silent drain and the engine restarted it from 0 (the start at 349.98 s in
  `web_seams.json`); it was silent and stopped on the next frame. No gap.
- Plots: `web/web_seam_1_title.png`, `web/web_seam_2_tavern_lute.png`.
  Screenshots: `web/web_title.png`, `web/web_title_after_seam.png`,
  `web/web_tavern.png`, `web/web_tavern_by_tobin.png`,
  `web/web_tavern_end.png`.

### Song changes (`web/diagnostic_runs/`)

The chooser is random and the final run kept song 1, so a song change was
not in it. Diagnostic run 7 (the same splice code, the clock before its
fixes, logging added) caught one: tavern_lute into tavern_lute_1to2 slipped
-64.9 ms (that song's clock was 162 ms behind, the fault since fixed; the
match is weak, 0.59), then tavern_lute_1to2 into tavern_lute_2 slipped
-0.12 ms; no gaps. Diagnostic run 8 (clock fixes 1 and 2, logging added)
had Tobin on song 2 looping into itself: slip -0.28 ms, no gap, and its
clock logged within 3 ms of the real audio through the whole song.

### Before the last clock fix (`web/before_clock_fix/`)

The first final run had the same-frame fix and a first version of the stall
fix, which still decided on the first report it saw after the stall. Tobin's
clock was 163 ms behind, so the old voice reached its end before the new
one was heard: a 157 ms gap at 349.77 s, the engine's restart from 0, and a
+91.8 ms slip (`web_seam_2_tavern_lute_gap.png`). That run had no logging;
163 ms behind is what a stale report taken after a stall gives (run 7 ran
162 ms behind that way), and judging the reports for a second, as the clock
now does, gave the clean final run. Earlier runs with the
first clock showed the same failure (runs 5 and 6: 135 and 164 ms gaps) or,
before the drain, 160 ms gaps at each of Tobin's splices (run 2).

## Open issues

- **A voice that starts late keeps a stale clock.** When the audio starts
  well after the frame that started it (the title at boot here; any voice
  held until the first click in a player's browser), the clock can only take
  the report's floor, which is a frame stale: -49 ms at the first title loop
  in headless Chromium, about 17 ms at most at 60 fps (not measured).
  Voices that start on time splice within a ms. A late start shorter than
  about 0.5 s is not seen at all: the clock then runs that much ahead, and
  the first splice skips that much audio. Godot's sample API gives no way
  to read a voice's real start.
- **Only measured in headless Chromium** (3 to 18 fps, frames of up to 2 s,
  no real audio device). A player's browser should do better, but it was
  not measured.
- **Tavern entry stall.** Registering Tobin's two songs and two transitions
  as samples decodes about 5.7 minutes of audio on the main thread when the
  tavern loads (about 3 s in headless Chromium). Godot 4.7 gives no
  asynchronous path.
- **last_stand's loop drops 8 dB** back into its quiet opening (the song's
  shape, not a fault of the join). If it reads as a dip in play, the fix is a
  join earlier in the song or an opening that starts after the swell.
