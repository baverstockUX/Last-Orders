# Lane 7C "Fix up the place": art self-review notes

Props by assets/art/_wip/polish_b/tavern/props.py (contact.png, wall_*.png from sheet.py).
In-game captures: room_none_* (empty), room_half_* (6 of 11 jobs), room_all_* (all jobs, six trophies),
buy_sconces_* (purchase moment), trophy_* (ceremony), cat_stretch, panel, panel_text150, menu_mara, buy_reduced_motion.

Round 1 (palette and trophies). Palette audit of every prop: the Croupier, Champion and Choirmaster trophies used the
Hearthlight ramp for gilt and pips beside their own accent ramp (two ramps). Gilt and chip pips moved to master
golds (w4); every prop is now master plus at most one ramp (guarded by upgrades_data_test). Trophy rows lowered
(y 30/64/98) so the top row clears the HUD caption and the chimney's dark crown; a soft hearth glow added once a
trophy hangs, since the top row read as black silhouettes under the room's CanvasModulate.

Round 2 (the leak). The split beam at the ceiling (y 17) was invisible in game: unlit, dark brown on dark timber, and
the drip and bucket sat on the keg stack. Moved the beam down onto the lit wall right of the second hearth, the bucket
to the floor, made the drop 3 px with a C6 highlight, and added a faint grey storm light through the hole (gone once
mended). Before and after now both read at 1x.

Round 3 (layering and consistency). Bunting on the second tile ran behind the founder's portrait (a gap in the string):
bunting moved to the mid layer so it drapes over the frame. The cat was on the back layer, so its stretch never ran and
the logs could cover it: now mid. The second wall tile kept its old stools and bare bar while the first was fixed up:
the stools and the bar rail now go on both tiles.

Honest gaps: the hammer-tap cue is an alias of dice_knock (no real hammer sound in the library); the beam stays
subtle in the dark corner by design; the bell by the cellar door overlaps the notice board's lower left corner.

## Revision round (after critic r1)
Round 1 (redraws). sconce-dead is now the lit sconce gone cold: flat tarnished Hearthlight disc with a lit rim, a 3-row candle stub with a bent black wick and wax over the lip (no moss, no globe shading). tip-stool: a clear jar read by its edges (Frost highlight, Night far side, lip, cork) over the dark room, a heap of Gold coins inside, no label. beam-broken: both halves sag into a V, splinter teeth reach into the break, the black spike and stain are gone (drip now falls from (33, 18)). bar-cask: lit Bone/Honey arc on the hoop and head top left, a two-step shadow crescent low right. window-mended: the broken diamond is new glass in a pale Honey putty bead with Frost and firelight glints; the thyme moved to the left of the sill.
Round 2 (trophies, layout). Plain shields: Ink outline, oak rim one step lighter, Hearthlight top lip; the bell went to master Frost/Night verdigris and the plume and card backs to master Arcane, so each mount is master plus Hearthlight only. Crown tips are an even 2-1-2, the gnaw moved to the band; Veteran ribbon tails 2 px shorter. Bunting is now 96 and 76 px swags hung post to post across bays at y 31 (438, 522, 1161): nothing over the founder portrait, clear of both HUD boxes in the 320/960 views, the right swag ends at 1257 (no edge clip). The larder is one compact 48 x 42 rail (thyme, ham, sausages, onions) at (893, 44), 9 px right of the portrait, never under the objectives HUD (x >= 810). Desc text updated.
Round 3 (sitting in the painting). Pennant dyes one step down (no Candle white). Every prop and trophy draws through scene.prop_tint [0.84, 0.78, 0.74] and wall-hung pieces cast scene.prop_shadow (1, 1) at 0.45, so they share the painting's value range and sit on the wall rather than on the glass.
Honest gaps: the foreground parallax lantern silhouette can cross the top-right trophy (seen in trophy_veteran_5.0); the beam's right half sits under the foreground beam silhouette.
