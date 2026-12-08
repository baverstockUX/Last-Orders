# Critic B: Newcomer in-hand weapons, set n4 (Warhammer, Spear, Twin Daggers)

Scope: weapon pixels only. Body poses are reused from the approved Shortsword strips and are not
scored against the weapon. Timing is not a fault: the game stretches each strip to the weapon's
own startup, active and recovery windows, holding frame 1 of each attack and frame 2 of the heavy
through the active window. Warhammer attack_2 is unused and not scored.

Method: viewed the calibration closeups (rapier attack_1, cleaver heavy part 1), the three
hit-frames sheets, the heavy part 1 closeups for all three weapons, and the warhammer attack_3 and
twin daggers attack_1 closeups. Scanned every raw strip frame for alpha, opaque edges that are not
Ink #0e0a12 (outside the feet row) and the extent of bright (Candle and Bone) pixels. check.md is
clean for all three: binary alpha, 0 off-palette, 16 or 17 colours, nothing on a cell edge.
In every frame without a smear, the weapon is fully closed in Ink; all non-Ink edge pixels found
are smear pixels, which is the house convention (the approved Shortsword smear is the same).
Coordinates are cell pixels, origin top left, frames 0-based. Positions marked "about" were read
from the closeups and may be 1 px out.

| Weapon | Score | Ships (8.0) |
|:-|:-|:-|
| Warhammer | 8.0 | Yes, just |
| Spear | 7.8 | No |
| Twin Daggers | 7.8 | No |

Calibration: the rapier and cleaver earn their 8s with one clear weapon shape per frame, a clean
Ink edge where weapon meets smear, and a held frame that tells you the action at 1x. I scored the
three below against that.

## 1. Warhammer: 8.0 / 10

The n3 fixes landed. attack_3 f1 now drops the haft from the fist (about x78, y50) down to a head
at about x92 to 98, y55 to 63, under a large overhead smear (bright pixels x66 to 102, y34 to 63):
the finisher finally reads as a downward blow and is clearly the biggest arc of the pair. The heavy
is the best strip of the three weapons: f0 swings the head behind at x39 to 47, y42 to 57, f1 lifts
it over the head at about x54 to 68, y31 to 39, and f2 brings a full over-the-head smear (x63 to 92,
y44 to 72) down to a low head at about x80 to 90, y62 to 72. Weight and anticipation are there.
What holds it on the bar rather than above it is where smear meets head, and the finisher's
wind-up.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel greys for the head, brown ramp for the haft, Candle smear; nothing wasted. |
| 2 | Silhouette and readability | 8.5 | A heavy blunt head at 1x in every held frame; heavy f2 reads as a slam from silhouette alone. |
| 3 | Scale, grid and technical fit | 8 | Clean check; anchor and canvas correct; heavy f2 head stays inside the cell. |
| 4 | Outline and line quality | 7.5 | Smear-to-head joins on attack_1 f1 and heavy f2 leave Candle pixels against the head's Ink, a broken edge; attack_3 f1 smear tail is a flat bar. |
| 5 | Pixel cleanliness | 7.5 | Small Candle fringe pixels on the head's right edge in heavy f2; otherwise tidy. |
| 6 | Light, form and material | 8 | Steel and wood clearly different; top-lit head faces. |
| 7 | Value hierarchy in context | 8 | Head and smear are the brightest things in the frame, where the eye should go. |
| 8 | Style and set consistency | 8 | Sits beside the cleaver and flail; head shape drifts a little between strips (see fix 4). |
| 9 | Animation | 8.5 | Strong heavy arc and follow-through (heavy f3 to f5 carry the head low and forward); attack_3 f0 wind-up is weak. |
| 10 | Originality and world fit | 8 | A tavern brawler's maul; plain and right. |

### Fixes (Warhammer)

