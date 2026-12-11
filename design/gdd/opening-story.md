# Opening Story: The Road to the Hollow Flagon

> **Status**: Built (PR with the restart night); art passed two Opus critics at 8.0 or better in round 6
> **Author**: Christian + Claude agents (narrative-director, writer, art-director roles)
> **Last Updated**: 2026-12-10
> **Implements Pillar**: Home between nights; The dice tell the story
> **Quick reference**: Layer: `Presentation` · Priority: `Vertical slice` · Key deps: `dialogue-and-story.md`, `tavern-hub.md`, `hud-and-menus.md`, art bible 2, 4, 8

## Summary

A playable, fully skippable prologue of about three minutes that plays once, before the first tavern visit of a story. The traveller hears a rumour in a cold roadside inn, follows the old west road through dusk and into the rain the Flagon never escapes, finds the tavern lit against the dark, and opens its door. Old Tobin tells it as the first page he keeps for the Newcomer in the Ledger of Tales. It ends on the exact moment the tavern already begins: the Newcomer stepping in at the front door, and Mara's "Sit, you're dripping on my floor."

## Overview

Today a new player presses New night and is dropped at the Flagon's bar with no reason to be there. The story bible is rich (the wager, the House, a night that never ends), but the player only learns it in fragments after several deaths. The opening gives them a reason, a mystery and a mood in the first two minutes:

- **A reason:** the traveller is broke, cold and walking nowhere in particular, and the rumour promises a free drink and a dry stool at the end of the old road. The story bible's premise holds: the Newcomer walks in out of the rain for one drink. The cellar is only a whisper on the way, never the plan.
- **A mystery:** a tavern where it is always raining, where nobody has called time for sixty years, and a coin nobody has minted since.
- **A mood:** cold, shabby world outside; one warm light at the end of the road. Firelight against the dark (art bible 1).

It is told in five short scenes between two Ledger pages. Two of the scenes are walked by the player, not watched, so the first thing the hands learn is to walk towards the light.

## Player Fantasy

"I chose to go there." The player should feel like a stranger who made a small, stubborn decision on purpose: hungry enough to believe a tinker's story about a free drink, stubborn enough to keep walking when the carters turned back. When the door opens on warmth and noise, it should feel like arriving somewhere that was waiting for them. That warmth is the hook; the faint wrongness (the clock, the rain, the coin) is the question that carries them into the cellar.

## Detailed Rules

### The frame

Old Tobin cannot sing, but he can tell. The prologue is the first page he keeps for the Newcomer in the Ledger of Tales (`tales.md`), pieced together "as it was told to me, near enough", so he can narrate a road he never walked. His voice is bookish and fond of ballad shape, and he addresses the Newcomer as "you" (`patron-voices.md`). It opens and closes on the Ledger, drawn with the tale book's art (`tale_panel.gd`). The last page leaves the Newcomer's line in red and unfinished, which Tobin's existing beat T2 (`tobin_first_death`: "I've written you in. Only a line, mind.") then pays off after the first death.

The Newcomer never speaks (dialogue rule 9). Who the traveller was before the rain is not said: Mara asks it on arrival (Background choice, `tavern-hub.md` pre-run rule 1). The prologue never names a past, a home or a trade, so every Background and both classes fit it.

### The script

Captions are Tobin's narration unless marked as a quoted speaker. Each caption is one to three sentences, British English, no em dashes, no double dashes (`patron-voices.md` house rule 3). Quoted speech is set in the dialogue box style with the speaker's name plate.

**Page 0. The Ledger (still, about 9 s).** A blank spread. The quill writes the heading in Tobin's hand.

> *The Newcomer's Tale. Page the first.*
> In the old ballads the hero sets out with a sword and a song. This one set out with neither. I tell it as it was told to me, near enough.

**Scene 1. The Drovers' Rest, Gallowmere (still with ambient animation, about 30 s).** A cold, crowded roadside inn in a market town far from the Flagon. Ash-grey light, a mean fire that warms nobody, wet coats steaming on pegs. In the foreground, the traveller's back and an empty purse on the table. At the next table an old tinker holds court under a lantern.

