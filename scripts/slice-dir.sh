#!/usr/bin/env bash
# slice-dir.sh — slice a folder of already-downloaded reference images (e.g.
# Dribbble shots fetched via Playwright + curl) into readable pieces and APPEND
# a shuffled list of piece paths to <outdir>/queue.txt.
#
#   bash scripts/slice-dir.sh <imagedir> <outdir>
#
# Single-screen images (Dribbble/Pinterest) stay whole; tall images are banded.
# Requires: ffmpeg (+ffprobe), python3.
set -e

SRC="${1:?usage: slice-dir.sh <imagedir> <outdir>}"
OUT="${2:?usage: slice-dir.sh <imagedir> <outdir>}"
PIECES="$OUT/pieces"; mkdir -p "$PIECES"

for f in $(find "$SRC" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' -o -name '*.webp' \) | sort); do
  H=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$f" 2>/dev/null) || continue
  W=$(ffprobe -v error -select_streams v:0 -show_entries stream=width  -of csv=p=0 "$f" 2>/dev/null) || continue
  [ -z "$H" ] && continue
  N=$(awk -v h="$H" 'BEGIN{n=int(h/2600+0.5); if(n<1)n=1; if(n>15)n=15; print n}')
  band=$(awk -v h="$H" -v n="$N" 'BEGIN{print int(h/n)}')
  base="dir_$(basename "$f" | sed -E 's/\.[a-z]+$//')"
  for i in $(seq 0 $((N-1))); do
    y=$((i*band))
    ffmpeg -y -loglevel error -i "$f" -vf "crop=${W}:${band}:0:${y},scale=700:-1" \
      "$PIECES/${base}_$(printf %02d "$i").png" 2>/dev/null || true
  done
done

python3 - "$PIECES" "$OUT/queue.txt" <<'PY'
import os, sys, random
pdir, outq = sys.argv[1], sys.argv[2]
files = [os.path.join(pdir, f) for f in os.listdir(pdir) if f.endswith('.png')]
random.shuffle(files)
open(outq, 'w').write('\n'.join(files))
print(f"{len(files)} pieces -> {outq} (shuffled). Read top-down; skip non-UI.")
PY
