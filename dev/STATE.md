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
  (`kMixxx = "Mixxx Lite"`) changes the window title and application name.
  On macOS the settings path is **not** derived from that name:
  `CoreServices::initializeSettings()` calls `Sandbox::migrateOldSettings()`,
  which hardcodes
  `~/Library/Containers/org.mixxx.mixxx/Data/Library/Application Support/Mixxx`
  unless `--settings-path` is passed.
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
- [x] CMake configure: Qt 6.5.3 static, `OPTIMIZE=portable`, target 12.0.
- [x] Full build succeeded (`x86_64`, `minos 12.0`, bundle id
      `technology.wizard.mixxxlite`).
- [x] Link fix: the bundle's `libsndfile.a` always needs Opus, so `OPUS=ON`.
- [x] Bundle assembled with `cmake --install`; `Contents/Resources` is present
      and is what the packaged app loads (not the source tree).
- [x] Packaging fix: `BundleInstall.cmake.in` now quotes `BUNDLE_NAME` so the
      space in “Mixxx Lite.app” survives codesign.
- [x] `dev/package.sh` installs + ad-hoc signs + zips; `dist/` is git-ignored.
- [x] `MIXXX_LITE` build option skips the four mandatory samplers, microphone
      and aux players (CoreServices).
- [x] LateNight defaults: 2 decks, cue at beginning, beat grid off, all-shader
      Simple waveform (falls back to RGB on a GL 2.1 context), sampler/effect/
      mic racks hidden, vinyl control shown.
- [x] Smoke test passed on the build host: visible window, LateNight parsed,
      Serato tables, a History session row, 2 waveform widgets, no Channel3/4
      players, no samplers, resources loaded from inside the app.
- [x] UI prune: removed the effect/sampler/mic racks, deck 3-4 singletons,
      4-deck mixer/waveforms, sampler/effect settings and their toolbar
      entries, and trimmed the toolbar and library sidebar (AutoDJ,
      Recordings, non-Serato importers). Packaged app footprint fell
      from ~355 MB to **~227–233 MB** (RSS ~420 MB → ~300 MB) on the host.
- [x] History re-enabled (it was removed with the sidebar prune). It is only
      a sidebar model plus one insert per track load, on the library thread.
      Measured on the host: 297.7 MB RSS / 229 MB footprint with one session;
      290.9 MB / 222 MB with 2,000 synthetic sessions, i.e. no measurable
      cost. Sessions can be exported with right-click → Export Playlist.
- [x] Only the dark `LateNight` skin ships; Deere, Shade, Tango and the
      64-sampler variants were removed.
- [x] Tested on the Air (macOS 12.2) by the user: runs well for the intended
      2-deck DVS workflow, ~230 MB idle vs ~1.29 GB for the Serato app.
- [x] History export tested on the Air after re-enabling it: the 2027-01-01
      session exported to `.m3u`, `.pls` and `.csv`. Prefer `.m3u8` for
      libraries with non-ASCII paths; plain `.m3u` falls back to ISO-8859-1
      and URL-encodes those paths.
- [x] User decided to stop memory work at this point and keep the build.
- [ ] Long-run checks if they come up: sleep/wake, multi-hour sets, large
      crate/serato re-import, and a one-off audio blip heard on the first
      deck load after launch (not reproduced; likely one-time shader/texture
      or decoder warm-up). If it recurs, check the log for underruns and
      raise the audio buffer.
- [ ] Next engine cuts: EffectsManager/effect units, RecordingManager,
      analysis scheduler. The corresponding UI and library features are
      already gone.

## Current artifact (2027-01-01)

```text
dist/Mixxx Lite.app          147 MB
dist/Mixxx Lite.zip           53 MB
sha256 53c952a0c780c5eaa6c730fe841cd0c3bec26f4d5f48ccad7b0a5145b34ba1a8
```

Baseline on the build host (iMac 5K, GL 2.1 fallback):
**~298 MB RSS / ~229 MB physical footprint** after startup with History
enabled, down from ~420 MB RSS / ~355 MB before the UI prune. Expect lower on
the Air's 1440×900 non-Retina display.

## Handoff: testing on the Air

1. Copy `dist/Mixxx Lite.zip` over, unzip, move `Mixxx Lite.app` to
   `/Applications`. It is ad-hoc signed, so the first launch may need
   right-click → Open.
2. Settings and the library database live in the macOS container path
   `~/Library/Containers/org.mixxx.mixxx/Data/Library/Application Support/Mixxx/`
   (hardcoded in `Sandbox::migrateOldSettings()`). This is separate from the
   legacy `~/Library/Application Support/Mixxx` folder and from the full app.
