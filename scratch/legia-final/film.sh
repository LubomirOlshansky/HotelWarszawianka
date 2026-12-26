#!/bin/zsh
# The two final takes of the Legia stadium reel on the Mac: summer, then winter. Lossless masters, no caption, no sound.
#   zsh film.sh OUT_DIR      run it from the root of a checkout of origin/main (d2bf3244e or later) whose city is baked.
# The state files lie beside this script. passes.md and life.md only point to the real notes in the shared folder.
set -e
OUT=${1:?OUT_DIR}
HERE=${0:A:h}
${GODOT:-godot} --headless --path game --import >/dev/null 2>&1 || true  # the reel's new scripts
python3 -I tools/still_place.py film $HERE/legia-summer.md
python3 -I tools/still_place.py take $HERE/legia-summer.md legia $OUT/summer --season=summer --open=0
python3 -I tools/still_place.py take $HERE/legia-winter.md legia_winter $OUT/winter --season=winter --open=0