> You came to Gallowmere with an empty purse and a name nobody asked for.
>
> **The tinker:** "There's a tavern at the end of the old west road. Lights in every window, rain on every tile, and nobody's called time in sixty years."
>
> **The tinker:** "First drink's on the house there. So's the last. And under the floor, they say, a cellar that pays out to anyone who'll play."
>
> By then you had stopped pretending not to listen.

**Scene 2. The coin (insert, about 12 s).** Close on the tinker's hand pushing a coin across the wet table. One face: a flagon. The other: a die showing a single pip. Tarnished silver, not gold (gold, spark and candle together are reserved for d20 moments, art bible 1).

> He paid for his ale with a coin nobody had minted in living memory: a flagon on one face, a die on the other.
>
> When you looked up, his stool was empty and his ale untouched. The coin had stayed.

(The single pip is Edric's rematch: the covered die in Ysolde's thread has shown a one ever since. It is planted, never explained.)

**Scene 3. The old west road (walked, about 45 s).** A side-on parallax road from dusk into night. The player holds right to walk; a prompt shows the walk control for the active device and fades after the first steps. Captions fire at distances along the road, not on timers, so the walk sets the pace. Waymarker stones count down as the traveller passes them, cut with carved tally notches (seven, five, three, one), never numerals or letters.

1. At the start, dusk: *The old road had not been mended in living memory. The waymarkers still counted down, as though they expected someone.*
2. At a cart turned back, its lantern swinging away: *Carters turned back at the seventh stone. One spat for luck. You kept walking.*
3. At a wayside shrine with a dead candle: *Somebody had left the shrine a dice cup instead of a candle. You did not touch it.*
4. At the last stone, the rain begins (a hard cut from dry to full rain in one frame, not a fade): *At the last stone the rain began. It did not feel like weather starting. It felt like walking into a room.*
5. Near the end, a warm light rises over the hill: *Then, through the rain, a light. And under it, a lute, and somebody laughing.*

The walk cannot fail. There is no combat, no fall and no backtracking past the start. Jump is accepted (the hero hops) but nothing needs it. Accept in a walked scene completes a typing caption; it never advances the scene.

**Scene 4. The Hollow Flagon (walked, about 20 s).** The tavern exterior from the title screen, at night in the rain, every window lit. The traveller, drawn small at this distance, walks up the lane to the door. Caption 1 fires on entering the scene, caption 2 when the traveller passes the first lit window.

> The Hollow Flagon. Every window lit, and chimney smoke that leaned into the wind instead of away from it.
>
> Through the glass you saw a clock at a minute to midnight, and people who looked as though they had been laughing for a very long time.

At the door the interact prompt reads "Open the door".

**Scene 5. The door (interactive close-up, about 12 s).** The oak door fills the screen: iron studs, a hanging sign with a carved flagon, rain on the step, warm light knifing out round the frame. Caption 1 shows on entering the scene and the interact prompt waits under it. On interact the latch lifts, the door swings in, light floods out over the step and the screen, and caption 2 shows over the light.

> You put your hand to the door. Behind you the rain went on. It always would.
>
> Inside, the clock above the bar said a minute to midnight. It did not tick for you. It had not ticked for anyone.

