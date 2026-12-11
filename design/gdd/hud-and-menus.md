# HUD and Menus

> **Status**: Designed
> **Author**: Christian + Claude agents
> **Last Updated**: 2026-12-05
> **Last Verified**: 2026-12-05
> **Implements Pillar**: The dice tell the story (every roll shows its modifiers); Every hit lands (the player always knows what happened)

## Summary

Everything the player reads: the in-run HUD, d20 pop-ups, the boss bar, the run map, perk, event and merchant screens, pause and settings, title, end-of-night summary, and the tavern's prompts and dialogue box. It sets readability rules for a 640x360 viewport, 44 CSS px touch targets and colour-blind safe signalling.

> **Quick reference**: Layer: `Presentation` · Priority: `MVP` · Key deps: `Input and Controls, Game Data, d20 Resolution, Combat, Progression, Run Map, Events, Run Economy, Tavern Hub, Dialogue, Save and Settings`

## Overview

The HUD stays in the corners during fights, so the centre of the 640x360 view belongs to combat. Information that needs a decision (perks, events, the map, the merchant) gets its own screen and pauses the game. Every d20 result is shown with its parts (roll, each modifier, total, DC, verdict), because a roll the player cannot read feels like the game cheating. All layouts are specified in viewport pixels at UI scale 1.0 and adapt per screen: text grows on small phones and touch targets never drop below 44 CSS px. Colour is never the only signal.

## Player Fantasy

A glance tells me how hurt I am, how much mana I have and how close the next level is. When the die lands, I see why I passed or failed, and I feel I earned it or was unlucky in a fair way. Menus are quick, the tavern prompts are clear, and nothing makes me squint on my phone.

## Detailed Design

### Core Rules

**1. Readability rules (all screens).**
- Text roles at text size 100%, in viewport px (the 640x360 base): Micro 11 (captions, odds, status strips, save cards), Body 13 (descriptions, dialogue, menu items, LEVEL UP), Heading 18 (screen and panel headings, speaker plates), Number 18 (big counters and the crit pop-up: pixel figures at 2x), Title 28 (title and results banners), HUD 12 (counters and prompts over the game world, plain roll pop-ups, tabular figures). Nothing smaller than 10 px is ever drawn. Damage numbers are not a font role: they are the hand-drawn `PixelNumerals` on the art grid (art bible 7), 1x (2x at text size 150%), crits one step bigger. The project stretches with `canvas_items`, so text is rasterised at the screen's own resolution: Body is 39 px on a 1080p screen and about 14 CSS px on an 844x390 phone.
- Every role size comes from `UiThemeBuilder` (theme type variations, `role_size()` or `live_role_size()` for text built in code), never a literal, so the Text size setting (100%, 125%, 150%) reaches every screen.
- Text drawn over the game world (HUD, prompts, room banners, combat pop-ups, telegraph words) has an Ink outline (`WORLD_OUTLINE`, 3 px) and a soft drop shadow in the smooth font, and a crisp 1 px Ink drop shadow in a pixel font. Damage numbers carry their own 1 px Ink outline and are drawn above the act's ambient tint, so their colours stay true. Save cards sit on their own oak card. Panel text needs contrast of at least 4.5:1 against its panel (`UiPalette.readable_on()` and `semantic_text()` nudge a colour along its own ramp until it passes), bar fills at least 3:1 against their backing.
- UI scale setting: 100%, 125%, 150%. On touch devices the default is the smallest step that keeps Body text at 12 CSS px or more (Formula 1). Every screen must fit at 150% without clipping; panels wrap text and lists scroll.
- Touch targets: when the device class is Touch, every tappable element is at least `ceil(44 / S)` viewport px in both dimensions (Formula 2). Mouse and pad layouts may be denser.
- No screen-wide flash happens more than 3 times per second. "Reduce flashing" swaps flashes for outlines.

**2. Colour-blind safe signalling.** Each state pair differs by shape, text or position as well as colour.

| Signal | Colour | Non-colour cue |
|-|-|-|
| Health / mana | red / blue | heart / droplet icon, separate rows, bar heights 10 and 6 px |
| Critical / fumble | Spark / grey | "CRIT" / "FUMBLE" word, 8-ray crit star and starburst / cracked die icon |
| Check success / failure | green / red | "SUCCESS" with tick icon / "FAIL" with cross icon |
| Relic rarity | grey, green, blue, gold | rarity word on every card; border with 0, 1, 2 notches, boss relics a crown |
| Stat an item builds (rule 16) | Flame, Frost, Arcane light, Honey | stat icon (fist, feather, eye, tankard) and the stat's name on every chip; the HUD relic lip is colour only, its tooltip shows the chip |
| Map nodes | per type | unique icon silhouette per type, name in the focus tooltip |
| Reachable / unreachable node | bright / dim | outline ring and pulse / no ring, 50% opacity |
| Can / cannot afford | normal / red price | lock icon and "Not enough gold" |
| Low health | red pulse | cracked heart icon, heartbeat sound |
| Damage dealt / taken | Candle or Spark / Ember red | above the enemy / above the player with a minus sign |

