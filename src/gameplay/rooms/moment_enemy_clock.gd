class_name MomentEnemyClock
extends EnemyClock
## The room's enemy clock with a time scale on top of hit-stop, so a staged
## moment ([RoomMoments]) can freeze or slow every enemy, enemy projectile
## and hazard patch together. [code]Engine.time_scale[/code] stays untouched
## (control manifest 21): UI, tweens and audio run on at full speed.

## 0 freezes, 1 is normal speed.
var time_scale: float = 1.0


## The hit-stop delta of [EnemyClock] multiplied by [member time_scale].
func scaled(delta: float) -> float:
	return super.scaled(delta) * clampf(time_scale, 0.0, 1.0)