(The clock does not move: its first tick is the second won hand's payoff, `dialogue-and-story.md`.)

**Page 6. The Ledger (still, about 8 s).** The quill finishes the page and draws one short line in red ink.

> A stranger, dripping on Mara's floor. I left a line for them in red, and did not fill it in. Not yet.
> *T.*

Then the screen fades into the tavern's existing first arrival (the Newcomer stepping in at the front door, `tavern-hub.md` pre-run rule 1), where Mara's first line plays ("Sit, you're dripping on my floor. First one's on the house. So's the last one, as it happens. It's always last orders here."). The tinker's promise comes true word for word, which is the point.

### Rules

1. **When it plays.** On New night when the profile has `runs_started == 0` and the flag `prologue_seen` is false. This covers a fresh save and every new story begun through `NewStoryFlow` (the profile reset clears both): a new story is a new traveller on the road, so it plays again (first-night tips, which teach controls, stay seen). It never plays before Continue or Straight Back Down.
2. **Existing saves.** Players who already have nights behind them do not get it forced on them. The title menu shows **Prologue** for every save, so it can be watched any time; replaying it from the title never changes progress and returns to the title.
3. **Skipping.** In the still scenes, Accept (or a tap, or a click) completes the typing caption, then advances to the next caption. Holding Accept for 0.8 s skips the whole prologue from any scene, with a ring that fills while held and a "Hold to skip" hint shown on the first press. Pressing pause (Esc, Start) pauses and shows a small menu: Resume (default) and Skip prologue. A skip counts as seen.
4. **Seen.** `prologue_seen` is set true when the last Ledger page is reached or the prologue is skipped, and saved at once, so a quit mid-way replays it next time but a finish or skip never does.
5. **Walking.** In the walked scenes the hero walks at the tavern walking speed and plays the class's walk sheet (the Newcomer or the Hedge Witch). Right walks forward, left walks back but never past the scene's start. Releasing stops. A captions-only fallback (auto-walk) starts after 6 s with no input so the prologue cannot stall.
6. **Reduced motion** (accessibility setting): no camera drift, no screen-wide light flood (a gentle fade instead), rain density halved.
7. **Text size** follows the Text size setting; captions wrap within the caption panel and never overlap the prompt strip.
8. **Input devices.** Keyboard, gamepad and touch all work; prompts use `InputPrompts` glyphs for the active device. Touch: tap to advance, hold the right half of the screen to walk.
9. **Audio.** Each scene has its own bed: inn murmur and a mean fire (scene 1), wind and crows over dry grass (scene 3, first half), rain (from the last milestone on), rain and muffled tavern music through the walls (scenes 4 and 5). One-shots: quill scratch, coin on wood, cart wheels, a distant bell, footsteps on gravel then on wet stone, door latch and creak, and a sudden rain hiss at the last stone. Never a clock tick (it is the second won hand's payoff). Footsteps reuse the game's own walk sounds. The title music does not play; the tavern lute swells in only as the door opens.
10. **Data driven.** Every caption, speaker, timing, distance trigger and audio cue lives in `data/balance/prologue.json`; the scene ids and art paths in the same file. No caption is hard-coded.

### States and transitions

`Page0 > Inn > Coin > Road > Arrival > Door > Page6 > Done`. Each state holds a caption queue. `Done` routes to `tavern` (first-night entry) or back to `title` (replay). Hold-to-skip jumps to `Done` from any state.

### Interactions with other systems

| System | How |
| --- | --- |
| Title screen | New night checks `PrologueGate.should_play`; the menu gains a Prologue item (`TitleMenuModel.PROLOGUE`) |
| Scene router | New scene id `prologue` in the scene catalogue |
| Save and settings | Reads and writes the `prologue_seen` flag; reads Text size, Reduce motion |
| Tavern hub | Unchanged: the prologue hands over to its existing first arrival and Mara's M1 line |
| Classes | The walked scenes use the active class's walk sheet |
| Audio director | Scene beds and one-shots through `AudioDirector`; new cues in `data/audio.json` |

## Formulas

**Caption hold.** A caption stays at least `max(min_hold_s, chars / read_cps)` seconds after it finishes typing before the auto-advance (scenes 1, 2 and 6 auto-advance; walked scenes wait for distance).

| Variable | Meaning | Default | Range |
| --- | --- | --- | --- |
| `type_cps` | Typing speed, characters per second | 40 | 20 to 80 (matches `dialogue.text_speed_cps`) |
| `read_cps` | Reading speed used for holds | 16 | 10 to 25 |
| `min_hold_s` | Shortest hold | 2.0 | 1.0 to 4.0 |
| `skip_hold_s` | Hold-to-skip duration | 0.8 | 0.5 to 1.5 |
| `walk_speed_px_s` | Walk speed in walked scenes | tavern walker speed | 40 to 120 |
| `auto_walk_after_s` | Idle time before auto-walk | 6.0 | 3 to 15 |

Worked example: "You came to Gallowmere with an empty purse and a name nobody asked for." is 71 characters: it types in 1.8 s and holds max(2.0, 71 / 16 = 4.4) = 4.4 s, so 6.2 s on screen. Scene budgets above are sums of these, plus walking time in walked scenes; the whole prologue runs about three minutes if every caption is left to auto-advance, and under a minute if the player taps through.

## Edge Cases

- **Quit mid-prologue:** nothing is saved until the end or a skip; the next New night plays it again from the start.
- **Hedge Witch new story:** plays again, with the Witch walking; the narration is neutral about who the traveller is.
- **Replay from the title with a run saved:** the replay is read-only; it returns to the title and the saved night is untouched.
- **Window loses focus:** the prologue pauses with the game and shows its Resume and Skip prologue menu.
- **No audio device (web autoplay blocked):** the first input unlocks audio, as on the title; captions never depend on sound.
- **Text size 150%:** every caption must fit three lines in the caption panel; a content test measures every caption.
- **The door twice:** the prologue's door scene ends on the light flood; the tavern then opens on the Newcomer already stepping in. The two read as one movement, not a repeat.

## Dependencies

| System | Direction | Contract |
| --- | --- | --- |
| `dialogue-and-story.md` | depends on | Lore, the Newcomer's silence, Mara's M1 line |
| `tavern-hub.md` | hands over to | First arrival unchanged |
| `hud-and-menus.md` | extends | Title menu item, caption panel style |
| `save-and-settings.md` | depends on | `prologue_seen` flag, Text size, Reduce motion |
| `veterans-and-classes.md` | depends on | Active class walk sheet |
| Art bible | depends on | Palette, value caps, firelight against the dark |

## Tuning Knobs

All in `data/balance/prologue.json`: per-caption text, speaker, `trigger_x` (walked scenes), `hold_s` override; per scene `bed` and one-shot cues; the formula variables above; `rain_starts_x`; `light_rise_x`.

## Visual Requirements

Every new piece goes through the art pipeline (art bible 8.6) and is scored by two Opus critics against Appendix A; it ships only at 8.0 or better from each, with no criterion below 6 and the palette check passed.

Mood rows (added to art bible 2 with this spec):

| State | Emotional target | Lighting character | Dominant colours |
| --- | --- | --- | --- |
| Prologue: the inn | Cold welcome, want | One small fire that warms nobody; flat ash daylight from a window; low contrast | Ash, Pewter, Dark oak, one small Flame |
| Prologue: the road | Resolve, then threshold | Dusk afterglow (Wine, Dusk) turning to Deep night; at the last stone the rain cuts in and only the far light is warm | Deep, Slate, Dusk, Wine, then Hearthlight on the horizon |
| Prologue: the door | Arrival, invitation | Hearthlight knifing out of a dark oak door in cold rain | Deep, Slate, Oak, Hearthlight |

| Asset | Size | Notes |
| --- | --- | --- |
| `bg_prologue-inn_640x360` | 640 x 360 | Cold inn interior: ash and pewter light (no teal: teal belongs to Act 2), small mean fire, crowded silhouettes, the tinker under a lantern, the traveller's back and purse in the foreground. The coldest "home" in the game, so the Flagon is the warmest. |
| `bg_prologue-coin-a_640x360`, `bg_prologue-coin-b_640x360` | 640 x 360 each | Built as two full-screen stills rather than an insert card: coin-a, the tinker's hand pushing the coin across the wet table; coin-b, the same frame with the hand gone, the die face showing its one pip, the stool empty and the ale untouched. coin-b differs from coin-a only inside the hand mask, so the swap reads as the hand vanishing. Tarnished silver. |
| `bg_prologue-road-sky_640x360` | 640 x 360 | Dusk to night sky gradient in bands (Deep, Slate, Dusk, a Wine afterglow), clouds; static. |
| `bg_prologue-road-far_640x120` (and `-wet`) | 640 x 120, tileable | Built as a separate scrolling far layer (parallax 0.35, bottom at screen y 300): fields, hedges, ridges and trees; capped at Dusk N4. |
| Road props | sprites | Built as separate props placed by `x` in `balance.prologue` instead of one painted mid layer: the turned-back cart, the shrine with the dice cup, the signpost, a tree, the far light (rises on the far layer) and its puddle glint (kept within 8 px under the light). |
| `bg_prologue-road-near` | 640 x 64, tileable | The road surface: ruts, gravel, grass verge, puddles that catch light after the rain starts. |
| Waymarker stones (7, 5, 3, 1 notches) | 24 x 32 each | Hand-drawn stones cut with tally notches; no numerals or letters (Appendix A: text fails). |
| `bg_prologue-door_640x360` | 640 x 360, plus an open variant | The Flagon's front door close up, warm light round the frame; the open variant floods the step. |
| Small traveller for the arrival | about 35 px tall in 48 x 48 cells, feet at (24, 47), 4-frame walk | Drawn for the title exterior's scale, cloaked, scarf tail kept. |

Reused: the title exterior (`backgrounds/title/far.png`) with its rain, smoke and window-flicker layers; the tale book spread and quill; the hero walk sheets.

## Audio Requirements

New one-shots and beds (ElevenLabs sound generation, processed with `tools/audio/sfx_process.py`): inn murmur bed, mean fire crackle, wind over grass bed, crows, cart wheels receding, distant bell, footsteps on gravel and wet stone, coin on wood, quill scratch, latch and creak, sudden rain hiss. Rain loops already exist. Built: prologue_quill, prologue_coin, prologue_cart, prologue_bell, prologue_rain_cut, prologue_door (data/audio.json) and the inn and wind beds (assets/audio/sfx/beds/, listed under `beds` in balance.prologue).

## Game Feel

The walk should feel like walking, not like a level: slow enough to read, never a loading bar. Captions type at the dialogue speed, and the player always controls the pace (accept advances). The cut to rain at the last milestone must land: a sudden hiss and a darker sky in one frame, so the player feels they crossed a line.

## UI Requirements

- Caption panel: the parchment strip used by Tale captions (`tale_caption.gd`), bottom third, Tobin's narration in italic-weight body text; quoted speech in the dialogue box with a name plate and no portrait (the tinker has none).
- Hold-to-skip ring in the bottom-right corner with "Hold to skip".
- Walk prompt: the key hint strip's walk glyph, faded after 2 s of walking.
- The Ledger pages reuse the tale book spread at full screen.

## Acceptance Criteria

1. On a fresh profile, New night plays the prologue, then the tavern's first arrival with Mara's M1 line (integration test on `PrologueGate` and the router targets; screenshot of each scene in `production/qa/evidence/prologue/`).
2. With `runs_started > 0` or `prologue_seen` true, New night goes straight to the tavern (unit test).
3. Holding Cancel for 0.8 s from any scene ends the prologue and sets `prologue_seen` (integration test with simulated input).
4. Every caption in `data/balance/prologue.json` is under 140 characters and one to three sentences, fits the caption panel at Text size 100% and 150% (content test), and contains no em dash or double dash (content test).
5. The Prologue item on the title replays it and returns to the title without changing the profile (unit test of the replay mode).
6. The walked scenes cannot stall: with no input, auto-walk reaches the end (integration test with an accelerated clock).
7. Every new art asset has two Opus critic verdicts of 8.0 or better, no criterion below 6, and a passed palette check, on file in `production/qa/evidence/prologue/critics/`.
8. The web build plays the prologue with sound after the first input (headless Chromium check, notes in `production/qa/evidence/prologue/web-audio.md`).
9. Quitting mid-way leaves `prologue_seen` false; finishing or skipping sets it; replaying from the title leaves the whole profile unchanged (unit tests).
10. Reduce motion: no camera drift and no light flood (screenshot of scene 5 with the setting on).
11. The rain cut at the last stone happens in a single frame (integration test reads the rain layer's state either side of `rain_starts_x`).
12. Touch: holding the right half of the screen walks (integration test with a simulated touch).

## Open Questions

- Voiced narration: a whispered Tobin voice reading the captions would be striking, but no other line in the game is voiced. Proposed as a later, optional pass (setting: Narration voice on or off), not part of this build.
- Should the coin become an item (a keepsake from Pip, who recognises it)? Proposed for a later Tale, not this build.
- Who is the tinker? Deliberately unexplained here. He cannot be the House itself (House Rule 4: it cannot cross the cellar door upward). Proposal for a later Tale (owner: narrative-director): someone who sat at the Croupier's table before Edric's wager and has walked the roads ever since, sending travellers on. New lore introduced here and registered in `design/registry/entities.yaml`: Gallowmere, the Drovers' Rest, the old west road, the tinker, the flagon-and-die coin.
