# Last Orders: 20-minute owner playtest

One person, one sitting, about 20 minutes. It settles the four scorecard rows a bot cannot: fun with nothing unlocked, input feel, fair losses, and attachment to the characters. Score each row 0 to 3 straight after its block, before you read the next one. Write one line on why.

**Scale.** 0 = no, it works against the game. 1 = rarely. 2 = mostly, with a clear exception. 3 = yes, every time I checked.

**Setup (2 minutes).** In a terminal at the repo root:

```
G=/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64      # or your own Godot 4.7.2
XDG_DATA_HOME=/tmp/playtest-fresh $G --path .           # a fresh, stripped profile
```

A new `XDG_DATA_HOME` folder is an empty profile: no Embers spent, no classes, no keepsakes, no patron history. Delete the folder to strip it again. Plug in a gamepad now if you have one. Keep a timer and this sheet beside you.

---

## Block 1. Is a minute of play enjoyable with every unlock stripped away? (6 minutes)

1. Launch with the fresh profile above. From the title press **New night**, walk to the cellar door and go down. Do not read the tips closely, just close them.
2. Take the first fight. Start a 60-second timer when the room's first enemy appears.
3. When the timer ends, carry on to the end of the second room, then pause.
4. Optional second look at a single room, no tavern: `XDG_DATA_HOME=/tmp/playtest-fresh $G --path . -- --route=combat_room --kind=fight --row=3 --seed=7 --no-tips`

**Notice:** did you want to keep playing at the 60-second mark? Did something happen every few seconds (a hit, a roll, a dodge, a choice)? Was there dead time walking or waiting? Did a d20 roll ever make you lean in?

**Score 0 to 3:** "With nothing unlocked, the first minute made me want a second minute." ____ Why: ______________________

## Block 2. Do inputs feel instant, weighty and satisfying to repeat hundreds of times? (5 minutes)

1. In the same night, fight one room on keyboard: light attack chains, one heavy, one dodge roll through an attack, a jump and a double jump, a spell if you have one.
2. Fight the next room on the gamepad only (see checklist below).
3. In a quiet moment press light attack 30 times in a row on an enemy and listen.

**Notice:** any press that seemed to arrive late or get eaten? Does a heavy hit feel heavier than a light one (pause, shake, sound)? Does the roll come out the frame you press it? After 30 presses, is the sound still pleasant or grating? Do crits and fumbles read at a glance?

**Score 0 to 3:** "Every input answered at once and still felt good on the thirtieth press." ____ Why: ______________________

## Block 3. Do losses feel earned rather than arbitrary? (5 minutes)

1. Play on until you die, or until the timer for this block runs out. Take an elite if one is offered.
2. If you have not died after 4 minutes, start a fresh night and play recklessly into the Act 1 boss: `XDG_DATA_HOME=/tmp/playtest-fresh $G --path .` then New night.
3. On the night-ends page, read what killed you.

**Notice:** for each big HP drop, could you name the attack and see its tell before it hit? Was there a hit you could not have avoided (off screen, no tell, from a hazard you could not see)? Did the death page match what you felt happened? Did you want to go again straight away? The bots found Act 1 elites (rows 3 to 6) and the Act 1 boss the most punishing: pay attention there.

**Score 0 to 3:** "Every time I lost a big chunk of HP, I knew why and what I would do differently." ____ Why: ______________________

## Block 4. Do players feel connected to characters? (4 minutes)

1. Back in the tavern after the night ends, talk to every patron who has something to say (Mara, Tobin, Hal, Brenna, Pip, Ysolde).
2. Start one more night and note whether anyone remarks on how the last one went.

**Notice:** can you name each patron and one thing about them? Did anyone react to what actually happened to you (the killer, how far you got)? Did you care what someone would say next time? Did any line repeat or feel generic?

**Score 0 to 3:** "I know who these people are and I want to hear what they say after my next night." ____ Why: ______________________

---

## Gamepad checklist (tick during Block 2)

- [ ] The title, tavern, map, events, merchant and results can all be used with the d-pad and South, without the mouse.
- [ ] East backs out of every panel; Start opens the pause menu in a fight.
- [ ] Prompts on screen show pad glyphs, not keys, as soon as the pad is touched.
- [ ] Stick movement has no drift and no dead zone you notice; roll and attack are on comfortable buttons.
- [ ] Rumble (if any) matches hits and is not constant.
- [ ] Unplugging the pad mid-fight pauses or is harmless.

Automated cross-check: `$G --path . -- --padbot --seconds=200` logs every focus problem as `PADBOT FAIL`.

## Touch checklist (a touch screen, or `-- --touch` with the mouse as a finger)

- [ ] On-screen stick and buttons appear in fights and nowhere they get in the way.
- [ ] Every button is big enough for a thumb and none sit under the HUD.
- [ ] Two thumbs at once (move and attack) both register.
- [ ] Menus, map nodes, the roll panel and dialogue can all be tapped.
- [ ] Text stays readable at arm's length.

## After the session

Copy the four scores and lines into `production/qa/playtest-<date>.md`, with the build (git commit) and the input devices used. One sentence on the single thing that most needs fixing is worth more than ten small notes.
