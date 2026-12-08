class_name HazardPatch
extends Node2D
## A floor patch left by an enemy: poison mould (Mould Caster, 6 s) and fire
## (Cinder Guest death, Ember Wedding kegs and cards). Feet inside the patch
## call a save on entry (fire: Finesse D 12, half; mould: Wits D 8, negate the
## poison), re-checked at most once per [code]recheck_s[/code]; fire deals its
## damage every interval while inside, mould applies refreshing poison
## (rooms-and-floors.md Hazards). A net (the Ratcatcher Warden's form,
## veterans-and-classes.md rule 4) deals nothing and slows: it carries an
## Area2D in group water_zone with metadata speed_mult, which the combat room
## already applies as wading. Outlives its owner.

const P = preload("res://src/gameplay/enemies/visuals/enemy_palette.gd")

var ctx: EnemyContext = null
var tune: EnemyTuning = null
var kind: StringName = &"fire"
var half_width: float = 48.0
var duration: float = 2.0
var damage: int = 4
var interval: float = 0.5
var save_stat: StringName = &"finesse"
var save_dc: int = 12
var on_save: StringName = &"half"
var success_damage: int = 2
var act: int = 1
var dmg_scale: float = 1.0
var target: Node2D = null
var target_hurtbox: Hurtbox = null
var _t: float = 0.0
var _tick_left: float = 0.0
var _check_left: float = 0.0
var _inside: bool = false
var _saved: bool = false


## A patch from [param owner_body] with data [param spec] centred on floor point [param at].
static func make(owner_body: EnemyBody, spec: Dictionary, at: Vector2) -> HazardPatch:
	var h := HazardPatch.new()
	h.ctx = owner_body.ctx
	h.tune = owner_body.tune
	h.global_position = at
	h.kind = StringName(String(spec.get("kind", "fire")))
	h.half_width = float(spec.get("half_width", 48))
	h.duration = float(spec.get("duration_s", 2.0))
	h.act = owner_body.def.act
	h.dmg_scale = EnemyScaling.dmg_mult(h.act, owner_body.tune.f("dmg_mult_step"))
	h.interval = float(spec.get("interval_s", 0.5))
	h.damage = roundi(float(spec.get("damage", 4)) * h.dmg_scale)
	var sv: Variant = spec.get("save", null)
	if sv is Dictionary:
		h.save_stat = StringName(String(sv.get("stat", "finesse")))
		h.save_dc = int(sv.get("dc", 12))
		h.on_save = StringName(String(sv.get("on_save", "half")))
		h.success_damage = roundi(float(sv.get("success_damage", 2)) * h.dmg_scale)
	if h.kind == &"mould":
		h.save_stat = &"wits"
		h.save_dc = owner_body.tune.i("mould_save_dc")
		h.on_save = &"negate"
	h.target = owner_body.target
	h.target_hurtbox = owner_body.target_hurtbox()
	if h.kind == &"net":
		h.add_child(_slow_zone(h.half_width, float(spec.get("speed_mult", 0.6))))
	return h


## The wading zone a net patch slows the player with.
static func _slow_zone(half_w: float, mult: float) -> Area2D:
	var zone := Area2D.new()
	zone.name = "NetZone"
	zone.collision_layer = 0
	zone.collision_mask = 0
	zone.monitoring = false
	zone.monitorable = false
	zone.add_to_group(&"water_zone")
	zone.set_meta(&"speed_mult", mult)
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(half_w * 2.0, 24.0)
	cs.shape = r
	cs.position = Vector2(0, -10)
	zone.add_child(cs)
	return zone


func _physics_process(delta: float) -> void:
	var d: float = ctx.clock.scaled(delta)
	if d <= 0.0:
		return
	_t += d
	if _t >= duration:
		queue_free()
		return
	_tick_left -= d
	_check_left -= d
	var was: bool = _inside
	_inside = _target_inside()
	if not _inside:
		queue_redraw()
		return
	if kind == &"net":
		queue_redraw()
		return
	var recheck: float = tune.f("mould_recheck_s")
	if not was or _check_left <= 0.0:
		_check_left = recheck
		if target_hurtbox != null and is_instance_valid(target_hurtbox) and not target_hurtbox.invulnerable:
			var dc: int = EnemyScaling.save_dc(save_dc, act, tune.i("save_dc_step"), tune.i("save_dc_max"))
			_saved = ctx.roll_save(save_stat, dc, 0, on_save, target.global_position + Vector2(0, -64), tune.f("save_popup_s")).success
			if kind == &"mould" and not _saved:
				PoisonTicker.apply(ctx, target, target_hurtbox, roundi(tune.f("mould_poison_dps") * dmg_scale), tune.f("mould_poison_s"), tune.f("poison_tick_s"))
	if kind == &"fire" and _tick_left <= 0.0:
		_tick_left = interval
		_burn()
	queue_redraw()


