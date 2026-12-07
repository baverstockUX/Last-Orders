# Drop through: evidence (wave 4, 2026-12-06)

Christian's play-test request: "Need to be able to press down to drop down ledges like most platformers."

## What changed for the player

- Standing on a one-way plank, pressing down (S, Down arrow, d-pad down, the left stick 45 degrees or more down past the 0.4 dead zone, or a fresh touch on the touch pad's down arrow) drops through it. Down plus jump still drops too.
- Stone never gives way: every floor contact must be a plank and no solid tile may lie within 5 px under any part of the feet.
- A down already held when the hero lands (falling from a higher plank, a missed spear pogo) or held through a menu does not drop until it is let go and pressed again.
- A stick held a little low while running (less than 45 degrees down) never drops.
- A drop spends coyote time; a jump pressed while falling through with down still held is ignored, so "down, then jump" never fires a double jump.
- Touch: down is no longer a slide target, so a thumb drifting up off an arrow onto down lets go of the arrow instead of dropping. Dropping takes its own touch.
- Combat key strip gains "S Drop" (d-pad down glyph on a pad) after Jump. It still fits one row at 640 x 360 on keyboard and pad; the gap between hints tightens from 9 to 4 px (the strip's own tight-gap rule). See `key_strip_combat_before_after_3x.png` (top: before, bottom: after).
- How to Play, Fighting page: "Standing on a thin wooden platform, press {drop} to drop down through it. Stone floors never give way." Controls page row "Drop down": S / Down, "D-pad or stick down", "Down arrow".

## Files

| File | What it shows |
|-|-|
| `room_keys_1_before_on_plank.png` | Real room `a1_fight_wine_racks`, 1x (640 x 360): the Newcomer standing on the left plank (feet y 224) |
| `room_keys_2_falling_through.png` | 0.12 s after S is pressed (InputMap `move_down`): through the plank, one-way collision off |
| `room_keys_3_after_on_floor.png` | 0.75 s later: on the floor below (feet y 320), one-way collision back on |
| `room_pad_1..3_*.png` | The same with a synthetic gamepad: the strip shows pad glyphs, left stick pushed fully down |
| `stone_1_before.png`, `stone_2_down_held_stays.png` | Real room `a1_fight_cask_hall`: down held for 0.9 s on the solid stone block; the hero stays put |
| `key_strip_combat_before_after_3x.png` | The combat key strip before and after, cropped and scaled 3x nearest for reading |
| `how_to_play_fighting_keys.png`, `how_to_play_fighting_pad.png` | The Moving section on keyboard and pad |
| `how_to_play_controls_keys.png`, `how_to_play_controls_pad.png` | The Controls page with the Drop down row |
| `capture_log.txt` | The harness log: position, floor contact and the one-way mask bit at each shot |
| `test_output.txt` | The drop-through suites from the full run |
| `padbot_summary.txt` | Pad bot: run 1 hit the known cellar-door timing flake; run 2 clean (0 fails, rescues, recovers), reached the Act 1 boss |
| `drop_capture.gd.txt`, `htp_capture.gd.txt` | The capture harnesses (kept as text so Godot does not import them) |

## How the shots were taken

```
G=/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64
cp drop_capture.gd.txt /tmp/drop_capture.gd
xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 640x360 \
  -s /tmp/drop_capture.gd -- --route=combat_room --room=a1_fight_wine_racks --seed=3 \
  --cap_out=/tmp/drop_shots --cap_mode=keys --cap_x=120 --cap_y=224
```

`--cap_mode=pad` drives the left stick instead; `--room=a1_fight_cask_hall --cap_x=320 --cap_y=272` is the stone block. The harness boots the real game (debug `--route`), places the hero on the surface, waits for the wave banner, presses down through the real input path and saves the root viewport. The HUD reads "Act 1, row 3" on debug routes (known, not this lane's).

## Tests

- `tests/unit/player/drop_through_test.gd` (21): the pure rules (`DropThrough`) and the motor at 60 Hz over a simulated plank: one-way, solid, mid-air, the latch, the window expiring after `drop_through_time`, down plus jump, the swallowed jump, a shallow stick, attack startup, hurt stun, a menu, a roll. Watched failing on the old motor (down alone did not drop).
- `tests/unit/input/touch_slide_test.gd` (6): the slide rule.
- `tests/integration/player/drop_through_room_test.gd` (5): the real player scene in a RoomBuilder room with the act 1 tiles, through the real `move_down` and `jump` actions. The plank-end case (feet 6 px short of stone) was watched failing with the solid probe switched off: the slide reports only the plank there, the drop started and sank the hero 2 to 3 px into the stone corner.
- Full suite: 1616 cases, 0 failures, 0 orphans.

There are no ladders in rooms or the tavern (ladders are map art only; player-controller.md puts them out of scope), so nothing for down to give way to there.
