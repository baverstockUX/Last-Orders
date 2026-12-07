# Title painting "threat" (polish pass 5, 2026-12-07)

The owner's brief: the title was too calm, and code-drawn overlays read as
decoration. The cellar threat is now painted into the title background.
Cosy above, wrong below: the cellar's arch beside the outbuilding is burst
open, its doors thrown aside, roots out over the verge, a sickly light on
the wall and the puddles, and something large in the dark with its hands on
the road.

## Files

| File | What |
|:-|:-|
| `../threat.png` | The painting, 640 x 360. Outside the repainted region it is `assets/art/backgrounds/title/far.png` pixel for pixel, so every light, smoke and rain anchor still lines up. |
| `../threat_light.png` | Patch from the lightning frame: wall, arch, doors, mud and puddles lit hard. Drawn at stepped alpha for the breathing light. |
| `../threat_creature.png` | Patch from the lightning frame: the thing risen in the arch. Shown for the flash of the big beat. |
| `../threat_roots.png` | Patch from the lightning frame: the roots along the verge lifted. |
| `build_threat_painting.py` | Rebuilds all four from the raw frames and prints where the patches sit. |
| `threat_meta.json` | The build's measurements. `src/ui/title/title_breach_art.gd` holds the same numbers; the build prints whether they agree. |
| `raw/` | The generations as downloaded (1280 x 720). `.gdignore` keeps them out of the Godot import and the export. |
| `paint_cellar_threat.py`, `paint_underglow.py` | Generators of the earlier code-drawn overlays. Still used by the "calm" background. |

`far.png` is untouched. `data/balance/ui.json` `ui.title.background` picks
`"threat"` or `"calm"`; debug builds take `--title-background=calm`.

## Steps

1. Generations (ElevenLabs flow `p3LPBNTelvEgx8vqCB25`, the title flow; model
   `gpt-image-2.5-sunburst`, 16:9, 1K, high; 3 images, about 433 credits each,
   about 1,299 credits in all; none re-run):
   - Calm frame: an edit of the shipped title generation
     `DEZ9RfAkbJYtuyAYYA6c` (pinned as node `A4gjd1vewut3aBr3MEia`), two
     variations on node `K346KB7Hx3KKrCcHUfFf`: `uHJTA7HVbBdKxZP9Hn5Y`
     (used, `raw/title_threat_B_uHJT.png`) and `vczuKm58FhvKTWRtFCC4`
     (unused, `raw/title_threat_A_vczu_unused.png`).
   - Lightning frame: an edit of the calm frame, one variation on node
     `4JEgNODeFZfW0St7rlLN`: `FJRXiq5oinOGkJpEFaOF`
     (`raw/title_threat_flash_FJRX.png`).
   Both came back aligned with `far.png` at offset 0, 0. Prompts below.
2. `python3 assets/art/title/_source/build_threat_painting.py` from the repo
   root (needs numpy, Pillow and `tools/asset-pipeline/scenepix.py`):
   3 x 3 median, area resample to 640 x 360, quantise in Lab to the master
   palette (no Arcane, no Ember red, no pale neutrals) plus the Cellar Mould
   ramp, clusters under 3 px merged. Pale warm lights are allowed only in
   the two lantern boxes, so the cellar's light lands on the Mould ramp. The
   usual `cleanpix` stage is not run: it accepts one accent ramp and this
   picture carries Hearthlight (the windows, as before) and Mould.
3. Composite: `far.png` outside `MASK` (11.4% of the frame is repainted),
   the calm frame inside it. By hand: the eyes are cleared and set as clean
   3 x 2 eyes on the grid; one stone of half-light on the inn wall above and
   below the barrel so the light steps down; no Hearthlight or flame colour
   is left inside the two reflection rects of `TitleLights.REGIONS` the
   repaint removed (the right downstairs window's and the wall lantern's),
   so the flicker shader has nothing to repaint there.
4. The lightning frame is cut into the three patches over the same region.
   Under the risen thing the light patch is the calm pixel one Mould step
   up, so the breathing light has no hole where the thing will be.
5. `godot --headless --path . --import` writes the `.import` files (same
   parameters as `far.png.import`).

## Prompts

Calm frame (2 variations):

