#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p build

PORT="${PORT:-4198}"
WIDTH="${WIDTH:-1920}"
HEIGHT="${HEIGHT:-1080}"
QUERY="${QUERY:-?shot=combat}"
BASE_URL="http://127.0.0.1:${PORT}"
AB_SESSION="fibrin-bench$$"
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
  timeout 30 agent-browser --session "$AB_SESSION" "$@"
}

cleanup() {
  tab close >/dev/null 2>&1 || true
  if [ -n "$SERVE_PID" ]; then
    kill "$SERVE_PID" 2>/dev/null || true
    wait "$SERVE_PID" 2>/dev/null || true
  fi
}
trap cleanup EXIT INT TERM

timeout 30 agent-browser --session "$AB_SESSION" --args --use-angle=vulkan,--enable-features=Vulkan,--ignore-gpu-blocklist,--enable-gpu,--disable-frame-rate-limit,--disable-gpu-vsync set viewport "$WIDTH" "$HEIGHT" >/dev/null
tab open "${BASE_URL}/${QUERY}" >/dev/null

i=0
while [ "$i" -lt 50 ]; do
  READY="$(tab eval 'Boolean(window.__gota && window.__gota.ready)' 2>/dev/null || echo false)"
  if [ "$READY" = "true" ]; then
    break
  fi
  sleep 0.1
  i=$((i + 1))
done

tab eval '(() => {
  const gl = document.getElementById("view").getContext("webgl2");
  const dbg = gl.getExtension("WEBGL_debug_renderer_info");
  const renderer = dbg ? gl.getParameter(dbg.UNMASKED_RENDERER_WEBGL) : gl.getParameter(gl.RENDERER);
  window.__bench = { done: false, result: null };
  const dts = [];
  let warmup = 24;
  let last = performance.now();
  function tick(now) {
    const dt = now - last;
    last = now;
    if (warmup > 0) warmup--;
    else dts.push(dt);
    if (dts.length >= 120) {
      const sorted = dts.slice().sort((a, b) => a - b);
      const mean = dts.reduce((a, b) => a + b, 0) / dts.length;
      const p50 = sorted[Math.floor(sorted.length * 0.50)];
      const p95 = sorted[Math.floor(sorted.length * 0.95)];
      window.__bench.result = {
        resolution: `${gl.canvas.width}x${gl.canvas.height}`,
        renderer,
        webgl_error: gl.getError(),
        textures_loaded: window.__gota.texturesLoaded,
        frames: dts.length,
        mean_ms: +mean.toFixed(2),
        p50_ms: +p50.toFixed(2),
        p95_ms: +p95.toFixed(2),
        fps: +(1000 / mean).toFixed(1)
      };
      window.__bench.done = true;
      return;
    }
    requestAnimationFrame(tick);
  }
  requestAnimationFrame(tick);
  return "started";
})()' >/dev/null

i=0
while [ "$i" -lt 80 ]; do
  DONE="$(tab eval 'Boolean(window.__bench && window.__bench.done)' 2>/dev/null || echo false)"
  if [ "$DONE" = "true" ]; then
    break
  fi
  sleep 0.1
  i=$((i + 1))
done

tab eval 'JSON.stringify(window.__bench.result)'
echo "errors:"
tab errors
