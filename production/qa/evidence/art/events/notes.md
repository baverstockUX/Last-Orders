# Event vignettes and the event page: evidence notes

Events lane, polish push of 2026-12-06. Observations, not a verdict: two
critics review this work.

## Files in this folder

| File | What it shows |
|---|---|
| `contact_sheet_1x.png` | All 26 plates at native size (256 x 192), in `data/events.json` order |
| `contact_sheet_2x.png` | The same at 2x, nearest neighbour |
| `ingame_a1_rat_dice.png` | Act 1 event page, choices up, dust motes, candle glow |
| `ingame_a2_drain_voice.png` | Act 2 page, drip motes, no warm glow |
| `ingame_a3_faceless_dealer.png` | Act 3 page, gilt motes, chandelier glow |
| `ingame_brides_ring.png` | Ember Wedding Tale event in Act 1, ember sparks |
| `ingame_song_drowned_hymn.png` | Drowned Choir Tale event in Act 2 |
| `ingame_any_lost_verse_act2.png` | An any-act event (warm candle plate) shown in Act 2 |
| `ingame_a1_candle_shrine_outcome.png` | A Wits check over the page (the shared roll panel) |
| `ingame_a1_candle_shrine_coin_outcome.png` | Outcome lines printed in page ink |
| `ingame_deed_room_outcome.png` | Act 3 Tale outcome with a relic line |

In-game shots are 1920 x 1080, the game's 640 x 360 grid at 3x: every plate
pixel is a 3 x 3 block, the text renders at full resolution. Command:

```
xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --rendering-driver opengl3 \
  --resolution 1920x1080 -- --route=event --demo --event=<id> --act=<n> [--tale=<tale>] \
  [--auto=<option_id>] --shot=<png> --seconds=6 --shot-delay=6
```

`--demo` is needed (otherwise the saved run sets the act). Two shot timers
listen to `--shot` (NodeUiKit's `--seconds`, default 2, and the UI lane's
UiShot `--shot-delay`, default 1.5) and the first to fire wins, so both get
the same delay, long enough for the typewriter text.

## Per-act style choices (for the Acts 2 and 3 art lane)

Every plate keeps to the 32-colour master palette plus one accent ramp, and is
quantised by material: each pixel is classed by Lab hue and chroma into a
material, and the material's own ramp gives its tone by luminance. Lights
(the Flame and Hearthlight tops) appear only inside hand-placed flame boxes.

- **Act 1, the cellars.** Stone on Neutrals (mauve and plum-grey shadow),
  wood, skin and candlelit surfaces on Oak with Ink below it, mould on Cellar
  Mould (M). A pixel needs chroma 9 to read as Oak (16 on the rat plates, so
  grey rats stay grey). Banners, capes and wax seals keep the Flame reds
  (rat court, Collector's notice). Warm light only from candles and lanterns.
  Ambience: dust motes rising, a soft Hearthlight glow on each flame.
- **Act 2, the cistern.** Stone on Ink plus Stone-and-night (C), water and
  verdigris on Drowned Teal (T), wood on dark Oak only. No warm light at all
  (bible 4.4); loot may keep its gold (coins in the drain, `act2l`), paper
  goes to Neutrals (`act2p`, the ledger). The one deliberate exception is the
  far lantern in `smiths_mark` (a few pixels): the Coalhand Lantern Tale is
  about that light, so it is warm on purpose. Flag it if the art director
  disagrees; the fix is to drop its light box in `build_events.py`.
  Ambience: falling 2 px drips, no flame glow.
- **Act 3, the vault.** Cloth and stone on Neutrals, felt and robes on Velvet
  (V), gilt on Oak plus Gold and Spark; ivory (deeds, bone tokens, chips) on
  the Neutral tops so it never turns gold. The chandelier is the light key.
  Ambience: gilt motes sinking and twinkling, a Spark glow on the chandelier.
- **Ember Wedding (Tale).** Neutrals and Oak with the Hearthlight (H) fire
  ramp; in the cistern (`grooms_toast`) the Act 2 stone and water with H fire.
  Ambience: embers rising.
- **Any-act events.** Master palette only (Neutrals and Oak) with one candle,
  so they sit in any act; the ambience follows the act they are shown in.

Composition, all plates: one focal subject, side-on with a slight look down,
a dark frame (two hard rings step the corners down their own ramp, no
gradient), no text or letters, no single-pixel orphans (a final pass replaces
every pixel that matches none of its eight neighbours).

## Recipe

1. Prompt: `assets/art/events/_wip/prompts/` (style block, subject, act light
   and colour, negatives; `mkprompt.sh` prints one). gpt-image-2.5-sunburst,
   16:9 at 1K, one image per call.
2. Source: the 1024 x 576 preview (one generation id per
   `creative_get_generations` call), in `_wip/raw/` with the generation id.
3. Build: `python3 assets/art/events/_wip/build_events.py [ids]` crops the
   centre 768 x 576 (an exact 3:1 downscale to 256 x 192) and runs
   `vigpix.build` with the act preset, the flame boxes and the face and hand
   detail boxes listed per event.
4. Lights: `python3 assets/art/events/_wip/measure_lights.py` prints the flame
   points that go into `data/balance/ui.json` `ui.events.plate_lights`.

Generation log with ids: `assets/art/events/_wip/generations.log`.
28 images, 190 credits each (about 5,330 credits): 26 kept, 2 rejected (the
first faceless dealer, too close to a known internet character; the first bell
chamber, muddy).