> Edit this pixel art game title background (an old timber-framed inn at
> night). Intended use: title screen of a 2D pixel art game; the mood becomes
> "cosy above, wrong below". Change (only the lower right of the picture: the
> small slanted wooden cellar hatch beside the stone annexe, the grass in
> front of it and the stretch of wet muddy road below it, between the second
> barrel and the fence): 1. The cellar hatch is burst open from below: its
> plank doors splintered and thrown aside, one door hanging off a hinge,
> broken planks on the grass. 2. Under and in front of it the ground has
> collapsed into one wide jagged pit that eats into the road, about a quarter
> of the picture wide, with broken stone steps and the top of a dark brick
> cellar vault visible inside the pit. 3. Something big is climbing out: a
> huge hunched black silhouette half-seen in the darkness of the pit, only
> its back and shoulders, with a cluster of five to seven small glowing
> yellow-green eyes, and two large dark clawed hands with long hooked fingers
> gripping the broken edge of the road. Suggestive, not gory: a shape, eyes
> and claws, no blood, no face detail. 4. Sickly yellow-green light (mould
> green, colour around #B8B254 and #94B04A, darker #4F6B2E) pours up out of
> the pit in flat stepped bands: it lights the rim of the pit, the underside
> of the stone annexe wall and the lower stones of the inn wall next to it,
> and makes long yellow-green reflections in the puddles of the road in front
> of the pit, beside the existing orange window reflections. 5. Several thick
> dark roots or tendrils with yellow-green lit top edges creep out of the pit
> across the mud and grass towards the inn door and towards the bottom of the
> picture, and deep claw scratch marks score the mud. 6. A small dropped
> lantern lies on its side on the road near the pit, still burning warm
> orange. Preserve: everything else exactly as it is, pixel for pixel where
> possible: the inn, its roof, chimney, all the warm orange windows, the door
> and its glow, the hanging sign, the barrels and bench, the stone annexe and
> its wall lantern, the fence, the bare tree, the sky and clouds, the left
> side of the road and grass, the framing, camera, scale and layout. The
> upper two thirds of the image stay warm, calm and inviting. Keep the far
> right edge (the fence and tree) and the top of the image unchanged and
> uncluttered. Style: the same hand as the original: chunky hand-made pixel
> art, large hard-edged square pixels on a coarse grid (the whole image about
> 320 pixels wide), big deliberate flat clusters, 3 flat tones plus 1
> highlight per material, no anti-aliasing, no blur, no soft glow haze, no
> gradients, no scattered single pixels. Constraints: no rain, no text, no
> letters, no logo, no watermark, no border, no extra buildings or
> characters, no smoke or fog added.

Lightning frame (1 variation):

> Edit this pixel art game title background. Intended use: the second
> animation frame of the same scene, shown for a split second when lightning
> strikes, so it must line up exactly with the first frame. Change (only the
> stone cellar archway in the lower right, the creature in it and the light
> coming out of it): 1. The creature has heaved itself further up and out:
> its huge hunched back, shoulders and a blunt head now fill the whole
> archway and bulge out past the arch stones, its two long arms planted wide
> on the mud with the same clawed hands. It is still a dark shape, but now
> hard rim-lit along its back, shoulders, arms and knuckles in pale
> yellow-green, so its form is clearly readable. A cluster of nine glowing
> pale yellow-green eyes of different sizes, wide open. A dark open mouth as
> one jagged shape under the eyes, suggestive, no gore, no blood. 2. The
> yellow-green light pouring out of the archway is much stronger: the arch
> stones, the stone wall above, the thrown-open hatch doors, the claws, the
> mud rim and the puddle reflections in front are lit bright pale
> yellow-green (around #DCD98E and #B8B254) in flat stepped bands. 3. Two of
> the roots near the arch lift off the ground with curled tips. Preserve:
> everything else exactly as it is, pixel for pixel: the inn, roof, windows,
> door, sign, barrels, bench, the wall lantern, the dropped lantern, the
> fence, the tree, the sky, the road, the framing, camera, scale and layout.
> The position, size and shape of the archway, the two broken hatch doors and
> the two clawed hands stay exactly where they are. Style: the same hand:
> chunky hand-made pixel art, large hard-edged square pixels on a coarse grid
> (the whole image about 320 pixels wide), big deliberate flat clusters, 3
> flat tones plus 1 highlight per material, no anti-aliasing, no blur, no
> soft glow haze, no gradients, no scattered single pixels. Constraints: no
> rain, no lightning bolt, no text, no logo, no watermark, no border, no
> extra characters.

## What moves (TitleBreachLayer, finished 2026-12-07)

Only the painting's own pixels and the three patches: the light patch at a
stepped alpha (it breathes and swells before a beat); the five painted eyes
stay awake, blink and glance, four more open on the eyes hint after every eye
has gone out for a moment; the roots patch on the feeler and the tendrils
hint; each hand a rect of the painting moved one pixel (`TitleBreachArt.HANDS`);
rats along `TitleBreachArt.RAT_PATH`; the creature patch with the light whole
on the big beat's lightning. Reduced motion: light and blinks only. Reduce
flashing: the creature rises and sinks in steps and is never held. The
hanging-sign menu is kept right of art column 500 (`ui.title.menu.board_w`,
`right_px`) so it never covers the arch or the creature patch (ends at 498).

## Revision 2 (2026-12-07, after the art critic's 7 of 10)

No new generations: everything below is done by `build_threat_painting.py`
on the same two raw frames, and by the title's scripts.

- **The light falls off.** Mould steps are stepped down in bands by distance
  from the arch mouth (`FALL_CALM`, `FALL_FLASH`) and are gone about 70 px
  away. The annexe's wall is redrawn in courses like its battlements
  (`paint_wall`): each stone one flat tone from its distance to the arch
  (`WALL_CALM`, `WALL_FLASH`), plain night stone no lighter than Dusk N4
  beyond (art bible 4.5). The strong light is on a ring of voussoirs
  (`paint_arch`), in the arch and on the road's lip in front (`LIP_LIGHT`).
  The half-lit stones on the inn wall are gone: outside the mask the painting
  is `far.png` exactly.
- **The ground is tidied** (`tidy`): matched to a short list of mud, puddle,
  grass and Mould tones, majority-filtered, clusters under 9 px merged.
- **The thing is redrawn, not kept from the generation.** Calm: two great
  eyes (3 x 2, Mould 6) and three pinpricks; each hand an Ink mound with three
  thick talons hooked over the lit lip, a Mould 4 rim on the knuckles and the
  talons. Lightning frame: an Ink silhouette (head between shoulders, a back
  that fills the arch, arms out to the hands) with a 2 px Mould rim along the
  head and shoulders (art bible 4.6 rule 3), the same two great eyes, and a
  mouth with the teeth of both jaws.
- **Palette.** Hearthlight and Mould in one file is a written exception in
  art bible 4.2 for these four files. 35 colours: `far.png`'s 29 plus the
  six Mould steps.
- `threat_meta.json` now also holds the hands' rects (`TitleBreachArt.HANDS`).
- Evidence: `production/qa/evidence/polish-a/p5-title/` (`capture.sh` there
  re-takes every shot; `calm-background-old.png` is `far.png` at 2x, nothing
  drawn over it).
