#!/usr/bin/env bash
# Launch the lite build with a throwaway settings dir, check it stays alive,
# print RSS and the settings that matter, then quit it.
#
# Usage: ./dev/smoke-test.sh

set -euo pipefail

REPO="${REPO:-/Users/jeremy/projects/mixxx-lite}"
APP="$REPO/build-lite/Mixxx Lite.app"
BIN="$APP/Contents/MacOS/Mixxx Lite"
SETTINGS="${SETTINGS:-/tmp/mixxx-lite-smoke}"
LOG="${LOG:-/tmp/mixxx-lite-smoke.log}"
WAIT="${WAIT:-15}"

if [ ! -x "$BIN" ]; then
  echo "missing binary: $BIN" >&2
  exit 1
fi

rm -rf "$SETTINGS" "$LOG"

"$BIN" --settings-path "$SETTINGS" >"$LOG" 2>&1 &
PID=$!
echo "launched pid=$PID"
sleep "$WAIT"

if ! kill -0 "$PID" 2>/dev/null; then
  echo "FAIL: app exited during startup" >&2
  tail -120 "$LOG" >&2
  exit 1
fi

echo "--- rss ---"
ps -o pid,rss,vsz,%cpu,command -p "$PID"

echo "--- settings keys ---"
CFG="$SETTINGS/mixxx.cfg"
if [ -f "$CFG" ]; then
  grep -nE 'num_decks|num_samplers|WaveformType|CueRecall|ShowSeratoLibrary' "$CFG" || true
else
  echo "no mixxx.cfg yet"
fi

echo "--- graceful quit ---"
osascript -e 'tell application "Mixxx Lite" to quit' 2>/dev/null || true
for _ in $(seq 1 10); do
  kill -0 "$PID" 2>/dev/null || break
  sleep 1
done
if kill -0 "$PID" 2>/dev/null; then
  echo "forcing quit"
  kill "$PID" 2>/dev/null || true
  sleep 2
  kill -9 "$PID" 2>/dev/null || true
fi

echo "--- log tail ---"
tail -120 "$LOG"
echo "--- done ---"
