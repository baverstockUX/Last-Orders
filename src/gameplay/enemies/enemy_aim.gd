class_name EnemyAim
extends RefCounted
## Pure geometry for enemies that face and shoot at the player (play-test
## fixes: shooters face what they shoot at; shots and sight lines stop on
## solid terrain). Art faces right ([SpriteLibrary]); a facing of -1 flips the
## sprite, the tell glint, the melee pivot and the muzzle together.
##
## Rays here see [constant PhysicsLayers.WORLD_SOLID] only, so one-way planks
## never block a shot or a sight line. The callers own the physics space
## (dependency injection): [EnemyBody] for sight, [EnemyProjectile] for its
## sweep, [ShotAction] for the floor under a wave.

## Muzzle when an attack gives none: in front of the feet at chest height.
const DEFAULT_MUZZLE := Vector2(16, -28)
## Height of the player's body centre above the feet (the 48 px hero).
const DEFAULT_AIM_DY: float = 24.0
## A target closer than this horizontally keeps the current facing.
const FACE_DEADZONE_PX: float = 1.0


## Facing (1 right, -1 left) towards a target [param dx] px away;
## [param current] when the target is straight above or below.
static func facing_toward(dx: float, current: int, deadzone: float = FACE_DEADZONE_PX) -> int:
	if absf(dx) <= deadzone:
		return current
	return 1 if dx > 0.0 else -1


## Where a shot leaves: [param muzzle] (authored facing right) from
## [param feet], mirrored for [param facing].
static func muzzle_point(feet: Vector2, muzzle: Vector2, facing: int) -> Vector2:
	return feet + Vector2(muzzle.x * float(facing), muzzle.y)


## The target's body centre for target feet [param feet].
static func body_centre(feet: Vector2, aim_dy: float = DEFAULT_AIM_DY) -> Vector2:
	return feet + Vector2(0.0, -aim_dy)


## Start of the sight line: the shooter's centre line at bow height. Starting
## on the centre line (not at the muzzle) means a bow pressed into a wall
## never looks through it.
static func sight_from(feet: Vector2, muzzle: Vector2) -> Vector2:
	return Vector2(feet.x, feet.y + muzzle.y)


## A ray query from [param from] to [param to] against solid terrain only.
static func terrain_ray(from: Vector2, to: Vector2) -> PhysicsRayQueryParameters2D:
	var q := PhysicsRayQueryParameters2D.create(from, to, PhysicsLayers.WORLD_SOLID)
	q.collide_with_areas = false
	q.collide_with_bodies = true
	q.hit_from_inside = false
	return q


## True when no solid terrain lies between [param from] and [param to].
static func has_sight(space: PhysicsDirectSpaceState2D, from: Vector2, to: Vector2) -> bool:
	if space == null:
		return true
	return space.intersect_ray(terrain_ray(from, to)).is_empty()


## The first solid surface below [param from] within [param depth] px, or
## [param fallback] when there is none (a pit, or no physics world).
static func ground_y(space: PhysicsDirectSpaceState2D, from: Vector2, depth: float, fallback: float) -> float:
	if space == null:
		return fallback
	var hit: Dictionary = space.intersect_ray(terrain_ray(from, from + Vector2(0.0, depth)))
	return float((hit["position"] as Vector2).y) if not hit.is_empty() else fallback


## The first solid surface met moving from [param from] to [param to] with a
## leading edge [param lead] px ahead of the centre, as
## {"position": Vector2, "normal": Vector2}; empty when the way is clear.
static func sweep(space: PhysicsDirectSpaceState2D, from: Vector2, to: Vector2, lead: float) -> Dictionary:
	if space == null:
		return {}
	var step: Vector2 = to - from
	if step.length_squared() < 0.0001:
		return {}
	var reach: Vector2 = to + step.normalized() * maxf(0.0, lead)
	var hit: Dictionary = space.intersect_ray(terrain_ray(from, reach))
	if hit.is_empty():
		return {}
	return {"position": hit["position"], "normal": hit["normal"]}