Palettes must also pass a deuteranopia, protanopia and tritanopia simulation (art-director owns the actual colours).

**3. In-run HUD layout** (viewport px, scale 1.0).

| Element | Position and size | Behaviour |
|-|-|-|
| Health | heart 12x12 at (6, 6); bar 120x10 at (20, 7); "84/110" Micro at (144, 6) | Ember red fill with a Flame top row and a Blood bottom row, over Ink with a Wine lip, in an oak frame with mirrored end caps; a 1 px Candle line marks the end of the fill. Damage leaves an Oak "chip" segment that drains after 0.4 s; a hit flashes the fill Candle. Below 25% the heart cracks, the bar pulses at 1 Hz and a 1 px red frame that steps in at the bar's cut corners shows in every mode (Reduce motion and Reduce flashing keep the frame and drop the pulse) |
| Mana | droplet at (6, 20); bar 120x6 at (20, 23); value at (144, 19) | Slim bar with a Tan lip and a Slate lip over Deep. A tick mark on the bar shows the equipped spell's cost |
| Level and XP | "Lv 3" Micro at (6, 32); bar 100x3 at (40, 36) | On level up the bar flashes once and "LEVEL UP" in Straw appears over the player beside its 16 px Honey and Straw chevron (Gold, Spark and the starburst belong to crits alone) |
| Slots | weapon, spell, item, 20x20 each at x = 6, 30, 54, y = 44 | Spell slot hatched and dimmed when mana is short; input glyph under the spell and item slots (not on touch) |
| Gold, Embers, Luck | right-aligned at x_r (Formula 3), y = 6 | Coin and ember icons with numbers; Luck as 3 clover pips, filled or hollow |
| Relic strip | right-aligned at x_r, y = 22, 16x16 icons, 2 px gap | Up to 10 icons then "+N". A new relic pulses 2 s. Full list in Pause > Build |
| Wave | "Wave 2/3" Micro, top-centre (320, 6) | Hidden outside Fight and Elite rooms and while the boss bar shows |
| Banner | centre band y = 120 to 180, the ribbon label on the kit ribbon; pushed down to clear the boss box when the two would meet, and lifted above the combat pop-up column when that reaches it (it gives way only when there is no room under the top clusters) | "Room cleared", "Wave 2" (prototype announce style), 1.2 s |
| Boss bar | top centre, y = 4: the name (Body; Micro when it is wider than the bar) on an oak tag, the bar under it (up to 300x10, same colours as Health) and the phase studs off its right cap. Centred between the player's cluster (health, mana, XP badge) and the right cluster (Luck, Embers, gold, relics); it slides along the top when one side is wide, and drops under both clusters, centred, when the top is too full (large UI scale) | Notches mark phase thresholds; lit studs are the phases left; chip drain as health; a phase change flashes the fill Candle. Only in Boss rooms, where it takes the act line's place |
| Interact prompt | world space, 8 px above the interactable | glyph plus verb, for example "[E] Open" |

**4. d20 pop-ups.** Three sizes, by how much the roll matters.
- **Attack rolls** (every swing): no pop-up unless something happened. Critical: "NAT 20! CRIT" or "CRIT 19" (crit range shown, for example "19-20") in Spark beside the hand-drawn 16 px crit star, while the hand-drawn 7-frame starburst (48x48, 40 ms a frame) plays on the target. Fumble: "FUMBLE", grey, cracked die. 0.8 s. Setting "Show every attack roll" adds a small number on each hit. Combat pop-ups (crits, fumbles, rolls, LEVEL UP, save cards) stack above the player, newest nearest the head, and never overlap; the column steps aside from the room banner, or the banner lifts above it. They take their sizes from theme variations only (crits Number, LEVEL UP Body, rolls HUD, save cards Micro) and scale with the UI scale and the text size.
- **Saving throws** (in combat, no pause): a 1.2 s chamfered oak card with brass studs above the player: a 16 px die; what the save was against ("Save vs Spikes", or "Wits save" when the source has no name); then the natural roll, each modifier as a small tag with its stat icon and signed value ("+2"; a source that is not a stat shows its name, "+1 Old Hand"), "= 15 vs DC 12" (just "vs DC 12" with no modifiers), the verdict word (SAVED or FAILED) and a 2 px tick or cross. It is the only save readout: no world text repeats it.
- **Skill checks** (events, dialogue, Fortune Roll): a centre panel, game paused. The die tumbles 0.8 s, lands, then each modifier slides in 0.15 s apart: "14 + Charm 2 + Silver Tongue 1 = 17", then "DC 16 (Hard)" and the verdict word. Natural 20 and natural 1 show "NATURAL 20" or "NATURAL 1" whatever the modifiers. Accept skips straight to the result. If the check failed, the player has Luck and the check allows rerolls (`d20-resolution.md`), the panel offers "Spend a Luck token to reroll? (Luck 2/3)" with "Keep result" focused by default.

