class_name PrologueArrival
extends Control
## The Hollow Flagon from the lane (design/gdd/opening-story.md Scene 4):
## the title's exterior painting at night with its rain, and the traveller
## drawn small at this distance (assets/art/scenes/prologue/
## char_prologue-traveller-small_*, 48 x 48 cells, feet at (24, 47), drawn
## facing right and flipped here) walking left along the lane to the door.
## [method sync] places him from a [PrologueWalk] whose distance runs from
## [member start_x] towards [member door_x].

const CELL: int = 48
const FEET: Vector2 = Vector2(24, 47)
const WALK_FPS: float = 8.0

var start_x: float = 470.0
var door_x: float = 214.0
var feet_y: float = 304.0
var rain: RainLayer
var _walker: AnimatedSprite2D
var _art: TextureRect


## Builds the scene from [param scene] (balance.prologue.scenes entry).
func build(scene: Dictionary, art_dir: String, rain_cfg: Dictionary, reduced: bool, flashes: bool, rng: RandomNumberGenerator) -> void:
	start_x = float(scene.get("start_x", start_x))
	door_x = float(scene.get("door_x", door_x))
	feet_y = float(scene.get("feet_y", feet_y))
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_art = TextureRect.new()
	var p: String = str(scene.get("art", "res://assets/art/backgrounds/title/far.png"))
	_art.texture = load(p) as Texture2D if ResourceLoader.exists(p) else null
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	_walker = AnimatedSprite2D.new()
	_walker.sprite_frames = _frames(art_dir)
	_walker.centered = false
	_walker.offset = -FEET
	_walker.flip_h = true
	_walker.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(_walker)
	_walker.play(&"idle")
	rain = RainLayer.new()
	rain.set_anchors_preset(Control.PRESET_FULL_RECT)
	rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(rain)
	rain.configure(rain_cfg, reduced, flashes, rng)
	rain.sky_art = _art


## The lane length the walk covers (start to the door).
func length() -> float:
	return maxf(1.0, start_x - door_x)


## The traveller's screen x for a walk at [param x].
func walker_x(x: float) -> float:
	return start_x - x


## Places the traveller for [param walk].
func sync(walk: PrologueWalk) -> void:
	_walker.position = Vector2(roundf(walker_x(walk.x)), feet_y)
	_walker.flip_h = walk.facing > 0
	var moving: bool = absf(walk.velocity) > 1.0 and walk.x > 0.0 and walk.x < walk.length
	var want: StringName = &"walk" if moving else &"idle"
	if _walker.animation != want:
		_walker.play(want)


func _frames(art_dir: String) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation(&"default")
	var strip: Texture2D = _load(art_dir.path_join("char_prologue-traveller-small_walk_strip04.png"))
	var idle: Texture2D = _load(art_dir.path_join("char_prologue-traveller-small_idle.png"))
	sf.add_animation(&"walk")
	sf.set_animation_speed(&"walk", WALK_FPS)
	if strip != null:
		for i: int in strip.get_width() / CELL:
			var at := AtlasTexture.new()
			at.atlas = strip
			at.region = Rect2(i * CELL, 0, CELL, CELL)
			sf.add_frame(&"walk", at)
	sf.add_animation(&"idle")
	if idle != null:
		sf.add_frame(&"idle", idle)
	elif strip != null:
		sf.add_frame(&"idle", sf.get_frame_texture(&"walk", 0))
	return sf


static func _load(p: String) -> Texture2D:
	return load(p) as Texture2D if ResourceLoader.exists(p) else null
