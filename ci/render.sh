#!/usr/bin/env bash
# Desenha um video do projeto, aplica marca e tela final. Uso: ci/render.sh <nome-do-clip>
set -euo pipefail
CLIP="$1"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
cat > settings.json <<JSON
{"voice": {"provider": "kokoro"}, "blender": "$ROOT/ci/blender", "render_jobs": 1}
JSON
if [ "$CLIP" = "demo" ]; then
  python3 make_video.py demo
else
  python3 make_video.py voice "$CLIP" --target ${TARGET:-32.6}
  python3 make_video.py check "$CLIP"
  python3 make_video.py final "$CLIP"
fi
python3 marca/finalizar.py "bounce/clips/$CLIP/out.mp4"
