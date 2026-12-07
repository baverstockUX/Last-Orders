# Critic B: in-hand weapon strips, Newcomer (r5)

Inputs: r5 4x sheets, hit-frame 8x sheets, check.md, the strips themselves (pixel checks), the three weapon icons, art-bible Appendix A.
Out of scope as briefed: playback stretch and hit-frame hold (shared code), shared body poses, the grey wedge over the head in heavy frames 2-3.

## Automated and pixel checks (mine)
- check.md: all 12 strips binary alpha, 16-17 colours, 0 off-palette, 0 edge-touching pixels. Frame counts 4/4/5/8 match the Shortsword set.
- Connected-component scan of every frame: **no opaque islands of 3 px or less** in any strip. No orphan pixels.
- Leftover Shortsword pixels: compared each frame against the Shortsword frame and the other two weapons. Remaining matches sit on body pixels or at the hand. No surviving old-blade strips found by eye in any 4x frame.
- Rapier attack2 frame 1: an ink pixel at (77,49) sits on a light-grey guard pixel at (77,50), directly in front of the chin. At 1x it reads as a speck on the face, not as a quillon.

## Scores (0-10; the Appendix A criteria plus the brief's focus)

| Criterion | Rapier | Cleaver | Chain Flail |
|:-|:-:|:-:|:-:|
| 1 Palette discipline | 9 | 8 | 8 |
| 2 Silhouette: does the swing read | 9 | 8 | 8 |
| 3 Scale/grid/tech fit | 9 | 9 | 9 |
| 4 Outline and line quality | 7 | 7 | 7 |
| 5 Pixel cleanliness (strays, jaggies, old-sword leftovers) | 8 | 8 | 8 |
| 6 Light and form (top key) | 8 | 7 | 8 |
| 7 Value hierarchy | 9 | 8 | 8 |
| 8 Set consistency (size/design vs icon) | 8 | 7 | 8 |
| 9 Animation (contact, one smear per swing) | 8 | 7 | 7 |
| 10 Originality and world fit | 8 | 8 | 8 |
| **Overall (mean)** | **8.3** | **7.7** | **7.9** |

Weapon-hand contact: good in all three. The grip always sits in the fist, and the hand never floats off the handle. No criterion is below 6.

## Rapier: 8.3 (passes)
The thrusts read clearly. The high line (attack1 f1) and the low line (attack2 f1) differ at 1x. attack3 f1 is the longest, flattest extension. The heavy lunge (f2) is clearly the biggest reach. The blade-as-smear idea works. The hilt is simpler than the icon (a cross guard and a small ring, where the icon has a swept cup), but it is consistent from frame to frame and still reads as a rapier.

Fixes (do not block the pass, but should be done):
1. **attack1 f1**: the diagonal bright blade has 2-1-2 stair steps, with ink pixels breaking the blade into dashes near the tip. Redraw it as an even 2:1 line, light core, with one ink edge on the underside only.
2. **attack2 f1**: remove or recolour the ink pixel at (77,49) and the grey pixel at (77,50) in front of the chin. Move the quillon tip down 1 px, onto the hand side.
3. **attack3**: the briefed tip glint appears on f2, but f1 is the held hit frame. Move the glint onto f1 (or copy it there) so it shows during the hold.

## Cleaver: 7.7 (below the bar)
The chop (attack1 f1) and the overhead finisher (attack3 f1) both read, and each has one smear.

1. **heavy f2 (Candle flash)**: the whole blade is filled flat Candle with no internal value. At 1x and 8x the shape reads as a white blob or ghost, with the hang hole as an "eye", not as a cleaver. Fix: keep the ink outline, keep a 1 px darker spine line along the back, and keep the cutting edge as the brightest row. That way the flash still reads as a cleaver. Bring the haft between hand and blade back to the length used in attack1/attack2 (about 4-5 px). On f2 it is visibly longer.
2. **attack2 f1 (rising cut)**: the cleaver and its handle are drawn over the face and hair line, which muddies the head silhouette on the held frame. Move the weapon 2-3 px right/up so it clears the head, or put the handle behind the hair outline. The lower end of the smear tails off into a 1 px grey stair-step. End it in a tapered 2 px cluster.
3. **attack1 f1 / attack3 f1 (light)**: the brightest steel pixels sit on the lower-right edge of the blade, and the blade's top/spine is mid-grey. With a top key light the spine should take the highlight and the lower edge the shadow, unless the edge is the deliberate bright bevel. If it is, add a 1 px highlight on the spine as well. The smear also sits directly on the blade's right edge with no ink between them. Add a 1 px ink separation so the blade's outline stays closed.
4. **Size consistency**: the blade's footprint varies by about 2 px between the overhead frames (attack1 f0, attack3 f0) and the low frames (attack1 f1, heavy f0). Lock the blade to one stamp (rotated in 90/45 degree steps only) so it matches the icon's proportions every time.

## Chain Flail: 7.9 (just below the bar)
attack1 (overhead to low) and attack3 (flat sidearm) read very well. The spiked head matches the icon, and the brown handle, chain and ball match the icon's construction. The heavy ring clearly covers both sides.

1. **attack2 f1**: the smear's arc runs down to the floor line (about y 75) and right, far beyond where the ball can reach. The chain here is only about 3-4 px, so the smear's radius does not match the weapon. Clip the smear so it starts at the ball and follows a radius of arm plus chain. Remove the 1 px grey stair-step tail at the bottom.
2. **heavy f2 (spin)**: the ring has no ink on its left end and fades to flat grey, so it reads as smoke rather than a steel arc. Give the outer edge a 1 px ink or dark-steel rim along the bottom of the ellipse and keep the brightest Candle on the top edge (top key). The chain crosses the ring on top. Break the ring 1 px where the chain passes so they do not merge into a blob near the hand.
3. **attack1 f1 / attack3 f1**: the ball's outline has a single-pixel white tip at the bottom spike (attack1 f1) that is brighter than the top spikes. Make the brightest spike pixel the top one, to match the top key light.
4. **Chain length**: the chain is about 3 px in attack2 f1 but about 7-10 px in attack3 f1 and heavy f2. Some variation is natural, but settle on two lengths only (slack and taut) so the ball does not seem to telescope between frames.

## Overall
Rapier 8.3 PASS, Cleaver 7.7 FAIL (heavy f2 flash shape, attack2 f1 head overlap), Chain Flail 7.9 FAIL (attack2 f1 smear radius, heavy f2 ring edge). All three are clean technically: no strays, no old-sword leftovers, palette and alpha correct. The remaining work is drawing quality on the held hit frames.
