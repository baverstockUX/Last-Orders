# Pad bot: a whole run with only a gamepad

`src/debug/pad_bot.gd` plays Last Orders from the title to the results screen using only synthetic gamepad events (`InputEventJoypadButton` and `InputEventJoypadMotion` through `Input.parse_input_event`). It never clicks, never presses a key and never calls a button's `pressed` itself unless it has already logged a failure. Any screen that traps focus, hides it, or cannot be left with East (B, Circle) shows up as a `PADBOT FAIL` line.

Debug builds only. `InputService` loads the bot by path when the user arguments contain `--padbot`, so release exports never compile it. Saves go to `user://padbot/`, emptied at start, so your own save is untouched.

## Run it

From the repo root, with `G` set to the Godot 4.7.2 binary:

```sh
# Under a virtual display (Linux CI or a cloud box), with screenshots:
xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 1920x1080 \
  -- --padbot --runs=1 --seconds=600 --shots=/tmp/padbot_shots > /tmp/padbot.log 2>&1
echo "exit $?"   # 0: no failures, 1: at least one FAIL line

# On a desktop with a window:
$G --path . -- --padbot --runs=1
```

Options (after the `--`):

| Option | Meaning |
|-|-|
| `--padbot` | Start the bot (required). |
| `--runs=N` | Stop after N finished runs (default 2). |
| `--seconds=N` | Hard time limit (default 240; a full run takes about 220 s of game time under xvfb). |
| `--shots=DIR` | Save screenshots there (default `user://padbot_shots`). |
| `--pad-family=xbox\|playstation\|nintendo` | Force the glyph set, to check prompts for another pad. |
| `--padbot-strict` | Quit at the first failure. |
| `--no-focus-guard` | Turn off the `PadRouter` focus guard to see each screen's raw focus behaviour. |
| `--guard-until-boss` | The first run cannot die before the Act 1 boss (to reach later screens). |
| `--padbot-start=<scene id>` | From the title go straight to one screen (for example `merchant`) with its demo run. |

## What it does

1. Title: waits, then fakes a pad connecting (`Input.joy_connection_changed`) and checks the prompts switch to the pad; presses New night with the d-pad and South.
2. Tavern: walks to every patron with the stick, talks with d-pad up, opens every panel (Background, Tale, Forge, Pip, Fortune) and closes each with East, then opens the pause menu with Start, Settings with South, changes tabs with the bumpers, opens and leaves the rebind screen, checks a held stick repeats at the menu rate, and backs out with East (focus must return to the button that opened each screen). Then it picks a background and a tale, rolls the fortune and goes down the cellar.
3. Map: moves the selection with the d-pad and stick, takes level-up and training cards, chooses a chamber with South.
4. Fights and the boss: moves with the stick, jumps, attacks, rolls away from telegraphs, uses items; opens the pause menu with Start once, and fakes a pad disconnect once (the pause menu must open with "Controller disconnected").
5. Events, treasure, the merchant and the Hearth: reaches each choice with the d-pad or stick and presses South; roll panels are kept or continued.
6. Results: presses Back to the tavern, then stops when the target number of runs is done.

## Reading the log

- `PADBOT FAIL screen=<scene>[/<panel>] ...`: a real problem (focus lost for 2 s, a button out of d-pad reach, East not closing a panel, Start not pausing).
- `RESCUE`: the `PadRouter` focus guard had to put focus back (the screen should be fixed at the source).
- `RECOVER`: after a FAIL the bot pressed a button directly so the run could go on.
- `done (...)`: the summary line, with runs finished, scenes visited and the counts of each.

A clean run ends with `fails=0 rescues=0 recovers=0 warnings=0` and exit code 0.
