class_name TeachingDummy
extends Node2D
## Mara's straw man (hud-and-menus.md rule 16a): the straw-and-barrel
## figure she keeps in the cellar for newcomers. An enemy-team [Hurtbox]
## that takes every hit and never dies: it rocks away from the blow (a
## harder rock for a heavy one), and reports the hit so the lesson can show
## the number and throw straw. Origin at the feet.
##
## The sprite is assets/art/sprites/training_dummy/ (sprite.json: "idle",
## "hit" and "heavy" strips drawn leaning to the right; a blow from the
## right mirrors them). Sizes and hit points are balance.onboarding.teaching.dummy.
## [codeblock]
## var dummy := TeachingDummy.new()
## dummy.configure(cfg.get("dummy", {}))
## actors.add_child(dummy)
## dummy.struck.connect(func(info: HitInfo, damage: int) -> void: print(damage))
## [/codeblock]

## A hit landed for [param damage].
signal struck(info: HitInfo, damage: int)

const SPRITE_DIR: String = "res://assets/art/sprites/training_dummy/"
const ANIM_IDLE: StringName = &"idle"
const ANIM_HIT: StringName = &"hit"
const ANIM_HEAVY: StringName = &"heavy"

## Story id (the room's kill and hit bookkeeping reads it from any body).
var enemy_id: String = "training_dummy"
## Shown name.
var display_name: String = "Straw man"
## Never empties: it refills when a blow would finish it.
var health: Health
var hurtbox: Hurtbox

var _cfg: Dictionary = {}
var _sprite: Sprite2D
var _anims: Dictionary = {}
var _cell: Vector2i = Vector2i(64, 64)
var _anchor: Vector2i = Vector2i(32, 63)
var _anim: StringName = ANIM_IDLE
var _t: float = 0.0
var _textures: Dictionary = {}


## Sets hit points and the hurtbox from [param cfg] ("max_hp",
## "hurtbox_px": [w, h]). Call before the node enters the tree.
func configure(cfg: Dictionary) -> void:
	_cfg = cfg


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	health = Health.new(maxi(int(_cfg.get("max_hp", 400)), 1))
	# Never dies: emptied by anything (a blow, a thrown flask), it is whole
	# again at once (Health.heal does not raise the dead, so hp is set).
	health.died.connect(func() -> void: health.hp = health.max_hp)
	hurtbox = Hurtbox.new()
	hurtbox.name = "Hurtbox"
	hurtbox.team = &"enemy"
	hurtbox.collision_layer = PhysicsLayers.ENEMY_HURTBOX
	hurtbox.collision_mask = 0
	hurtbox.monitoring = false
	var size: Variant = _cfg.get("hurtbox_px", [22, 44])
	var rect := RectangleShape2D.new()
	rect.size = Vector2(float(size[0]), float(size[1]))
	var shape := CollisionShape2D.new()
	shape.shape = rect
	shape.position = Vector2(0, -rect.size.y * 0.5)
	hurtbox.add_child(shape)
	add_child(hurtbox)
	hurtbox.hurt.connect(_on_hurt)
	_load_sheet()
	_sprite = Sprite2D.new()
	_sprite.centered = false
	_sprite.region_enabled = true
	_sprite.position = -Vector2(_anchor.x, _anchor.y + 1)
	add_child(_sprite)
	_show(ANIM_IDLE, 0)


## Always false: the straw man cannot be killed.
func is_dead() -> bool:
	return false


## The animation playing now (&"idle", &"hit" or &"heavy").
func current_anim() -> StringName:
	return _anim


## Where a blow reads from: the middle of the chest.
func chest() -> Vector2:
	return global_position + Vector2(0, -26)


func _on_hurt(info: HitInfo) -> void:
	var dmg: int = info.damage_for(1.0)
	health.apply(dmg)
	# Lean away from the blow: the strips lean right, so a blow from the
	# right (knockback to the left) mirrors them.
	_sprite.flip_h = info.knockback.x < 0.0
	_anim = ANIM_HEAVY if TeachingModel.step_for_move(info.move_id) == "heavy" and _anims.has(ANIM_HEAVY) else ANIM_HIT
	_t = 0.0
	struck.emit(info, dmg)


func _process(delta: float) -> void:
	if _anim == ANIM_IDLE and int(_spec(ANIM_IDLE).get("frames", 1)) <= 1:
		return
	_t += delta
	var spec: Dictionary = _spec(_anim)
	var frame: int = frame_at(spec.get("frame_ms", []), _t * 1000.0, bool(spec.get("loop", false)))
	if frame < 0:
		_anim = ANIM_IDLE
		_t = 0.0
		frame = 0
	_show(_anim, frame)


## The frame showing [param at_ms] into a strip whose frames last
## [param frame_ms] each: -1 once a strip that does not [param loop] is over.
static func frame_at(frame_ms: Array, at_ms: float, loop: bool) -> int:
	var total: float = 0.0
	for ms: Variant in frame_ms:
		total += float(ms)
	if total <= 0.0:
		return 0 if loop else -1
	var t: float = fmod(at_ms, total) if loop else at_ms
	if t >= total:
		return -1
	var acc: float = 0.0
	for i: int in frame_ms.size():
		acc += float(frame_ms[i])
		if t < acc:
			return i
	return frame_ms.size() - 1


func _spec(anim: StringName) -> Dictionary:
	var v: Variant = _anims.get(String(anim), {})
	return v if v is Dictionary else {}


func _show(anim: StringName, frame: int) -> void:
	var spec: Dictionary = _spec(anim)
	var file: String = str(spec.get("file", ""))
	if file.is_empty():
		return
	if not _textures.has(file):
		_textures[file] = load(SPRITE_DIR + file) as Texture2D if ResourceLoader.exists(SPRITE_DIR + file) else null
	var tex: Texture2D = _textures[file]
	if tex == null:
		return
	_sprite.texture = tex
	_sprite.region_rect = Rect2(frame * _cell.x, 0, _cell.x, _cell.y)
	# The mirror turns about the anchor column.
	_sprite.position = Vector2(-(_cell.x - _anchor.x) if _sprite.flip_h else -_anchor.x, -(_anchor.y + 1))


func _load_sheet() -> void:
	var path: String = SPRITE_DIR + "sprite.json"
	if not FileAccess.file_exists(path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not (parsed is Dictionary):
		return
	var d: Dictionary = parsed
	var cell: Variant = d.get("cell", [64, 64])
	var anchor: Variant = d.get("anchor", [32, 63])
	_cell = Vector2i(int(cell[0]), int(cell[1]))
	_anchor = Vector2i(int(anchor[0]), int(anchor[1]))
	_anims = d.get("anims", {}) if d.get("anims") is Dictionary else {}
