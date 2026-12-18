---
name: yse-engine-sync
description: Use when the user signals that the yse-soundengine has been changed and dart-yse needs to catch up. Triggers on phrases like "yse-engine is updated", "yse-engine is fixed", "engine updated", "engine rebuilt", "rebuild yse", "refresh yse bindings", "sync yse", "yse changed", "new engine release", "test against the dev engine". Default flow - a new engine release tag: bump the submodule pin, regenerate bindings, fetch the release with tool/fetch_engine.dart. Opt-in flow - an unreleased change: build the dev clone at D:\yse-soundengine and point YSE_DLL_PATH at it for a local test run, never committing bindings generated from it.
---

# yse-engine-sync

Two engine trees are involved, and they are deliberately separate:

1. **Pinned submodule** at `D:\dart-yse\third_party\yse-soundengine` — an ordinary submodule checkout at an engine **release tag**. `ffigen` (`ffigen.yaml`), the drift tests (`gen_obj_constants_test`, `gen_patcher_snapshot_test`, `port_patcher_notes_test`, `patcher_objects_test`), the docs data and `tool/fetch_engine.dart` all read this tree. CI only ever uses it.
2. **Engine dev clone** at `D:\yse-soundengine` — where engine development happens. dart-yse only touches it in the opt-in *unreleased engine* mode (flow B), and never as a source for committed bindings.

First decide which flow the user means:

- **A. The engine change is released** (a new tag exists, or the user says "new release", "bump the engine") → default flow.
- **B. The engine change is not released yet** and the user wants to validate it through the wrapper → opt-in unreleased-engine mode. If it is unclear which, ask.

## A. Default: bump the pin to a new release tag, then fetch

1. Check the submodule is a clean pinned checkout:
   ```powershell
   git -C D:\dart-yse submodule status third_party/yse-soundengine
   git -C D:\dart-yse\third_party\yse-soundengine describe --tags --exact-match
   ```
   The status line must start with a space (not `+`, `-` or `U`) and `describe` must print a release tag. If not, report it and stop — don't reset or re-init the submodule without the user's go-ahead.
