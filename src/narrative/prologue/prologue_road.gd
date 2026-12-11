class_name PrologueRoad
extends Control
## The old west road (design/gdd/opening-story.md Scene 3), drawn side on
## from the prologue art (assets/art/scenes/prologue/): a static sky, the
## far fields scrolling at [constant FAR_PARALLAX], the road strip and the
## props at the walk's pace, and the verge grass in front at
## [constant GRASS_PARALLAX]. The traveller is the active class's walk
## sheet. At the rain line everything swaps to its wet twin in one frame
## and the rain falls ([RainLayer]); towards the end the far light rises
## over the ridge, with its glint kept on the road under it.
## [method sync] places everything from a [PrologueWalk].

const FAR_PARALLAX: float = 0.35
const GRASS_PARALLAX: float = 1.25
## The feet line (screen y) the traveller and props stand on.
const FEET_Y: float = 304.0
const FAR_Y: float = 180.0
const NEAR_Y: float = 296.0
## The far light's bottom row on screen when fully risen, and how far below
## that it starts (hidden behind the ridge).
const LIGHT_BASE_Y: float = 223.0
const LIGHT_RISE_PX: float = 10.0
## Screen x of the traveller at the start; the camera follows once he has
## walked [constant LEAD_PX].
const START_X: float = 120.0
const LEAD_PX: float = 100.0
## The puddle glint stays this far right of the light's left edge.
const GLINT_DX: float = 4.0
const GLINT_BOTTOM_Y: float = 320.0

## The rain over the road (visible once it is raining).
var rain: RainLayer
## Camera offset in road px.
var cam: float = 0.0
var _art: String = ""
var _sky: TextureRect
var _far: Array[Sprite2D] = []
var _near: Array[Sprite2D] = []
var _grass: Array[Sprite2D] = []
var _props: Array[Dictionary] = []
var _light: Sprite2D
var _glint: Sprite2D
var _hero: AnimatedSprite2D
var _hero_y: float = 0.0
var _hero_vy: float = 0.0
var _wet: bool = false
var _end_light_x: float = 470.0
var _length: float = 1000.0
var _walk_fps_scale: float = 0.45


## Builds the road from [param scene] (balance.prologue.scenes entry) with
## art from [param art_dir]; [param entity] is the class's sprite id
## ("newcomer"); [param rain_cfg] configures the rain like the title's.
func build(scene: Dictionary, art_dir: String, entity: String, rain_cfg: Dictionary, reduced: bool, flashes: bool, rng: RandomNumberGenerator, walk_speed: float) -> void:
	_art = art_dir
	_length = float(scene.get("length_px", 1000.0))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	clip_contents = true
	_sky = TextureRect.new()
	_sky.texture = _tex("bg_prologue-road-sky_640x360.png")
	_sky.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sky)
	_light = _sprite("prop_prologue-farlight.png")
	_light.visible = false
	_far = _tiles("bg_prologue-road-far_640x120.png", FAR_Y)
	_near = _tiles("bg_prologue-road-near_640x64.png", NEAR_Y)
	_glint = _sprite("prop_prologue-puddle-glint.png")
	_glint.visible = false
	var raw_props: Variant = scene.get("props", [])
	if raw_props is Array:
		for p: Variant in raw_props:
			if not (p is Dictionary):
				continue
			var s := _sprite(str(p.get("art", "")))
			_props.append({"sprite": s, "x": float(p.get("x", 0.0)), "drift": float(p.get("drift_px_s", 0.0)),
				"wet": str(p.get("wet", "")), "moved": 0.0})
	_hero = SpriteLibrary.make_sprite(entity)
	if _hero == null:
		_hero = SpriteLibrary.make_sprite("newcomer")
	if _hero != null:
		add_child(_hero)
	# The newcomer's run cycle strides 96 px in 0.64 s; slowed to the walk.
	_walk_fps_scale = clampf(walk_speed / 150.0, 0.2, 1.0)
	_grass = _tiles("fg_prologue-grass_640x48.png", 360.0 - 48.0)
	rain = RainLayer.new()
	rain.set_anchors_preset(Control.PRESET_FULL_RECT)
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rain)
	rain.configure(rain_cfg, reduced, flashes, rng)
	rain.clear_warmth()
	rain.visible = false
	# The far light ends over the ridge's shoulder, ahead of the traveller.
	_end_light_x = 470.0 + _cam_for(_length) * FAR_PARALLAX


## True once the road has turned wet.
func is_wet() -> bool:
	return _wet


## The traveller's screen x for a walk at [param x].
func hero_x(x: float) -> float:
	return START_X + x - _cam_for(x)


