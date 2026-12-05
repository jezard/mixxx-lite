# Project State — Mixxx Lite (DVS)

Last updated: 2026-12-05

## Goal

Personal, stripped-down Mixxx build for a **2-deck DVS** setup with a
**Reloop Flux Go**. Only these are required:

- load library tracks into a maximum of 2 decks
- cue at the start of the track (0:00.000)
- one waveform per deck, for progress only (no beat alignment)
- library, including **Serato crates**
- vinyl/timecode control (DVS)

Explicitly **not** needed: recording, broadcasting/"on air", effects, AutoDJ,
samplers, key detection, Engine Prime export, HID/bulk/FireWire controllers.

## Machines

### Target

- MacBook Air (Early 2014)
- Intel Core i5-4260U, 1.4 GHz dual-core (Haswell), 4 GB DDR3-1600
- macOS **12.2 Monterey** (12.7.6 is the last Monterey release; could update)
- Intel HD 5000 (OpenGL 4.1)
- Reloop Flux Go (USB-C DVS audio interface)

### Build host

- Intel Core i5-6500 (Skylake), 24 GB RAM
- macOS 15.8.3
- Xcode Command Line Tools (install pending at time of writing)
- CMake 3.31.6 + Ninja 1.13.2 in `~/.local` (no Homebrew, no sudo)
- 392 GB free disk

The resulting `x86_64` app targets macOS 12.0, so it runs on **both** the Air
(12.2) and the build host (15.8.3).

## Base branch decision

Use **Mixxx 2.5 stable** (`upstream/2.5`, project version 2.5.7):

- The prebuilt 2.5 bundle contains **Qt 6.5.3 (static)**, which targets
  macOS 11+, so 12.2 Monterey is safely supported.
- Prebuilt deps: `mixxx-deps-2.5-x64-osx-min1100-release-40c29ff.zip`
  (972 MB packed, 2.5 GB extracted,
  SHA256 `a9b7dd2cb9ab00db6d05ac1f05aab933ed0ab2697f71db1a1bad70305befcf1b`).
- Legacy skins are still available; `QML=OFF` keeps the lighter widget UI.

Do **not** use `main` (2.7-dev): it uses Qt 6.10, which targets **macOS 13+**.

Fallback if the Qt 6.5.3 bundle misbehaves on 12.2: Mixxx **2.4** (Qt 5.15,
triplet `min1012`, macOS 10.12+).

## Portability rules

- Architecture: `x86_64` (both machines are Intel).
- Deployment target: `CMAKE_OSX_DEPLOYMENT_TARGET=12.0`.
- `-DOPTIMIZE=portable`. **Never `native`**: the host is Skylake and the target
  is Haswell; `-march=native` can emit instructions the Air does not have.
- Both CPUs support SSE4.2/AVX2, so `-march=haswell` is a possible later
  performance experiment, but portable is the safe default.

## Decisions

- Personal use only; not redistributed. Keep the "Mixxx Lite" name and icon
  under Mixxx's personal-fork trademark exception, with an "unofficial"
  disclaimer. A publicly distributed build must be renamed and re-iconed.
- Git commits: `Jeremy Summers <2387216+jezard@users.noreply.github.com>`.
- License: **GPLv2-or-later**. Preserve `LICENSE`, `COPYING`, copyright
  headers, and the bundled third-party notices.
- Skins are **CC BY-SA 3.0**: retain author credit and license link; share
  modified skins under the same license.
- No `git push` and no PRs unless explicitly requested.

## Branding / identity

- Bundle name: `Mixxx Lite`, bundle ID `technology.wizard.mixxxlite`.
- One-line source change in `src/util/versionstore.cpp`
  (`kMixxx = "Mixxx Lite"`) makes the window title and the default settings
  path `~/Library/Application Support/Mixxx Lite`, separate from the installed
  full Mixxx.
- Optional cosmetic follow-ups in `src/main.cpp`:
  `setOrganizationDomain("wizard.technology")` and
  `setDesktopFileName("technology.wizard.mixxxlite")`.
- Keep the existing Mixxx icon for personal use, with the README/About
  disclaimer. Replace it before any public distribution.

## UI policy for disabled features

Prefer **inert UI over deletion** where removal is entangled:

- Compile-time removals (`BROADCAST`, `MODPLUG`, `KEYFINDER`) already disappear
  via `#ifdef`; no stub is needed.
- Recording, AutoDJ, effects, samplers, microphone, preview deck and
  key/beat-detection preferences stay in the UI but are gated behind a
  `MIXXX_LITE` compile define. Clicking them shows
  *"… is not available in this lite build."*
- Hide the corresponding skin racks with the existing `show_*` attributes so
  the stub controls don't open empty panels.
- Delete source code only where it measurably reduces memory or build size;
  otherwise leave it inert and reversible.

## Status

