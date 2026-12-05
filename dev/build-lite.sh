#!/usr/bin/env bash
# Build a stripped, DVS-capable Mixxx ("Mixxx Lite") for Intel Macs.
#
# Base: Mixxx 2.5 stable (bundled Qt 6.5.3, macOS 11+).
# Target: macOS 12.0+ x86_64 — runs on the 2014 Air (12.2) and the build host.
#
# Usage:
#   ./dev/build-lite.sh            # configure + build
#   ./dev/build-lite.sh --fresh    # wipe build dir first
#
# Everything is reversible: the feature switches are just CMake flags in the
# CMAKE_FLAGS array below. Delete a -D flag to restore that feature.
#
# First run uses the pre-downloaded bundle in dev/buildenv/. If it is missing,
# tools/macos_buildenv.sh downloads it (~972 MB) automatically.
# No Homebrew or sudo is required.

set -euo pipefail

PROJECTS="${PROJECTS:-/Users/jeremy/projects}"
REPO="${REPO:-$PROJECTS/mixxx-lite}"
FORK_URL="${FORK_URL:-git@github.com:jezard/mixxx-lite.git}"
UPSTREAM_URL="${UPSTREAM_URL:-https://github.com/mixxxdj/mixxx.git}"
BASE_REF="${BASE_REF:-2.5}"        # 2.5 = Qt 6.5.3 = macOS 11+
BRANCH="${BRANCH:-lite}"
BUILD="${BUILD:-$REPO/build-lite}"
JOBS="${JOBS:-$(sysctl -n hw.ncpu)}"
CONFIGURE_ONLY=0

# Shared dependency bundle (kept outside the repo so re-clones don't re-download).
export BUILDENV_BASEPATH="${BUILDENV_BASEPATH:-$PROJECTS/dev/buildenv}"
export BUILDENV_RELEASE=TRUE

export PATH="$HOME/.local/bin:$PATH"

# --- source checkout ---------------------------------------------------------
if [ ! -d "$REPO/.git" ]; then
  git clone "$FORK_URL" "$REPO"
fi

cd "$REPO"

git remote get-url upstream >/dev/null 2>&1 || git remote add upstream "$UPSTREAM_URL"
git fetch upstream "$BASE_REF"

if git show-ref --verify --quiet "refs/heads/$BRANCH"; then
  git checkout "$BRANCH"
else
  git checkout -b "$BRANCH" FETCH_HEAD
fi

# --- build environment -------------------------------------------------------
# The upstream buildenv script is not `set -u` safe (it reads optional
# GITHUB_ENV / BUILDENV_* variables), so relax nounset just around it.
set +u
# shellcheck disable=SC1091
source tools/macos_buildenv.sh setup
set -u

# --- configure ---------------------------------------------------------------
CMAKE_FLAGS=(
  # core config
  -DCMAKE_BUILD_TYPE=Release
  -DCMAKE_OSX_DEPLOYMENT_TARGET=12.0
  -DCMAKE_OSX_ARCHITECTURES=x86_64
  -DCMAKE_TOOLCHAIN_FILE="$MIXXX_VCPKG_ROOT/scripts/buildsystems/vcpkg.cmake"
  -DVCPKG_TARGET_TRIPLET="$VCPKG_TARGET_TRIPLET"

  # Portability: host is Skylake, target is Haswell. Never use `native`.
  -DOPTIMIZE=portable

  # platform
  -DQT6=ON
  -DQML=OFF                 # legacy skin engine = lighter, easier to strip
  -DMIXXX_LITE=ON           # skip samplers/mic/aux players in CoreServices
  -DMACOS_BUNDLE=ON
  "-DMACOS_BUNDLE_NAME=Mixxx Lite"
  -DMACOS_BUNDLE_IDENTIFIER=technology.wizard.mixxxlite
  -DCOREAUDIO=ON            # native mp3/aac decoder
  -DBATTERY=OFF             # no battery meter

  # KEEP: DVS / vinyl control (needed for the Reloop Flux Go)
  -DVINYLCONTROL=ON

  # STRIP: network / broadcast / effects / analysis / controller drivers
  -DBROADCAST=OFF
  -DQTKEYCHAIN=OFF
  -DLILV=OFF                # LV2 effects
  -DAU_EFFECTS=OFF          # Audio Unit effects
  -DKEYFINDER=OFF           # musical key detection
  -DENGINEPRIME=OFF         # Denon export
  -DHID=OFF                 # USB HID controllers
  -DBULK=OFF                # USB bulk controllers
  -DHSS1394=OFF             # FireWire controllers

  # STRIP: niche audio formats (FFmpeg still covers mp3/aac/flac/wav)
  # NOTE: cannot disable Opus. The prebuilt libsndfile.a in the 2.5 bundle is
  # compiled with Opus support and references the opus symbols unconditionally,
  # so the link fails with OPUS=OFF. Keep it ON (it is small).
  -DOPUS=ON
  -DMODPLUG=OFF
  -DWAVPACK=OFF
  -DMAD=OFF

  # dev / packaging
  -DBUILD_TESTING=OFF
  -DBUILD_BENCH=OFF
  -DDOWNLOAD_MANUAL=OFF
  -DWARNINGS_FATAL=OFF
  -DDEBUG_ASSERTIONS_FATAL=OFF
)

if [ "${1:-}" = "--fresh" ]; then
  rm -rf "$BUILD"
elif [ "${1:-}" = "--configure-only" ]; then
  CONFIGURE_ONLY=1
fi
mkdir -p "$BUILD"

cmake -S "$REPO" -B "$BUILD" -G Ninja "${CMAKE_FLAGS[@]}"

# --- build -------------------------------------------------------------------
if [ "$CONFIGURE_ONLY" -eq 0 ]; then
  cmake --build "$BUILD" --parallel "$JOBS"

  echo
  echo "Built: \"$BUILD/Mixxx Lite.app\" (or $BUILD/mixxx)"
else
  echo
  echo "Configured only: $BUILD"
fi
