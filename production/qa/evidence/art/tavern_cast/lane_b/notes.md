# Tavern cast lane B: Brenna, Ysolde and the ghost regular (wave 3, 2026-12-06)

Proper sprite sets for the three tavern figures that were still PixelFigures placeholders, built
like Old Tobin round 4: every part is a hand-placed palette-letter layer in cell coordinates,
frames are rigid offsets and pose swaps, then a 1 px Ink outline outside the silhouette only,
enclosed holes filled, 1 px Ink pockets given the darkest neighbouring fill and single-pixel colour
clusters merged. Patron cell 96 x 80, anchor [48, 79], faces right, solid Ink sole on row 79.

Sources: `assets/art/_wip/tavern_cast/lane_b/` (`cast_common.py` shared tools, `brenna.py`,
`ysolde.py`, `ghost.py`, `build_all.py` writes the folders, `evidence.py` this folder, `census.py`
`palette_check.md`, `props.py` PIL copies of the two tables and of PatronView's ghost tint for the
composites). The AI sheets (`raw_*.jpg`, previews only) were guides for costume and pose; the
proportions are hand-set to Tobin's and the Newcomer's (heads 12 to 14 px wide).

| Figure | Folder | Animations | Height |
|:-|:-|:-|:-|
| Brenna Coalhand | `assets/art/sprites/brenna/` | idle 8 x 160 ms, talk 4 x 120 ms, strike 6 (one shot) | 54 px (53 to 56 as the head and hammer move) |
| Sister Ysolde | `assets/art/sprites/ysolde/` | idle 8 x 170 ms, talk 4 x 120 ms, throw 8 (one shot) | 54 px to the hood tip (55 to 56 with breath and head lift), standing on the 4 px dais |
| Ghost regular | `assets/art/sprites/ghost/` | idle 8 x 180 ms, talk 4 [140, 180, 260, 160] | 48 to 50 px from cap to wisp tip (cap at row 28, coat hem at row 62, wisp tip at row 76: never touches the floor) |

## What each does

- **Brenna**: broad, sleeveless, copper hair, hammer resting on her shoulder (bible 3 silhouette),
  leather apron with a strap ring, a rag in her near hand, soot on the forearm, booted. Idle: the
  rag hand wipes up and down at the hip and she breathes, one blink. Talk: the near palm turned
  up, head bob, mouth open and wide. Strike (her idle gesture, picked up by PatronView's
  "gesture" role list): the hammer bounced down on her shoulder on frame 0, the head ducking,
  then the recoil and settle. Frame 0 is the impact because tavern_view.gd fires the anvil clang
  and the sparks as the gesture starts; the spark origin (x - 14, floor - 50) sits at the hammer
  head over her shoulder while she faces right.
- **Ysolde**: tall charcoal hood with an H5 rim on its top and front, the opening lined with
  Velvet (V3 brim and near edge, V4 far edge), the face half in shadow (brow and eye in W2/W3,
  cheek and nose lit), two Bone dice on a cord, a corded waist, a bell sleeve, and the Fortune die
  on her open palm: a 6 x 7 Velvet die (V4 lit facets, V3 shade, kept Ink border) with a 2 px Gold
  mark (bible 7). Velvet appears nowhere else on her. Idle: the die tips over on her palm through
  four turns twice (a 1 px hop as it goes over an edge), a breath, one blink. Talk: the palm and
  die lifted to the listener, the head up on stressed frames, the mouth opening, the hand bobbing.
  Throw (her idle gesture): a dip, the toss, the die turning at the top of its arc beside the
  hood, the catch.
- **Ghost regular**: an old drinker in a flat cap and long coat, hollow eyes, long beard, hunched
  at the ghost table with his hands round his tankard, the coat fraying into a ragged hem and a
  wisp that curls back under the table. Idle (drifting): a wave travels down the wisp, the hem
  flutters, a slow breath and a 1 px nod. Talk (also used for "react", and the toast for the
  bell): he lifts a ghostly pewter tankard to his chest, raises it high clear of his face, clinks
  with his mouth open and brings it down.

## The ghost and the tint

Drawn for PatronView's existing GHOST_TINT (1.5, 1.8, 1.9, 0.55) so lane A need not change it:
only N1 outline and N2 to N6 inside. The tint multiplies by 1.5 to 1.9, so N7 and N8 would both
clip to the same white; N2 to N6 land on five distinct cold steps (N3 dusk blue, N4 lilac, N5
pale blue, N6 near white). `ghost_*_tinted_at_table_4x.gif` and the composites simulate the tint
(colour times modulate, alpha 0.55); the in-game shots show the real thing under the tavern's
CanvasModulate.

## Files in this folder

- `contact_1x.png`, `contact_4x.png`: every frame of every animation (the ghost tinted).
- `<id>_<anim>_4x.gif`: each animation at its authored frame times on Umbra; the ghost's also
  `ghost_<anim>_tinted_at_table_4x.gif`, tinted, behind his table and tankards.
- `side_by_side_tobin_<id>.png`: the Newcomer, Old Tobin and the figure (idle and talk frame 0)
  at 4x on Umbra, with a 1x strip on the tavern floor below.
- `before_after_ingame_<id>.png`: the old PixelFigures placeholder and the new sprite from
  in-game shots at the same camera (`--tavern-x=470` for Brenna, 900 for Ysolde and the ghosts,
  `--tavern-hands=1`), 2x of the 3x window.
- `tavern_composite_1x.png`, `tavern_composite_3x.png`, `tavern_composite_talk_3x.png`: the
  painted tavern (scene.py base) with Tobin, Brenna, the Newcomer, Ysolde on her dais behind her
  velvet table and the two ghosts tinted at theirs (the right one mirrored, see the report).
- `ingame_x470_1x.png`, `ingame_x900_1x.png`, `ingame_x930_1x.png`: real game frames at 1x
  (the 1920 x 1080 window reduced by 3 with nearest neighbour); `ingame_ghosts_crop_2x.png`
  and `ingame_ysolde_crop_2x.png` closer crops. Taken with
  `xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 1920x1080 -- --route=tavern --tavern-hands=1 --tavern-x=<x> --tavern-shot=<png> --tavern-shot-at=4`.
- `palette_check.md`: pixelize and strip checks, colour census, single-pixel counts.
- `raw_*.jpg`: the six AI preview sheets (guides only).

## Observations

- In game Brenna turns to face the Newcomer when near (PatronView.face_x), so her hammer then
  sits on her right; the spark origin in tavern_view.gd does not mirror with her.
- Ysolde's table is to her left (x 1004, she stands at 1026) and she faces right unless the
  Newcomer is within notice_px; her robe below the waist is mostly behind the table cloth.
- Both ghosts face right; the one at x 712 sits past the table's right end facing away from it.
