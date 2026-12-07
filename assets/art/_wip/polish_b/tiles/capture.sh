#!/bin/sh
# In-game captures for lane 6A. Usage (repo root): capture.sh <before|after|subdir> [room ids...]
# Same room, seed and delay every time, a fresh profile per shot.
G=${GODOT:-/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64}
OUT="$PWD/production/qa/evidence/polish-b/p6-art/tiles/$1"; shift
mkdir -p "$OUT"
ROOMS=${*:-a2_fight_sluice_gate a2_fight_cistern_steps a2_fight_choir_loft a3_fight_card_room a3_fight_chip_towers a3_fight_coin_vault}
for r in $ROOMS; do
  XDG_DATA_HOME=$(mktemp -d) timeout 90 xvfb-run -a -s "-screen 0 1280x720x24" "$G" --path . --rendering-driver opengl3 --resolution 1280x720 -- --no-tips --route=combat_room --room=$r --seed=7 --shot="$OUT/$r.png" --shot-delay=${DELAY:-6} >/tmp/cap_$r.log 2>&1
  echo "$r $?"
done