**5. Run map screen.** Opens after each node and from the `map` action (read-only, game paused). Header 24 px: act name, HP, gold, Luck. Rows run bottom (row 1) to top (boss) at the y values in Formula 4; nodes in a row are centred with 100 to 120 px spacing (positions from `run-map.md`). Node icons 24x24 with a 32 px focus ring. Taken path: solid line; possible paths: dotted; reachable nodes pulse. Focus moves only between reachable nodes; a tooltip at the bottom names the node and its reward type. Accept travels. On touch, the first tap focuses and shows the tooltip, a second tap on the same node or the "Go" button travels; only reachable nodes take taps, so overlapping hit areas of other rows never matter.

**6. Level-up perk choice.** Pauses the game; header "Level 4! Choose a perk". Three cards 184x236 at x = 28, 228, 428, y = 72: icon 32x32, name (Heading), tag line (Micro), description (Body, up to 6 lines), "Owned 1/3" for stacking perks. Left and right move focus; accept takes the focused card. Input lock per `input-and-controls.md` (0.4 s). Touch: tap to focus, tap again or "Take" to confirm.

**7. Event screen.** Art 200x150 at (16, 40); title Heading above; text Body in a panel x = 232 to 624; options listed below the text. An option with a check shows a badge and the odds: "[Charm, DC 12] Talk him down (need 10+, 55%)" (Formula 5). Options the player cannot take stay visible, dimmed, with the reason: "Requires 30 gold". Results show in the same panel with the effects listed ("+1 Luck", "-12 HP").

**8. Merchant screen.** Gold at top right. Stock as 64x72 tiles in a 4x2 grid on the left; a detail panel on the right shows name, description and price. If Charm changes the price, the old price is struck through beside the new one ("60 54"). Accept on a tile focuses the panel's "Buy" button; a second accept buys. Unaffordable stock stays focusable for reading, shows the lock icon and "Not enough gold". "Leave" is always the last focus stop.

**9. Pause menu.** Dims the game to 40% brightness. Items: Resume (default), Build, Map, Settings, Restart night, Abandon night, Save and quit. Restart night ends the night as an abandon and starts a fresh one at once (`run-restart.md`). Build shows weapon, spell, stats with modifiers ("Finesse +2"), crit range ("Crit on 19-20"), perks, every relic with its description, and the Tale card. Abandon night asks "Abandon this night? It ends as if you fell. You keep your Embers." with "Keep playing" focused. Save and quit says "Your night resumes at the start of this room." (runs save per node, `save-and-settings.md`).

**10. Settings.** Tabs: Gameplay (show odds as needed roll, percent or both; show every attack roll; damage numbers on or off; roll speed Normal, Fast or Instant; dialogue text speed; erase profile with a double confirm). Display (fullscreen, window scale, screen shake 0 to 100%, reduce flashing, UI scale). Audio (master, music, effects, ambience, voice blips). Controls (rebinding and touch settings from `input-and-controls.md`). Every change previews immediately; Cancel reverts the tab, Back keeps it.

**11. Title screen.** Boot shows the logo and "Press any button" (sets the device, unlocks browser audio). Menu: Continue ("Continue night 7, Act 2", only with a saved run), Enter the tavern, Settings, Credits, Quit (desktop only). A first boot shows a one-line photosensitivity notice before the menu.

**Dice tray (added 2026-12-07, scorecard lane dice-tray).** Under the level badge (below the wave line when that moves there), the next attack d20 at 32 px with a 2x numeral and a word: Next, CRIT (gold die, eight rays) or GLANCE (cracked Pewter die). With Luck to spend, the push_luck key or pad glyph, a horseshoe and "Reroll"; on touch a contextual LUCK button. Motion, flashing and colour-blind rules and numbers: `design/gdd/scorecard/dice-tray.md`, `balance.d20.tray.view`. Implementation: `DiceTrayHud`.

**12. End-of-night summary.** After the death fade and the bell (1.0 s), a full screen card: "Last orders." on death, "A hand won." on victory. Left: night number, Tale, how far ("Act 2, row 5"), time, what ended it (enemy icon and name). Middle: level reached, weapon, relic icons, crits, fumbles, checks passed ("5 of 7"). Right: Embers from rooms, then the gold line exactly as `run-economy.md` computes it ("87 gold: half is 43, makes 4 Embers"), then the total counting up over 1.0 s (accept skips). Bottom: "Something has changed in the tavern." when story flags changed; no spoilers. Accept returns to the tavern bar.

