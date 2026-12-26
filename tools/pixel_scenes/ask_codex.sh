#!/bin/bash
# Asks Codex for one picture in our pixel style; snap.py then puts it on our grid.
#   tools/pixel_scenes/ask_codex.sh OUT.png "WHAT TO DRAW" STYLE.png [PHOTO.jpg ...]
# STYLE.png: a sheet of ours (art/smola/), so that the look and a person's face stay the same. For a place, add a real photo or a
# game shot of the spot. About a minute a picture; several can run at once. Sign in first: python3 -I tools/codex_auth.py sync-in
set -eu
out=$(realpath -m "$1"); what=$2; shift 2
pics=(); for p in "$@"; do pics+=(-i "$(realpath "$p")"); done
work=$(mktemp -d); cd "$work"
style="Use your image generation tool to make exactly ONE picture, 1536x1024. True low-resolution pixel art like the first attached picture (same style, same pixel look): big square pixels, flat colours, 2-3 tones a surface with hue-shifted shadows (shadows towards violet, lights towards warm yellow), no gradients, no anti-aliasing, one dark ink outline exactly one art-pixel thick round every figure, none in the background, no words, no letters, no logos. Invented people, nobody real. "
codex exec --skip-git-repo-check -s workspace-write -m gpt-6.2-sol -c model_reasoning_effort=low "${pics[@]}" -- "$style$what" > log.txt 2>&1 < /dev/null || true
# the picture as it was made, not the copy that Codex may have shrunk
id=$(sed -n 's/^session id: //p' log.txt | head -1)
made=$(ls -t "$HOME/.codex/generated_images/$id/"* 2>/dev/null | head -1)
[ -n "$made" ] || { echo "ask_codex: no picture, see $work/log.txt"; tail -5 log.txt; exit 1; }
cp "$made" "$out" && echo "ask_codex: $out"
