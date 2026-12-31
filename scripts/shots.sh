#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build

PORT="${PORT:-4197}"
WIDTH="${WIDTH:-1280}"
HEIGHT="${HEIGHT:-720}"
BASE_URL="http://127.0.0.1:${PORT}"
AB_SESSION="fibrin-shots$$"
SERVE_PID=""

if ! curl -sf "${BASE_URL}/index.html" >/dev/null 2>&1; then
  caddy file-server --root web --listen "127.0.0.1:${PORT}" >/dev/null 2>&1 &
  SERVE_PID=$!
  i=0
  while [ "$i" -lt 40 ]; do
    if curl -sf "${BASE_URL}/index.html" >/dev/null 2>&1; then
      break
    fi
    sleep 0.1
    i=$((i + 1))
  done
fi

tab() {
  timeout 25 agent-browser --session "$AB_SESSION" "$@"
}

cleanup() {
  tab close >/dev/null 2>&1 || true
  if [ -n "$SERVE_PID" ]; then
    kill "$SERVE_PID" 2>/dev/null || true
    wait "$SERVE_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

timeout 25 agent-browser --session "$AB_SESSION" --args --use-angle=vulkan,--enable-features=Vulkan,--ignore-gpu-blocklist,--enable-gpu set viewport "$WIDTH" "$HEIGHT" >/dev/null
tab open "${BASE_URL}/?shot=title" >/dev/null

i=0
while [ "$i" -lt 50 ]; do
  READY="$(tab eval 'Boolean(window.__gota && window.__gota.ready)' 2>/dev/null || echo false)"
  if [ "$READY" = "true" ]; then
    break
  fi
  sleep 0.1
  i=$((i + 1))
done

for pair in title:title combat:combat floor2:floor2 boss_finale:boss-finale shop:shop bestiary:bestiary summary:summary; do
  shot="${pair%%:*}"
  outname="${pair#*:}"
  OUT_FILE="build/gate3-${outname}.png"
  tab eval "window.__gota.setShot('${shot}')" >/dev/null
  sleep 0.25
  tab screenshot "$OUT_FILE" >/dev/null
  PROB="$(tab eval 'document.getElementById("problem")?.textContent || "ok"')"
  GLERR="$(tab eval 'document.getElementById("view")?.getContext("webgl2")?.getError()')"
  echo "${shot}: ${OUT_FILE} problem=${PROB} webgl_error=${GLERR}"
done

echo "errors:"
tab errors
