# Mixxx Lite (DVS)

A personal, stripped-down fork of [Mixxx](https://mixxx.org) for a low-spec
Intel MacBook Air (4 GB RAM) running a **2-deck DVS** setup with a
**Reloop Flux Go**.

This is **not** an official Mixxx release. It is based on **Mixxx 2.5 stable**
(Qt 6.5.3) and is licensed under the **GPLv2-or-later**. It is an unofficial
personal fork, not affiliated with or endorsed by Mixxx e.V.

## Target

- MacBook Air (Early 2014): Intel Core i5-4260U, 1.4 GHz dual-core, 4 GB RAM
- macOS **12.2 Monterey**
- Intel HD 5000 (OpenGL 4.1)
- Reloop Flux Go (USB-C DVS audio interface)
- Turntables/CDJs sending timecode

It also runs on the Intel build host (macOS 15.8.3), because the app is built
for `x86_64` with a macOS 12.0 deployment target.

## Why 2.5 and not `main`

Mixxx `main` (2.7-dev) uses Qt 6.10, which targets **macOS 13+**. The Air is on
12.2, so this project stays on **2.5 stable**, whose bundled Qt 6.5.3 targets
macOS 11+.

## Features kept

- Two decks
- Library with crates, including **Serato library/crate import**
- Session **History** with playlist export (right-click → Export Playlist)
- One progress waveform per deck
- Cue at the start of the loaded track
- Vinyl/timecode control (DVS)
- CoreAudio output
- One dark skin (LateNight); all other bundled skins are removed

## Removed / disabled at build time

- Live broadcasting / "on air"
- LV2 and Audio Unit effects
- Key detection
- Engine Prime export
- HID / USB-bulk / FireWire controller drivers
- WavPack, Modplug and MAD decoders
- Battery meter

Opus is **kept** even though it is not a target format: the prebuilt
`libsndfile.a` in the dependency bundle is compiled with Opus support, so
disabling it fails at link time. The cost is negligible.

Each item is a single, reversible CMake switch in [`dev/build-lite.sh`](dev/build-lite.sh).

## Still to disable (roadmap)

Samplers, microphone and auxiliary players are already skipped at runtime by
the `MIXXX_LITE` build option, and their racks are hidden. The remaining items
stay in the UI as **inert controls** that show *"not available in this lite
build"*; source is removed only where it measurably helps.

- Recording
- AutoDJ
- Built-in effects engine
- Key/beat-detection preference pages

Each of these will land as its own commit so it can be reverted independently.

## Build

Requirements: macOS 12+, Xcode Command Line Tools, CMake 3.22+, Ninja.
No Homebrew required.

```sh
./dev/build-lite.sh          # configure + build
./dev/build-lite.sh --fresh  # wipe the build directory first
./dev/package.sh             # install resources + sign + zip
./dev/smoke-test.sh          # launch against a throwaway settings dir
```

The first configure uses the ~972 MB prebuilt 2.5 dependency bundle in
`dev/buildenv/`. The build targets `x86_64` with
`CMAKE_OSX_DEPLOYMENT_TARGET=12.0` and `OPTIMIZE=portable` (never
`-march=native`, because the build host is Skylake and the Air is Haswell).

`cmake --build` only produces the executable inside the bundle. The skins and
translations are added by `cmake --install`, which `dev/package.sh` runs; it
writes the self-contained app and zip to `dist/`.

## Settings

On macOS the app stores its settings and library in Mixxx's container-style
path, even though this build is not sandboxed:

```text
~/Library/Containers/org.mixxx.mixxx/Data/Library/Application Support/Mixxx/
```

The location is hardcoded in `Sandbox::migrateOldSettings()` and is used by
every macOS launch that does not pass `--settings-path`. The directory is still
named `Mixxx`, not `Mixxx Lite`, and is separate from the legacy
`~/Library/Application Support/Mixxx` folder and from the installed full Mixxx
app.

You can force a different location at launch:

```sh
"build-lite/Mixxx Lite.app/Contents/MacOS/Mixxx Lite" --settings-path /path/to/settings
```

## License, attribution, and trademarks

This fork is **GPLv2-or-later**, like Mixxx. See [`LICENSE`](LICENSE) and
[`COPYING`](COPYING).

If you distribute a build (give the `.app` to someone else):

- Keep `LICENSE`, `COPYING`, and all copyright headers intact.
- Make the corresponding source available — this repository plus the build
  scripts in `dev/`.
- Keep the third-party license notices that CMake installs with the app
  (Qt, PortAudio, FFmpeg, and the rest of the bundled libraries).
- Do not add restrictions of your own on top of the GPL.

**Skins are licensed separately.** The bundled skin (`LateNight`) is
**CC BY-SA 3.0**. If you modify it, keep the author credit and license link in
`skin.xml`, and share the modified skin under CC BY-SA 3.0.

**Trademarks.** "Mixxx" is a trademark of Mixxx e.V. Personal, non-redistributed
forks may keep the name; publicly distributed builds must use a distinct
product name and must not use the Mixxx logo. See
<https://mixxx.org/trademark/>.

"Serato", "Reloop", and "Flux Go" are trademarks of their respective owners and
are used here only to describe compatibility.