1. **heavy f2 (held): close the head's Ink edge where the smear lands.** The smear's leading edge
   runs down x86 to 91, y49 to 60 and then sits directly against the head's right side at about
   x88 to 91, y62 to 70, leaving Candle and Bone pixels inside the head's outline. Give the head a
   full 1 px Ink edge on its right and top, and end the smear 1 px above the head's top face (about
   y61) so the two shapes read separately, as on the cleaver heavy f2.
2. **attack_3 f0: give the finisher a real wind-up.** The head sits at about x52 to 60, y43 to 49,
   tucked behind the shoulder and over the cape, and at 1x it reads as a grey patch on the body.
   Raise and pull it back clear of the silhouette to about x44 to 52, y34 to 42 (haft angled up and
   back from the fist), so f0 to f1 is a visible 30 px drop rather than a pop.
3. **attack_3 f1: taper the smear's start.** The tail is a flat, 3 px thick grey and Bone bar at
   x77 to 86, y34 to 36. Step it down to 1 px over its first 6 px (runs of 3, 2, 1 per 8.2) so it
   curves into the arc instead of starting as a slab.
4. Minor: lock one head design. attack_1 f1 and attack_3 f1 show an upright block of about 7 x 10
   px; heavy f1 (about x54 to 62, y31 to 39) is a wedge with a slanted back that reads closer to an
   axe. Redraw heavy f1 with the same block head, rotated.
5. Minor: attack_1 f1, same join as fix 1 at about x84 to 87, y62 to 70; end the smear on the
   head's top and keep the Ink edge.

## 2. Spear: 7.8 / 10

Progress since n3: the heavy now has its own lunge (f2, spear horizontal at y49 to 52 out to x121)
with speed lines that run continuously, and the recovery f6, f7 drags the spear back at an angle.
The shaft line work is still the cleanest in the set. The remaining problem is that the motion
streaks are painted onto the shaft itself in every held frame. Where the rapier passes with a
clean, uninterrupted blade, the spear's held frames show a shaft with irregular Bone and Candle
patches (unoutlined streak pixels at y49 to 54, x84 to 103 on attack_1 f1), so at 1x it reads as a
thick, blotchy pole rather than a fast thrust.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Correct ramps; Candle streaks are the only accent. |
| 2 | Silhouette and readability | 8.5 | Reach is unmistakable in all four held frames; the lunge reads. |
| 3 | Scale, grid and technical fit | 8 | Clean check; heavy f2 tip at x121 keeps 6 px clear of the edge. |
| 4 | Outline and line quality | 7.5 | Streaks merge with the shaft and break its Ink top and bottom; attack_3 f1 tip is split. |
| 5 | Pixel cleanliness | 7.5 | Single Bone pixels at tips (attack_1 f1 x114, y50; attack_3 f1 x116, y46 and x116, y48). |
| 6 | Light, form and material | 7 | Streak patches break the shaft's 3-tone order, reading as banding along the wood. |
| 7 | Value hierarchy in context | 8 | Brightest values sit along the line of attack. |
| 8 | Style and set consistency | 8 | Proportions match the set; the head is small but in keeping. |
| 9 | Animation | 7.5 | Heavy f0 low to f1 overhead to f2 underhand thrust is a re-grip, not one motion. |
| 10 | Originality and world fit | 8 | A plain boar spear; fits. |

### Fixes (Spear)

1. **attack_1 f1, attack_2 f1, attack_3 f1, heavy f2: lift the streaks off the shaft.** Restore
   each shaft to its clean 2 to 3 px wood ramp with its Ink edges (attack_1 f1 rows y50 to 53 from
   x84 to 103; attack_2 f1 along y54 to 60, x89 to 103; attack_3 f1 along y47 to 53, x87 to 105;
   heavy f2 rows y48 to 51, x83 to 109). Put the motion on 1 px speed lines 2 px above and below
   the shaft, behind the hand, as heavy f2 already does above it (y48, x98 to 105). If that costs
   too much clarity, drop the streaks: the rapier passes with none.
