# Trailer kit

How the "Last Orders" gameplay trailer (69 s, 1080p, cut to the game's own soundtrack) was made.
Nothing here ships with the game: this folder has a `.gdignore`, and the two capture autoloads in
`tools/trailer/` only run when `override.cfg` registers them.

## 1. Capture real gameplay

1. Copy `override.cfg.example` to the project root as `override.cfg` (1920x1080 window plus the
   `TrailerWalk` and `TrailerTrack` autoloads). Never commit it.
2. For clean footage, make local edits only: `data/balance/ui.json` key_hints.enabled false,
   `data/balance/settings.json` volume_music 0 (keeps SFX, drops game music), and
   `data/balance/meta.json` tavern interact_range_px 0 (hides [E] prompts).
3. `GODOT=/path/to/godot ./capture.sh NAME SECONDS [game args]`, for example
   - `./capture.sh full2 200 --autoplay --guard-until-boss` (a whole run)
   - `./capture.sh e3 40 --autoplay --route=combat_room --room=<id>` (an elite room)
   - `./capture.sh b1 45 --autoplay --route=boss_room --room=a1_boss_warden_cellar`
   - `./capture.sh tavern3 20 --route=tavern --tavern-x=60 --trailer-walk=800:5`
   Movie Maker runs at about 20 to 45% of real time in a headless VM.
4. `python3 contacts.py NAME` lists moments when the hero is within reach of an enemy, which make
   good in-points for fight shots. `./strip.sh NAME START END out.png` makes a quick 8-frame strip.

## 2. Edit

- `edl.py` is the edit decision list. Cuts sit on each track's bar grid (title 94.81 BPM,
  tavern_lute 178.25, cellar 126.85, elites 128.40). `hero()` shots follow the player using the
  track CSV; `ui()` shots are static push-ins on menus.
- `cues.json` holds the title cards, flashes and fades; `overlay.html` draws them as a pure
  function of time.
- Render:
  ```
  NODE_PATH=$(npm root -g) node render_overlay.mjs cues.json $TRAILER_OUT/ov 30 69.2
  python3 edit.py            # writes $TRAILER_OUT/last-orders-trailer.mp4
  ffmpeg -i $TRAILER_OUT/last-orders-trailer.mp4 -c:v copy \
    -af "volume=-1.3dB,alimiter=limit=0.84:level=false" -c:a aac -b:a 256k final.mp4   # -14 LUFS
  ```
  Environment: `TRAILER_CAP` (captures, default /tmp/cap), `TRAILER_OUT` (default /tmp/trailer-build).
  Needs ffmpeg, numpy and Playwright with Chromium.
