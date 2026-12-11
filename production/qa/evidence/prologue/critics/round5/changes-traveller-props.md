# Prologue art, round 5: traveller and props lane

Answers the traveller (item 8) and props (item 7) sections of `critics/round4/critic-a.md` (A) and `critic-b.md` (B), as the union of both critics' fixes, plus the coordinator's four top issues. Scripts: `assets/art/_wip/prologue/traveller.py` and `props.py`. Rebuilt with `python3 build_prologue.py traveller props check`.

All coordinates are 1x pixels in the shipped PNG, checked by reading its pixels with PIL (palette-name dumps), not the script.

Previews in this folder, on an Umbra N3 ground: `props_1x.png`, `props_4x.png`, `props_6x.png` (shrine, waymarks 7, 5, 3, 1, wet waymark 1); `traveller-small_strip_1x.png`, `_4x`, `_6x` (4 walk frames, then the idle).

## Invariants

| Check | Result |
|:-|:-|
| Names and sizes | Unchanged: strip 192 x 48, idle 48 x 48, shrine 36 x 55, waymarks 24 x 32. Cart, signpost, tree and far light are not edited. |
| Alpha, palette, trio | Binary alpha, 0 off-palette pixels and no F5/F6/N8 trio in every traveller and prop file (check.py). |
| Orphans | 0 in every traveller and prop file (check.py). |
| Traveller anchor | Heights 35, 34, 35, 35 px (top row 13, 14 on the down frame); bottom row 47 in every frame; faces right. |
| Determinism | Two rebuilds give byte-identical files (md5). |

## 7. Props

| Fix | Change and pixel check |
|:-|:-|
| Tallies count (A7.2, B7.2, coordinator 1) | The five-gate slash is gone. Each stone carries its true count of separate cuts: one Soot N2 row 3 px long from the left edge (against the Ink outline), a Pewter N6 lip on the row under it, and lit stone between. Shipped cut rows: 7-stone 5, 8, 11, 14, 17, 20, 23 (7 cuts, 3-row pitch, all the 24 x 32 canvas allows); 5-stone 8, 12, 16, 20, 24 (5 cuts); 3-stone 10, 14, 18 (3); 1-stone 14 (1); 4-row pitch on the last three. Counted from the PNG rows holding 3 or more N2 pixels: 7, 5, 3, 1. At 1x (`props_1x.png`) the 7-stone is a dense ladder and the 5-stone a sparser one, so they look different. The cuts are horizontal (1 px thick, 3 px long) rather than vertical strokes: 7 vertical strokes with lit stone between need 13 px or more, wider than these stones, and a horizontal cut has an upward-facing lip that the top light catches. |
| Dice cup (A7.1, B7.3, coordinator 2) | A tall, conical leather cup tipped on the ledge, 10 px long (x 3 to 12). Its lower side lies flat on the ledge (row 29, the ledge top is row 30); its upper side rises in steps from the closed Bark W1 end (x 3, rows 26 to 29) to the mouth (rows 23 to 29), so the sides converge. The mouth faces the die as a closed upright oval: Tan W4 ring x 9 to 12, rows 23 to 29, round a 2 x 4 Ink void (x 10 to 11, rows 24 to 27), with 2 Honey W5 pixels on its top (one alone is swept as an orphan). Oak W3 top line, Dark oak W2 body, Bark W1 underside, no bands. Its closed end sits on the ledge (ledge from x 3), not past it. The die (x 14 to 16, rows 26 to 29) sits one clear column from the mouth; the cup's Ink edge no longer cuts into the candle. |
| Top light only (B5.2, B7.1, coordinator 3) | Waymarks: the left-lit and right-shade columns are gone; both sides are the body Ash N4, the crown's top row in each column is N6 with N5 under it, right across the stone (the round 4 crown light stopped at the peak). Underside rows stay N3. Shrine: the left N5 and right N3 shaft columns are gone (both sides N4 from row 36 to 46, F1 only where the ribbon crosses); Umbra N3 rows under the cap's eave and under the ledge; ledge top N6; both niche jambs in Ink shade (no lit right jamb); the roundel lit on its top row (N6) and shaded on its bottom row (N3), no longer top left. |
| Cap (B7.3) | A plain pitched gable (one slope each side, N6 on both slopes, N2 eave underside), no stepped overhang, so the stone-lantern read goes. Ball finial kept. |
| Ribbon (A7.3) | 2 rows, F2 over F1 (shipped rows 34 and 35), with the knot above; tails to row 42 with a 1 px kink each. |

## 8. Arrival traveller

| Fix | Change and pixel check |
|:-|:-|
| Scarf tail (A8.1, B8.1, coordinator 4) | A short, 2 px wide cloth tail hangs down the back from a knot under the cowl (row 24, x 19 to 22). Rows 25 to 30, it steps back 1 px every 2 rows: frame 0 root x 18 to 19 at row 25, tip x 15 to 16 at row 30. Measured centre to centre that is 59 degrees from horizontal on the flicked frames (contact, passing) and 68 degrees on the settled frames (down, up, idle). Only its last 2 rows break the back silhouette; above that it lies along the cloak's edge, replacing the Straw rim there. The flap moves only those 2 rows, by 1 px frame to frame (tip x 15, 16, 15, 16 before the down frame's 1 px drop). Colour is cloth, clearly not the cloak: Honey W5 outer column and Tan W4 inner column, the last 2 rows Tan W4 and Oak W3, against the cloak's Ash N4 and Dusk N5. The front wrap (rows 22 and 23) has a 1 px Oak kink where it turns round the neck. |
| Hood (A8.3, B8.2) | A soft rounded hood with no brow, peak or visor: the front edge steps back from the crown (row 13 shipped, 4 px wide) into a dark opening 2 px deep with the Tan cheek inside it. The hood's back drapes over the shoulder as a cowl to row 23 (3 to 4 px wide, Straw rim on its back edge), and the scarf knot sits directly under it at row 24, so hood, knot and shoulders read as one shape. (The planned N3 underside on the cowl is covered by the knot; not shipped.) |
| Front rim (A8.2) | The H4 Hearthlight rim runs only on the upper chest (rows 24 to 28 below the H5 hood rim), is broken under the arm, and returns as 2 pixels on the hem's front corner. |
| Stride (B8.3) | The front hem lifts 1 row on the contact and passing frames (front hem row 39), so the stride shows 1 more px of leg. |

## Not changed

Walk timing (planted foot 3 px back a frame, 12 px a cycle). Cart, signpost, tree, far light. The lane placement note (A8, B8.4) is game layout, not art.

## Known limits

The 7-stone's 3-row pitch is the tightest the canvas allows for 7 cuts; at 1x it is a clear ladder of 7 but denser than the others. The stones' right edges keep their small chipped steps from round 4.
