#!/usr/bin/env bash
# Smoke gate for Last Orders (proof kit): boots the title, tavern, a map, a
# fight and the results page headless, then plays 60 game seconds with each
# bot policy. Fails (exit 1) when any boot prints a script or data error.
#
# Usage: tools/batch/smoke.sh [project_dir]
#   GODOT=/path/to/godot tools/batch/smoke.sh
# Logs: /tmp/proof-kit-smoke/<step>.log. Runs one process at a time.
set -u
PROJECT="${1:-$(cd "$(dirname "$0")/../.." && pwd)}"
G="${GODOT:-/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64}"
LOGS=/tmp/proof-kit-smoke
mkdir -p "$LOGS"
export XDG_DATA_HOME=/tmp/xdg-proof-kit-smoke
# Lines that fail the gate. Engine exit noise (leaked ObjectDB instances,
# resources in use at exit) is not a game error and is ignored.
FAIL_RE='SCRIPT ERROR|Parse Error|Compile Error|DATA ERROR|ERROR: Failed to load|ERROR: Cannot open|Invalid call|Invalid access|Nonexistent function|SOFTLOCK'
IGNORE_RE='resources still in use at exit|ObjectDB instances were leaked'
fails=0

check() {
  local name="$1" log="$LOGS/$1.log" bad
  bad=$(grep -E "$FAIL_RE" "$log" | grep -Ev "$IGNORE_RE" | sort | uniq -c | sort -rn | head -8)
  if [ -n "$bad" ]; then
    echo "FAIL $name"
    echo "$bad" | sed 's/^/    /'
    fails=$((fails + 1))
  else
    echo "ok   $name"
  fi
}

boot() {
  local name="$1"; shift
  timeout 120 "$G" --headless --path "$PROJECT" --fixed-fps 60 --quit-after 600 -- "$@" > "$LOGS/$name.log" 2>&1
  check "$name"
}

echo "smoke: project $PROJECT"
boot title --route=title
boot tavern --route=tavern --no-tips
boot run_map --route=run_map --no-tips
boot combat_room --route=combat_room --no-tips
boot run_results --route=run_results --no-tips
for p in novice average skilled; do
  timeout 300 "$G" --headless --path "$PROJECT" --fixed-fps 60 -- --autoplay --bot="$p" --seed=1 --runs=1 --seconds=60 \
    > "$LOGS/bot_$p.log" 2>&1
  check "bot_$p"
  grep -q "scene combat_room\|scene boss_room" "$LOGS/bot_$p.log" || { echo "FAIL bot_$p never reached a fight"; fails=$((fails + 1)); }
done
if [ "$fails" -gt 0 ]; then
  echo "smoke: $fails step(s) failed (logs in $LOGS)"
  exit 1
fi
echo "smoke: all steps passed"
