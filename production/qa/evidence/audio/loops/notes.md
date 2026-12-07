# Music loops and song changes: evidence (2026-12-06)

Owner requests (Christian, 2026-12-06): every music track loops without a stop,
each loop flowing back into the song's start; Act 2 gets Drowned_Cellar for its
dungeon and The_Taverns_Last_Stand for its elites and boss; the elites track
plays in the Act 1 boss fight; Tobin gets a second song, chosen at random
against the first, at the same positional level, changing seamlessly; Act 3
stays as it is.

Owner request (Christian, 2026-12-06, wave 4): Act 3 ("The Vault") gets
Battling_the_Shadow for its dungeon levels and The_Dark_Lords_Tavern for its
elites and boss, built and looped the same way. See "Act 3" below.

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
| Act 3 map, fights, events, merchant, hearth, treasure | music_act3 | battling_the_shadow.ogg |
| Act 3 elites | music_elite_act3 | dark_lords_tavern.ogg |
| Act 3 boss | music_boss_act3 | dark_lords_tavern.ogg |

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
| battling_the_shadow | music_act3 | 188.5 (194 by the join) | 124.750 | 0.562 (pre-roll 0.3) | hit, 1.27 s | 2.270 | 126.458 | 124.188 |
| dark_lords_tavern | music_elite_act3, music_boss_act3 | 191 (197 by the join) | 123.243 | 0.410 (pre-roll 0.3) | hit, 1.26 s | 2.260 | 125.093 | 122.833 |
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
| battling_the_shadow | -8.4 | 0.01 | 0.57 | -22.5 |
| dark_lords_tavern | -5.0 | 0.04 | 0.57 | -21.8 |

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

## Act 3 (wave 4)

Sources: `assets/audio/music/source/battling_the_shadow.mp3` (Christian's
"Act 3 standard music", Battling_the_Shadow, 159.6 s) and
`dark_lords_tavern.mp3` ("Boss and Elites for Act 3",
The_Dark_Lords_Tavern, 182.0 s), copied byte for byte from the uploads.
Built with `python3 -I tools/audio/music_loops.py battling_the_shadow
dark_lords_tavern` (pinned in `TRACKS`), then the Godot import. Both files
are -16.1 and -16.2 LUFS integrated (the others: -16.0 to -16.2), sample peak
-2.4 and -2.3 dBFS; the cue trims match their Act 2 counterparts (dungeon
-1.5 dB, elite and boss -1.0 dB). Wiring needed no change in
`data/balance/audio.json`: `scene_music` and `scene_music_by_kind` already
name `music_act{act}`, `music_elite_act{act}` and `music_boss_act{act}`;
only the three Act 3 cues in `data/audio.json` moved to the new files.

**The songs.** Two Suno songs in the same mould: about 188 to 190 bpm at the
start, drifting up to 194 to 197 bpm by two minutes in. Each opens with a
one-beat pickup (a drum roll, a riser) into a downbeat hit, then a sparse
intro (the bass drops out for three bars, comes in for one or two, drops
out again, and the full groove starts about 10 s in). Both songs end at full
level (Battling stops dead at 158 s).

