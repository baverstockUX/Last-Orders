#!/bin/bash
# capture.sh NAME SECONDS [game args...]
# Records a 1080p Movie Maker clip of the game (MJPEG + game audio) to $TRAILER_CAP/NAME.avi
# and the player/enemy track CSV that edit.py uses for close-ups. Needs xvfb-run and
# tools/trailer/edit/override.cfg.example copied to the project root as override.cfg (never commit it).
name=$1; secs=$2; shift 2
CAP=${TRAILER_CAP:-/tmp/cap}; GODOT=${GODOT:-godot}
mkdir -p "$CAP"; cd "$(dirname "$0")/../../.."
xvfb-run -a -s "-screen 0 1920x1080x24" "$GODOT" --path . --rendering-driver opengl3 \
  --write-movie "$CAP/$name.avi" --fixed-fps 30 --quit-after $((secs*30)) \
  -- "$@" --trailer-track="$CAP/$name.csv" > "$CAP/$name.log" 2>&1
echo "done $name"
