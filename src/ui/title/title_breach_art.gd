class_name TitleBreachArt
extends RefCounted
## Where the animated pieces sit on the title's "threat" painting
## (assets/art/title/threat.png, 640 x 360): the burst cellar arch beside
## the outbuilding with something in its dark. Measured by the painting's
## generator (assets/art/title/_source/build_threat_painting.py, which
## writes them to _source/threat_meta.json and prints whether they agree
## with this file). Pure data and arithmetic.
## [codeblock]
## var at: Vector2 = TitleBreachArt.eye_at(0, Vector2i(0, -1))
## var tex: Texture2D = TitleBreachArt.eye_texture(TitleThreat.Eye.OPEN, 0)
## [/codeblock]

## The three patches cut from the lightning frame, top-left on the art (px):
## the light (wall, arch, doors, mud and puddles lit hard), the thing
## itself risen in the arch, and the roots along the verge lifted.
const LIGHT_AT := Vector2(234, 243)
const CREATURE_AT := Vector2(368, 272)
const ROOTS_AT := Vector2(293, 276)
## The patches' sizes (px), for the tests and the redraw region.
const LIGHT_SIZE := Vector2i(278, 117)
const CREATURE_SIZE := Vector2i(131, 78)
const ROOTS_SIZE := Vector2i(80, 31)
## The eyes in the dark of the arch: top-left of each 3 x 2 eye (art px).
## The first [constant EYES_PAINTED] are in the painting itself; the first
## [constant EYES_AWAKE] of those stay open and only blink; every other one
## is a spot [TitleThreat] opens ([method spot_eye]).
const EYES: Array[Vector2] = [
	Vector2(434, 318), Vector2(442, 318), Vector2(438, 324), Vector2(431, 324), Vector2(446, 323),
	Vector2(424, 320), Vector2(448, 329), Vector2(428, 312), Vector2(449, 314),
]
const EYES_PAINTED: int = 5
const EYES_AWAKE: int = 5
## An eye's size (px). The dark round every eye is plain Ink for
## [constant LUNGE_MAX] px above it, so a painted eye is hidden by an Ink
## rect of this size and an eye may be drawn that far up.
const EYE_SIZE := Vector2(3, 2)
const LUNGE_MAX: int = 2
## The first [constant EYES_MAIN] eyes are the thing's two great eyes (the
## whole 3 x 2, Cellar Mould 6: the brightest pixels of the picture's
## cellar); every other eye is a pinprick, so it has a face and not a
## spider's cluster.
const EYES_MAIN: int = 2
## A great eye's pixels, the left one and the right one (they slant in
## towards each other): open (looking ahead, left, right) and half shut.
## 6, 5, 4, 3: Cellar Mould 6, 5, 4, 3; a dot leaves the dark.
const GREAT_OPEN_L: PackedStringArray = ["66.", "656"]
const GREAT_OPEN_R: PackedStringArray = [".66", "656"]
const GREAT_LEFT_L: PackedStringArray = ["66.", "566"]
const GREAT_LEFT_R: PackedStringArray = [".66", "566"]
const GREAT_RIGHT_L: PackedStringArray = ["66.", "665"]
const GREAT_RIGHT_R: PackedStringArray = [".66", "665"]
const GREAT_HALF: PackedStringArray = ["...", "656"]
## A lesser eye's pixels: one px of Mould 4 (Mould 3 half shut) that moves
## a px when it glances.
const EYE_OPEN: PackedStringArray = ["...", ".4."]
const EYE_LEFT: PackedStringArray = ["...", "4.."]
const EYE_RIGHT: PackedStringArray = ["...", "..4"]
const EYE_HALF: PackedStringArray = ["...", ".3."]
const PALETTE: Dictionary[String, Color] = {
	"6": Color("#DCD98E"), "5": Color("#B8B254"), "4": Color("#8A8638"), "3": Color("#5C5A2A"),
}
## The soft light the arch throws on the rain over the road in front of it
## when its light swells: the halo's centre x, y and radius (art px), low
## enough to leave the dark of the arch dark. A run-time light (art bible
## 4.6 rule 5), Cellar Mould 5.
const HALO := Vector3(430, 338, 70)
const HALO_COLOUR := Color("#B8B254")
## The painted wall lantern (it swings after a thud).
const LANTERN := Rect2(445, 255, 14, 24)
## Dust shaken off the arch's crown into its dark: start x, y and drift x,
## y in px per second.
const DUST: Array[Vector4] = [
	Vector4(424, 304, -2, 10), Vector4(430, 301, -1, 14), Vector4(436, 300, 0, 9), Vector4(441, 300, 1, 13),
	Vector4(447, 301, 1, 10), Vector4(452, 303, 2, 12), Vector4(439, 302, 0, 17),
]
## The dust's colours, fresh and settling: Cellar Mould 4 and 3.
const DUST_COLOURS: Array[Color] = [Color("#8A8638"), Color("#5C5A2A")]
## The thing's hands on the road, left and right (art px): each shifts a
## pixel up when it flexes (the painting's own pixels, moved).
const HANDS: Array[Rect2] = [Rect2(399, 315, 24, 17), Rect2(453, 326, 25, 19)]
const HAND_LEFT: int = 0
const HAND_RIGHT: int = 1
## The way a rat flees: out of the dark at the arch's left jamb, over the
## lit lip of mud, along the verge and into the shadow under the bench
## (top-left of its sprite, art px). Nothing of it is drawn left of
## [constant RAT_HIDE_X].
const RAT_PATH: Array[Vector2] = [
	Vector2(412, 309), Vector2(396, 305), Vector2(372, 302), Vector2(352, 298), Vector2(330, 294), Vector2(306, 290),
]
const RAT_HIDE_X: float = 316.0
## Downstairs windows whose wet-road reflection the repaint replaced with
## the cellar's own (indices of [constant TitleUnderglowArt.PANES_AT]'s
## panes): a green window shows no reflection there.
const REPAINTED_REFLECTIONS: PackedInt32Array = [1]