**13. Tavern prompts and dialogue.** Within interact range (`tavern-hub.md`) a patron shows name (Micro) and the prompt ("[E] Talk"; verbs: Talk, Read, Roll, Forge, Ledger, Descend). A speech-bubble "!" icon above a patron means unheard lines (Pillar 3). Dialogue box: panel 608x96 at (16, 256); portrait 64x64 at (24, 272); name Body at (100, 262); text Body from (100, 280), wrap width 508, up to 4 lines. Text types at 40 characters per second; accept completes the line, then advances. A bobbing chevron at the bottom right marks "more". Choices appear in a panel above the box; a choice with a check shows the same badge and odds as events. `map` opens a log of the last 50 lines. On touch, a tap anywhere advances; touch controls hide during dialogue. Plain replies take one tap; choices with a cost or check take two (tap to focus, tap to confirm).

**14. Key hints (added 2026-12-06 for the first friends play test).** On keyboard and mouse, a quiet strip along the bottom of every screen names the keys that matter there: keycaps drawn in code plus a Micro word ("[A][D] Move  [Space] Jump  [J] Attack ... [Esc] Pause"). It follows the moment: the scene's own controls, menu keys while the game is paused or a menu control has focus (tavern panels, level-up cards), Next and Close while a conversation is open. Keys are read from the live InputMap, so a rebind shows at once. On a gamepad it shows the pad's own glyphs for the same hints (see `input-and-controls.md`); it is hidden on a touchscreen until a key or button is pressed. Placement per scene keeps it clear of footers and buttons (inside the right of the run screens' status bar, bottom left on the title and the map, bottom centre in play). Hints that do not fit drop from the end. Implementation: `KeyHintBar` (overlay layer 96), `KeyHintModel`, `KeyCap`; config `ui.key_hints`.

**15. How to Play (added 2026-12-06, owner request).** A How to Play item on the title menu, between New night and Settings, opens an oak panel of eight short pages for new players: Basics (the night, start to finish), Fighting, Dice (crits, fumbles, checks, saves, advantage, Luck, the four stats), Tavern (who does what, the cellar door's three requirements), Cellars (the map and chamber types), Growth (XP, perks, weapons, relics, magic, gold and Embers), Foes (elites and bosses) and Controls (a table of every action for keyboard, controller and touch). Words live in `data/balance/how_to_play.json` and follow these GDDs; a `{token}` in the text names the input on the player's current device (keys from the live InputMap, so rebinds show; pad and touch names from the controls rows). Left and right, Q and E or the bumpers turn pages; up and down scroll; confirm reads on and closes after the last page; cancel, pause, the corner close button, a tap outside the panel and the back gesture close it. Footer Previous, Next and Back are for mouse and touch and never take focus. Implementation: `HowToPlayScreen`, `HowToPlayModel`.

**16. First-night help and decluttering (added 2026-12-06, playtest feedback).** Tips: during a player's first three nights (`data/balance/onboarding.json` max_runs) a short Tip card explains each thing the first time it appears: the tavern, each tavern panel, the run map, the first fight, elite, boss, event, merchant, hearth and treasure, each level-up choice, a newly learnt spell and the tavern after a death. A card pauses the game, names inputs for the current device, and offers Got it and Turn off tips. Each tip shows once; what was seen lives in the profile's `onboarding` record. The Gameplay setting "Tips for new players" turns them off, and turning it back on replays them all. Spells: a new spell gets its own tip (what it does, the cast input, its mana cost) and a small reminder plate under the HUD in fights until the first cast. Run map: the seed is hidden (ui.json map.show_seed), the legend lists only chamber types the player can see ahead (map.legend "ahead"), and Relics and Embers appear on the strip only once the player has some. Events: the player's stat modifiers show under the choices, with the stat the focused option tests underlined; the focused option's caption says what it gives ("You get: ..." or "Pass: ... Fail: ...") and flags the check with the player's best odds. Implementation: `TipOverlay`, `OnboardingModel`, `EventOutcomePreview`.

**16a. Teaching the first fight through play (added 2026-12-07, polish B item 7.1).** On a player's first night, while tips are active (rule 16), never on a Veteran night, and only until it has been finished, timed out or skipped once, the first cellar node (an Act 1 Fight entered first) is Mara's teaching room `a1_teaching_cellar` (rooms.json kind `teaching`, in no room pool). The swap happens at node entry in `RunFlow._node_state` with no random draw, so the map, the node's seed and every RNG stream are what the seed gave (unit-proved); the scripted first fight and Fortune Bad Company move on to the next Fight, and the room pays no clear reward. The room has no waves and never pauses. A straw-and-barrel training dummy (it never dies, rocks away from each blow, shows damage numbers and throws straw) stands on the floor; chalk prompts on the wall near where each thing matters show the key or pad glyph the player really has bound (the key hint strip's glyphs, live on device switch and Text size): Move, Jump, Drop down (the ledge), Attack, Heavy attack, Dash through, and Cast only while a spell is held. Each prompt ticks in Lichen with a small pop and chalk dust (no pop under Reduce motion) and a tick cue when the player does it. The door opens when the core prompts (Move, Jump, Attack, Dash) are ticked, after `timeout_s`, or when the skip input is held for `skip_hold_s` (a tap on the "Tap here to skip" mark on touch), so nobody is ever stuck; a one-line caption from Mara opens and closes the lesson. The key hint strip uses the `teaching` context. What happened is kept in the profile's `onboarding` record (`teaching: {done, how}`), which a new story keeps and switching tips back on clears. With the room in place the paused tips keep only what cannot be shown in the world (the d20 and checks, Luck, Embers, where to go in the tavern), each at most two short lines. Config: `balance.onboarding.teaching`. Implementation: `TeachingModel` (pure, unit tested), `TeachingLesson`, `ChalkPrompt`, `TeachingDummy`; sprite `assets/art/sprites/training_dummy/`.

**17. Stat colours (added 2026-12-06, owner request).** Everything the player can take in a run says at a glance which of the four stats it builds, in one colour per stat everywhere: Might Flame, Finesse Frost, Wits Arcane light, Charm Honey (`UiPalette.STAT_COLOURS`, art bible 4.3). The mark is the **stat chip**: a Soot plate in a 1 px Ink outline holding, for each stat, a 3 px band of the stat colour, the 16 px stat icon (fist, feather, eye, tankard) and the stat's name in its colour; a Training card says the gain instead ("+1 Might"). The stat colour never sits on parchment or touches a rarity frame: the chip brings its own Soot ground, so the frame keeps meaning rarity, the oak card keeps meaning a neutral choice, and Finesse's Frost cannot be read as the Uncommon frame (shape, icon and word tell them apart).
- *Where it shows.* Level-up perk, Training, Seasoned and spoils (boss relic) cards: centred between the description and the footer. Treasure kit cards: top right (icons only when two stats). Merchant: each tile at the bottom right (icons only; when the price row also carries a note such as "short" or "haggled" and the icons do not fit, the chip slims to its colour bands) and the info plate beside the name, always in full. Tavern Background panel: the stat icon on each open background and a "+1 Might" chip in the detail well. HUD relic strip: a 3 px lip of the stat colour under each relic icon (two halves with an Ink seam for two stats), and the relic tooltip shows name, rarity line, chip and description. A dimmed card (a capped Training stat, a sold tile) dims its chip. The accessibility name of a card or tile ends with the stat names ("Keen Edge, Might").
- *Text.* Names use the LabelMicro theme variation (the font switch and Text size reach them); only the font colour is overridden.
- *Tagging rule.* An item's stats come from its effects, not hand-written tags (`StatTags`). Each effect counts once, for: its own `stat` field ("trap" reads as Wits, "all" as all four), else its modifier key's stat (`ui.stat_marks.modifier_keys`), else its effect type's stat (spell casts and mana are Wits), else its buff id's. Only buffs count: a positive value, or a negative one for keys where lower is better (price, dash cooldown, damage taken). A penalty or a disadvantage never marks the stat it hurts. Stats are ordered by how many effects name them, ties in the fixed order Might, Finesse, Wits, Charm. A weapon reads its `scaling`: every stat at 0.4 or more, heaviest first. Seasoned is Might (max HP); a merchant whetting takes the carried weapon's stats; a Luck token is neutral.
- *Neutral rule.* An item that builds no stat, or more than two (the Twin-Faced Coin builds all four), shows no chip and no lip: it reads as neutral, like the oak card. Two stats show two segments.
- *Override.* An entry may carry `stat_tag` (a stat id, a list of up to two, or "none") when its effects cannot say it; the data schemas must list the field before an entry uses it. No shipped item needs one.

Implementation: `StatTags` (pure, unit tested), `StatChip`, `UiPalette.stat()`; config `ui.stat_marks`.

### States and Transitions

| Screen | Opens from | Pauses game | Closes to |
|-|-|-|-|
| Title | boot, Save and quit | n/a | Tavern or resumed run |
| Tavern HUD and dialogue | title, end-of-night summary | dialogue only | run map (cellar door) |
| Run HUD | entering a room | no | modal screens, pause, summary |
| Run map | node finished, `map` action | yes | next node, or back (read-only) |
| Perk, event, merchant, Hearth | game events | yes | Run HUD or run map |
| Skill-check panel | event or dialogue option | yes | the screen that opened it |
| Pause, settings | `pause`, focus loss, pad disconnect | yes | previous screen |
| End-of-night summary | death, boss of Act 3 beaten | yes | Tavern |

### Interactions with Other Systems

Reads player HP, mana, XP and level (`player-controller.md`, `progression.md`), attack and save results (`combat.md`, `d20-resolution.md`), map state (`run-map.md`), events and outcomes (`events.md`), stock and prices (`run-economy.md`), tavern interactables (`tavern-hub.md`), lines and flags (`dialogue-and-story.md`), settings (`save-and-settings.md`), glyphs and device class (`input-and-controls.md`), names, icons and `balance.ui` (`game-data.md`). It never changes game state itself; it sends the player's choice back to the owning system.

## Formulas

1. **Text size on screen.** `size_css = f * t * S`, where f is the role size in viewport px (11 to 28), t the UI scale (1.0, 1.25, 1.5) and S the CSS px per viewport px (`input-and-controls.md`, 0.89 to 4). Auto default on touch: smallest t with `13 * t * S >= 12`, that is t >= 12 / (13 * S). Example 568x320 phone: S = 0.8875, t >= 1.04, so t = 1.25 and Body text is 14.4 CSS px. On 1280x720 desktop S = 2.0, t = 1.0, Body is 26 px; at 1920x1080, S = 3.0 and Body is 39 px.
2. **Touch target.** `h_min = ceil(44 / S)` viewport px. Example: S = 0.8875 gives 50 px; S = 1.0417 (667x375) gives 43 px; S = 1.6 gives 28 px. List rows on touch are `max(20, h_min)` tall.
3. **Right cluster edge.** `x_r = 634` with no touch overlay; `x_r = 640 - (74 + 20) * c - 6` with it (c from the touch layout). Example c = 1.24: x_r = 640 - 116.6 - 6 = 517.
4. **Map row height.** `y_r = 318 - (r - 1) * 38` for r = 1 to 8 (8 is the boss): 318, 280, 242, 204, 166, 128, 90, 52.
5. **Shown odds.** `need = DC - M`, `P = clamp((21 - need) / 20, 0.05, 0.95)`, where M is the sum of all modifiers (stat, relics, perks, situational; range about -1 to +8) and the clamp reflects natural 1 failing and natural 20 succeeding. Example: DC 12, Charm +2: need 10, P = 11 / 20 = 55%. DC 20 with M = 0: need 20, P = 5%. "Need" is shown as "need 2+" at minimum and "need 20" at maximum.
6. **Bar fill.** `w = floor(W * clamp(v / v_max, 0, 1))`, but at least 1 px while v > 0. Example: 1/110 HP on a 120 px bar gives 1.09, so 1 px, never an empty bar on a living player.

## Edge Cases

- **Two pop-ups at once** (a save during a crit): both stack above the player, the older pushed above the newer; they never share a position. The column steps aside from the room banner; when it cannot (a wide save card at text size 150%) the banner lifts above it. Skill checks never happen in real time.
- **Many hits at once** (twin daggers, a crowd): each new damage number takes the first free slot beside or above the live ones, with 3 px of air side by side, so two numbers never overlap or read as one; when every slot is busy, the oldest number in the way ends early.
- **Level-up during a boss fight**: the perk screen waits until the room is cleared; the "LEVEL UP" text still shows at once.
- **Several level-ups at once**: perk screens queue; the header shows "Level 5! (1 of 2)".
- **Relic gained while the strip is full**: the newest relic takes the last visible place for 2 s, then the strip shows "+N".
- **Boss with no phase thresholds**: no notches. Boss name longer than the bar: wrap is not allowed, the name shrinks to Micro.
- **Luck reroll offered with 0 Luck**: not offered. Natural 1 that cannot be rerolled (`d20-resolution.md`): the offer is not shown.
- **Merchant stock sells out**: the tile shows "Sold" and stays as a focus stop so focus never jumps.
- **Dialogue line longer than 4 lines at 150% scale**: the writer must split it; the content test checks line length against the box at 150%.
- **UI scale 150% on a 568x320 phone**: perk cards stack 1 visible plus side arrows (carousel) instead of 3 across.
- **Window resized mid-run**: layouts recompute on the next frame; the touch layout and text scale re-evaluate.
- **Pad disconnects on the end-of-night screen**: it already waits for accept, so nothing extra happens.
- **An item builds no stat, or three or four** (rule 16): no chip and no HUD lip; it reads as neutral. An item whose only stat effect is a penalty (a higher price, disadvantage) is neutral too.
- **A two-stat weapon on a merchant tile**: the tile chip shows the two bands and icons only; the info plate's chip and the accessibility name give both names. If the tile is also too dear ("short") or haggled, the price, the note and the icons cannot share the row, so the tile keeps the note and its chip slims to the two bands (measured in the live font, so a larger text size slims sooner).
- **A new modifier key with no stat row in `ui.stat_marks`**: the item shows no mark for that effect, and the shipped-data unit test fails until the key is given a stat or listed as neutral.

## Dependencies

| System | Direction | What |
|-|-|-|
| `input-and-controls.md` | this depends on | device class, glyphs, modal lock, touch scale c and S |
| `game-data.md` | this depends on | names, descriptions, icons, `balance.ui` |
| `player-controller.md`, `combat.md` | this depends on | HP, mana, hits, crits, fumbles, boss phases |
| `d20-resolution.md` | this depends on | roll, modifier list, DC, verdict, reroll permission |
| `progression.md` | this depends on | XP, level, perk offers |
| `run-map.md` | this depends on | node layout, reachability, node types |
| `events.md` | this depends on | text, options, checks, outcomes |
| `run-economy.md` | this depends on | stock, prices, Charm discount, gold to Ember conversion |
| `tavern-hub.md`, `dialogue-and-story.md` | this depends on | interactables, interact range, lines, choices, unheard-line flag |
| `save-and-settings.md` | this depends on | all settings values, run resume point |
| All of the above | depend on this | they display through it and must send their data in the shapes above |

## Tuning Knobs

All in `data/balance.json` section `ui` unless stated.

| Knob | Key | Default | Safe range | Affects |
|-|-|-|-|-|
| Low-health threshold | `low_hp_pct` | 0.25 | 0.15 to 0.35 | When the warning starts |
| Chip drain delay | `chip_delay_s` | 0.4 | 0.2 to 0.8 | How readable a hit's size is |
| Crit text life | `float_text_s` | 0.8 | 0.5 to 1.5 | Clutter versus readability |
| Save card life | `save_card_s` | 1.2 | 0.8 to 2.0 | Same |
| Check tumble time | `check_tumble_s` | 0.8 | 0.3 to 1.5 | Drama versus pace (Fast halves, Instant is 0) |
| Modifier step | `check_mod_step_s` | 0.15 | 0.05 to 0.3 | Same |
| Text speed | `dialogue_cps` | 40 | 20 to 120 | Reading pace |
| Relic strip cap | `relic_strip_max` | 10 | 6 to 14 | HUD width used |
| Banner time | `banner_s` | 1.2 | 0.8 to 2.0 | Interruption length |
| Dialogue log length | `dialogue_log_lines` | 50 | 20 to 200 | Memory versus reach |
| Key hints on or off | `key_hints.enabled` | true | true or false | Whether the bottom key strip shows |
| Key hints opacity | `key_hints.alpha` | 0.6 | 0.4 to 0.9 | How quiet the strip is |
| Key hints per scene | `key_hints.scenes`, `key_hints.contexts` | see data | n/a | Which keys show where, and where the strip sits |
| Starburst frame time | `combat.fx.crit_frame_s` (`data/balance/combat.json`) | 0.04 | 0.03 to 0.06 | How long the crit starburst holds (7 frames) |
| Damage number rise | `combat.fx.number_rise_px`, `number_s`; crits `crit_number_rise_px`, `crit_number_s` | 8 px in 0.3 s; 12 px in 0.4 s | 4 to 16 px | How far numbers float before they fade |
| Damage number hold | `combat.fx.number_hold_s` | 0.25 | 0.1 to 0.5 | How long a number stays after it stops rising |
| Damage number stacking | `combat.fx.number_stagger_x_px`, `number_stagger_y_px`, `number_gap_px`, `number_rows` | 8, 10, 3, 4 | n/a | Where a new number goes when its spot is taken |
| Boss bar width | `ui.hud.boss_bar_w`, `ui.hud.boss_bar_min_w` | 300, 120 | 200 to 300 | Widest boss bar, and the narrowest before it drops under the clusters |
| Most stats on one mark | `stat_marks.max_marks` | 2 | 1 to 2 | Items building more stats than this read as neutral (rule 16) |
| Weapon scaling threshold | `stat_marks.weapon_scaling_min` | 0.4 | 0.3 to 0.6 | Which of a weapon's scaling stats it is marked with |
| Stat of each effect | `stat_marks.modifier_keys`, `effect_types`, `buff_ids`, `stat_aliases`, `lower_is_better`, `never_buffs` | see data | n/a | Which stat each effect marks, and which effects never mark |

## Visual/Audio Requirements

Art-director owns fonts (a pixel font legible at 10 px and clean at 125% and 150%), palette and icons; this doc owns sizes, positions and the non-colour cues. Sounds: die tumble and land, a bright sting on success or natural 20, a dull thud on failure or natural 1, coin on purchase, page turn on perk cards, heartbeat at low health.

## Game Feel

Crits feel like a punch: Spark text beside the crit star, the hand-drawn starburst on the target, the prototype's longer hit-stop. A failed check should sting but read as fair: the modifiers are on screen before the verdict.

## UI Requirements

This document is the UI requirement. Per-screen UX specs may follow in `design/ux/` and must not contradict it.

## Cross-References

`input-and-controls.md`, `game-data.md`, `player-controller.md`, `combat.md`, `d20-resolution.md`, `progression.md`, `run-map.md`, `events.md`, `run-economy.md`, `tavern-hub.md`, `dialogue-and-story.md`, `save-and-settings.md`, `design/accessibility-requirements.md` (to be written).

## Acceptance Criteria

1. No text on any screen renders below 10 viewport px (automated scan of Label and RichTextLabel font sizes).
2. On a 568x320 CSS touch viewport, UI scale defaults to 125% and every tappable element measures at least 44x44 CSS px (automated over 568x320, 667x375, 844x390).
3. Every screen at 150% UI scale on 640x360 shows no clipped or overlapping text (screenshot per screen in `production/qa/evidence/`).
4. With a greyscale filter, a tester can tell health from mana, crit from fumble, success from failure, every map node type and every relic rarity (playtest checklist, 10 of 10).
5. A skill check with roll 14, Charm +2, a +1 relic against DC 16 displays "14 + Charm 2 + [relic name] 1 = 17", "DC 16 (Hard)" and "SUCCESS".
6. An event option at DC 12 with Charm +2 shows "need 10+, 55%"; at DC 20 with +0, "need 20, 5%" (unit test of Formula 5).
7. A player at 1 HP shows a 1 px health fill and the cracked heart.
8. Accept during the die tumble skips to the full result within one frame.
9. On a failed rerollable check with Luck 2, the reroll offer appears with "Keep result" focused; with Luck 0 it does not appear.
10. Taking two level-ups from one kill shows two perk screens in order, labelled "1 of 2" and "2 of 2".
11. Every HUD and menu glyph changes to the new device's set within one frame of a device switch.
12. On touch, one tap on a reachable map node only focuses it; a second tap travels. A tap on an unreachable node does nothing.
13. The end-of-night summary's Ember line matches `run-economy.md`'s result for 0, 9, 10, 87 and 999 unspent gold.
14. "Reduce flashing" on: no full-screen flash occurs during a crit, level-up or low-health state (screen capture review).
15. On keyboard and mouse, every scene in the catalogue shows its key hints without overlapping a footer or button, the pause menu swaps them to menu keys, and a gamepad press swaps them to that pad's glyphs within one poll (unit tests of `KeyHintModel` plus screenshots in `production/qa/evidence/ui/key_hints/`).
16. In a Boss room at UI scale 100%, 125% and 150%, at text size 150% and in a 640x360 window, the boss name, bar and phase studs sit at the top centre (or, when the top is too full, centred under the clusters) and overlap none of the health, mana and XP rows, the XP badge, the Luck tokens, the relic strip or the room banner (unit tests of `HudLayout.boss_box` and `HudLayout.banner_top`, plus screenshots in `production/qa/evidence/ui/hud/round3/`).
17. Six damage numbers on one spot within 0.3 s give six numbers whose rects, and the space they still rise through, never overlap (unit test of `CombatFx.free_offset`); each fades as one piece.
18. A save shows exactly one readout, the HUD save card, and it names what the save was against when the source has a name (screenshot).
19. Every shipped perk, relic, spell, consumable and weapon resolves to one or two stats or to neutral, the same on every call; every buffing modifier key in the data has a stat or is listed as neutral; Keen Edge is Might, Eagle Eye Finesse, Cellar Lantern Wits, the Shortsword Might and Finesse, the Twin-Faced Coin neutral (unit tests `stat_tags_test.gd`, `merchant_stat_tile_test.gd`).
20. The four stat colours are distinct, none is a reserved colour (Gold, Spark, Candle, Ember red, Lichen, and the crit, failure, success, hostile and damage colours), and each reads at 4.5:1 or better on the chip's Soot (unit test `stat_colours_test.gd`).
21. With a greyscale filter, a tester names the stat of every level-up, Training, spoils, treasure and merchant offer from its icon and word alone (playtest checklist); screenshots in `production/qa/evidence/ui/stat_colours/` show the chip on each, and the stat lip on the HUD relic strip.

## Open Questions

- Should odds show by default, or only after the first event (to keep early mystery)? Recommended: both on by default (Pillar 2).
- Damage numbers on by default? Recommended on; Christian to confirm.
- Stat marks (rule 16) are not yet on the hearth weapon upgrade card, a HUD perk readout or the pause Build view (rule 9), because those do not exist or are owned elsewhere; when built they should use `StatChip` and `StatTags`.
