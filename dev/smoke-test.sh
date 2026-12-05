#!/usr/bin/env bash
# Launch the packaged lite build against a throwaway settings dir and verify the
# lite defaults. Mixxx writes its config on a *graceful* quit only, and on a
# brand-new settings dir it opens a "choose music folder" dialog before the main
# window, so we seed an empty library directory first.
#
# Usage: ./dev/smoke-test.sh
#   APP="/path/Mixxx Lite.app" ./dev/smoke-test.sh

set -euo pipefail

REPO="${REPO:-/Users/jeremy/projects/mixxx-lite}"
if [ -n "${APP:-}" ]; then
  :
elif [ -x "$REPO/dist/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" ]; then
  APP="$REPO/dist/Mixxx Lite.app"
else
  APP="$REPO/build-lite/Mixxx Lite.app"
fi
BIN="$APP/Contents/MacOS/Mixxx Lite"
SETTINGS="${SETTINGS:-/tmp/mixxx-lite-smoke}"
MUSIC="${MUSIC:-/tmp/mixxx-lite-smoke-music}"
LOG="$SETTINGS/mixxx.log"

if [ ! -x "$BIN" ]; then
  echo "missing binary: $BIN" >&2
  exit 1
fi

rm -rf "$SETTINGS" "$MUSIC"
mkdir -p "$SETTINGS" "$MUSIC"

# --- first run: create the database only, then stop at the folder dialog ------
"$BIN" --settings-path "$SETTINGS" >/dev/null 2>&1 &
P0=$!
for _ in $(seq 1 24); do
  [ -f "$SETTINGS/mixxxdb.sqlite" ] && break
  sleep 1
done
sleep 1
kill -9 "$P0" 2>/dev/null || true
wait "$P0" 2>/dev/null || true

if [ ! -f "$SETTINGS/mixxxdb.sqlite" ]; then
  echo "FAIL: database was not created" >&2
  exit 1
fi
sqlite3 "$SETTINGS/mixxxdb.sqlite" \
  "INSERT OR IGNORE INTO directories (directory) VALUES ('$MUSIC');"

# --- second run: let the UI come up ------------------------------------------
# Launch through LaunchServices. Launching the binary directly can leave the
# initial 3x3 QOpenGLWindow unexposed in a background shell, which stalls the
# rest of the UI initialization. GL exposure is occasionally flaky right after
# the seeding run is killed, so allow one retry.
launch() {
  pkill -f "$BIN" 2>/dev/null || true
  sleep 2
  open -n -a "$APP" --args --settings-path "$SETTINGS"
  sleep 2
  osascript -e 'tell application "Mixxx Lite" to activate' >/dev/null 2>&1 || true
}

wait_ready() {
  PID=""
  for _ in $(seq 1 40); do
    PID="$(pgrep -n -f "$BIN" 2>/dev/null || true)"
    # "Running Mixxx" is logged just before exec(), but qDebug occasionally
    # buffers it. These two markers are emitted after the skin and audio
    # device are up, which is far enough through startup to be meaningful.
    if [ -n "$PID" ] &&
       grep -q 'Loaded skin "LateNight"' "$LOG" 2>/dev/null &&
       grep -q 'PortAudio: Started stream successfully' "$LOG" 2>/dev/null; then
      sleep 4
      return 0
    fi
    sleep 1
  done
  return 1
}

launch
if ! wait_ready; then
  echo "note: first launch stalled before the window; retrying"
  launch
  if ! wait_ready; then
    echo "FAIL: app did not reach the main window" >&2
    tail -80 "$LOG" >&2 2>/dev/null || true
    [ -n "$PID" ] && kill -9 "$PID" 2>/dev/null || true
    exit 1
  fi
fi
if [ -z "$PID" ]; then
  PID="$(pgrep -n -f "$BIN" 2>/dev/null || true)"
fi
echo "launched pid=$PID"

sleep 8
echo "--- rss ---"
ps -o pid,rss,vsz,%cpu,command -p "$PID"

echo "--- resources path ---"
grep -m1 'Loading resources from' "$LOG" || true

echo "--- checks ---"
fail=0
check() { # name, condition-result
  if [ "$2" -eq 1 ]; then echo "ok   $1"; else echo "FAIL $1"; fail=1; fi
}
has() { grep -q "$1" "$LOG" && echo 1 || echo 0; }
count() { grep -c "$1" "$LOG" 2>/dev/null || true; }

check "skin LateNight loaded" \
  "$(has 'Loaded skin "LateNight"')"
check "Serato tables created" \
  "$(has 'Creating Serato library table')"
check "only 2 waveform widgets" \
  "$([ "$(count 'waveform widget added in factory, index 2')" -eq 0 ] && echo 1 || echo 0)"
check "no Channel3 player (2 decks)" \
  "$([ "$(count 'No player found for group: \[Channel3\]')" -gt 0 ] && echo 1 || echo 0)"
check "no Sampler1 player (0 samplers)" \
  "$([ "$(count 'No player found for group: \[Sampler1\]')" -gt 0 ] && echo 1 || echo 0)"
check "no EmptyWaveform fallback" \
  "$([ "$(count "not found -- using 'EmptyWaveform'")" -eq 0 ] && echo 1 || echo 0)"
check "no fatal startup error" \
  "$([ "$(count 'Fatal error')" -eq 0 ] && echo 1 || echo 0)"

echo "--- runtime waveform lines ---"
grep -E 'WaveformWidgetFactory|waveform widget' "$LOG" | tail -5

# --- quit (AppleScript first, then hard kill) --------------------------------
osascript -e 'tell application "Mixxx Lite" to quit' >/dev/null 2>&1 || true
for _ in $(seq 1 10); do
  kill -0 "$PID" 2>/dev/null || break
  sleep 1
done
if kill -0 "$PID" 2>/dev/null; then
  kill "$PID" 2>/dev/null || true
  sleep 2
  kill -9 "$PID" 2>/dev/null || true
fi

echo "--- log tail ---"
tail -20 "$LOG"

if [ "$fail" -ne 0 ]; then
  echo "SMOKE TEST FAILED" >&2
  exit 1
fi
echo "SMOKE TEST PASSED"