2. Bump the pin (only with the user's go-ahead; moving the pin is their decision, normally on a branch tied to an issue):
   ```bash
   cd D:/dart-yse
   git -C third_party/yse-soundengine fetch --tags
   git -C third_party/yse-soundengine checkout <new-tag>
   git add third_party/yse-soundengine
   ```
3. Regenerate the bindings from the newly pinned headers:
   ```bash
   cd D:/dart-yse && dart run ffigen --config ffigen.yaml
   git -C D:/dart-yse diff --stat lib/src/bindings/
   ```
   If ffigen complains about libclang, the `llvm-path` and `compiler-opts` in `ffigen.yaml` point at MSYS2 Clang64's libclang; if MSYS2 moved to a new clang version, glob `C:/msys64/clang64/lib/clang/*/include` for the new directory and update the path.
4. Fetch the release binaries for the new pin and use them:
   ```powershell
   cd D:\dart-yse
   dart run tool/fetch_engine.dart
   $env:YSE_DLL_PATH = "<the path it prints on its last line>"
   ```
5. `dart analyze`, then the full `dart test` (drift tests included). Analyzer errors usually mean the C ABI changed in a way the hand-written wrappers in `lib/src/*.dart` didn't anticipate — surface them and offer to fix. No `UNRELEASED ENGINE` banner should appear; if one does, `YSE_DLL_PATH` is not the fetched release.
6. Report: old and new tag, whether the bindings changed, analyze/test results. Don't commit unless asked.

"Engine updated" is not the same as "artifact fresh": always run against the fetched release of the *current* pin before reporting results.

## B. Opt-in: test against the unreleased dev clone

This mode exists to try an engine change before it is tagged. It changes the **runtime library only**.

1. Report the dev clone's state so the user knows what is about to be built:
   ```bash
   git -C D:/yse-soundengine branch --show-current
   git -C D:/yse-soundengine rev-parse --short HEAD
   git -C D:/yse-soundengine status --short
   ```
2. Build it (from an MSYS2 Clang64 environment; the engine links MSYS2's libsndfile / libportaudio; CMake fetches RtMidi with git and links it statically). The `release` preset's binary dir is `D:\yse-soundengine\build`:
   ```bash
   [ -f D:/yse-soundengine/build/CMakeCache.txt ] || PATH="/c/msys64/clang64/bin:$PATH" cmake --preset release -S D:/yse-soundengine
   PATH="/c/msys64/clang64/bin:$PATH" cmake --build D:/yse-soundengine/build
   ls -la D:/yse-soundengine/build/bin/libyse.dll   # mtime must have advanced
   ```
3. Make `build/bin` self-contained: `libyse.dll` must have its MSYS2 runtime DLLs next to it, or consumers hit "procedure not found" (Win32 error 127) from older copies on PATH. Copy missing non-system deps, recursively:
   ```bash
   copy_yse_deps() {
     local dll="$1" dst_dir="$2" src_dir="/c/msys64/clang64/bin"
     objdump -p "$dll" 2>/dev/null | awk '/DLL Name:/ {print $3}' | while read dep; do
       case "$dep" in
         api-ms-win-*|KERNEL*|USER*|kernel32*|user32*|advapi32*|ole32*|oleaut32*|ws2_32*|gdi32*|shell32*|comctl32*|setupapi*|version*|ntdll*|WINMM*|winmm*|MSVCRT*|msvcrt*|RPCRT4*|rpcrt4*|secur32*|crypt32*|bcrypt*|mfplat*|mf*|d3d*|dxgi*|imm32*)
           continue ;;
       esac
       if [[ -f "$src_dir/$dep" && ! -f "$dst_dir/$dep" ]]; then
         cp "$src_dir/$dep" "$dst_dir/$dep"; echo "  copied $dep"
         copy_yse_deps "$dst_dir/$dep" "$dst_dir"
       fi
     done
   }
   copy_yse_deps D:/yse-soundengine/build/bin/libyse.dll D:/yse-soundengine/build/bin
   ```
   (`objdump` lives at `/c/msys64/clang64/bin/objdump` if it is not on PATH.)
4. Point the wrapper at it for this shell only and run the tests:
   ```powershell
   cd D:\dart-yse
   $env:YSE_DLL_PATH = "D:\yse-soundengine\build\bin"
   dart analyze
   dart test
   ```
   Every engine suite prints an `UNRELEASED ENGINE` banner (from `test/support/engine_pin.dart`): that is expected and confirms the mode is active. Snapshot / drift-test failures under the banner may be caused by the dev engine alone — explain them, don't "fix" the wrapper or snapshots against an unreleased engine.
5. **Bindings:** do not regenerate the committed bindings from the dev clone. If an experiment needs new C API functions, point the `headers.entry-points` path in `ffigen.yaml` at `D:/yse-soundengine/YseEngine/c_api/include/yse_c/yse_all.h` locally, and revert both `ffigen.yaml` and `lib/src/bindings/` before anything is committed. The real route is an engine release tag plus flow A.
6. Report: the dev clone's branch + short SHA, deps copied, test results **labelled as run against the unreleased engine**, and the pin vs dev-clone versions:
   ```bash
   git -C D:/dart-yse/third_party/yse-soundengine describe --tags   # the pin
   git -C D:/yse-soundengine describe --tags                         # the dev clone
   ```
   Remind the user that `YSE_DLL_PATH` must be pointed back at the fetched release (`dart run tool/fetch_engine.dart`) for pinned results.

Suggest `dart run example/hello_sound.dart` for an end-to-end check, but don't auto-run it — audio output can surprise people.

## When NOT to use this skill

- The user is debugging engine code itself (no dart-yse involvement).
- The user changed only dart-yse wrapper code (`lib/src/*.dart`, not bindings) — `dart analyze` and `dart test` against the fetched release are enough.
- The user is asking how the sync works rather than asking to perform it — explain, don't execute.
