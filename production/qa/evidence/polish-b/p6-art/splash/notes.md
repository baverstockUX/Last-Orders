# Lane 6D, boss splash cards (plan item 6.4): self-review notes

14 cards (6 bosses, 8 Veteran forms). Each is two layers: a 384 x 96 backdrop and a 128 x 120
figure that stands on the card's near end and breaks 24 px out of its top. Generator:
`assets/art/_wip/polish_b/splash/` (`build.py` writes the PNGs and the sheets here; `kit.py` is the
rig; one module per boss family). Figures use master plus one accent ramp (M Act 1, T Act 2, V Act 3,
H for the Lantern-Keeper as a patron); backdrops master plus the act ramp.

Files here: `sheet_<family>_4x.png`, `sheet_all_1x.png`, `sheet_all_2x.png` (contact sheets on the
room wall colour); `ingame/` (the nine bosses and forms reachable with `--route=boss_room --act=N
[--boss-form=<id>]`, captured mid-entrance); `bench/` (every card through the real entrance code in
`src/gameplay/rooms/dev/splash_bench.tscn`: `card_<id>.png`, mirrored `right_*`, Text size 150%
`text150_*`, Reduce motion `reduce_motion_*`, and the slide-in strip `slide_gilded_king_0..5`).

## Round 1
- First rig shaded parts with the sprite pipeline's column bands: flat slabs. Replaced with dome
  shading per part (distance field, Lambert against a top key, cut into 3 tones and a highlight),
  cast shadows under front parts and selective lines. Still read as balloons with tiny heads.
- Redrew every figure face-first: heads 36 to 44 px tall, faces built from separate planes (brow,
  cheek, nose, jaw) so they catch the top light; props moved to break out of the card top.

## Round 2
- Rat King: open mouth with long incisors, lumped ermine collar with tail tips, ears moved back,
  lit top plane on the muzzle. Champion: bigger head with jaw, cheekbone, moustache and smirk under
  the brim's shadow. Lantern-Keeper: lantern now hangs from the fist instead of sitting on it,
  lighter skin so the eyes read. Croupier: collar rebuilt as two petals over a dark lining, smile
  moved onto the face, a gold trim line that crossed the hand removed. Choirmaster: bell sleeve and
  hand; the Bellwether's bell made teal bronze (it merged with the bone robe).
- Card widened from 320 to 384 px so every name sets in the title blackletter on at most two lines
  beside the figure ("The Ratcatcher Warden" was the limit); a name that still cannot fit drops to
  the heading role.

## Round 3 (in game)
- Champion coat lifted one step (it sank into the Velvet band behind it); stand collars on Champion
  and Croupier to shorten their necks; High Roller gets gold lapel piping.
- Rat King whiskers shortened: they ran under the first letter of the name.
- Exit: the card slid away while the name faded in place; it now fades where it stands.

## Honest scores (out of 10, as a stranger would judge a shipped game)
| Card | Score | Why not higher |
|:-|:-|:-|
| cellar_warden | 6.5 | Good face and hood; raised arm is a tapered post, cloak forms are simple |
| iron_warden | 6.5 | Helm and pauldron read; same arm |
| ratcatcher_warden | 6.5 | Net and rat are clear at 1x; net is a flat overlay |
| rat_king | 6 | Reads at once; head is one dark mass, cape is flat |
| plague_king | 6 | As above; cough is three small lobes |
| gilded_king | 6 | Coins and tooth help; cape is loud |
| drowned_choirmaster | 7 | Best face of the set; baton arm is stiff |
| tidal_choirmaster | 6.5 | Wave collar reads; otherwise a recolour |
| bellwether | 6.5 | Horns carry it; bell is half hidden behind the cowl |
| lantern_keeper | 7 | Warm lantern on cold card works; face is small in the hood |
| croupiers_champion | 6.5 | Cards and brim read; body is a symmetrical block |
| high_roller | 6.5 | Hat and dice are clear; hand under the dice is a lump |
| loan_champion | 6 | Note of debt reads as paper, seal is small |
| croupier | 6.5 | Mask, smile and d20 are strong; right collar petal hides behind the hand |

