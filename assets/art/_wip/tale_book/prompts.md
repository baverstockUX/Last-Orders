# Tale book and tavern props: sources

Sources in `gen/` are 512 x 288 previews from ElevenLabs gpt-image-2.5
(four variants per prompt, the best kept). The full-resolution files were not
downloaded; the previews are enough for the target sizes.

| File | What was asked for (summary) |
|-|-|
| dresser.jpg | Oak Welsh dresser with pewter plates, jugs and bottles, front view, flat magenta backdrop |
| kegs.jpg | Pyramid of oak ale kegs with iron hoops and taps, a grain sack beside them, magenta backdrop |
| ysolde_table.jpg, portrait.jpg, ghost_table.jpg | Superseded: these three props are hand-drawn in `props_hand.py` |
| vig_<tale>.jpg | Woodcut book illustration in brown ink on parchment, one per Tale, showing its scene (see data/tales.json ledger_text) |

Pipelines: `props.py` (pixelize, despeckle, tidy), `props_hand.py` (hand-drawn props),
`book.py` (book art and the woodcut plates). Run each from the repo root.
