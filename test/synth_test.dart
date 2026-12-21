// Integration + unit tests for the synth subsystem wrappers (issue #23):
// Synth, SfzInstrument, Dx7Bank, PositionHandler, the VaWaveform enum and the
// Sound.fromSynth attachment.
//
// The engine-touching cases drive the real `libyse.dll` / `libyse.so`, so they
// require the library to be resolvable — set `YSE_DLL_PATH` to the directory
// holding it (see README / CLAUDE.md):
//
//   Windows:  $env:YSE_DLL_PATH = "$PWD\third_party\yse-soundengine\build\bin"
//             dart test
//   Linux:    export YSE_DLL_PATH="$PWD/third_party/yse-soundengine/build/bin"
//             dart test
//
// Threading (CLAUDE.md Boundaries): everything runs on the one isolate that
// calls `System.initOffline()`. The offline path is headless — it drives the
// engine via `renderOffline()` rather than an audio device. Voice cloning runs
// on the engine's background setup pool, so the tests pump `update()` +
// `renderOffline()` (with short sleeps) until `voiceCount` reflects the cloned
// pool, exactly as an app would poll a file-backed sound for readiness.
//
// The engine clones a synth's voices only once a sound attaches it, so every
// voiced test attaches its synth with `Sound.fromSynth` before it pumps.
@TestOn('vm')
library;

import 'dart:io';
import 'dart:typed_data';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/synth_ready.dart';

/// Write a tiny valid 16-bit mono PCM WAV so libsndfile has a real sample to
/// decode for the sampler tests. Returns the file path.
String writeSampleWav(String dir) {
  const sampleRate = 8000;
  const numSamples = 800;
  const dataSize = numSamples * 2;
  final b = BytesBuilder();
  void ascii(String v) => b.add(v.codeUnits);
  void u32(int v) =>
      b.add((ByteData(4)..setUint32(0, v, Endian.little)).buffer.asUint8List());
  void u16(int v) =>
      b.add((ByteData(2)..setUint16(0, v, Endian.little)).buffer.asUint8List());

  ascii('RIFF');
  u32(36 + dataSize);
  ascii('WAVE');
  ascii('fmt ');
  u32(16);
  u16(1); // PCM
  u16(1); // mono
  u32(sampleRate);
  u32(sampleRate * 2); // byte rate
  u16(2); // block align
  u16(16); // bits per sample
  ascii('data');
  u32(dataSize);
  final samples = ByteData(dataSize);
  for (var i = 0; i < numSamples; i++) {
    samples.setInt16(i * 2, i.isEven ? 3000 : -3000, Endian.little);
  }
  b.add(samples.buffer.asUint8List());

  final path = '$dir${Platform.pathSeparator}sample.wav';
  File(path).writeAsBytesSync(b.toBytes());
  return path;
}

/// Build a framed 32-voice packed DX7 bulk dump
/// (`F0 43 00 09 20 00` + 4096 payload bytes + checksum + `F7`).
///
/// Every voice is zeroed except its 10-byte, space-padded name (packed bytes
/// 118..127), which is [names] at that index or `VOICE nn`.
Uint8List buildDx7Bank(Map<int, String> names) {
  const voiceSize = 128;
  final payload = Uint8List(32 * voiceSize);
  for (var v = 0; v < 32; v++) {
    final name = (names[v] ?? 'VOICE ${(v + 1).toString().padLeft(2, '0')}')
        .padRight(10);
    for (var i = 0; i < 10; i++) {
      payload[v * voiceSize + 118 + i] = name.codeUnitAt(i);
    }
  }
  final sum = payload.fold<int>(0, (a, b) => a + b);
  final checksum = (0x80 - (sum & 0x7f)) & 0x7f;
  return Uint8List.fromList([
    0xF0, 0x43, 0x00, 0x09, 0x20, 0x00, //
    ...payload,
    checksum,
    0xF7,
  ]);
}