2. **attack_3 f1: close the tip.** The tip at x114 to 117, y46 to 48 has Bone pixels at (116, 46)
   and (116, 48) with no Ink between, so it reads as forked. Make it a single leaf point ending at
   (117, 47), Ink on both upper and lower edges, one Bone highlight on the upper face only.
3. **heavy f1: keep the grip the thrust will use.** f1 holds the spear overhead and pointing up
   (butt at about x42, y45, tip at x77, y25) and f2 then thrusts underhand at y49 to 52. Redraw f1
   as a draw-back: spear level or tilted 10 to 15 degrees, pulled back so the head sits at about
   x84, y50 and the butt passes behind the body, giving f1 to f2 a single forward drive.
4. Minor: remove the single Bone tip pixels at attack_1 f1 (114, 50) and heavy f3 (119, 52); end
   each point in Ink with the highlight 1 px in.

## 3. Twin Daggers: 7.8 / 10

The light attacks are right for five quick cuts: small, tight arcs on the near-hand dagger
(attack_1 f1 smear x79 to 86, y50 to 69), an upward cut on attack_2 f1, and a broader finisher
smear on attack_3 f1. The reverse-grip second dagger sits across the chest in every light attack
and reads as held. The heavy has improved: there are now two slashes in f2. They still read as a V,
not an X, and the finisher's blade is still longer than the dagger it should be.

| # | Criterion | Score | Note |
|:-|:-|:-|:-|
| 1 | Palette discipline | 8 | Steel and Candle used correctly. |
| 2 | Silhouette and readability | 7.5 | Light cuts read; heavy f2 reads as one cut plus a stroke, not a cross. |
| 3 | Scale, grid and technical fit | 8 | Clean check. |
| 4 | Outline and line quality | 7.5 | Chest dagger's lower edge melts into the tunic; far-hand slash is a 1 to 2 px line with no taper. |
| 5 | Pixel cleanliness | 7.5 | Far slash crossing the arm and chest leaves broken runs. |
| 6 | Light, form and material | 8 | Steel reads as steel at small size. |
| 7 | Value hierarchy in context | 7.5 | Heavy f2 far slash is Candle over the light skin and Straw cape, so it loses contrast where it crosses the body. |
| 8 | Style and set consistency | 8 | Matches the set; attack_3 blade length drifts (fix 2). |
| 9 | Animation | 8 | Snappy and light; heavy f0 to f1 shows both blades loading. |
| 10 | Originality and world fit | 8 | A cutpurse's pair; fits the Newcomer. |

### Fixes (Twin Daggers)

1. **heavy f2 (held): make the cross happen in the middle.** The far-hand slash runs from about
   (56, 53) down to (79, 73) and meets the near-hand crescent (about x80 to 91, y52 to 73) at its
   bottom, so the pair forms a V. Redraw the far slash from about (74, 50) to (92, 70), so it
   crosses the near crescent near its midpoint at about (86, 61), and taper both ends to 1 px. That
   gives the X the design asks for and moves the far slash off the body.
2. **attack_3 f1 (finisher): shorten the blade to the dagger.** The blade runs about 13 px from the
   fist (about x78) to the tip (about x91), against about 8 px on attack_1 f1. Trim it to end at
   about x86 and close the tip in Ink; let the smear (x70 to 96, y36 to 52) carry the reach.
3. **heavy f2: separate the far slash from skin and cape.** Wherever the far slash still passes
   over the body after fix 1, give it a 1 px Ink edge on its underside so it holds 3:1 against the
   skin and Straw.
4. Minor: give the chest dagger an Ink lower edge in all light-attack frames where it lies over the
   tunic (attack_1 f0 to f3, about x54 to 71, y50 to 54), as asked in n3.

## Shared notes

- Warhammer is ready at 8.0; fixes 1 and 2 would put it clear of the bar.
- Spear and Twin Daggers each need one focused change: the Spear, clean shafts with the motion
  moved off them; the Twin Daggers, a true X on the heavy and a dagger-length finisher.
- No text, watermarks or IP resemblance in any strip.
