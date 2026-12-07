# Tavern name tags (wave 4, owner request "Put names above the NPCs")

Each regular in the tavern now has their name over their head: Mara, Old Tobin,
Hal (once found), Brenna, Pip and Ysolde. The ghost regulars have no Tale name
anywhere in the data, so they get no tag.

## What the shots show

All shots are 1x (640 x 360). They were taken in a 640 x 360 window (UiShot
saves those at 2x) and halved with nearest sampling, so one image pixel is one
game pixel. `tavern_names_zoom_3x_sheet.png` is a 3x crop of four of them.

| File | What to look for |
|-|-|
| `tavern_before_names_1x.png` | Before: no names; fresh-line candles float at a fixed height. |
| `tavern_names_debug_route_1x.png` | The brief's route (`-- --route=tavern --shot=... --shot-delay=4`) on the real profile. |
| `tavern_names_west_1x.png` | Mara beside the Newcomer at full strength; Old Tobin and Brenna fainter with distance. The candles now stand over the names. |
| `tavern_names_prompt_1x.png` | In reach of Mara: "[E] Talk to Mara" shows and her tag has faded out (the prompt names her). Old Tobin's tag stays. |
| `tavern_names_east_ysolde_pip_ghosts_1x.png` | Pip, and Ysolde on her dais with her name across the lit second hearth (the 1 px Ink outline keeps it readable there). The ghosts have no names. |
| `tavern_names_hal_brenna_1x.png` | Hal found (`--tavern-hal`): Hal and Brenna side by side, tags clear of each other. |
| `tavern_names_touch_1x.png` | Touch scheme: the dim "[Tap] Talk to Pip" prompt replaces Pip's tag; the others stay. |
| `tavern_names_text150_1x.png` | Text size 150%: names at 2x; Hal's and Brenna's tags step apart instead of touching. |
| `tavern_names_dialogue_hidden_1x.png` | In conversation every tag is hidden, so nothing competes with the dialogue box. |
| `tavern_names_padbot_pad_prompt_1x.png` | From the pad bot run (1080p, halved by 3): the gamepad glyph prompt replaces Mara's tag; Old Tobin has turned to face the Newcomer and his tag re-centred over him. |

## Rules (NameTagLayout, tuned in data/balance/ui.json "tavern.names")

- Text: the micro text role's font and size at the player's Text size, Straw,
  drawn with `UiThemeBuilder.draw_world_text` (a true 1 px Ink outline on the
  pixel font). On its own camera-following CanvasLayer, so the night
  CanvasModulate never greys it. No font overrides.
- Place: centred on `body_rect()` (each figure's real opaque box; Tobin's now
  reads his seated lute art), on whole pixels, with its line box `gap_px` plus
  the idle bob's reach above the head, so it never moves with the bob. It
  follows Pip's patrol and every turn (the box mirrors with the facing).
- Stack: head, name, fresh-line candle (`candle_gap_px` clear of the
  capitals), then the prompt, lifted only if the stack would reach it
  (`prompt_gap_px`). The candle slot is kept whether lit or not, so the prompt
  never jumps.
- Strength: full within `near_px` of the Newcomer, `far_alpha` from `far_px`
  out, smoothstep between; fades at `fade_per_s`.
- Gives way: hidden while that patron's own prompt shows, in conversations,
  panels and the walk down, and while the patron is hidden (Hal).
- Neighbours closer than `separate_px` (only at 150% text) split the overlap.
- A touch or click on a showing tag counts as one on its patron.
- Names have one source: the "name" of each patron station in
  `TavernView.STATIONS`; the prompt verb is built from it ("Talk to %s").

## Checks run

- Full suite: 1616 test cases, 0 failures. Pad bot (one run, 600 s cap):
  fails=0, rescues=0, warnings=0.

- `tests/unit/tavern/name_tag_layout_test.gd` (pure placement, separation,
  candle, prompt lift, alpha, fade) and `tests/unit/tavern/name_tags_test.gd`
  (real patron views: real top, bob, patrol, turn, candle, Tobin's art box,
  dais, no overlaps, prompt and conversation hiding).
- `-- --route=tavern --tavern-selftest` now also checks: names show, prompts
  above every stack, a tap on a name finds its patron, no ghost names, Mara's
  prompt replaces her name, names hidden in conversation and back afterwards.
