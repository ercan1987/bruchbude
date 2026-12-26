#!/bin/sh
# Test starten: tests/lauf.sh bruch 640x360   (auch: echte, look). Braucht xvfb, Godot 4.8 im Pfad
cd "$(dirname "$0")/.." && T=$1 && shift
godot --headless --import . >/dev/null 2>&1
xvfb-run -a -s "-screen 0 1280x720x24" godot --path . --rendering-driver opengl3 --audio-driver Dummy "res://tests/$T.tscn" -- --test "$@" 2>&1 | grep -E "^OK|FEHLER|Fehler|SCRIPT ERROR|at: .*(scripts|tests)|laut|leise|geschafft|erwischt|Aufrufe"