None of these reaches the 8/10 bar in my judgement: they are clean, on palette and readable, but
they are shape-built busts with stiff frontal poses, not hand-painted illustration. The card
framing, lettering fit and motion are solid. Switch: `rooms.moments.splash.enabled` false restores
the plain name card (or remove one id from `cards` to drop that card only).

## Revision round (after critic R1)

Method change: the rig gained sculpted parts (`kit.py` relief helpers: `ball`, `bump`, `ridge`, `strand`, `face`,
`facing`). A head is now a height field (skull, brow, sockets, nose wedge, cheekbones, hollows, chin) turned
three-quarters and lit from the top left with 5 tones and its own thrown shadows, as hal.png and brenna.png are
built (big dark planes, few highlights, a lit nose and cheek). Cloth takes fold ridges instead of ruled lines.

Round 1 (rebuild every head, match the fight):
- Croupier: rebuilt to the in-game sheet and 6C's Likeness note. Tilted, waisted top hat with a lit side, gold band
  and tucked card; porcelain mask with brow, sockets, nose and cheekbones; a real open grin with teeth; purple cheek
  diamond; collar wings; bow tie and shirt front; glove with shaded fingers.
- Champion family: sculpted gaunt face under the cap's shadow. High Roller wears the cap (no top hat) with dice in
  the air; Loan Champion keeps the coat, with a note spiked on the rake.
- Wardens: the orc-in-a-hood was not the fight's figure. Now the stone hump with mould and a pale brute head (brow
  shelf, cheek planes), harness and padlock; boulders shaded from the top. Iron: greys and rivets only.
  Ratcatcher: tan tint, a sagging knotted net and a rat, no lattice.
- Lantern-Keeper: to the Likeness note. Peaked hood, sculpted face, beard in lit strands with a fork and two broken
  grey strands, crossed chains, crook with the hanging lantern, which throws Gold on the cheek, nose and beard.
- Choirmaster family: sculpted face, fold ridges in robe and stole, cowl tail with bobble. Tidal: no foam pads, the
  tide rises up the robe with lit crests. Bellwether: no horns, pale robes and the bell.
- Rat Kings: sculpted head, lit jaw over a dark neck, sceptre moved off the ear, far ear removed, varied ermine
  tufts, cape folds; Gilded loses the coin dots and the taller crown.

Round 2 (4x and bench): Croupier mask lifted to bone white; Champion face lifted and cards moved off the chin; the
Keeper's beard separated from a now dark tunic and the lantern moved 4 px off the lettering; net moved off the
Warden's face; cowl bracket removed; Rat King head one step lighter.

Round 3 (in game): jaw and mouth clean-ups; all nine reachable entrances recaptured with `--route=boss_room
--kind=boss --act=N [--boss-form=<id>] --room-shot=<png> --room-seconds=3.1`.

Bench: each card now shows its own boss's line (`BOSS_TALES` in `splash_bench.gd`; the bench also registers effects,
without which two Tales and their lines were dropped).

| Card | New score | Still weak |
|:-|:-|:-|
| croupier | 7.5 | coat below the epaulettes is plain; right collar wing hides behind the hand |
| lantern_keeper | 7.5 | hood is smooth beside Hal's mottled cloth |
| cellar_warden / iron / ratcatcher | 7 / 7 / 6.5 | hump is still rounded lumps; net is thin |
| drowned / tidal / bellwether | 7 / 6.5 / 6.5 | robe folds are faceted; bell is small |
| champion / high_roller / loan | 7 / 7 / 6.5 | far half of the face is dark; note is small |
| rat_king / plague / gilded | 6.5 / 6.5 / 6.5 | profile head is simpler than the three-quarter faces; cape is plain |

Honest view: a clear step up and faithful to the fight, but in my judgement still short of the 8 of the portraits.

## Revision round 2 (after critic R2)

