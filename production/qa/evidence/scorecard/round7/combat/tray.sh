#!/bin/bash
# usage: tray.sh <outdir> <name> [bench args...]
cd /home/user/last-orders
G=/tmp/godot-bin/Godot_v4.7.2-stable_linux.x86_64
OUT=$1; NAME=$2; shift 2
mkdir -p $OUT
XDG_DATA_HOME=/tmp/xdg-combat7 timeout 120 xvfb-run -a -s "-screen 0 1280x720x24" $G --path . --rendering-driver opengl3 res://src/ui/hud/dice_tray_bench.tscn -- --no-tips --shots=$OUT --name=$NAME "$@" 2>&1 | grep -E "DiceTrayBench|SCRIPT ERROR|Parse Error|ERROR: res" | head -8
