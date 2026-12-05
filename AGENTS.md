# Agent Notes — Mixxx Lite

This is a **personal fork** of Mixxx. The goal is a small, low-memory,
2-deck DVS build for a **MacBook Air (Early 2014, i5-4260U, 4 GB RAM)** on
**macOS 12.2 Monterey**, controlled through a Reloop Flux Go. It should also
run on the Intel build host (macOS 15.8.3).

## Hard constraints

- Base branch is **Mixxx 2.5** (bundled Qt 6.5.3, macOS 11+). Do **not** rebase
  onto `main`/2.7: Qt 6.10 requires macOS 13+.
- Vinyl control / DVS must keep working.
- Keep the library, Serato crate import, and one waveform per deck.
- Target macOS 12+, `x86_64`, deployment target `12.0`.
- Use `OPTIMIZE=portable`. Never `native`: the host is Skylake, the Air is
  Haswell, and `-march=native` can emit unsupported instructions.
- Do **not** push upstream or open PRs. Work on the local `lite` branch unless
  the owner asks otherwise.
- Every removal must be reversible: one commit per feature, with the build flag
  or source diff documented.
- Keep the GPLv2-or-later license and Mixxx attribution intact.
- Preserve `LICENSE`, `COPYING`, copyright headers, and
  `res/skins/*/skin.xml` notices.
- Skins are **CC BY-SA 3.0**: keep attribution and the license link, and share
  modified skins under the same license.
- Keep the installed third-party license bundle that CMake packages with the
  app.
- Do not use the Mixxx name or logo in a publicly distributed build. Personal
  builds may keep the name but must say "unofficial".
- Avoid APIs newer than macOS 12.0 in code we add.

## Build

```sh
./dev/build-lite.sh          # configure + build
./dev/build-lite.sh --fresh  # wipe the build directory first
```

The first configure uses the prebuilt 2.5 dependency bundle in
`dev/buildenv/` (972 MB). No Homebrew or sudo is required for the build itself.

## Layout

```text
src/            C++ source (engine/, library/, vinylcontrol/, qml/, preferences/)
res/skins/      Legacy skins (QML is disabled in this build)
dev/            Build script and project notes for this fork
dev/buildenv/   Downloaded prebuilt dependencies (not in the repo)
build-lite/     Build output (git-ignored)
```

## Style

Follow the surrounding Mixxx style: 4 spaces, `m_` members, `p` pointers,
`snake_case` ControlObject keys, `///` doc comments in headers. Keep formatting
commits separate from logic commits.

## Upstream policy

The upstream project has its own AI-contribution rules. This fork is personal
and does not submit upstream PRs, so those rules do not apply here. If that
ever changes, re-read `AGENTS.md` upstream before opening a PR.