The Croupier and the Drowned Choirmaster are untouched (their PNGs are byte-identical; checked after every build) and
were the benchmark for the rest. New rig helper: `kit.toplit` (a lit band along a part's upper contour, shadow bands
on its right and underside, so stone is lit from above and never as rings).

Round 1 (every fix in the verdict table):
- Lantern-Keeper: skin on W2 to W6, beard on W1 to W3, so the face is a tan plane over a dark beard; the blue peak
  across the brow is gone; the grey slab is replaced by the forge sledge slung on the near shoulder (square iron head
  out past the silhouette, haft down to a bare fist with a broken manacle).
- Rat Kings: collar is one band of white fur, tufted on top, scalloped below, with staggered black ermine tails; the
  crown is a Gold band with four pointed, pearl-tipped points and jewels (verdigris on the Plague King); the ear has
  a bowl with two shade steps; the cough is one rolling cloud with breath lines and spit; the Gilded cape is honey
  and Gold cloth, no Ember red. No throne is drawn (the in-game throne is being redrawn).
- Wardens: hump, back slab and shoulder boulder are shaded with `toplit` plus a bright upper lip and cracks; brown
  leather wraps on the shoulder and wound up the forearm (riveted iron bands on the Iron Warden, who also takes a
  Gold F5 forge rim as his one accent).
- Champion family: lighter face ramp, a lit near cheek, a white glint in each eye, a shorter peak shadow; the left
  epaulette lies along the shoulder line with a pin button and its fringe over the sleeve; dice grown from 16 to 26
  px with motion ticks; the note of debt grown to about 40 by 50 px with a heading, small print, a sum underlined
  in red and a large wax seal with ribbons.
- Tidal and Bellwether: the bell is drawn in front of the cowl, whole, with a true bell profile, a wooden handle in
  the fist, a lip and a clapper; the cowl lip and rim keep Tide teal; a far-cheek and jaw shade plane and a lit near
  cheek on the face; a wine throat with a Blood glint inside the mouth.

Round 2 (4x): beard overlays capped so the lantern does not lift it back to the skin's value; ermine tails changed
from crosses to tapered dashes; the hump's plateau no longer hides the lit band; forearm wraps cut from four fat
bands to three thin ones.

Round 3 (bench and in game): the cough moved 5 px left, off the "K" of King; bench cards, Text size 150%, slide and
Reduce motion strips, and the nine in-game entrances recaptured.

| Card | New score | Still weak |
|:-|:-|:-|
| lantern_keeper | 7.5 | hood is still smooth; the near fist is small |
| rat_king / plague / gilded | 7.5 / 7 / 7 | cape is mostly hidden by the collar; the cough is still a dense mass |
| cellar / iron / ratcatcher | 7.5 / 7 / 7 | slabs are simple; the Iron Warden is still mostly grey |
| tidal / bellwether | 7.5 / 7 | the bell sits on the sleeve like a post bell; fist reads small |
| champion / high_roller / loan | 7.5 / 7.5 / 7.5 | body is still a symmetrical block |

## Revision round 4 (after critic-r3; targeted fixes only)
- Iron Warden: the forge-orange rim no longer touches the Ink outline (a row of dark iron sits between; `inner_rim`);
  rivets on the harness, collar, shoulder bands and arm bands are warm F5/F6; an Ink gap parts the head from the
  shoulder armour. Weakness: the inner rim breaks into steps on the steep part of the hump.
- Bellwether and Tidal Choirmaster: the base teal cowl, robe and grey stole again; only the prop differs (a grey
  hand bell; the wave).
- Cellar Warden (and the Ratcatcher, same body): near shoulder and raised arm are brown leather with dark straps, as
  the in-game sprite; the head is about 15 % smaller.
- Lantern-Keeper: face one step lighter (W3 to W6) with a lighter hood shadow; an Ink line under the moustache.
- Sheets, the affected bench cards, three Text 150 % cards and the six Act 1 and 2 in-game entrances recaptured.