**Beat level.** The search's usual half-tempo track (bpm halved above 150)
slips by an eighth note five times in Battling (at 78, 98, 100, 134 and
152 s), which put its bar counts off by up to two beats. A spec may now pin
`pulse`: the search then tracks at the full tempo (no slips in either
song), places the anchor's beat from the settled grid 4 to 12 beats after
it, and scores twice as many beats ahead. The pre-roll (`a` = 0.3 s) keeps
the pickup in the loop; the blend is a one-bar "hit" (the opening at full
level after 15 ms, the song's tail fading out under it).

**The join.** Bar 100 in both songs (C = 124.750 and 123.243 s). There each
song drops into a breakdown that is a reprise of its intro: the opening's
first 4 s against the song's own next 4 s differ by 0.0037 and 0.0014 in
spectral distance (other bars in the search range: 0.005 to 0.028), and
the beat-by-beat score is the best of all candidates (0.70 and 0.70; next
0.60 and 0.64). So the intro takes the breakdown's place and the loop
sounds like the song's own section change. The cost: the songs' last 35 s
(Battling, 124 to 159 s) and 59 s (Dark Lords, 123 to 182 s) are never
heard, and the loop drops to the quiet intro (level step -8.4 and -5.0 dB;
the songs' own step into their breakdowns there is -3.5 and -3.3 dB, so the
intro is 4.8 and 1.0 dB quieter than the breakdown it replaces). Joins a
bar or two into the breakdown have smaller steps (Battling bar 102: -4.4 dB;
Dark Lords bar 102: -0.5 dB) but run the breakdown straight into the intro,
a longer lull, and cut the breakdown's own return of the bass. Later joins
(bars 112 to 126) keep more of the song but step -7 to -11 dB from full
groove into the intro.

**Beat alignment.** The seam check's onset match is near zero for both
(0.01 and 0.04): the intro's onsets correlate only weakly with the busy song
anywhere (0.06 to 0.14 at the best lag), so `fine_align` cannot place the
join, and it had put Battling 18 to 26 ms early. `--grid` (new) measures it
instead: the eighths of a DP beat track on the 2.5 ms onset envelope, and
least-squares grids through the strong onsets before the join and after S
(`act3_grid_check.json`). They put the song's grid onto the opening's at
124.745 to 124.768 s and 123.243 to 123.245 s; the pins sit between, towards
the earlier, because the opening is about 4 % slower than the song at the
join (11 ms a beat), which keeps the offset smallest on the first beats,
where the old song is still loud. Taking the middle of Battling's two
estimates, the offset is about 6 ms on the downbeat and the next beat and
16 ms on the one after, where the old song is 7.5 dB down; the estimates
themselves differ by 23 ms there (2 ms for Dark Lords), which is the
uncertainty that remains.

Plots: `battling_the_shadow.png`, `dark_lords_tavern.png` (no "before" row:
Act 3 had no files of its own). Seam metrics: the two new rows in
`seam_check.json` and the tables above. Twin match -22.5 and -21.8 dB, wrap
step 0.014 and 0.011 against a typical step of 0.11: the native wrap adds no
click.

### Act 3 web smoke (`web/act3/`)

Debug web export (`--export-debug "Web"` to `/tmp/act3_web`), served with
`python3 -m http.server` on a fresh port (8747; server log: 14 requests, all
200, `web/act3/server.log`), headless Chromium with
`scripts/check_act3.js`. Two copies of `index.html` pass user args to the
engine: `--route=combat_room --act=3 --kind=fight` and `--route=boss_room
--act=3 --kind=boss` (debug builds only). Each run recorded the music voices
for 150 and 140 s, across the track's first loop, and `scripts/web_seams.py`
(file list extended, the first heard voice now found by matching) measured:

| Run | Track heard (match) | Splice | Realigns | Slip | Gaps | Output RMS |
|---|---|---|---|---|---|---|
| Act 3 fight room | battling_the_shadow (0.999) | at 130.41 s, 0.42 s into the twin | 2 | -27.7 ms | none | 0.047 |
| Act 3 boss room | dark_lords_tavern (0.998) | at 131.72 s, 0.28 s into the twin | 1 | +2.65 ms | none | 0.049 |

- The scene change at boot starts the Act 1 cue (the router asks before the
  room is built, and a debug route has no run, so act 1); the room's own
  request replaces it in the same frame (fight room) or 49 ms later (boss
  room). In play the act comes from the run, so the scene change already
  asks for the Act 3 cue.
- The fight room's -27.7 ms is the boot start of finding 5 (a voice that
  starts late keeps a stale clock): its voice started at boot, in the same
  frame as the replaced Act 1 voice. The boss room's voice started a frame
  later and spliced within 3 ms. In play Act 3's music starts on a scene
  change, not at boot.
- The HUD reads "Act 1" in the fight room shots for the same reason (it
  reads the run, which a debug route does not have); the room itself is
  built as Act 3 (the Vault's curtains and wheel).
- Elite fights cannot be reached this way (the elite track is chosen from
  the run's node kind), so `music_elite_act3` is covered by the unit tests
  (`music_data_test.gd`: shipped data, `scene_music_test.gd`: the lookup).
- Screenshots: `web_act3_room_start.png`, `web_act3_room_after_seam.png`,
  `web_act3_boss_start.png`, `web_act3_boss_after_seam.png`. Splice plots:
  `web_seam_room_battling_the_shadow.png`,
  `web_seam_boss_dark_lords_tavern.png`.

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
- **Act 3's loops leave out the songs' endings** (Battling's last 35 s,
  Dark Lords' last 59 s, including their loudest stretch) and drop into the
  quiet intro: -8.4 dB for Battling, whose intro is 4.8 dB quieter than the
  breakdown it replaces. If that reads as a dip in play, Battling's bar 102
  join (124 to 127 s, -4.4 dB) is the gentler choice, at the cost of a
  longer lull; `--search battling_the_shadow` lists it.
- **A boot start slips the first Act 3 loop** (-27.7 ms in the debug
  route): the stale clock above, seen only when the music starts at boot.
