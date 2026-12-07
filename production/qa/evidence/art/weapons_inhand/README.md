# In-hand weapon strips: evidence

- r1 to r22: critic rounds. Each round keeps critic-A.md (art director) and critic-B.md (technical artist), both Opus subagents given the art bible and the images only. Images are kept for r8 (Rapier and Cleaver pass) and r22 (the latest Chain Flail round).
- Rapier passed in r8 at 8.05 and 8.3; Cleaver at 8.05 and 8.2. Both strips are frozen from r8 (r22 rebuilds them byte for byte).
- Chain Flail: best round r21 at 7.8 and 7.9; not yet at 8, so its strips sit under "weapon_anims_pending" in sprite.json and fights show the base strips for it.
- ingame/: Godot 4.7.2 screenshots. `debug_arena.tscn -- --weapon=<id> --autoplay=combo|heavy --shot_hit=<n>` for the swings; `-- --route=tavern --no-tips --tavern-demo=forge --tavern-rack=rapier` for the owned Weapon Rack row.