- [x] Recon: hardware, licenses, base branch, feature flags.
- [x] CMake + Ninja installed in `~/.local`.
- [x] Draft README / AGENTS / STATE.
- [x] Pre-download 2.5 dependency bundle — SHA256 verified, extracted (Qt 6.5.3).
- [ ] Xcode Command Line Tools install. The packages are already downloaded and
      Apple-signed in `/Library/Updates/082-41241`. Install them directly
      (this does **not** update macOS):

      ```sh
      sudo -v
      sudo installer -pkg /Library/Updates/082-41241/CLTools_Executables.pkg -target /
      sudo installer -pkg /Library/Updates/082-41241/CLTools_macOSNMOS_SDK.pkg -target /
      sudo installer -pkg /Library/Updates/082-41241/CLTools_macOSLMOS_SDK.pkg -target /
      sudo installer -pkg /Library/Updates/082-41241/CLTools_macOS_SDK.pkg -target /
      sudo installer -pkg /Library/Updates/082-41241/CLTools_SwiftBackDeploy.pkg -target /
      sudo xcode-select --switch /Library/Developer/CommandLineTools
      xcode-select -p
      ```

      Never run the placeholder `xcode-select --switch path/to/Xcode.app`.
      Do not install the “macOS Tahoe” software update.
- [ ] Git config, clone fork, create `lite` branch from `upstream/2.5`.
- [ ] First build via `dev/build-lite.sh`.
- [ ] Smoke test on build host (macOS 15.8.3).
- [ ] Package and copy to the Air; test on macOS 12.2.
- [ ] Lite defaults: `num_decks=2`, `CueRecall=Beginning`,
      `WaveformType=Simple`, `num_samplers=0`.
- [ ] Minimal skin: LateNight-derived, 2 decks + mixer + library + waveform.
- [ ] Code cuts, one commit each: AutoDJ, samplers, effects engine, 4-deck,
      recording, microphone.
- [ ] Measure RSS after each stage.

## Build flags (2.5)

Kept:

- `VINYLCONTROL=ON` (DVS), `COREAUDIO=ON`, `QT6=ON`, `MACOS_BUNDLE=ON`

Disabled:

- `QML=OFF`, `BROADCAST=OFF`, `QTKEYCHAIN=OFF`, `LILV=OFF`, `AU_EFFECTS=OFF`
- `KEYFINDER=OFF`, `ENGINEPRIME=OFF`
- `HID=OFF`, `BULK=OFF`, `HSS1394=OFF`, `BATTERY=OFF`
- `OPUS=OFF`, `MODPLUG=OFF`, `WAVPACK=OFF`, `MAD=OFF`
- `BUILD_TESTING=OFF`, `BUILD_BENCH=OFF`, `DOWNLOAD_MANUAL=OFF`

Not build flags (need source edits later): recording, AutoDJ, samplers,
built-in effects, 4-deck engine objects.

## Settings map

| Requirement | Setting |
|---|---|
| 2 decks | `[App] num_decks = 2` |
| Cue at start | `[Controls] CueRecall = 1` (`SeekOnLoadMode::Beginning`) |
| Waveform progress | `[Waveform] WaveformType = 5` (`Simple`) |
| Serato crates | `[Config] ShowSeratoLibrary = 1` (default) |
| No samplers | `[App] num_samplers = 0` (verify 0 is allowed on 2.5) |

Settings directory (separate from the installed full Mixxx):

```text
~/Library/Application Support/Mixxx Lite/
```

## Commands

```sh
# build
./dev/build-lite.sh
./dev/build-lite.sh --fresh

# run with explicit settings
"build-lite/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" --settings-path "$HOME/Library/Application Support/Mixxx Lite"

# inspect binary compatibility
otool -l "build-lite/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" | grep -A4 LC_BUILD_VERSION
vtool -show-build "build-lite/Mixxx Lite.app/Contents/MacOS/Mixxx Lite"

# measure memory
ps -o pid,rss,command -p "$(pgrep -f 'Mixxx Lite.app/Contents/MacOS/Mixxx Lite' | head -1)"
```

## Risks / watch items

- 4 GB RAM is tight; waveform rendering, effects and sampler slots are the
  likely memory/CPU costs. Measure before and after each cut.
- Intel HD 5000 + OpenGL 4.1 is supported, but the `Simple` waveform is the
  lightest option. Qt 6.5.3 still supports OpenGL on macOS 12.
- `QML=OFF` legacy UI must be smoke-tested on 2.5.
- The 2.5 branch is 2.5.7-dev; 2.5.6 is the stable fallback.
- macOS 12.2 is old; if Qt 6.5.3 hits a runtime API issue, test 2.4/Qt 5.15.
- The Air is dual-core 1.4 GHz: expect slow library scans. Disable automatic
  analysis and scan in small batches.