func _burn() -> void:
	if target_hurtbox == null or not is_instance_valid(target_hurtbox):
		return
	var info := HitInfo.new()
	info.team = &"enemy"
	info.damage = EnemyScaling.save_damage(damage, _saved, on_save, success_damage)
	info.element = &"fire"
	info.tags = [&"hazard", &"dot"]
	info.source = self
	if info.damage > 0:
		target_hurtbox.receive(info)


func _target_inside() -> bool:
	if target == null or not is_instance_valid(target):
		return false
	var f: Vector2 = target.global_position
	return absf(f.x - global_position.x) <= half_width and absf(f.y - global_position.y) <= 12.0


func _draw() -> void:
	var fade: float = clampf((duration - _t) / 0.4, 0.0, 1.0)
	var w: float = half_width
	if kind == &"net":
		for i: int in int(w / 6.0) + 1:
			var x: float = -w + float(i) * 12.0
			draw_line(Vector2(x, 0), Vector2(x + 12.0, -10), Color(P.TAN, fade), 1.0)
			draw_line(Vector2(x + 12.0, 0), Vector2(x, -10), Color(P.TAN, fade), 1.0)
		draw_line(Vector2(-w, -10), Vector2(w, -10), Color(P.HONEY, fade), 1.0)
		return
	if kind == &"mould":
		draw_rect(Rect2(-w, -4, w * 2.0, 4), Color(P.MOULD[2], 0.9 * fade))
		draw_rect(Rect2(-w, -5, w * 2.0, 1), Color(P.LICHEN, fade))
		for i: int in int(w / 8.0):
			var x: float = -w + 8.0 + float(i) * 16.0
			var h: float = 3.0 + absf(sin(_t * 3.0 + float(i))) * 4.0
			draw_circle(Vector2(x, -4.0 - h), 2.0, Color(P.MOULD[4], fade))
			draw_rect(Rect2(x - 1.0, -4.0 - h, 2, h), Color(P.MOULD[3], fade))
			if i % 3 == 0:
				draw_circle(Vector2(x + 4.0, -10.0 - fmod(_t * 12.0 + float(i) * 5.0, 18.0)), 1.0, Color(P.LICHEN, fade * 0.8))
	else:
		# Art round 8 ([lane:combat]): art bible 4.3, whole palette pixels
		# drawn unshaded: an F3 base bar on an Ink edge with Ink ticks, and
		# F4 spikes rimmed F3 with Spark F6 tips. The patch shrinks as it
		# ends instead of fading through other colours.
		if material == null:
			material = TellMarks.unshaded_material()  # [lane:combat] art round 8
		if fade <= 0.0:
			return
		var ww: float = roundf(w)
		draw_rect(Rect2(-ww - 1.0, -4.0, ww * 2.0 + 2.0, 5.0), P.INK)
		for sp: PackedVector2Array in fire_spikes(ww, _t, fade):
			draw_colored_polygon(TellMarks.grow_polygon(sp, 1.0), P.INK)
		draw_rect(Rect2(-ww, -3.0, ww * 2.0, 3.0), P.TELL)
		for x: float in fire_ticks(ww):
			draw_rect(Rect2(x, -2.0, 1.0, 2.0), P.INK)
		for sp: PackedVector2Array in fire_spikes(ww, _t, fade):
			var tip: Vector2 = sp[1]
			var h: float = -tip.y
			draw_colored_polygon(sp, P.TELL)
			draw_colored_polygon(PackedVector2Array([sp[0] + Vector2(1, 0), tip + Vector2(0, 2), sp[2] - Vector2(1, 0)]), P.FLAME)
			if h >= 7.0:
				draw_colored_polygon(PackedVector2Array([tip + Vector2(-1, 5), tip + Vector2(0, 2), tip + Vector2(1, 5)]), P.SPARK)


## Art round 8 ([lane:combat]): the fire spikes of a patch [param w] px
## half wide at [param t] seconds, scaled by [param grow] (0 to 1): one
## triangle per 12 px, [left foot, tip, right foot], on whole pixels.
static func fire_spikes(w: float, t: float, grow: float) -> Array[PackedVector2Array]:
	var out: Array[PackedVector2Array] = []
	for i: int in int(w / 6.0):
		var x: float = roundf(-w + 6.0 + float(i) * 12.0)
		if x > w - 4.0:
			break
		var h: float = roundf((6.0 + absf(sin(t * 9.0 + float(i) * 1.7)) * 8.0) * clampf(grow, 0.0, 1.0))
		if h < 3.0:
			continue
		out.append(PackedVector2Array([Vector2(x - 4.0, -2.0), Vector2(x, -2.0 - h), Vector2(x + 4.0, -2.0)]))
	return out


## Art round 8 ([lane:combat]): the x of each Ink tick on a fire patch's
## base bar [param w] px half wide, between the spikes.
static func fire_ticks(w: float) -> Array[float]:
	var out: Array[float] = []
	var x: float = -w + 12.0
	while x < w - 1.0:
		out.append(roundf(x))
		x += 12.0
	return out