## How many eye spots [TitleThreat] opens and shuts.
static func spot_count() -> int:
	return EYES.size() - EYES_AWAKE


## The eye of [constant EYES] that threat spot [param spot] is.
static func spot_eye(spot: int) -> int:
	return EYES_AWAKE + spot


## Where eye [param i] is drawn when the thing has moved [param lunge] px.
static func eye_at(i: int, lunge: Vector2i) -> Vector2:
	return EYES[i] + Vector2(lunge)


## True while awake eye [param i] is shut in a blink: it blinks for
## [param blink_s] every [param every_s] seconds of [param t], each eye
## [param stagger_s] after the one before (never for a non-positive
## period).
static func blinking(i: int, t: float, every_s: float, blink_s: float, stagger_s: float) -> bool:
	if every_s <= 0.0 or blink_s <= 0.0:
		return false
	var period: float = every_s + float(i) * stagger_s
	return fposmod(t + float(i) * stagger_s * 2.0, period) > period - blink_s


## Where the awake eyes glance at [param t] seconds: every
## [param every_s] they run once through [constant TitleThreat.EYE_LOOK],
## a step every [param step_s], and look ahead the rest of the time (-1
## left, 0 ahead, 1 right; always ahead for a non-positive period).
static func glance(t: float, every_s: float, step_s: float) -> int:
	if every_s <= 0.0 or step_s <= 0.0:
		return 0
	var into: float = fposmod(t, every_s) - (every_s - step_s * float(TitleThreat.EYE_LOOK.size()))
	return TitleThreat.look_at(into, step_s) if into >= 0.0 else 0


## Where a fleeing rat's sprite sits [param progress] (0 to 1) of the way
## along [constant RAT_PATH], in lane [param lane] (0 or 1: a px lower),
## on whole pixels.
static func rat_at(progress: float, lane: int) -> Vector2:
	var total: float = 0.0
	for i: int in range(1, RAT_PATH.size()):
		total += RAT_PATH[i - 1].distance_to(RAT_PATH[i])
	var left: float = clampf(progress, 0.0, 1.0) * total
	var at: Vector2 = RAT_PATH[RAT_PATH.size() - 1]
	for i: int in range(1, RAT_PATH.size()):
		var seg: float = RAT_PATH[i - 1].distance_to(RAT_PATH[i])
		if left <= seg and seg > 0.0:
			at = RAT_PATH[i - 1].lerp(RAT_PATH[i], left / seg)
			break
		left -= seg
	return (at + Vector2(0, lane)).floor()


## The pixel map of eye [param i] of [constant EYES] in [param state]
## glancing [param look] (-1 left, 0 ahead, 1 right); empty when shut. The
## first [constant EYES_MAIN] are the great eyes; any other index (and the
## default) is a lesser one.
static func eye_map(state: TitleThreat.Eye, look: int, i: int = -1) -> PackedStringArray:
	var great: bool = i >= 0 and i < EYES_MAIN
	match state:
		TitleThreat.Eye.HALF:
			return GREAT_HALF if great else EYE_HALF
		TitleThreat.Eye.OPEN:
			if great:
				var left_eye: bool = i % 2 == 0
				if look < 0:
					return GREAT_LEFT_L if left_eye else GREAT_LEFT_R
				if look > 0:
					return GREAT_RIGHT_L if left_eye else GREAT_RIGHT_R
				return GREAT_OPEN_L if left_eye else GREAT_OPEN_R
			if look < 0:
				return EYE_LEFT
			return EYE_RIGHT if look > 0 else EYE_OPEN
	return PackedStringArray()


## The light patch's alpha at underglow [param level], from
## [param alphas] (one per level, the last repeated), never under
## [param flash] (0 to 1: how much of the lightning frame shows).
static func light_alpha(level: int, alphas: PackedFloat32Array, flash: float) -> float:
	var a: float = 0.0
	if not alphas.is_empty():
		a = alphas[clampi(level, 0, alphas.size() - 1)]
	return clampf(maxf(a, flash), 0.0, 1.0)


## [param map] as a texture (an eye; built once per map by the layer).
static func texture(map: PackedStringArray) -> Texture2D:
	var h: int = map.size()
	var w: int = map[0].length() if h > 0 else 0
	var img: Image = Image.create_empty(maxi(w, 1), maxi(h, 1), false, Image.FORMAT_RGBA8)
	for y: int in h:
		for x: int in w:
			var k: String = map[y][x]
			if PALETTE.has(k):
				img.set_pixel(x, y, PALETTE[k])
	return ImageTexture.create_from_image(img)