## Places everything for [param walk] after [param delta] seconds.
func sync(walk: PrologueWalk, delta: float) -> void:
	cam = _cam_for(walk.x)
	if walk.raining and not _wet:
		_go_wet()
	_scroll(_far, cam * FAR_PARALLAX)
	_scroll(_near, cam)
	_scroll(_grass, cam * GRASS_PARALLAX)
	for p: Dictionary in _props:
		var s: Sprite2D = p["sprite"]
		if float(p["drift"]) > 0.0 and walk.x > float(p["x"]) - 220.0:
			p["moved"] = float(p["moved"]) + float(p["drift"]) * delta
		s.position = Vector2(roundf(START_X + float(p["x"]) - float(p["moved"]) - cam), FEET_Y + 1.0 - float(s.texture.get_height()) if s.texture != null else FEET_Y)
	var k: float = walk.light()
	_light.visible = k > 0.0
	var lx: float = roundf(_end_light_x - cam * FAR_PARALLAX)
	var lh: float = float(_light.texture.get_height()) if _light.texture != null else 0.0
	_light.position = Vector2(lx, roundf(LIGHT_BASE_Y + 1.0 - lh + LIGHT_RISE_PX * (1.0 - k)))
	_light.modulate.a = clampf(k * 2.0, 0.0, 1.0)
	_glint.visible = _wet and k > 0.0
	_glint.modulate.a = _light.modulate.a
	if _glint.texture != null:
		_glint.position = Vector2(lx + GLINT_DX, GLINT_BOTTOM_Y + 1.0 - float(_glint.texture.get_height()))
	_place_hero(walk, delta)


## A small hop (jump is accepted but nothing needs it).
func hop() -> void:
	if _hero_y >= 0.0:
		_hero_vy = -150.0


func _place_hero(walk: PrologueWalk, delta: float) -> void:
	if _hero == null:
		return
	if _hero_vy != 0.0 or _hero_y < 0.0:
		_hero_vy += 600.0 * delta
		_hero_y = minf(0.0, _hero_y + _hero_vy * delta)
		if _hero_y >= 0.0:
			_hero_vy = 0.0
	_hero.position = Vector2(roundf(hero_x(walk.x)), FEET_Y + roundf(_hero_y))
	_hero.flip_h = walk.facing < 0
	var moving: bool = absf(walk.velocity) > 1.0 and walk.x > 0.0 and walk.x < walk.length
	var want: StringName = &"run" if moving else &"idle"
	if _hero_y < 0.0 and _hero.sprite_frames.has_animation(&"jump"):
		want = &"jump"
	if _hero.sprite_frames.has_animation(want) and _hero.animation != want:
		_hero.play(want)
	_hero.speed_scale = _walk_fps_scale if want == &"run" else 1.0


func _cam_for(x: float) -> float:
	return maxf(0.0, x - LEAD_PX)


# Dry to wet in one frame: no fade (Game Feel: the cut must land).
func _go_wet() -> void:
	_wet = true
	_sky.texture = _tex("bg_prologue-road-sky-wet_640x360.png")
	_swap(_far, "bg_prologue-road-far-wet_640x120.png")
	_swap(_near, "bg_prologue-road-near-wet_640x64.png")
	_swap(_grass, "fg_prologue-grass-wet_640x48.png")
	for p: Dictionary in _props:
		if not str(p["wet"]).is_empty():
			(p["sprite"] as Sprite2D).texture = _tex(str(p["wet"]))
	rain.visible = true


func _swap(tiles: Array[Sprite2D], file: String) -> void:
	var t: Texture2D = _tex(file)
	if t == null:
		return
	for s: Sprite2D in tiles:
		s.texture = t


func _scroll(tiles: Array[Sprite2D], offset: float) -> void:
	if tiles.is_empty() or tiles[0].texture == null:
		return
	var w: float = float(tiles[0].texture.get_width())
	var base: float = -fposmod(roundf(offset), w)
	for i: int in tiles.size():
		tiles[i].position.x = base + w * float(i)


func _tiles(file: String, y: float) -> Array[Sprite2D]:
	var out: Array[Sprite2D] = []
	for i: int in 2:
		var s := _sprite(file)
		s.position = Vector2(640.0 * float(i), y)
		out.append(s)
	return out


func _sprite(file: String) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture = _tex(file)
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(s)
	return s


func _tex(file: String) -> Texture2D:
	var p: String = _art.path_join(file)
	return load(p) as Texture2D if ResourceLoader.exists(p) else null
