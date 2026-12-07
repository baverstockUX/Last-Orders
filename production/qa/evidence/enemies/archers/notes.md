# Archers lane (wave 4 play-test fixes)

Christian's reports:

1. "The archer creatures face the wrong way to the way theyre shooting."
2. "If there is a wall why do archers shoot me through it."

## Causes found

**Facing.** Every sprite (and the procedural fallback art) is drawn facing
right and is flipped by `EnemyVisual.set_facing`. The body only pushed the
brain's facing to the sprite, the melee pivot and the tell glint when it
*changed*. Bodies start with `facing = -1` but the sprite starts unflipped
(scale 1), so an enemy whose target stayed on its left never flipped: it drew
facing right while its brain, aim line, muzzle and arrow all went left. Archers
kite and keep their distance, so the player rarely crosses them and the
mismatch lasted the whole fight. The same desync put melee hitboxes and tell
glints on the wrong side for any enemy that spawned with the player on its left.
`before_after_facing_x4.png` shows the old evidence shot (bow on the right,
aim line from its back) beside the fixed one.

**Walls.** Enemy projectiles are Area2Ds with `monitorable = false`. In Godot
4.7.2 such an area does not report static bodies (probed: a monitorable area
overlapping the same wall did, a non-monitorable one never did), so
`body_entered` never fired for walls or tiles and every arrow, orb, card and
crown flew through terrain. Archers also never checked for a sight line.

**Floor (found on the way).** Rooms keep two bedrock rows under the floor, so
`ctx.arena.end.y` is 32 px below the floor the player stands on. Barrel rolls,
ground waves, rat tides, keg and dice landings and summons used that edge, so in
real rooms they ran or landed inside the floor (waves could not reach the
player's hurtbox at all). The enemy arena's flat floor hid this.

## Fixes

- `EnemyBody.set_facing` flips sprite, melee pivot and glint together; called at
  build, on every brain facing change, at tell start and on the release tick.
- Brains face the target while spawning; facing uses `EnemyAim.facing_toward`.
- Shots leave from `EnemyAim.muzzle_point` on the facing side; the archer's
  muzzle moves to the drawn bow and nocked arrow (22, -23).
- `EnemyProjectile` sweeps a ray along each tick's step against world_solid only
  (walls, floors, tiles, closed doors; one-way planks pass), stops with its
  leading edge on the surface and leaves an Ash puff plus the old spark. The
  first sweep starts on the shooter's centre line, so a bow pressed into a wall
  cannot fire through it.
- Aimed shots with `"los": true` (Cellar Archer arrow, Choir Wisp orb) only
  start when a ray from bow height on the shooter's centre line to the target's
  body centre meets no solid terrain. Without it the kiter or flyer closes to
  its near range and waits; the 0.75 s tell is unchanged.
- Floor-hugging shots, keg and dice landings, death patches and summons use the
  first solid surface under them (`ShotAction.floor_under`).

## Stills (1x, 640 x 360, debug arena loading real rooms with `--archers`)

| File | Shows |
|-|-|
| `archer_draw_facing_left.png` | a1_fight_cask_hall: target on the left, archer faces it, aim line from the bow |
| `archer_loose_facing_left.png` | the arrow leaving the bow towards the target |
| `archer_draw_facing_right.png` | target on the right, archer faces right |
| `archer_holds_without_sight.png` | cask stack between bow and target (dashed red sight line): 0 tells in 3 s, archer closed in and waits |
| `archer_draws_when_sight_returns.png` | target steps into view: draws at once |
| `arrow_flying_at_wall.png` | target ducked behind the stack mid-draw; arrow heading for the stack |
| `arrow_stopped_at_wall.png` | arrow stopped on the stack face with a puff; nothing beyond |
| `wisp_cast_facing_left.png` | a2_fight_sluice_gate: Choir Wisp faces the target it casts at |
| `barrel_roll_on_floor.png` | a1_elite_brute_den: barrel rolls on the floor surface |
| `before_after_facing_x4.png` | 4x crop, old evidence against the fix |
| `contact_sheet.png` | the nine stills |

The thin sight line (pale when clear, dashed Ember red when blocked) is an
evidence overlay drawn only by the debug arena's archer suite.

Regenerate: `xvfb-run -a -s "-screen 0 1920x1080x24" $G --path . --rendering-driver opengl3 --resolution 640x360 res://src/gameplay/enemies/debug/enemy_arena.tscn -- --archers`

## Tests

- `tests/unit/enemies/enemy_aim_test.gd` (18): facing decision, muzzle side,
  sight-line points, terrain-only ray masks, kiter facing while backing off,
  facing at tell start and at release after a cross-over, no shot without sight,
  authored tell kept when sight returns, blind archer and wisp close in, melee
  ignores sight, data flags.
- `tests/integration/enemies/enemy_shooter_world_test.gd` (12): sprite, pivot
  and glint flipped from the first frame, arrow looses from the bow side, arrow
  stops on a StaticBody wall (with puff) and on a tile wall, passes a one-way
  plank, a muzzle pressed into a wall cannot fire through it, floor waves run on
  the floor surface and stop at a wall, kegs land on the floor surface, the
  archer holds fire behind a wall and shoots once it is gone, one-way planks do
  not block sight, shipped data flags.
- Each regression test was run against the unfixed code first and failed.
