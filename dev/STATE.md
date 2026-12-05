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
- [x] Xcode Command Line Tools installed (16.4, clang 17); macOS was not updated.
- [x] Git config, SSH key, clone fork, `lite` branch from `upstream/2.5`.
- [x] First lite slice committed and pushed (`4f9c66dc0c`).
- [x] CMake configure succeeded: Qt 6.5.3 static, `OPTIMIZE=portable`,
      deployment target 12.0.
- [ ] Full build in progress (`./dev/build-lite.sh`, background).
- [ ] Smoke test on build host (macOS 15.8.3).
- [ ] Package and copy to the Air; test on macOS 12.2.
- [x] Lite defaults set in LateNight: `num_decks=2`, `CueRecall=Beginning`,
      `WaveformType=Simple`, `num_samplers=0`; verify at runtime.
- [x] Phase 1 minimal skin: LateNight racks hidden via `show_*` attributes.
- [ ] Phase 2: remove unused rack templates / add inert UI stubs with messages.
- [ ] Code cuts where they measurably help: AutoDJ, samplers, effects engine,
      4-deck, recording, microphone.
- [ ] Measure RSS after each stage.

## Handoff / autonomous plan (2026-12-05)

The first full build is running in the background (`./dev/build-lite.sh`,
background shell `sh_246005c13001n5pf0npDA4E8uU`). When it finishes:

1. **If it failed:** read the log, fix the compile/configure error, commit, and
   rerun. Do not change the 2.5 base or the pinned Qt 6.5.3 bundle to work
   around a compiler issue.
2. **If it succeeded:**
   - Verify `build-lite/Mixxx Lite.app` exists.
   - `vtool -show-build` / `otool -l` should show `minos 12.0` and `x86_64`.
   - Launch with a throwaway settings directory so the full Mixxx install is
     never touched:

     ```sh
     "build-lite/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" \
       --settings-path /tmp/mixxx-lite-test
     ```

   - Check the log for skin/deck/sampler errors and confirm:
     two decks, no samplers, Simple waveform, cue at 0:00, Serato library visible.
   - Measure RSS with `ps -o pid,rss,command -p <pid>`.
3. **Package for the Air:** `ditto -c -k --keepParent "Mixxx Lite.app" "Mixxx Lite.zip"`.
4. Commit/push the results and update this file.
5. **Optional next slice:** add the `MIXXX_LITE` stubs for recording, AutoDJ,
   effects, samplers, mic and key/beat prefs, then rebuild.

Keep the full `/Applications/Mixxx.app` install untouched.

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
