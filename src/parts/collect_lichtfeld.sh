#!/usr/bin/env bash
# Puts LichtFeld Studio in /out, at the same path, because the program looks for its files there.
# Everything is kept except what only compiling needs, so new versions don't lose files they start using.
set -ex
OUT=/out/opt/LichtFeld-Studio
mkdir -p /out
tar c -C / --exclude-from="$(dirname "$0")/lichtfeld_exclude.txt" opt/LichtFeld-Studio | tar x -C /out
git -C /opt/LichtFeld-Studio -c safe.directory='*' log -1 --format='%H %cd' > $OUT/REVISION
test -f $OUT/build/src/python/_lfs_panel_contract.py
test -f $OUT/build/src/visualizer/resources/assets/rmlui/viewport_overlay.rml
du -sh $OUT
