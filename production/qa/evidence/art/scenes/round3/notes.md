# Scenes lane, round 3: evidence notes

Scope: critic-ui-r2-B fix 1 and critic-ui-r2-A ("outside the kit"). The
Treasure chest, Hearth campfire, Merchant stall and the stepped disc behind
the results page were code-drawn flat shapes. They are now 1x pixel art
sprites and frame strips, drawn by hand-placed generators (PIL and numpy, no
image model), and the four views draw those textures.

## What is in this folder

| Path | What it shows |
|-|-|
| `before/before_*_1x.png` | The four screens before this round, in-game, 1x |
| `after/after_*_1x.png` | The same screens after, 1x: Treasure Act 1 locked and open, Act 2 open (hoard light on cold stone), Act 3 locked; Hearth; Merchant Acts 1, 2 and 3; results page |
| `after/after_*_3x.png` | Three of them at the real 1920 x 1080 window size |
| `pair_*_1x.png` | Before (left) and after (right) side by side |
| `padbot/padbot_*_1x.png` | The pad bot's own shots of the Merchant, the Hearth and the results page in a real run (1 run, fails=0, reached results). The results shot still shows the old disc: see below |
| `sheets/sheet_*_1x.png`, `sheet_*_4x.png` | Contact sheets: chest strips (loot and empty), padlock, glint, sconce flame; campfire burn and roar loops, kettle; keeper, scales, three lanterns, hands; results table, glow layer and candle; the alcoves and stalls per act; the interlude backdrops |

The 1x shots are the 1920 x 1080 capture sampled back to the 640 x 360 base
(nearest), so the scene pixels are exact and the UI text is approximate.

## How the shots were taken

- Treasure: `--route=treasure --demo --act=N --locked` or `--unlocked --auto=open`
- Hearth: `--route=hearth --demo`
- Merchant: `--route=merchant --demo --act=N`
- Results: a harness outside the project (`/tmp/scenes_r3/harness/results_shot.gd`)
  opens `run_results.tscn` and puts `NodeBackdrop` (with `results = true`)
  in place of the code-drawn `ResultsTable`. That swap lives in
  `src/run/results/run_results.gd`, which the Screens lane owns, so until
  they make it the live results page still draws the old disc. The harness
  prints a compile warning about the `Bus` autoload while the `-s` script
  loads; the page still builds and the shot is the real screen.

## The art

- Palette: master 32 plus at most one accent ramp per file (Cellar Mould
  for Act 1 stone, Drowned Teal for Act 2, Velvet for Act 3, Hearthlight for
  the fire, the Hearth alcove and the results table). Alpha is 0 or 255
  everywhere.
- Census, all 34 files: 0 off-palette, 0 semi-transparent, 0 single-pixel
  colour clusters (8-connected, Ink exempt). The generator now runs an
  orphan clean-up pass on every file; on the light overlays a lone pixel is
  dropped so the base shows through.
- Props carry a 1 px Ink outline; flames are emissive with no outline
  (bible 4.6). Light is from the top: chest lid top lightest, sides mid,
  underside darkest; seams use the darkest wood tone, not Ink.
- Chest: 128 x 104 cells, 5 frames from shut to open (lid turned about its
  back hinge), loot and empty versions, brass padlock, a 4-frame glint on the
  padlock and the coins.
- Campfire: 48 x 60 cells, 8 frames at 100 ms (bible 6), a calm and a
  roaring loop, stone ring and logs in front of the flames, a warm swell
  layer for the light pool, kettle on a tripod.
- Merchant: per-act stall (shelves, wares, valance), a counter, the keeper
  (idle, breath, blink, nod), hands, brass scales (5 tilts), a lantern
  (6 frames at 100 ms; Act 2 burns cold).
- Results: an oak table at the end of the night, a candle with a stepped
  warm pool, a tankard, a key, coins and dice. The page sits over it.
- Per act: Act 1 cellar brick with mould; Act 2 cistern stone, cold, with
  water stains and a grate (the only warm pixels are the loot light and the
  player, bible 4.4); Act 3 vault stone with a velvet swag and gold tassels.

## Credits

0 ElevenLabs credits used. All art is hand-placed in the generators under
`assets/art/scenes/_src/` (excluded from import by `.gdignore`).
