#!/bin/bash
# sheet.sh OUT.jpg COLS files...
o=$1; c=$2; shift 2; n=$#; t=$(mktemp -d); i=0; for f in "$@"; do ln -s "$(realpath $f)" $t/$(printf %03d $i).${f##*.}; i=$((i+1)); done
ffmpeg -v error -y -framerate 1 -i $t/%03d.${1##*.} -vf "scale=640:-2,tile=${c}x$(( (n+c-1)/c )):padding=4" -frames:v 1 -q:v 3 $o; echo "$@" | tr ' ' '\n' | xargs -n1 basename | tr '\n' ' '
