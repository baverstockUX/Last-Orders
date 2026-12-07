#!/usr/bin/env bash
# Captures the same five screens in each font style for a side-by-side sheet.
# Usage: tools/ui/font_style_shots.sh <godot binary> <out dir> [style ...]
# Styles default to: pixel jersey mixed. Shots are 1920 x 1080 (3x the game grid).
set -u
G="$1"; OUT="$2"; shift 2
[ $# -gt 0 ] && STYLES=("$@") || STYLES=(pixel jersey mixed)
mkdir -p "$OUT"
DATA=$(mktemp -d)
run() { XDG_DATA_HOME="$DATA" timeout 60 xvfb-run -a -s "-screen 0 1920x1080x24" "$G" --path . --rendering-driver opengl3 --resolution 1920x1080 "$@" >/dev/null 2>&1; }
for s in "${STYLES[@]}"; do
  run -- --font-style="$s" --route=event --demo --event=a1_strongbox --act=1 --shot="$OUT/$s-event.png" --seconds=9 --shot-delay=9
  run res://src/ui/menus/dev/screens_gallery.tscn -- --font-style="$s" --screen=levelup_perk --gallery-shot="$OUT/$s-levelup.png"
  run res://src/ui/menus/dev/screens_gallery.tscn -- --font-style="$s" --screen=settings --gallery-shot="$OUT/$s-settings.png"
  run -- --font-style="$s" --route=combat_room --act=1 --kind=fight --shot="$OUT/$s-combat.png" --seconds=3 --shot-delay=3
  run -- --font-style="$s" --route=tavern --tavern-runs=2 --tavern-shot="$OUT/$s-tavern.png"
  echo "$s done"
done
rm -rf "$DATA"
