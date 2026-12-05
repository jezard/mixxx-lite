#!/usr/bin/env bash
# Assemble a self-contained Mixxx Lite.app (binary + res/) from the build tree
# and produce a zip for copying to the MacBook Air.
#
# The plain `cmake --build` target only produces the executable inside the
# bundle; skins, translations and Qt resources are added by `cmake --install`.
#
# Usage: ./dev/package.sh
#   DIST=/somewhere ./dev/package.sh   # override output directory

set -euo pipefail

export PATH="$HOME/.local/bin:$PATH"

REPO="${REPO:-/Users/jeremy/projects/mixxx-lite}"
BUILD="${BUILD:-$REPO/build-lite}"
DIST="${DIST:-$REPO/dist}"
CMAKE="${CMAKE:-cmake}"

APP="$DIST/Mixxx Lite.app"
ZIP="$DIST/Mixxx Lite.zip"

if [ ! -x "$BUILD/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" ]; then
  echo "No build found at $BUILD. Run ./dev/build-lite.sh first." >&2
  exit 1
fi

mkdir -p "$DIST"
rm -rf "$APP"

echo "Installing bundle into $DIST ..."
"$CMAKE" --install "$BUILD" --prefix "$DIST"

if [ ! -x "$APP/Contents/MacOS/Mixxx Lite" ]; then
  echo "Install did not produce $APP" >&2
  exit 1
fi
if [ ! -d "$APP/Contents/Resources/skins" ]; then
  echo "Bundle is missing Contents/Resources/skins" >&2
  exit 1
fi

# Ad-hoc sign so Gatekeeper is happier and the copy behaves consistently.
codesign --force --deep --sign - "$APP"

echo "Zipping ..."
ditto -c -k --keepParent "$APP" "$ZIP"

echo
du -sh "$APP" "$ZIP"
shasum -a 256 "$ZIP"