3. First run asks for a music folder. Pick the folder that contains the Serato
   `_Serato_` directory so the Serato crates can be imported.
4. Verify: two decks, no sampler/effect/mic racks, Simple waveform, cue at
   0:00 on load (`[Controls] CueRecall = 1`).
5. History: a session is created per launch. Play a track, then right-click
   the session under History → **Export Playlist** to confirm `.m3u8` export.
   The Air's database already contains one session from 2026-12-04.
6. Vinyl control: Preferences → Vinyl Control, select the Flux Go inputs,
   absolute mode; confirm the DVS signal meters move.
7. Watch Activity Monitor RSS while playing two tracks. If it is tight on
   4 GB, the next cut is the effects engine/manager and recording manager.

## Previous plan (completed)

The first full build was run in the background; it failed only at link time
(missing Opus) and was fixed by keeping `OPUS=ON`. The app was then installed
into a proper bundle, packaged, and smoke-tested as described above.

Keep the full `/Applications/Mixxx.app` install untouched.

## Build flags (2.5)

Kept:

- `VINYLCONTROL=ON` (DVS), `COREAUDIO=ON`, `QT6=ON`, `MACOS_BUNDLE=ON`

Disabled:

- `QML=OFF`, `BROADCAST=OFF`, `QTKEYCHAIN=OFF`, `LILV=OFF`, `AU_EFFECTS=OFF`
- `KEYFINDER=OFF`, `ENGINEPRIME=OFF`
- `HID=OFF`, `BULK=OFF`, `HSS1394=OFF`, `BATTERY=OFF`
- `MODPLUG=OFF`, `WAVPACK=OFF`, `MAD=OFF`
- `BUILD_TESTING=OFF`, `BUILD_BENCH=OFF`, `DOWNLOAD_MANUAL=OFF`

`OPUS` stays **ON**: the bundle's `libsndfile.a` references it unconditionally.

`MIXXX_LITE=ON` skips the sampler, microphone and aux players in
`CoreServices::initialize`. Still source edits: recording, AutoDJ, built-in
effects engine, key/beat preference pages.

## Settings map

| Requirement | Setting |
|---|---|
| 2 decks | `[App] num_decks = 2` |
| Cue at start | `[Controls] CueRecall = 1` (`SeekOnLoadMode::Beginning`) |
| Waveform progress | `[Waveform] WaveformType = 20` (all-shader Simple; falls back to RGB on a GL 2.1 context) |
| No beat grid | `[Waveform] beatGridAlpha = 0` |
| Serato crates | `[Config] ShowSeratoLibrary = 1` (default) |
| No samplers | `MIXXX_LITE` skips all sampler players; the rack is removed |

Settings and database (macOS container path, separate from the installed full
Mixxx and from the legacy `~/Library/Application Support/Mixxx`):

```text
~/Library/Containers/org.mixxx.mixxx/Data/Library/Application Support/Mixxx/
```

## Commands

```sh
# build
./dev/build-lite.sh
./dev/build-lite.sh --fresh

# install resources, sign, zip -> dist/
./dev/package.sh

# launch a throwaway copy and verify 2 decks / 0 samplers / Serato / RSS
./dev/smoke-test.sh

# run with explicit settings (overrides the macOS container default)
"dist/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" --settings-path /tmp/mixxx-lite-settings

# inspect binary compatibility
otool -l "dist/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" | grep -A4 LC_BUILD_VERSION
vtool -show-build "dist/Mixxx Lite.app/Contents/MacOS/Mixxx Lite"

# measure memory
ps -o pid,rss,command -p "$(pgrep -f 'Mixxx Lite.app/Contents/MacOS/Mixxx Lite' | head -1)"
```

## Risks / watch items

- 4 GB RAM is tight; waveform rendering, effects and sampler slots are the
  likely memory/CPU costs. Measure before and after each cut.
- Intel HD 5000 + OpenGL 4.1 is supported, but the `Simple` waveform is the
  lightest option. Qt 6.5.3 still supports OpenGL on macOS 12. On the build
  host Qt only gets a GL 2.1 context, so the all-shader Simple waveform falls
  back to RGB; the Air may vary. Verify which widget is used there.
- `QML=OFF` legacy UI must be smoke-tested on 2.5.
- The LateNight skin still instantiates sampler/deck 3–4 templates and the
  parser logs “No player found” warnings for them. They are harmless, but
  pruning those templates is the next easy memory/startup win.
- The 2.5 branch is 2.5.7-dev; 2.5.6 is the stable fallback.
- macOS 12.2 is old; if Qt 6.5.3 hits a runtime API issue, test 2.4/Qt 5.15.
- The Air is dual-core 1.4 GHz: expect slow library scans. Disable automatic
  analysis and scan in small batches.
