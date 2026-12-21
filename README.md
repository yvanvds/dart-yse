# yse

[![pub package](https://img.shields.io/pub/v/yse.svg)](https://pub.dev/packages/yse)

Dart bindings for the [YSE sound engine](https://github.com/yvanvds/yse-soundengine)
— 3D audio playback, mixing, DSP, MIDI, and generative music. Runs on
**Windows x64, Linux x64 and Android** (arm64-v8a, x86_64); the engine is
downloaded and bundled by the package's build hook, so there is nothing
else to install.

## Quick start

```bash
dart pub add yse        # Dart app
flutter pub add yse     # Flutter app
```

```dart
import 'package:yse/yse.dart';

void main() {
  final sys = System.instance;
  sys.init(); // throws YseException when no audio device opens

  final sound = Sound.fromFile('drone.ogg', loop: true);
  sound.play();

  // Pump the engine for 3 seconds.
  for (var i = 0; i < 180; i++) {
    sys.update();
    sys.sleep(16);
  }

  sound.dispose();
  sys.close();
}
```

`dart run` it, or run [`example/main.dart`](https://github.com/yvanvds/dart-yse/blob/main/example/main.dart),
which plays a generated tone and needs no sound file.
`System.startUpdateTimer()` wraps the update loop in a `Timer.periodic`
if you prefer event-driven code.

- **Dart ≥ 3.10** (Flutter ≥ 3.38): build hooks are stable from there on.
- **Android:** set your app's `minSdk` to 26; see [Android](#android).
- **Linux:** install the runtime libraries the engine links:
  `sudo apt-get install -y libportaudio2 libsndfile1 libasound2t64 libjack-jackd2-0`
  (the package names on both Ubuntu 24.04 and 26.04). The engine needs
  glibc 2.39 or newer, which is Ubuntu 24.04 and later.
- **Windows, one program at a time:** while a program that uses `yse`
  is running, another `dart run` or `dart test` in the same project
  fails with `PathAccessException ... .dart_tool\lib\...dll`. The Dart
  SDK re-copies the bundled DLLs on every start and Windows locks the
  ones in use. Stop the running program first.
- **Windows, fresh install:** the first build can fail with
  `CERTIFICATE_VERIFY_FAILED: unable to get local issuer certificate`.
  Windows adds many root certificates only when its own TLS stack first
  needs one, and Dart doesn't trigger that. Run
  `powershell -Command "Invoke-WebRequest -UseBasicParsing -Method Head <url>"`
  once with the URL the error names, then build again.

Full documentation, tutorials and the API reference:
<https://yvanvds.github.io/dart-yse/>.

## Status

**Pre-release.** v0.x supports **Windows, Linux, and Android**; iOS / macOS
have no engine release yet.

**0.4.0 binds libYSE v3.3.0.** Most code written for 0.3.0 runs as it is,
but some behaviour changed: channel peak meters read the largest magnitude
and fall to 0 by themselves, `setParams` lands at once on a patcher that is
not rendering, `Patcher.messages` also receives what a patch sends while it
renders, many more inlets report that they take lists, the log file opens
only when something is written to it, and MIDI output ports close when
nothing uses them. An exhaustive `switch` over `InletAccepts` needs a case
for the new `link` value. The
[0.4.0 upgrade guide](https://yvanvds.github.io/dart-yse/intro/upgrading_0_4.html)
lists every change with before / after code, and the
[changelog](https://pub.dev/packages/yse/changelog) has the full release
notes. New in 0.4.0: the reason a patch cord was refused, reading and
writing one object's saved state, `Patcher.close` and file request counts,
virtual MIDI ports (Linux), and a Linux engine that loads on Ubuntu 24.04
and 26.04 alike. Coming from 0.2.0 (libYSE 3.1), read the
[0.3.0 upgrade guide](https://yvanvds.github.io/dart-yse/intro/upgrading_0_3.html)
first; from 0.1.0 (libYSE 2.4), the
[0.2.0 upgrade guide](https://yvanvds.github.io/dart-yse/intro/upgrading.html)
before that.

The full C++ API is wrapped except for these areas:

- **Custom DSP sources** (`dspSourceObject` subclassing) and the
  **callback-based `YSE::io` VFS** — these need audio-thread-safe
  callback plumbing that lands in a later release. `BufferIO` covers
  the common asset-pack use case in the meantime.

## How the engine gets into your app

The package's native-assets build hook (`hook/build.dart`) downloads the
prebuilt engine its bindings were generated from (libYSE **v3.4.0**)
from the [engine's GitHub release](https://github.com/yvanvds/yse-soundengine/releases),
checks it against the sha256 digest embedded in the package, and
bundles it into your app. `dart run`, `dart test`, `dart build cli` and
`flutter run` / `flutter build windows|linux|apk|appbundle` all pick it
up; on Windows the hook also bundles the engine's runtime DLLs (libc++,
PortAudio, libsndfile and its codecs) next to `libyse.dll`.

- **Network once:** the first build of a project downloads the engine
  (~11 MB on Windows, ~5 MB on Linux, ~8 MB for Android) into
  `.dart_tool/`; later builds, offline ones included, reuse it.
  `flutter clean` deletes `.dart_tool/`, so the next build downloads
  again.
- No second package is needed on Android (the former
  `yse_flutter_libs` plugin is deprecated and not published).

To run against another engine build (a source build, an unreleased
engine), point `YSE_DLL_PATH` at the directory holding `libyse.dll` /
`libyse.so`; it takes precedence over the bundled copy.
`System.version` reports the library actually loaded.

## Android

```bash
flutter pub add yse
```

is all a Flutter Android app needs (#96). The build hook maps the
target ABI to the engine's prebuilt Android release,
`libyse-<tag>-android.tar.gz`, downloads it once per project, checks
its sha256 and reports `lib/<abi>/libyse.so` as the code asset
`package:yse/libyse`. Flutter packages it into the APK / AAB under
`lib/<abi>/`. The release libraries come without debug symbols and take
about 11 MiB per ABI in a release APK. The library links Oboe,
libsndfile and the C++ runtime statically and needs only system
libraries (`libc`, `libm`, `libdl`, `liblog`, `libOpenSLES`), so no
`libc++_shared.so` or other library is bundled with it. No NDK or CMake
build of the engine is involved.

The log file's default path is relative, and an Android app can't write
there, so no file appears. Set `Log.instance.logfile` to an absolute path
in the app's own storage, or listen to `Log.instance.messages`.

The separate `yse_flutter_libs` plugin that used to package the engine
(#91) is deprecated and will not be published: an app that still lists
it keeps building (from 0.3.0 it packages nothing), but should drop it.
See [its README](https://github.com/yvanvds/dart-yse/blob/main/packages/yse_flutter_libs/README.md) for the
migration.

**Offline builds, unreleased engines, 32-bit ABIs.** The hook's
`engine_dir` user-define replaces the download with a local folder laid
out like an unpacked `libyse-<tag>-android` release, i.e. holding
`lib/<abi>/libyse.so`. Set it in the app's `pubspec.yaml` (a relative
path resolves against that file):

```yaml
hooks:
  user_defines:
    yse:
      engine_dir: /path/to/libyse-android
```

For an offline build, `dart run tool/fetch_engine.dart --platform
android` in a dart-yse checkout unpacks the pinned release into
`.engine/<tag>/libyse-<tag>-android/`. For an
[unreleased engine](#unreleased-engine-opt-in) or `armeabi-v7a` (which
the release does not ship), build `libyse.so` per ABI from an engine
checkout with the NDK, as the engine's release workflow does, and copy
each into `lib/<abi>/`:

```bash
cmake -B build-android-arm64 -G Ninja \
  -DCMAKE_TOOLCHAIN_FILE=$ANDROID_NDK/build/cmake/android.toolchain.cmake \
  -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-26 \
  -DCMAKE_BUILD_TYPE=Release
cmake --build build-android-arm64 --target yse   # -> build-android-arm64/bin/libyse.so
```

With `engine_dir` set, the 64-bit ABIs must be in the folder; a 32-bit
ABI it lacks just gets no engine, as with the release.

Requirements:

- Flutter ≥ 3.38 (Dart 3.10), which runs build hooks for Android
- `minSdk` 26 so Oboe negotiates the AAudio backend (older devices fall
  back to OpenSL ES, which the engine still supports through Oboe but
  has fewer guarantees on latency). Flutter's app template defaults
  lower, so set it in your app's `build.gradle`.
- ABIs: `arm64-v8a`, `x86_64`, the ones the engine's Android release
  ships. On a 32-bit device without an `engine_dir` build, `System`
  throws a `YseException` saying the engine is not in the app.

A minimal end-to-end Flutter sample lives at
[`example/android_sample/`](https://github.com/yvanvds/dart-yse/tree/main/example/android_sample) — see the README
there for the one-time `flutter create` scaffold and run instructions.

**Permissions.** Oboe playback needs no runtime permission. Add
`RECORD_AUDIO` to your manifest only if you exercise an input-capture
code path (none is exposed by `package:yse` today).

**Threading.** The audio callback runs on a thread owned by Oboe /
AAudio. As with desktop builds, never call into `yse` from a callback
you didn't install, and keep all `yse.*` calls on the same isolate that
called `System.init()`. On Flutter, that is typically the UI isolate.

**Render threads.** The engine renders with `physical cores - 1` worker
threads (at most 8) by default. On low-end devices set `System.instance.renderThreads
= 0` before `init()` to render on the audio thread alone (the output is
bit-identical); the Android sample does this.

## What's wrapped

| Subsystem | Coverage | Notes |
|-----------|----------|-------|
| `System`     | Device and offline sessions, `requestedSampleRate`, headless speaker layout, device listing without a stream (`refreshDevices`), auto-reconnect with outcome (`reconnectState`, `activeDevice`), render threads, block size, RNG seeding, occlusion callback, MIDI device enumeration, global reverb, underwater FX, update loop, version / CPU load | full |
| `DomainClock` / `ClipTransport` | Named, rampable beat clocks, host-owned (read-only to patches) with `hostOwned`; beat-timed clips played on the audio thread into synths and MIDI ports | full |
| `Listener`   | Position, velocity, orientation | full |
| `Sound`      | File / buffer / multichannel buffer / patcher / synth sources, transport, 3D, occlusion, mixing, DSP-chain attachment, `busName` | full |
| `Channel`    | Pre-built singletons, user channels, aux sends and return buses, insert DSP, peak metering, virtualisation, reverb attach, `busName` | full |
| `Reverb`     | Positioned + global, presets, full parameter surface, preset values + morph (`ReverbPresetValues`) | full |
| `Device`     | Read-only descriptors + owned `DeviceSetup` builder | full |
| `DspBuffer`  | `DspBuffer` / `DrawableBuffer` / `FileBuffer` / `Wavetable` subclasses, bulk Float32List I/O, drawing, load/save, buffer math, copy/swap, band-limited wavetable generators; `DspMultiBuffer` for multichannel sources | full |
| `DspObject`  | 11 base effects (lowpass, highpass, bandpass, sweep, basicDelay + lp/hp variants, phaser, ringMod, difference, granulator) with the inherited bypass/impact/LFO surface, chain walking; mix-grade `Compressor` (with the libYSE 3.2 range, freeze, gate, lookahead, sidechain-filter and linking controls), `ParametricEq`, `Chorus`, `PlateReverb`, `FeedbackDelay`, `MorphingReverb`, `Underwater`; patcher inserts | full |
| DSP processors (`package:yse/dsp.dart`, imported `as dsp`) | Standalone `YSE::DSP` classes, the `dsp` namespace with their C++ names, run on your own `DspBlock`s, on any isolate: filters (`OnePole`, `Lores`, `Reson`, `StateVariableFilter`, `Allpass`, `PhaseShift`, `BiquadCascade`, `Crossover`, `FilterBank`, `FilterCoefficients`, `Slide`, `RampSmooth`, `SlewLimiter`) and filter design (`FilterDesign`, `FilterResponse`, `FilterBands`, `ZPlane`); oscillators and noise (`Phasor`, `Cycle`, `BlSaw`, `BlRect`, `BlTri`, `PinkNoise`, `BandLimitedRandom`, `Click`, `PulseTrain`, `Kink`, `OscillatorBank`, `TriangleShape`, `TrapezoidShape`, `SampleCounter`); envelopes and sequencers (`Adsr`, `CurveSegments`, `LineSegments`, `Zigzag`, `Techno`, `EventSequencer`, `Updown`, `ShapeEnvelope`, `TriggeredRamp`); the phasor toolkit and clock followers (`PhasorRate`, `PhasorSubdiv`, `PhasorStepDiv`, `PhasorSwing`, `PhasorTwist`, `PhasorWhere`, `PhasorWhat`, `StepCounter`, `StepFunction`, `SampleHoldMemory`, `SignalStash`, `Snowfall`, `BeatSpan`, `ClockFollower`); operators (`Accumulator`, `ReverseSubtract`, `ReverseDivide`, `Modulo`, `Bitwise`, `Bitnot`, `Bitshift`, `Bitsafe`, `Compare`, `Minimum`, `Maximum`, `Degrade`, `Delta`, `Downsample`, `Fold`, `Overdrive`, `CartToPolar`, `PolarToCart`, `PhaseWrap`, `Round`, `Trunc`, `Scale`, `Trig`, `ArcTangent2`, `AmpToDb`, `DbToAmp`, `MsToSamples`, `SamplesToMs`); analysis and meters (`Direction`, `EdgeDetector`, `SchmittTrigger`, `SpikeDetector`, `ZeroCrossing`, `PeakTracker`, `MovingAverage`, `MinMax`, `LoudnessMeter`, `PitchTracker`, `SampleCapture`, `LevelMeter`, `ScopeCapture`, `SpectrumAnalyzer`, `PlotData`, positions in `DspReports`); delays and shifters (`Comb`, `DelayLine`, `DelayTap`, `SampleDelay`, `PitchShifter`, `Tuning`, `Retune`, `FrequencyShifter`); dynamics (`Limiter`, `MultibandCompressor`, `GainFader`, `Normalize`); routing (`SignalSelector`, `MixMatrix`, `VoiceAllocator`); shared sample buffers, the host side of a patch's `~buffer` (`SampleBuffer`, with `version` and `writes` counters that tell when to redraw it, `SampleSet`, `SampleReader`, `SampleWriter`); sampling (`BufferPlayer`, `GroovePlayer`, `BufferRecorder`, `SampleAccess`, `SampleIndexReader`, `SampleIndexWriter`, `TableLookup`, `TransferLookup`, `WaveReader`, `FirFilter`, `Stutter`, `TimeStretch`, `WaveformView`); streaming from disk, each file task a `Future` (`FileStreamPlayer` with `FileStreamCues` tables, `FilePlaylist`, `FileRecorder`, `SfzSampler`); spectral processing (`StreamingFft`, `StreamingInverseFft`, `Stft` with a per-frame Dart callback on `StftFrame`s, `StftAnalysis`, `StftSynthesis`, `FrameClock`, `Vectral`, `FrameDelta`, `FrameAccumulate`, `FrameAverage`, `FrameSmooth`, `FrameSource`, `FrameSnapshot`, `SpectralPitchShift`, `SpectralFreqShift`) | full: all 14 category headers (the engine's named signal buses stay inside the patcher) |
| `Patcher`    | Max/MSP-style graph: all 508 objects as `Obj` constants, connect (with the reason a cord was refused), names and `patcher.<name>.<slot>` bus slots, subpatchers, `messages` stream (the C++ `oscHandler`), GUI value protocol (one read per poll), typed readers for the display objects (`~meter`, `~scope`, `~spectroscope`, `~plot`, `~waveform`, ...), JSON round-trip, saved state per object (`dumpState` / `restoreState`), host file path resolver (`pathResolver`), file request counts (`fileRequestsInFlight`, `fileRequestsDropped`), a `close` that lets file requests finish, full `PHandle` and registry introspection (including the `YSE::DSP` classes an object runs, link pins and variadic parameters) | full |
| `Synth`      | Sine / virtual-analog / FM (DX7 banks from file or memory) / SFZ sampler voice pools, per-note 3D positions, `busName`, `isAttached` | full minus audio-thread hooks (note-rewrite callback, custom voices) |
| `Bus`        | Host publish, exact-address subscribe, prefix tap | full |
| `MidiFile`   | Load / play / pause / stop, synth sink | full |
| `MidiOut`    | Note / pressure / control / program / `raw3` + `raw` (any length, SysEx) / reset / all-notes-off; `openVirtual` creates a port of your own (Linux) | full (Windows/Linux) |
| `MidiIn`     | Raw and parsed message streams, synth sink; `inject` drives a patch's MIDI input objects without a device; `openVirtual` creates a port of your own (Linux) | full (Windows/Linux) |
| `Note`/`PNote`/`Scale`/`Motif` | Pitch/volume/length/channel, position, has/nearest/clear, transpose, setFirstPitch | full |
| `Player`     | Generative sequencer on a `Synth`: pitch / velocity / gap / length ranges, voices, scale (with cross-fade), weighted motifs | full |
| `LiveCoding` | Submit scripts to the embedded Python interpreter, error stream | full (needs `YSE_ENABLE_PYTHON=ON`) |
| `Log`        | sendMessage, level, logfile, broadcast `messages` Stream | full |
| `BufferIO`   | Register `Uint8List` bytes under an ID; load by ID | full |

[`example/main.dart`](https://github.com/yvanvds/dart-yse/blob/main/example/main.dart)
is the minimal program; 15 more demos under
[`example/`](https://github.com/yvanvds/dart-yse/tree/main/example) are ports of the C++
demos shipped with yse-soundengine, plus a few extras (`demo19_bus.dart`,
`demo20_clocks_clips.dart`, live coding, log + buffer I/O). Two run with no
audio device: `demo21_dsp_processors.dart` renders a filtered oscillator
with the standalone DSP processors and writes it to a WAV file, and
`demo22_shared_buffer.dart` fills a sample buffer from Dart that a patch
plays, and reads back what the patch recorded.

## Threading

- All Dart calls must come from the **same isolate** that called
  `System.init()`. The engine maintains internal queues per-thread.
- **Exception:** the standalone DSP processors (`package:yse/dsp.dart`)
  need no session and may be created and used on any isolate. Each stays
  on the isolate that made it (it cannot be sent), and its calls run on
  the calling thread. See the
  [DSP processors](https://yvanvds.github.io/dart-yse/api/dsp_processors.html)
  page.
- The audio callback runs on a private thread the wrapper never
  exposes — never call into `yse` from a callback you didn't
  install.
- `System.update()` must be called from that isolate every frame
  (or use `startUpdateTimer`). It drives message delivery,
  listener-velocity computation, the occlusion callback, bus delivery
  and the auto-reconnect watchdog.
- Engine callbacks reach Dart either synchronously inside `update()`
  (occlusion) or as stream events (`Bus`, `Patcher.messages`,
  `Log.messages`, `MidiIn`). The docs'
  [mental model](https://yvanvds.github.io/dart-yse/intro/mental_model.html)
  page has the per-callback table.

## License

Eclipse Public License 2.0 — matches the upstream YSE license.

## Links

- [API reference site](https://yvanvds.github.io/dart-yse/) — Sphinx
  docs with tutorials, mental model, and the full Dart API. Built
  from the dartdoc comments in `lib/`; see [docs/README.md](https://github.com/yvanvds/dart-yse/blob/main/docs/README.md)
  for the local build recipe.
- [yse-soundengine](https://github.com/yvanvds/yse-soundengine) — the C++ engine this package wraps.
- [Issue tracker](https://github.com/yvanvds/dart-yse/issues)

## Working on dart-yse

The rest of this README is for working on dart-yse itself, from a
clone of <https://github.com/yvanvds/dart-yse>.

### The engine submodule

`third_party/yse-soundengine` is an ordinary git submodule pinned to an
engine release tag. The C headers `ffigen` reads, the patcher metadata
the drift tests compare against, and the docs data all come from that
pinned tree, so a local checkout sees exactly what CI sees.

- **Get it:** clone with `--recurse-submodules` (as below), or run
  `git submodule update --init` in an existing clone.
- **Bump it:** check out the new release tag inside the submodule and
  commit the gitlink:

  ```bash
  git -C third_party/yse-soundengine fetch --tags
  git -C third_party/yse-soundengine checkout v3.4.0   # the new tag
  git add third_party/yse-soundengine
  git commit -m "chore(infra): bump libYSE to v3.4.0"
  ```

  Then regenerate the bindings (`dart run ffigen --config ffigen.yaml`),
  set the new tag and its asset digests in `lib/src/engine_release.dart`
  (what the build hook downloads), and rerun the
  tests, `test/engine_release_test.dart` included. Committed bindings always come from the pinned tag's
  headers; never commit bindings generated against an unreleased engine
  (see [Unreleased engine](#unreleased-engine-opt-in)).
- **Engine development** happens in a separate clone of
  yse-soundengine, not through the submodule. Keep the submodule on its
  release tag; `git status` should show it clean.

Two upstream CMake options matter to the wrapper:
`-DYSE_ENABLE_PYTHON=ON` (default `OFF`, desktop only) embeds the
interpreter behind `LiveCoding`, and `YSE_ENABLE_MIDI_DEVICE` (default
`ON` on Windows / Linux) builds the RtMidi backend behind `MidiIn` /
`MidiOut` and the MIDI-device patcher objects.

### Prebuilt engine (default)

In a checkout, too, `dart test` and `dart run` use the release the
build hook bundles, with no setup: clone with the submodule,
`dart pub get`, `dart test`. The pin the hook reads is
`lib/src/engine_release.dart` (tag plus one sha256 per release asset),
the copy of the submodule pin that ships in the published package;
`test/engine_release_test.dart` fails when the two drift or the digests
differ from the release's own. Bump them together.

To name the engine explicitly with `YSE_DLL_PATH` instead, or to prepare
an offline Android build, fetch the release yourself. The engine
publishes `libyse` binaries for every release tag.
`tool/fetch_engine.dart` reads the tag the submodule pins
(`git describe --tags --exact-match`), downloads that release's asset
for your platform from
`https://github.com/yvanvds/yse-soundengine/releases`, checks it
against the sha256 digest GitHub reports for it, and unpacks it into
the gitignored `.engine/<tag>/`. A tag that is already there is not
downloaded again (`--force` re-fetches). It needs only the Dart SDK,
`git` and `tar` (built into Windows 10+ and Linux); no `gh`, MSYS2 or
CMake. It fails if the pin is not a release tag.

```powershell
# Windows
git clone --recurse-submodules https://github.com/yvanvds/dart-yse
cd dart-yse
dart pub get
dart run tool/fetch_engine.dart
$env:YSE_DLL_PATH = "$PWD\.engine\v3.4.0\libyse-v3.4.0-windows-x64\bin"
dart test
```

```bash
# Linux (x86_64). Runtime libraries only, no build toolchain:
sudo apt-get install -y libportaudio2 libsndfile1 libasound2t64 libjack-jackd2-0

git clone --recurse-submodules https://github.com/yvanvds/dart-yse
cd dart-yse
dart pub get
dart run tool/fetch_engine.dart
export YSE_DLL_PATH="$PWD/.engine/v3.4.0/libyse-v3.4.0-linux-x64/lib"
dart test
```

The tool prints the exact `YSE_DLL_PATH` for the pinned tag as its last
line. The Windows `bin/` holds `libyse.dll` and all its runtime DLLs. The
release builds use the default options: MIDI device I/O on, Python
(`LiveCoding`) off. The C headers `ffigen` reads still come from the
submodule.

`--platform android` fetches the Android asset instead (one
`lib/<abi>/libyse.so` per ABI), for an offline Android build through the
build hook's `engine_dir` user-define; see [Android](#android).

The loader looks for the engine in this order: `YSE_DLL_PATH`, the
release the build hook bundled, then the submodule's source build in
`third_party/yse-soundengine/build/bin` (only reached where the hook
bundles nothing). It does not look in `.engine/` by itself: that folder
exists only in a dart-yse checkout, never in a published package, so
using it means saying so with `YSE_DLL_PATH`. To try an engine that has
no release yet, see [Unreleased engine](#unreleased-engine-opt-in).

### Building the engine from source

Use this for a platform without a prebuilt asset, or to change build
options such as `-DYSE_ENABLE_PYTHON=ON`.

#### Windows

Requires MSYS2 Clang64 (the same toolchain YSE itself uses) and CMake.

```powershell
# Clone with the submodule.
git clone --recurse-submodules https://github.com/yvanvds/dart-yse
cd dart-yse

# Build libyse.dll once.
cmake -S third_party/yse-soundengine -B third_party/yse-soundengine/build -G Ninja `
      -DCMAKE_BUILD_TYPE=Release `
      -DCMAKE_C_COMPILER=C:/msys64/clang64/bin/clang.exe `
      -DCMAKE_CXX_COMPILER=C:/msys64/clang64/bin/c++.exe
cmake --build third_party/yse-soundengine/build --target yse

# Install the Dart dependencies.
dart pub get
```

At runtime point `YSE_DLL_PATH` at the directory containing
`libyse.dll`; left unset, the loader takes the release the build hook
bundles instead:

```powershell
$env:YSE_DLL_PATH = "$PWD\third_party\yse-soundengine\build\bin"
dart run example/hello_sound.dart
```

(Or copy that directory's contents next to your Dart executable.)

#### Linux

Tested on Ubuntu 24.04. Requires CMake ≥ 3.20, Ninja, GCC or Clang,
and the system development packages that YSE links against. CMake fetches
RtMidi with git on the first configure and links it statically.

```bash
sudo apt-get install -y \
  build-essential cmake git ninja-build pkg-config \
  portaudio19-dev libsndfile1-dev libasound2-dev libjack-jackd2-dev

git clone --recurse-submodules https://github.com/yvanvds/dart-yse
cd dart-yse

# Build libyse.so once.
cmake -S third_party/yse-soundengine -B third_party/yse-soundengine/build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release
cmake --build third_party/yse-soundengine/build --target yse

dart pub get
```

At runtime point `YSE_DLL_PATH` at the build output; left unset, the
loader takes the release the build hook bundles instead:

```bash
export YSE_DLL_PATH="$PWD/third_party/yse-soundengine/build/bin"
dart run example/hello_sound.dart
```

The upstream CMake build embeds `$ORIGIN` in the `.so`'s RPATH, so
sibling shared libraries are discovered automatically — no
`LD_LIBRARY_PATH` setup needed.

### Unreleased engine (opt-in)

dart-yse is also where engine changes get tried before they are tagged.
To do that, build your own clone of yse-soundengine (not the submodule,
which stays on its release tag) and point `YSE_DLL_PATH` at its output:

```powershell
# Windows, with the dev clone built at D:\yse-soundengine\build
$env:YSE_DLL_PATH = "D:\yse-soundengine\build\bin"
dart test
```

```bash
# Linux
export YSE_DLL_PATH="$HOME/src/yse-soundengine/build/bin"
dart test
```

This mode is only ever entered on purpose; nothing in the default flow
reads or builds a dev clone. While it is active, every engine test suite
prints an `UNRELEASED ENGINE` banner in its setup output, naming the
pinned tag and the library actually loaded. The banner appears when
`System.version` differs from the pinned tag (`3.4.0` for `v3.4.0`) or
when the library comes from anywhere other than the build hook's bundled
release, `.engine/<tag>/` or the submodule's own `build/bin` (libYSE's
version string only changes
at release time, so a dev build just after a tag still reports that
tag). It never fails a test. Expect snapshot and drift tests to fail
when the dev engine has changed what they check; CI always runs the pin.

On Android the same mode is the build hook's `engine_dir` user-define
pointing at `libyse.so` files built from the dev clone (see
[Android](#android)). Leave it out of anything you commit.

To try new C API functions you can regenerate the bindings against the
dev clone's headers (point the `headers.entry-points` path in
`ffigen.yaml` at the clone's `yse_all.h`), but only locally: committed
bindings, and `ffigen.yaml` itself, must stay on the pinned tag's
headers in the submodule. When the
engine change is released, bump the pin to the new tag, regenerate,
and run `dart run tool/fetch_engine.dart`.

### Linux validation from Windows (optional)

`tool/ci-linux/Dockerfile` builds an image with the engine deps and
the Dart SDK so you can reproduce the Linux build from a Windows dev
box without rebooting:

```powershell
docker build -t dart-yse-ci -f tool/ci-linux/Dockerfile .
docker run --rm -v ${PWD}:/workspace dart-yse-ci
```

The default command configures + builds `libyse.so` into
`.docker-build/yse/bin/` (a `.gitignore`d directory inside dart-yse —
keeps Docker artefacts out of the Windows `build/` tree and out of
the submodule, so neither toolchain trips on stale CMakeCache
entries left by the other), runs `dart analyze`, and exercises the
FFI surface via `tool/linux_smoke.dart` (initOffline → renderOffline;
no audio device required).

