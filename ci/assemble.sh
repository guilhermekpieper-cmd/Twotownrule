#!/usr/bin/env bash
# Junta os trechos ja desenhados, mistura o audio, grava a marca e a tela final. Uso: ci/assemble.sh <clip>
set -euo pipefail
CLIP="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
cat > settings.json <<JSON
{"voice": {"provider": "kokoro"}, "blender": "$ROOT/ci/blender", "render_jobs": 1}
JSON
CLIPDIR="$ROOT/bounce/clips/$CLIP"
# cada trecho chega numa pasta seg-<n>; o projeto espera segs/<n>
for d in "$CLIPDIR"/segs/seg-*; do
  n="${d##*/seg-}"
  mv "$d" "$CLIPDIR/segs/$n"
done
python3 make_video.py voice "$CLIP" --target ${TARGET:-32.6}
python3 bounce/tools/story_render.py "$CLIPDIR" --res 1080x1920 --samples 24 --quality final --only-post
python3 marca/finalizar.py "bounce/clips/$CLIP/out.mp4"
