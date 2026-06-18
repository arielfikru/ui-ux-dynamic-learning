#!/usr/bin/env bash
# fetch-refs.sh — download UI/UX reference projects, slice the (tall) boards into
# readable pieces, and emit a SHUFFLED queue of piece paths for the agent to read
# and filter (skipping non-UI presentation slides).
#
#   bash scripts/fetch-refs.sh <outdir> <project-url> [<project-url> ...]
#
# Example:
#   bash scripts/fetch-refs.sh /tmp/uiref \
#     https://www.behance.net/gallery/246643779/AniBox-... \
#     https://www.behance.net/gallery/240198007/Anime-...
#
# Requires: gallery-dl, ffmpeg (+ffprobe), python3.
# Output: <outdir>/queue.txt — shuffled list of piece PNG paths (read top-down,
#         skip presentation/explanation slides, keep ~6-8 real UI screens).
set -e

OUT="${1:?usage: fetch-refs.sh <outdir> <url> [url...]}"; shift
[ "$#" -ge 1 ] || { echo "give at least one project URL"; exit 1; }

DL="$OUT/dl"; PIECES="$OUT/pieces"
rm -rf "$DL" "$PIECES"; mkdir -p "$DL" "$PIECES"

i=0
for u in "$@"; do
  i=$((i+1))
  if echo "$u" | grep -q '/gallery/[0-9]'; then
    id="be$(echo "$u" | sed -E 's#.*/gallery/([0-9]+)/.*#\1#')"
  elif echo "$u" | grep -qi 'pinterest'; then
    id="pin$i"
  else
    id="src$i"
  fi
  echo "downloading $id ..."
  gallery-dl -D "$DL/$id" --range 1-3 "$u" >/dev/null 2>&1 || echo "  (gallery-dl failed for $u)"
done

# slice every board into ~2600px bands, scaled to width 700
for f in $(find "$DL" -type f \( -name '*.png' -o -name '*.jpg' -o -name '*.jpeg' -o -name '*.webp' \) | sort); do
  id=$(basename "$(dirname "$f")")
  H=$(ffprobe -v error -select_streams v:0 -show_entries stream=height -of csv=p=0 "$f" 2>/dev/null) || continue
  W=$(ffprobe -v error -select_streams v:0 -show_entries stream=width  -of csv=p=0 "$f" 2>/dev/null) || continue
  [ -z "$H" ] && continue
  N=$(awk -v h="$H" 'BEGIN{n=int(h/2600+0.5); if(n<1)n=1; if(n>15)n=15; print n}')
  band=$(awk -v h="$H" -v n="$N" 'BEGIN{print int(h/n)}')
  base=$(basename "$f" | sed -E 's/\.[a-z]+$//')
  for i in $(seq 0 $((N-1))); do
    y=$((i*band))
    ffmpeg -y -loglevel error -i "$f" -vf "crop=${W}:${band}:0:${y},scale=700:-1" \
      "$PIECES/${id}_${base}_$(printf %02d "$i").png" 2>/dev/null || true
  done
done

python3 - "$PIECES" "$OUT/queue.txt" <<'PY'
import os, sys, random
pdir, outq = sys.argv[1], sys.argv[2]
files = [os.path.join(pdir, f) for f in os.listdir(pdir) if f.endswith('.png')]
random.shuffle(files)
open(outq, 'w').write('\n'.join(files))
print(f"{len(files)} pieces -> {outq} (shuffled). Read top-down; skip non-UI slides.")
PY