/// Render in small chunks until [done] holds, or [maxBlocks] blocks have
/// rendered. Returns whether [done] was reached.
bool renderUntil(System sys, bool Function() done, {int maxBlocks = 4000}) {
  for (var rendered = 0; rendered < maxBlocks; rendered += 4) {
    if (done()) return true;
    sys.update();
    sys.renderOffline(4);
  }
  return done();
}

void main() {
  setUpAll(noticeUnpinnedEngine);

  // ── Pure-Dart unit coverage (no engine required) ───────────────────────────

  group('VaWaveform (unit)', () {
    test('every value carries a distinct native code', () {
      final natives = VaWaveform.values.map((w) => w.native).toSet();
      expect(natives.length, VaWaveform.values.length);
    });
  });

  group('PositionHandler (unit)', () {
    test('the three built-in handler factories are const-constructible', () {
      const handlers = [
        PositionHandler.fixed(1, 2, 3),
        PositionHandler.randomSpread(radius: 2, seed: 7),
        PositionHandler.orbit(radius: 3, rate: 1.5),
      ];
      expect(handlers, hasLength(3));
    });
  });

  // ── Engine-touching integration coverage ───────────────────────────────────

  late System sys;
  late Directory tmpDir;
  late String samplePath;

  setUpAll(() {
    sys = System.instance;
    sys.initOffline();
    tmpDir = Directory.systemTemp.createTempSync('yse_synth_test');
    samplePath = writeSampleWav(tmpDir.path);
  });

  tearDownAll(() {
    sys.close();
    if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);
  });

  group('Synth lifecycle', () {
    test('create, isValid, and dispose round-trip', () {
      final synth = Synth();
      expect(synth.isValid, isTrue);
      expect(synth.voiceCount, 0, reason: 'no voices added yet');

      synth.dispose();
      expect(synth.isValid, isFalse);
      // Idempotent.
      synth.dispose();
    });
  });

  group('Sine voices + playback', () {
    test('voices clone, a sound wraps the synth, and notes play', () {
      final synth = newSynth();
      synth.addSineVoices(6, channel: 0, attack: 0.005, release: 0.05);

      // Cloning is async on the setup pool; it starts once a sound renders the
      // synth. The wrapping sound is the user-visible readiness path.
      final sound = Sound.fromSynth(synth, volume: 0.7);
      addTearDown(sound.dispose);
      expect(sound.isValid, isTrue);

      final cloned = pumpVoices(sys, synth, 6);
      expect(cloned, 6, reason: 'the full requested pool should clone');

      // Drive notes, pedals and controllers — none of these should throw while
      // the engine renders.
      synth.noteOn(60, channel: 1, velocity: 0.8);
      synth.noteOn(64, channel: 1);
      synth.aftertouch(0.5, channel: 1, noteNumber: 60);
      synth.controller(1, 0.3, channel: 1); // mod wheel
      synth.pitchWheel(0.25, channel: 1);
      synth.sustain(true, channel: 1);
      sys.renderOffline(256);
      synth.sustain(false, channel: 1);
      synth.noteOff(60, channel: 1);
      synth.noteOff(64, channel: 1);
      synth.allNotesOff();
      sys.renderOffline(64);

      expect(synth.voiceCount, 6, reason: 'the pool size is stable');
    });
  });

  group('Virtual-analog voices', () {
    test('VA voices clone and every VA setter is a safe no-throw', () {
      final synth = newSynth();
      synth.addVaVoices(4);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);

      expect(pumpVoices(sys, synth, 4), 4);

      // Exercise the glitch-free atomic setters while a note sounds.
      synth.noteOn(48);
      synth
        ..setVaOscWave(0, VaWaveform.saw)
        ..setVaOscWave(1, VaWaveform.pulse)
        ..setVaOscDetune(1, 0.1)
        ..setVaOscLevel(0, 0.8)
        ..setVaOscPulseWidth(1, 0.4)
        ..setVaWavetablePosition(0.5)
        ..setVaCutoff(1800)
        ..setVaResonance(0.3)
        ..setVaKeyTracking(0.5)
        ..setVaFilterEnvAmount(2)
        ..setVaFilterVelAmount(1)
        ..setVaAmpAttack(0.01)
        ..setVaAmpDecay(0.2)
        ..setVaAmpSustain(0.7)
        ..setVaAmpRelease(0.3)
        ..setVaAmpVelAmount(0.5)
        ..setVaFilterAttack(0.01)
        ..setVaFilterDecay(0.2)
        ..setVaFilterSustain(0.6)
        ..setVaFilterRelease(0.3)
        ..setVaLfoType(LfoType.sine)
        ..setVaLfoRate(4)
        ..setVaLfoToPitch(0.5)
        ..setVaLfoToCutoff(1)
        ..setVaLfoToWavetable(0.2)
        ..setVaGain(0.9)
        ..loadVaWavetable(0, List<double>.filled(64, 0.0));
      sys.renderOffline(256);
      synth.noteOff(48);

      expect(synth.voiceCount, 4);
    });
  });

  group('FM voices', () {
    test('FM voices clone and every headline FM setter is a safe no-throw', () {
      final synth = newSynth();
      synth.addFmVoices(4);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);

      expect(pumpVoices(sys, synth, 4), 4);

      synth
        ..setFmAlgorithm(5)
        ..setFmFeedback(4)
        ..setFmTranspose(24)
        ..setFmLfoSpeed(35)
        ..setFmLfoDelay(0)
        ..setFmLfoWaveform(0)
        ..setFmLfoPitchModDepth(10)
        ..setFmLfoAmpModDepth(0)
        ..setFmPitchModSens(3);
      for (var op = 0; op < 6; op++) {
        synth
          ..setFmOpOutputLevel(op, 90)
          ..setFmOpFreqCoarse(op, 1)
          ..setFmOpFreqFine(op, 0)
          ..setFmOpDetune(op, 7)
          ..setFmOpOscMode(op, 0)
          ..setFmOpEnabled(op, true);
      }

      synth.noteOn(60);
      sys.renderOffline(256);
      synth.noteOff(60);
      expect(synth.voiceCount, 4);
    });
  });

  group('SFZ sampler voices', () {
    test('a one-region instrument loads and clones sampler voices', () {
      final inst = SfzInstrument.fromSample(
        samplePath,
        name: 'probe',
        root: 60,
        low: 48,
        high: 72,
      );
      expect(inst.isValid, isTrue);

      final synth = newSynth();
      synth.addSamplerVoices(inst, 3);
      // The voice group retains its own share, so disposing the instrument
      // right after add-voices is safe.
      inst.dispose();

      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      expect(pumpVoices(sys, synth, 3), 3);

      synth.noteOn(60);
      sys.renderOffline(256);
      synth.noteOff(60);
    });
  });

  group('Per-channel voice pools (#41)', () {
    // The channel + key-range arguments thread straight through the C ABI to
    // the engine's voice filter. These are smoke-level: they confirm each pool
    // kind accepts a non-omni channel and still clones + plays. Whether the
    // filter actually gates notes by channel is validated by the engine's own
    // tests, not here (CLAUDE.md: don't re-test engine-only behaviour).
    test('VA / FM / sampler pools build on a specific channel and clone', () {
      final inst = SfzInstrument.fromSample(
        samplePath,
        name: 'probe',
        root: 60,
        low: 48,
        high: 72,
      );

      final synth = newSynth();

      // Split three pools across three channels + key ranges — the point of
      // #41 is that each non-sine pool can register on its own MIDI channel.
      synth.addVaVoices(2, channel: 1, lowestNote: 0, highestNote: 59);
      synth.addFmVoices(2, channel: 2, lowestNote: 60, highestNote: 71);
      synth.addSamplerVoices(
        inst,
        2,
        channel: 3,
        lowestNote: 72,
        highestNote: 127,
      );
      // The sampler group retains its own share, so disposing here is safe.
      inst.dispose();

      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);

      // Six voices across the three channel-scoped pools.
      expect(pumpVoices(sys, synth, 6), 6);

      // A note on each pool's channel renders without throwing.
      synth.noteOn(48, channel: 1);
      synth.noteOn(64, channel: 2);
      synth.noteOn(80, channel: 3);
      sys.renderOffline(256);
      synth.noteOff(48, channel: 1);
      synth.noteOff(64, channel: 2);
      synth.noteOff(80, channel: 3);

      expect(synth.voiceCount, 6);
    });
  });

  group('Per-note position handlers', () {
    test('attaching handlers and steering positions never throws', () {
      final synth = newSynth();
      synth.addSineVoices(4, channel: 0);
      synth.setPositionHandler(const PositionHandler.orbit(radius: 2, rate: 1));

      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      expect(pumpVoices(sys, synth, 4), 4);

      synth.noteOn(60);
      synth.setHandlerCenter(1, 2, 3);
      synth.setNotePosition(60, 4, 5, 6, channel: 1);
      sys.renderOffline(256);
      synth.noteOff(60);
    });

    test(
      'getVoicePosition returns the origin for a note that is not sounding',
      () {
        final synth = newSynth();
        synth.addSineVoices(2, channel: 0);
        final sound = Sound.fromSynth(synth);
        addTearDown(sound.dispose);
        pumpVoices(sys, synth, 2);

        // Never played note 99 → best-effort snapshot is the origin.
        expect(synth.getVoicePosition(99), const Pos.zero());
      },
    );
  });

  group('Instrument loader error paths', () {
    test('loading a missing SFZ file throws', () {
      expect(
        () => SfzInstrument.load('does-not-exist.sfz'),
        throwsA(isA<YseException>()),
      );
    });

    test('loading a missing DX7 bank throws', () {
      expect(
        () => Dx7Bank.load('does-not-exist.syx'),
        throwsA(isA<YseException>()),
      );
    });
  });

  group('DX7 bank from memory + patch lookup (#67)', () {
    late Uint8List bankBytes;
    late String bankPath;

    setUpAll(() {
      bankBytes = buildDx7Bank({4: 'E.PIANO 1', 31: 'BRASS'});
      bankPath = '${tmpDir.path}${Platform.pathSeparator}bank.syx';
      File(bankPath).writeAsBytesSync(bankBytes);
    });

    test('fromBytes matches load: patch count and every patch name', () {
      final fromFile = Dx7Bank.load(bankPath);
      addTearDown(fromFile.dispose);
      final fromMem = Dx7Bank.fromBytes(File(bankPath).readAsBytesSync());
      addTearDown(fromMem.dispose);

      expect(fromMem.patchCount, 32);
      expect(fromMem.patchCount, fromFile.patchCount);
      for (var i = 0; i < fromFile.patchCount; i++) {
        expect(fromMem.patchName(i), fromFile.patchName(i), reason: 'patch $i');
      }
      expect(fromMem.patchName(4), 'E.PIANO 1');
    });

    test('fromBytes does not retain the caller buffer', () {
      final copy = Uint8List.fromList(bankBytes);
      final bank = Dx7Bank.fromBytes(copy);
      addTearDown(bank.dispose);
      copy.fillRange(0, copy.length, 0); // scribble over the source
      expect(bank.patchName(31), 'BRASS');
    });

    test('fromBytes rejects empty and corrupt input', () {
      expect(
        () => Dx7Bank.fromBytes(Uint8List(0)),
        throwsA(isA<YseException>()),
      );
      final corrupt = Uint8List.fromList(bankBytes);
      corrupt[corrupt.length - 2] ^= 0x01; // break the checksum
      expect(() => Dx7Bank.fromBytes(corrupt), throwsA(isA<YseException>()));
    });

    test('indexOf finds an existing name and maps a miss to null', () {
      final bank = Dx7Bank.fromBytes(bankBytes);
      addTearDown(bank.dispose);
      expect(bank.indexOf('E.PIANO 1'), 4);
      expect(bank.indexOf('BRASS'), 31);
      expect(bank.indexOf('VOICE 01'), 0);
      expect(bank.indexOf('NO SUCH'), isNull);
      expect(bank.indexOf('e.piano 1'), isNull, reason: 'case-sensitive');
    });

    test('an indexOf result selects the patch into an FM synth', () {
      final bank = Dx7Bank.fromBytes(bankBytes);
      addTearDown(bank.dispose);
      final synth = newSynth();
      synth.addFmVoices(2);
      synth.setFmPatch(bank, bank.indexOf('E.PIANO 1')!);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      expect(pumpVoices(sys, synth, 2), 2);
    });
  });

  group('Note-driven playNote / releaseNote (#67)', () {
    const where = Pos(1, 2, 3);

    test('channel, rounded pitch and release map through to the voice', () {
      final synth = newSynth();
      synth.addSineVoices(4, channel: 0, attack: 0.001, release: 0.005);
      // A fixed handler parks every sounding voice at `where`, so
      // getVoicePosition doubles as a "is (channel, note) sounding" probe.
      synth.setPositionHandler(const PositionHandler.fixed(1, 2, 3));
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      // The voices only render (and so only report a position) while the
      // wrapping sound plays.
      sound.play();
      expect(pumpVoices(sys, synth, 4), 4);

      final note = Note(pitch: 60.6, volume: 0.8, channel: 2);
      addTearDown(note.dispose);

      synth.playNote(note);
      expect(
        renderUntil(
          sys,
          () => synth.getVoicePosition(61, channel: 2) != const Pos.zero(),
          maxBlocks: 400,
        ),
        isTrue,
        reason: 'playNote must start a voice',
      );
      expect(
        synth.getVoicePosition(61, channel: 2),
        where,
        reason: 'pitch 60.6 rounds to note 61 on the note\'s channel',
      );
      expect(synth.getVoicePosition(60, channel: 2), const Pos.zero());
      expect(synth.getVoicePosition(61, channel: 1), const Pos.zero());

      synth.releaseNote(note);
      expect(
        renderUntil(
          sys,
          () => synth.getVoicePosition(61, channel: 2) == const Pos.zero(),
          maxBlocks: 400,
        ),
        isTrue,
        reason: 'releaseNote must end the voice',
      );
    });
  });

  group('ClipTransport → Synth sink', () {
    test('a clip connects and disconnects an internal synth', () {
      final clock = DomainClock('synth-clip', tempo: 120);
      addTearDown(clock.dispose);
      final synth = newSynth();
      synth.addSineVoices(4, channel: 0);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      pumpVoices(sys, synth, 4);

      final clip = ClipTransport(clock);
      addTearDown(clip.dispose);
      clip.connectSynth(synth);
      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 1, channel: 1, pitch: 60),
        ClipEvent(startBeat: 1, durationBeats: 1, channel: 1, pitch: 64),
      ], loopBeats: 2);
      clip.play();
      sys.renderOffline(512);
      expect(clip.isPlaying, isTrue);

      clip.disconnectSynth(synth);
      clip.stop();
      expect(clip.isPlaying, isFalse);
    });

    test('a clock disposed before its clip: no crash, the clip stops '
        'firing (#67)', () {
      final synth = newSynth();
      synth.addSineVoices(2, channel: 0, attack: 0.001, release: 0.005);
      synth.setPositionHandler(const PositionHandler.fixed(1, 2, 3));
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      sound.play();
      expect(pumpVoices(sys, synth, 2), 2);

      bool sounding() =>
          synth.getVoicePosition(60, channel: 1) != const Pos.zero();

      final clock = DomainClock('clock-first', tempo: 240);
      var clockDisposed = false;
      addTearDown(() {
        if (!clockDisposed) clock.dispose();
      });
      final clip = ClipTransport(clock);
      clip.connectSynth(synth);
      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 0.5, channel: 1, pitch: 60),
      ], loopBeats: 1);
      clip.play();

      // Positive control: the clip fires, then releases inside each loop.
      expect(renderUntil(sys, sounding), isTrue, reason: 'clip fires');
      expect(renderUntil(sys, () => !sounding()), isTrue, reason: 'note-off');

      // Dispose the clock while the clip is still bound and playing, in the
      // silent half of the loop so no note is left held by a frozen clock.
      clock.dispose();
      clockDisposed = true;

      // A live clock would retrigger the note every loop (a quarter second
      // at 240 BPM); several loops' worth of rendering must stay silent.
      expect(
        renderUntil(sys, sounding, maxBlocks: 1000),
        isFalse,
        reason: 'a clip on a destroyed clock must stop firing',
      );

      // And the clip itself is still safe to drive and dispose afterwards.
      clip.stop();
      clip.dispose();
    });
  });

  group('ClipTransport beat-scheduled start/stop (#168)', () {
    // A synth whose voice for pitch 60 on channel 1 reports a non-zero
    // position exactly while the note sounds, wired to a fresh clip on a
    // fresh 240 BPM clock (a beat is a quarter second).
    var seq = 0;
    late Synth synth;
    late DomainClock clock;
    late ClipTransport clip;

    bool sounding() =>
        synth.getVoicePosition(60, channel: 1) != const Pos.zero();

    /// Render until the clock reaches [beat]; true if [sounding] held in
    /// none of the checks on the way.
    bool silentUntil(double beat) {
      var silent = true;
      renderUntil(sys, () {
        if (sounding()) silent = false;
        return clock.beatPosition >= beat;
      });
      return silent;
    }

    setUp(() {
      synth = newSynth();
      synth.addSineVoices(2, channel: 0, attack: 0.001, release: 0.005);
      synth.setPositionHandler(const PositionHandler.fixed(1, 2, 3));
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      sound.play();
      expect(pumpVoices(sys, synth, 2), 2);

      clock = DomainClock('at-${seq++}', tempo: 240);
      addTearDown(clock.dispose);
      clip = ClipTransport(clock);
      // Dispose the clip before the sound and synth (tear-downs run LIFO).
      addTearDown(clip.dispose);
      clip.connectSynth(synth);
    });

    /// One long note on the clip's beat 0, played once.
    void heldNote() => clip.setEvents(const [
      ClipEvent(startBeat: 0, durationBeats: 1000, channel: 1, pitch: 60),
    ], loopBeats: 0);

    /// Start [heldNote] through playAt and wait until it sounds.
    void startHeld() {
      heldNote();
      clip.playAt(clock.beatPosition + 0.25);
      expect(renderUntil(sys, sounding), isTrue, reason: 'note starts');
      expect(clip.isPlaying, isTrue);
    }

    test('playAt starts on the beat, with the clip\'s beat 0 there', () {
      heldNote();
      renderUntil(sys, () => clock.beatPosition >= 1);
      final target = clock.beatPosition + 2;
      clip.playAt(target);
      expect(clip.isPlaying, isFalse, reason: 'nothing happened yet');

      expect(silentUntil(target - 0.1), isTrue, reason: 'silent before');
      expect(clip.isPlaying, isFalse);
      expect(renderUntil(sys, sounding), isTrue, reason: 'event at 0 plays');
      expect(clock.beatPosition, greaterThanOrEqualTo(target));
      expect(clip.isPlaying, isTrue);
    });

    test('playAt on a beat already passed starts at once, in phase', () {
      // A 1-beat loop with a note on its first half.
      clip.setEvents(const [
        ClipEvent(startBeat: 0, durationBeats: 0.5, channel: 1, pitch: 60),
      ], loopBeats: 1);
      renderUntil(sys, () => clock.beatPosition >= 2);
      final origin = clock.beatPosition - 0.6; // missed one note start
      clip.playAt(origin);

      expect(
        renderUntil(sys, () => clip.isPlaying, maxBlocks: 16),
        isTrue,
        reason: 'starts at once',
      );
      // The missed start at `origin` is not played late: the next note is
      // the one on the following loop pass, at origin + 1.
      expect(silentUntil(origin + 0.9), isTrue, reason: 'missed note skipped');
      expect(renderUntil(sys, sounding), isTrue, reason: 'next pass plays');
      expect(clock.beatPosition, greaterThanOrEqualTo(origin + 1));
    });

    test('cancelPlayAt and stop() drop a pending start', () {
      heldNote();
      var target = clock.beatPosition + 1;
      clip.playAt(target);
      clip.cancelPlayAt();
      expect(silentUntil(target + 1), isTrue);
      expect(clip.isPlaying, isFalse);

      target = clock.beatPosition + 1;
      clip.playAt(target);
      clip.stop();
      expect(silentUntil(target + 1), isTrue);
      expect(clip.isPlaying, isFalse);
    });

    test('stopAt releases the notes on the beat', () {
      startHeld();
      final target = clock.beatPosition + 1;
      clip.stopAt(target);

      renderUntil(sys, () => clock.beatPosition >= target - 0.1);
      expect(sounding(), isTrue, reason: 'still sounding before the beat');
      expect(clip.isPlaying, isTrue);
      expect(renderUntil(sys, () => !clip.isPlaying), isTrue, reason: 'stops');
      expect(clock.beatPosition, greaterThanOrEqualTo(target));
      expect(clock.beatPosition, lessThan(target + 0.1), reason: 'on time');
      expect(renderUntil(sys, () => !sounding()), isTrue, reason: 'released');
    });

    test('stopAt on a beat already passed stops at once', () {
      startHeld();
      clip.stopAt(clock.beatPosition - 0.5);
      expect(
        renderUntil(sys, () => !clip.isPlaying, maxBlocks: 8),
        isTrue,
        reason: 'stops at once',
      );
      // The voice then runs out its release.
      expect(renderUntil(sys, () => !sounding()), isTrue, reason: 'released');
    });

    test('disconnectSynth releases the notes the clip started (libYSE 3.4, '
        '#170)', () {
      // play(), not playAt, so this also runs on libYSE 3.3, where the note
      // keeps sounding. play() counts from the clock's beat 0.
      clip.setEvents([
        ClipEvent(
          startBeat: clock.beatPosition + 0.25,
          durationBeats: 1000,
          channel: 1,
          pitch: 60,
        ),
      ], loopBeats: 0);
      clip.play();
      expect(renderUntil(sys, sounding), isTrue, reason: 'note starts');
      clip.disconnectSynth(synth);
      expect(clip.isPlaying, isTrue, reason: 'the clip plays on');
      expect(renderUntil(sys, () => !sounding()), isTrue, reason: 'released');
    });

    test('cancelStopAt keeps the clip playing', () {
      startHeld();
      final target = clock.beatPosition + 0.5;
      clip.stopAt(target);
      clip.cancelStopAt();
      renderUntil(sys, () => clock.beatPosition >= target + 1);
      expect(sounding(), isTrue);
      expect(clip.isPlaying, isTrue);
    });

    test('switch clips on a shared clock: stopAt + playAt on one beat '
        '(#165)', () {
      // Clip A holds pitch 60; clip B, on the same clock, plays pitch 62
      // once, half a beat into its own time line.
      startHeld();
      final b = ClipTransport(clock);
      addTearDown(b.dispose);
      b.connectSynth(synth);
      b.setEvents(const [
        ClipEvent(startBeat: 0.5, durationBeats: 1000, channel: 1, pitch: 62),
      ], loopBeats: 0);
      bool bSounding() =>
          synth.getVoicePosition(62, channel: 1) != const Pos.zero();

      // An off-grid beat on an advanced clock: B's event lands on
      // target + 0.5, which no clock-aligned reading would give.
      renderUntil(sys, () => clock.beatPosition >= 3);
      final target = clock.beatPosition + 1.25;
      clip.stopAt(target);
      b.playAt(target);

      var early = false;
      renderUntil(sys, () {
        if (bSounding()) early = true;
        return clock.beatPosition >= target + 0.4;
      });
      expect(early, isFalse, reason: 'B silent before its beat 0.5');
      expect(clip.isPlaying, isFalse, reason: 'A stopped on the beat');
      expect(b.isPlaying, isTrue, reason: 'B started on the beat');

      expect(renderUntil(sys, bSounding), isTrue, reason: 'B event plays');
      expect(clock.beatPosition, greaterThanOrEqualTo(target + 0.5));
      expect(clock.beatPosition, lessThan(target + 0.6), reason: 'on time');
      expect(sounding(), isFalse, reason: 'A released');
    });

    test('a beat that is not finite throws', () {
      for (final beat in [
        double.nan,
        double.infinity,
        double.negativeInfinity,
      ]) {
        expect(() => clip.playAt(beat), throwsArgumentError);
        expect(() => clip.stopAt(beat), throwsArgumentError);
      }
    });
  });

  group('Voice pool sealing (#81, #114)', () {
    test('adding voices or a handler after the attach throws', () {
      final synth = newSynth();
      synth.addSineVoices(2, channel: 0);
      expect(synth.isAttached, isFalse);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      expect(synth.isAttached, isTrue);

      // Straight after the attach, before any block renders: the engine has
      // sealed the pool and would reject these too (YSE_ERR_GENERIC since
      // libYSE 3.2.1, upstream #1336); the wrapper throws first.
      expect(() => synth.addSineVoices(2), throwsStateError);
      expect(() => synth.addVaVoices(2), throwsStateError);
      expect(() => synth.addFmVoices(2), throwsStateError);
      final inst = SfzInstrument.fromSample(samplePath);
      addTearDown(inst.dispose);
      expect(() => synth.addSamplerVoices(inst, 2), throwsStateError);
      expect(
        () => synth.setPositionHandler(const PositionHandler.fixed(0, 0, 0)),
        throwsStateError,
      );
      expect(pumpVoices(sys, synth, 2), 2, reason: 'only the first group');
    });

    test('a synth is not built before it is attached, however long its '
        'voices take to arrive (upstream #1177)', () {
      // Leave a synth setup job queued on an idle worker: build one synth,
      // let the worker go idle (it then polls in 1 ms sleeps) and render a
      // block with a fresh synth waiting. libYSE 3.1 let that job build the
      // waiting synth before its voices were added, so with 30 ms between
      // `Synth()` and `addSineVoices` it kept 0 voices in 10 of 10 runs.
      final first = newSynth()..addSineVoices(2);
      final firstSound = Sound.fromSynth(first);
      addTearDown(firstSound.dispose);
      expect(pumpVoices(sys, first, 2), 2);
      sleep(const Duration(milliseconds: 20));

      final synth = newSynth();
      sys.update();
      sys.renderOffline(1);
      sleep(const Duration(milliseconds: 30));
      sys.renderOffline(1);
      synth.addSineVoices(4, channel: 0);
      synth.addSineVoices(2, channel: 2);
      final sound = Sound.fromSynth(synth);
      addTearDown(sound.dispose);
      expect(pumpVoices(sys, synth, 6), 6);
    });

    test('a synth that is never attached never builds its pool', () {
      final synth = newSynth()..addSineVoices(4);
      for (var i = 0; i < 10; i++) {
        sys.update();
        sys.renderOffline(16);
        sleep(const Duration(milliseconds: 5));
      }
      expect(synth.voiceCount, 0);
      expect(synth.isAttached, isFalse);
      synth.addSineVoices(2); // still open: nothing sealed it
    });

    test('disposing a never-attached VA or FM synth leaves the next attach '
        'working (upstream #1175)', () {
      // libYSE 3.1 crashed the process while the next attached synth cloned.
      final bank = Dx7Bank.fromBytes(buildDx7Bank({0: 'FM'}));
      addTearDown(bank.dispose);
      (Synth()..addVaVoices(2)).dispose();
      (Synth()
            ..addFmVoices(2)
            ..setFmPatch(bank, 0))
          .dispose();
      sys.update();
      sys.renderOffline(4);

      final synth = newSynth()..addSineVoices(4);
      final sound = Sound.fromSynth(synth)..play();
      addTearDown(sound.dispose);
      expect(pumpVoices(sys, synth, 4), 4);
      synth.noteOn(60);
      sys.renderOffline(64);
      synth.allNotesOff();
    });
  });
}
