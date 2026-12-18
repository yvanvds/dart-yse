// Integration tests for the Patcher wrapper against the engine 3.x C ABI
// (issue #55): YseStatus-returning init / parseJson, the "nothing here"
// ID sentinels, and the registry category enum.
//
// These drive the real `libyse.dll` / `libyse.so`, so the library must be
// resolvable — set `YSE_DLL_PATH` to the directory holding it (see README /
// CLAUDE.md).
@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:yse/yse.dart';

import 'support/engine_pin.dart';
import 'support/sound_ready.dart';

void main() {
  setUpAll(noticeUnpinnedEngine);

  late System sys;

  setUpAll(() {
    sys = System.instance;
    sys.initOffline();
  });

  tearDownAll(() {
    sys.close();
  });

  Patcher newPatcher({int mainOutputs = 2}) {
    final p = Patcher(mainOutputs: mainOutputs);
    addTearDown(p.dispose);
    return p;
  }

  group('Patcher construction', () {
    test('a valid configuration initialises without throwing', () {
      expect(newPatcher, returnsNormally);
    });

    test('a negative output count is rejected with YseException', () {
      expect(
        () => Patcher(mainOutputs: -1),
        throwsA(
          isA<YseException>().having((e) => e.status, 'status', isNotNull),
        ),
      );
    });
  });

  group('Patcher.isMounted (#160)', () {
    test('is false for a patcher no sound ever played', () {
      final p = newPatcher();
      expect(p.isMounted, isFalse);
      p.dispose();
      expect(p.isMounted, isFalse);
    });

    test('is true while a sound owns the patcher, false once released', () {
      final p = newPatcher();
      final sound = Sound.fromPatcher(p)..play();
      addTearDown(sound.dispose);
      expect(p.isMounted, isTrue);
      pumpUntilReady(sys, sound);
      expect(p.isMounted, isTrue);

      // The engine lets go of the patcher on its own pool, some time after
      // dispose() returned.
      sound.dispose();
      final clock = Stopwatch()..start();
      while (p.isMounted && clock.elapsed < const Duration(seconds: 5)) {
        sys.update();
        sys.renderOffline(1);
        sleep(const Duration(milliseconds: 1));
      }
      expect(p.isMounted, isFalse, reason: 'the sound never let go');
    });

    test('is false after dispose while the sound still lives', () {
      final p = newPatcher();
      final sound = Sound.fromPatcher(p);
      addTearDown(sound.dispose);
      expect(p.isMounted, isTrue);
      p.dispose();
      expect(p.isMounted, isFalse);
    });
  });

  group('Patcher.connect result (#149)', () {
    test('every engine result has a Dart value', () {
      expect(
        PatcherConnectResult.values.map((r) => r.native).toSet(),
        hasLength(PatcherConnectResult.values.length),
      );
      for (final r in PatcherConnectResult.values) {
        expect(PatcherConnectResult.fromNative(r.native), r);
      }
    });

    test('link cords', () {
      final p = newPatcher();
      final tapin = p.createObject(Obj.dTapin, args: '1000');
      final other = p.createObject(Obj.dTapin, args: '1000');
      final tapout = p.createObject(Obj.dTapout, args: '10');
      final mul = p.createObject(Obj.dMultiply, args: '0.5');

      expect(tapin.outputDataType(0), OutType.buffer);
      expect(tapin.isLinkOutput(0), isTrue);
      expect(tapin.isLinkOutput(1), isFalse, reason: 'no such outlet');
      expect(tapout.isLinkOutput(0), isFalse);
      expect(tapout.acceptsLinkInput(0), isTrue);
      expect(tapout.acceptsLinkInput(1), isFalse);
      expect(mul.acceptsLinkInput(0), isFalse);

      expect(
        p.connect(tapin, outlet: 0, to: mul, inlet: 0),
        PatcherConnectResult.linkTarget,
      );
      expect(tapin.connectionCount(0), 0);
      expect(
        p.connect(tapin, outlet: 0, to: tapout, inlet: 0),
        PatcherConnectResult.ok,
      );
      expect(
        p.connect(tapin, outlet: 0, to: tapout, inlet: 0),
        PatcherConnectResult.duplicate,
      );
      expect(
        p.connect(other, outlet: 0, to: tapout, inlet: 0),
        PatcherConnectResult.linkOccupied,
      );

      // A loop through the link is the legal way to feed back.
      expect(
        p.connect(tapout, outlet: 0, to: mul, inlet: 0),
        PatcherConnectResult.ok,
      );
      expect(
        p.connect(mul, outlet: 0, to: tapin, inlet: 0),
        PatcherConnectResult.ok,
      );
    });

    test('signal loop, missing pin, foreign and dead ends', () {
      final p = newPatcher();
      final a = p.createObject(Obj.dMultiply, args: '1');
      final b = p.createObject(Obj.dMultiply, args: '1');
      expect(p.connect(a, outlet: 0, to: b, inlet: 0), PatcherConnectResult.ok);
      expect(
        p.connect(b, outlet: 0, to: a, inlet: 0),
        PatcherConnectResult.signalLoop,
      );
      expect(
        p.connect(a, outlet: 3, to: b, inlet: 0),
        PatcherConnectResult.invalidPin,
      );

      final q = Patcher();
      final foreign = q.createObject(Obj.dMultiply, args: '1');
      expect(
        p.connect(a, outlet: 0, to: foreign, inlet: 0),
        PatcherConnectResult.foreignHandle,
      );
      q.dispose();

      expect(
        p.connect(a, outlet: 0, to: p.getHandleById(999), inlet: 0),
        PatcherConnectResult.invalidHandle,
      );
    });

    for (final (box, expected) in [
      (Obj.dPoly, PatcherConnectResult.polyBoundary),
      (Obj.dPfft, PatcherConnectResult.pfftBoundary),
    ]) {
      test('a signal cord into a $box is refused', () {
        final p = newPatcher();
        final outside = p.createObject(Obj.dSine, args: '440');
        final container = p.createObject(box);
        final inside = p.createObject(Obj.dMultiply, args: '1');
        p.setContainer(inside, container);
        expect(p.connect(outside, outlet: 0, to: inside, inlet: 0), expected);
        expect(outside.connectionCount(0), 0);
      });
    }
  });

  group('Patcher.parseJson', () {
    test('returns how many saved cords it dropped (#149)', () {
      final src = newPatcher();
      final tapin = src.createObject(Obj.dTapin, args: '1000');
      final tapout = src.createObject(Obj.dTapout, args: '10');
      src.connect(tapin, outlet: 0, to: tapout, inlet: 0);
      final clean = src.dumpJson();

      final dst = newPatcher();
      expect(dst.parseJson(clean), 0);
      dst.clear();

      // Aim the link at ~tapout's right inlet, which takes none.
      final bad = clean.replaceFirst(RegExp(r'"Inlet":\s*0'), '"Inlet": 1');
      expect(jsonDecode(bad), isNot(jsonDecode(clean)));
      expect(dst.parseJson(bad), 1);
      expect(dst.objects, 2, reason: 'the objects still load');
    });

    test('malformed JSON throws and leaves the patch unchanged', () {
      final p = newPatcher();
      final a = p.createObject(Obj.gInt);
      final b = p.createObject(Obj.gInt);
      p.connect(a, outlet: 0, to: b, inlet: 0);
      final before = p.dumpJson();
      final count = p.objects;

      expect(() => p.parseJson('not json'), throwsA(isA<YseException>()));
      expect(p.objects, count);
      expect(p.dumpJson(), before);
    });

    test('loading adds to the existing patch; clear() first replaces it', () {
      final src = newPatcher();
      src.createObject(Obj.gInt);
      src.createObject(Obj.gFloat);
      final json = src.dumpJson();

      final dst = newPatcher();
      dst.createObject(Obj.gInt);
      dst.parseJson(json);
      expect(dst.objects, 3);

      dst.clear();
      dst.parseJson(json);
      expect(dst.objects, 2);
    });
  });

  group('Patcher.name (#50)', () {
    // Matched by name: the public surface does not re-export YseStatus.
    final invalidArgument = isA<YseException>().having(
      (e) => e.status?.name,
      'status',
      'YSE_ERR_INVALID_ARGUMENT',
    );

    test('an unnamed patcher gets an auto-generated patcher_<N> name', () {
      expect(newPatcher().name, matches(RegExp(r'^patcher_\d+$')));
    });

    test('the factory name: parameter names the patcher', () {
      final p = Patcher(name: 'lead');
      addTearDown(p.dispose);
      expect(p.name, 'lead');
    });

    test('set and read back; null and empty restore the auto-name', () {
      final p = newPatcher();
      p.name = 'pad';
      expect(p.name, 'pad');
      p.name = null;
      expect(p.name, matches(RegExp(r'^patcher_\d+$')));
      p.name = 'pad';
      p.name = '';
      expect(p.name, matches(RegExp(r'^patcher_\d+$')));
    });

    test('a name over 55 characters is refused and the old name kept', () {
      final p = newPatcher();
      p.name = 'keep';
      expect(() => p.name = 'x' * 56, throwsA(invalidArgument));
      expect(p.name, 'keep');
      p.name = 'y' * Patcher.maxNameLength;
      expect(p.name, 'y' * Patcher.maxNameLength);
    });

    test('a too-long factory name throws', () {
      expect(() => Patcher(name: 'x' * 56), throwsA(invalidArgument));
    });

    test('the name round-trips through dumpJson / parseJson', () {
      final src = newPatcher();
      src.name = 'saved';
      src.createObject(Obj.gInt);
      final dst = newPatcher();
      dst.parseJson(src.dumpJson());
      expect(dst.name, 'saved');
    });

    Future<void> flush() => Future<void>.delayed(Duration.zero);

    test('a gSend publishes under patcher.<name>.<slot>', () async {
      final p = Patcher(name: 'lead');
      addTearDown(p.dispose);
      final send = p.createObject(Obj.gSend, args: 'cutoff');

      final frames = <BusFrame>[];
      final sub = Bus.subscribe('patcher.lead.cutoff').listen(frames.add);
      addTearDown(sub.cancel);

      send.sendFloat(0, 0.25);
      await flush();
      expect(frames.map((f) => f.value), [const BusFloat(0.25)]);
    });

    test('renaming re-anchors the slot under the new name', () async {
      final p = newPatcher();
      p.name = 'before';
      final send = p.createObject(Obj.gSend, args: 'gate');

      final seen = <String>[];
      final sub = Bus.tap('patcher.').listen((f) => seen.add(f.address));
      addTearDown(sub.cancel);

      send.sendBang(0);
      await flush();
      p.name = 'after';
      send.sendBang(0);
      await flush();

      expect(seen, ['patcher.before.gate', 'patcher.after.gate']);
    });

    test('a Bus.publish to patcher.<name>.<slot> reaches a gReceive', () {
      final p = newPatcher();
      p.name = 'synth1';
      final recv = p.createObject(Obj.gReceive, args: 'note');
      final store = p.createObject(Obj.gInt);
      p.connect(recv, outlet: 0, to: store, inlet: 0);

      Bus.publish('patcher.synth1.note', const BusInt(64));
      sys.update();
      expect(store.guiValue, '64');
    });
  });

  group('PHandle ID sentinels', () {
    test('the first object in a patcher has ID 0', () {
      final p = newPatcher();
      final first = p.createObject(Obj.gInt);
      final second = p.createObject(Obj.gInt);
      expect(first.id, 0);
      expect(second.id, 1);
      expect(p.getHandleById(0).id, 0);
    });

    test('an absent object reports a null ID', () {
      final p = newPatcher();
      p.createObject(Obj.gInt);
      expect(p.getHandleById(12345).id, isNull);
    });

    test('a real edge reports its target; an absent edge reports null', () {
      final p = newPatcher();
      final a = p.createObject(Obj.gInt);
      final b = p.createObject(Obj.gInt);
      p.connect(a, outlet: 0, to: b, inlet: 1);

      expect(a.connectionCount(0), 1);
      expect(a.connectionTargetId(0, 0), b.id);
      expect(a.connectionTargetInlet(0, 0), 1);

      // Connection index past the outlet's edge count.
      expect(a.connectionTargetId(0, 1), isNull);
      expect(a.connectionTargetInlet(0, 1), isNull);
      // Outlet index past the object's outlet count.
      expect(a.connectionTargetId(99, 0), isNull);
      expect(a.connectionTargetInlet(99, 0), isNull);
      // An object with no outgoing edges.
      expect(b.connectionTargetId(0, 0), isNull);
    });
  });

  group('subpatchers (#61)', () {
    /// `[patcher: ~inlet 0 -> ~* 0.5 -> ~outlet 0]`, built inside [p].
    ({PHandle sub, PHandle inlet, PHandle gain, PHandle outlet}) halfGain(
      Patcher p,
    ) {
      final sub = p.createObject(Obj.patcher);
      final inlet = p.createObject(Obj.dInlet, args: '0');
      final gain = p.createObject(Obj.dMultiply, args: '0.5');
      final outlet = p.createObject(Obj.dOutlet, args: '0');
      for (final h in [inlet, gain, outlet]) {
        p.setContainer(h, sub);
      }
      p.connect(inlet, outlet: 0, to: gain, inlet: 0);
      p.connect(gain, outlet: 0, to: outlet, inlet: 0);
      return (sub: sub, inlet: inlet, gain: gain, outlet: outlet);
    }

    /// Master post-fader peak over a few update + render cycles.
    double renderPeak() {
      var peak = 0.0;
      for (var i = 0; i < 20; i++) {
        sys.update();
        sys.renderOffline(4);
        final level = Channel.master.peakLinearPost();
        if (level > peak) peak = level;
      }
      return peak;
    }

    test('~sine -> [~inlet -> ~* 0.5 -> ~outlet] -> ~dac is audible', () {
      final p = newPatcher();
      final sine = p.createObject(Obj.dSine, args: '440');
      final sub = halfGain(p).sub;
      final dac = p.createObject(Obj.dDac);
      // Wired by the subpatcher's pin numbers only.
      p.connect(sine, outlet: 0, to: sub, inlet: 0);
      p.connect(sub, outlet: 0, to: dac, inlet: 0);
      p.connect(sub, outlet: 0, to: dac, inlet: 1);

      final sound = Sound.fromPatcher(p)
        ..position = const Pos(0, 0, 1)
        ..play();
      addTearDown(sound.dispose);
      pumpUntilReady(sys, sound);

      expect(renderPeak(), greaterThan(0.01), reason: 'signal crosses');

      // Disconnecting by pin number resolves to the same boundary edge.
      p.disconnect(sine, outlet: 0, to: sub, inlet: 0);
      renderPeak(); // let the release settle
      expect(renderPeak(), lessThan(1e-4), reason: 'silent once cut');
    });

    test('connect to a subpatcher pin lands on its boundary object', () {
      final p = newPatcher();
      final parts = halfGain(p);
      final src = p.createObject(Obj.dSine);
      final dst = p.createObject(Obj.dDac);
      p.connect(src, outlet: 0, to: parts.sub, inlet: 0);
      p.connect(parts.sub, outlet: 0, to: dst, inlet: 0);

      expect(src.connectionTargetId(0, 0), parts.inlet.id);
      expect(parts.outlet.connectionTargetId(0, 0), dst.id);
    });

    test('message and signal boundaries share one index space', () {
      final p = newPatcher();
      final sub = p.createObject(Obj.patcher);
      p.setContainer(p.createObject(Obj.gInlet, args: '0'), sub);
      p.setContainer(p.createObject(Obj.dInlet, args: '1'), sub);
      p.setContainer(p.createObject(Obj.gOutlet, args: '2'), sub);

      expect(sub.subpatcherInlets, 2);
      expect(sub.subpatcherOutlets, 3, reason: 'one past the highest index');
      expect(sub.inputs, 0, reason: 'a patcher object owns no pins');
      expect(sub.outputs, 0);
      expect(p.createObject(Obj.gInt).subpatcherInlets, 0);
    });

    test('container reads back, nests, and returns to the top level', () {
      final p = newPatcher();
      final outer = p.createObject(Obj.patcher);
      final inner = p.createObject(Obj.patcher);
      final obj = p.createObject(Obj.gInt);
      expect(obj.container, isNull);

      p.setContainer(inner, outer);
      p.setContainer(obj, inner);
      expect(obj.container, inner);
      expect(inner.container, outer);
      expect(outer.container, isNull);

      p.setContainer(obj, null);
      expect(obj.container, isNull);
    });

    test('a cycle is refused and changes nothing', () {
      final p = newPatcher();
      final a = p.createObject(Obj.patcher);
      final b = p.createObject(Obj.patcher);
      p.setContainer(a, b);
      expect(() => p.setContainer(b, a), throwsA(isA<YseException>()));
      expect(() => p.setContainer(a, a), throwsA(isA<YseException>()));
      expect(a.container, b);
      expect(b.container, isNull);
    });

    test('a non-patcher container is refused', () {
      final p = newPatcher();
      final notASub = p.createObject(Obj.gInt);
      final obj = p.createObject(Obj.gInt);
      expect(() => p.setContainer(obj, notASub), throwsA(isA<YseException>()));
      expect(obj.container, isNull);
    });

    test('a handle from another patcher is an ArgumentError', () {
      final p = newPatcher();
      final other = newPatcher();
      final sub = p.createObject(Obj.patcher);
      final foreign = other.createObject(Obj.gInt);
      final foreignSub = other.createObject(Obj.patcher);
      expect(() => p.setContainer(foreign, sub), throwsArgumentError);
      expect(
        () => p.setContainer(p.createObject(Obj.gInt), foreignSub),
        throwsArgumentError,
      );
      expect(foreign.container, isNull);
    });

    test('deleting a subpatcher deletes its contents transitively', () {
      final p = newPatcher();
      final outer = halfGain(p).sub;
      final inner = halfGain(p).sub;
      p.setContainer(inner, outer);
      final kept = p.createObject(Obj.gInt);
      expect(p.objects, 9);

      p.deleteObject(outer);
      expect(p.objects, 1);
      expect(p.getHandleAt(0), kept);
    });

    test('dumpJson -> clear -> parseJson round-trips containment', () {
      final p = newPatcher();
      final outer = p.createObject(Obj.patcher);
      final parts = halfGain(p);
      p.setContainer(parts.sub, outer);
      final json = p.dumpJson();

      p.clear();
      expect(p.objects, 0);
      p.parseJson(json);
      expect(p.dumpJson(), json);

      // Find the reloaded objects by type and check the nesting.
      final byType = <String, PHandle>{
        for (var i = 0; i < p.objects; i++)
          p.getHandleAt(i).type: p.getHandleAt(i),
      };
      final subs = [
        for (var i = 0; i < p.objects; i++)
          if (p.getHandleAt(i).type == Obj.patcher) p.getHandleAt(i),
      ];
      expect(subs, hasLength(2));
      final reInner = byType[Obj.dInlet]!.container!;
      expect(byType[Obj.dMultiply]!.container, reInner);
      expect(byType[Obj.dOutlet]!.container, reInner);
      expect(reInner.container, isNotNull);
      expect(reInner.container!.container, isNull);
      expect(reInner.subpatcherInlets, 1);
      expect(reInner.subpatcherOutlets, 1);
    });
  });

  group('GUI value protocol (#63)', () {
    test('.multislider: cell count, per-cell write and read', () {
      final p = newPatcher();
      final ms = p.createObject(Obj.gMultislider, args: '4 0 1');
      expect(ms.guiValueIsSettable, isTrue);
      expect(ms.guiValueCount, 4);

      // Cells are engine-formatted strings ('0.' for zero), so compare them
      // as numbers.
      double cell(int i) => double.parse(ms.guiValueAt(i));

      ms.setGuiValueAt(2, '0.5');
      expect(cell(2), 0.5);
      expect(cell(0), 0);
      expect(ms.guiValue.split(' ').map(double.parse), [0, 0, 0.5, 0]);

      // The raw message form the convenience wraps.
      ms.sendList(0, 'set 1 0.25');
      expect(cell(1), 0.25);

      // Past the end reads empty; a negative index is a caller error.
      expect(ms.guiValueAt(4), '');
      expect(() => ms.guiValueAt(-1), throwsRangeError);
      expect(() => ms.setGuiValueAt(4, '1'), throwsRangeError);
    });

    test('.multislider: restoring the whole state resizes the bank', () {
      final p = newPatcher();
      final ms = p.createObject(Obj.gMultislider, args: '4 0 1');
      ms.restoreGuiValue('0.1 0.2 0.3 0.4 0.5 0.6');
      expect(ms.guiValueCount, 6);
      expect(double.parse(ms.guiValueAt(5)), closeTo(0.6, 1e-6));
    });

    test('.slider round trip: read, change, restore', () {
      final p = newPatcher();
      final slider = p.createObject(Obj.gSlider);
      expect(slider.guiValueIsSettable, isTrue);
      expect(slider.guiValueCount, 1);

      slider.sendFloat(0, 0.75);
      final saved = slider.guiValue;
      expect(double.parse(saved), 0.75);
      expect(slider.guiValueAt(0), saved, reason: 'cell 0 is the scalar');

      slider.sendFloat(0, 0.2);
      expect(slider.guiValue, isNot(saved));

      slider.restoreGuiValue(saved);
      expect(slider.guiValue, saved);

      slider.setGuiValueAt(0, '0.4');
      expect(double.parse(slider.guiValue), closeTo(0.4, 1e-6));
    });

    test('.textedit takes a cell write as the whole state', () {
      final p = newPatcher();
      final text = p.createObject(Obj.gTextedit);
      expect(text.guiValueIsSettable, isTrue);
      text.setGuiValueAt(0, 'set 0 hello');
      expect(text.guiValue, 'set 0 hello');
    });

    test('.b is not settable and the conveniences refuse it', () {
      final p = newPatcher();
      final b = p.createObject(Obj.gButton);
      expect(b.guiValueIsSettable, isFalse);
      expect(() => b.restoreGuiValue('on'), throwsStateError);
      expect(() => b.setGuiValueAt(0, 'on'), throwsStateError);
    });

    test('.preset: cell 0 the active slot, then one cell per slot (#119)', () {
      // Upstream #1229: cells 1..slots say which slots hold a snapshot.
      final p = newPatcher();
      final preset = p.createObject(Obj.gPreset, args: '4');
      final slider = p.createObject(Obj.gSlider);
      List<String> cells() => [
        for (var i = 0; i < preset.guiValueCount; i++) preset.guiValueAt(i),
      ];

      expect(preset.guiValueIsSettable, isFalse);
      expect(preset.guiValueCount, 5);
      expect(preset.guiValue, '-1');
      expect(cells(), ['-1', '0', '0', '0', '0']);
      expect(preset.guiValueAt(5), '');

      slider.sendFloat(0, 0.5);
      preset.sendList(0, 'store 2');
      slider.sendFloat(0, 0.1);
      preset.sendList(0, 'store 0');
      expect(cells(), ['0', '1', '0', '1', '0']);

      preset.sendInt(0, 2);
      expect(double.parse(slider.guiValue), closeTo(0.5, 1e-6));
      // The whole state stays the active slot alone, not every cell joined.
      expect(preset.guiValue, '2');

      // Clearing a slot that is not the active one shows only in its cell.
      preset.sendList(0, 'clear 0');
      expect(preset.guiValue, '2');
      expect(cells(), ['2', '0', '0', '1', '0']);

      preset.sendList(0, 'clearall');
      expect(cells(), ['-1', '0', '0', '0', '0']);
    });

    // A consume-on-read press is reported once, to the poll that takes it
    // (#106). Reading it twice per poll used to hand the press to the size
    // query and the idle state to the caller.
    group('a destructive poll reports the press once (#106)', () {
      test('.b reads on, then off', () {
        final p = newPatcher();
        final b = p.createObject(Obj.gButton);
        b.sendBang(0);
        expect(b.guiValue, 'on');
        expect(b.guiValue, 'off');
      });

      test('.b through the per-cell read', () {
        final p = newPatcher();
        final b = p.createObject(Obj.gButton);
        b.sendBang(0);
        expect(b.guiValueAt(0), 'on');
        expect(b.guiValueAt(0), 'off');
      });

      for (final type in [Obj.gLed, Obj.gTextbutton]) {
        test('$type momentary reads 1, then 0', () {
          final p = newPatcher();
          final h = p.createObject(type, args: 'momentary go');
          h.sendInt(0, 1);
          expect(h.guiValue, '1');
          expect(h.guiValue, '0');
        });
      }

      test('a latching .led is not consumed by a poll', () {
        final p = newPatcher();
        final led = p.createObject(Obj.gLed);
        led.sendInt(0, 1);
        expect(led.guiValue, '1');
        expect(led.guiValue, '1');
      });

      test('a state larger than the first buffer reads whole', () {
        final p = newPatcher();
        final ms = p.createObject(Obj.gMultislider, args: '200 0 1');
        ms.restoreGuiValue(List.generate(200, (i) => '0.5').join(' '));
        final cells = ms.guiValue.split(' ');
        expect(cells, hasLength(200));
        expect(cells.map(double.parse), everyElement(0.5));
      });
    });

    // The older MIDI builders send a list whose characters are the raw
    // bytes (status 0x90 first), which is not UTF-8 (#109).
    test(
      'a .l holding a binary MIDI message reads without throwing (#109)',
      () {
        final p = newPatcher();
        final noteOn = p.createObject(Obj.mNoteOn, args: '0');
        final list = p.createObject(Obj.gList);
        p.connect(noteOn, outlet: 0, to: list, inlet: 0);
        noteOn.sendInt(1, 100);
        noteOn.sendInt(0, 60);

        final value = list.guiValue;
        expect(value, isNotEmpty);
        expect(value, contains('\u{FFFD}'), reason: 'the status byte');
        expect(list.guiValueAt(0), isA<String>());
      },
    );
  });

  group('libYSE 3.2 patch round trips (#119)', () {
    /// Dumps [p], clears it and loads the dump back.
    void reload(Patcher p) {
      final json = p.dumpJson();
      p.clear();
      p.parseJson(json);
    }

    /// The reloaded object of [type]; there is exactly one.
    PHandle only(Patcher p, String type) => [
      for (var i = 0; i < p.objects; i++)
        if (p.getHandleAt(i).type == type) p.getHandleAt(i),
    ].single;

    test('.nodes keeps its node layout', () {
      // Upstream #1228: the field reloads with the count a field list set,
      // not the creation count.
      final p = newPatcher();
      final nodes = p.createObject(Obj.gNodes, args: '2');
      const field = '0.1 0.2 0.3 0.4 0.5 0.6 0.7 0.8 0.9';
      nodes.sendList(0, field);
      expect(nodes.guiValueCount, 3);

      reload(p);
      final back = only(p, Obj.gNodes);
      expect(back.params, '2');
      expect(back.guiValueCount, 3);
      expect(back.guiValue.split(' ').map(double.parse), [
        for (final v in field.split(' ')) closeTo(double.parse(v), 1e-6),
      ]);
    });

    test('.m and .l keep their whole creation text', () {
      // Upstream #1194 / #1225: the parameter used to keep the first word.
      final p = newPatcher();
      p.createObject(Obj.gMessage, args: 'hello big world 3');
      p.createObject(Obj.gList, args: '1 2 3 four');

      reload(p);
      final m = only(p, Obj.gMessage);
      final l = only(p, Obj.gList);
      expect(m.params, 'hello big world 3');
      expect(m.guiValue, 'hello big world 3');
      expect(l.params, '1 2 3 four');
      expect(l.guiValue, '1 2 3 four');
    });
  });

  group('display objects (#115)', () {
    /// Plays [p] as a sound and renders about a second of audio, offline.
    void render(Patcher p) {
      final sound = Sound.fromPatcher(p)..play();
      addTearDown(sound.dispose);
      pumpUntilReady(sys, sound);
      for (var i = 0; i < 100; i++) {
        sys.update();
        sys.renderOffline(4);
      }
    }

    test('[~phasor 100] -> [~scope 2 64 0 1 0.5]: a rising ramp from 0.5', () {
      final p = newPatcher();
      final phasor = p.createObject(Obj.dPhasor, args: '100');
      final scope = p.createObject(Obj.dScope, args: '2 64 0 1 0.5');
      p.connect(phasor, outlet: 0, to: scope, inlet: 0);

      // `0 0 0` before the first trace.
      final before = scope.readScope();
      expect(before.isEmpty, isTrue);
      expect(before.traceNumber, 0);
      expect(before.points, 0);
      expect(before.mode, ScopeMode.waveform);

      render(p);
      final t = scope.readScope();
      expect(t.isEmpty, isFalse);
      expect(t.mode, ScopeMode.waveform);
      expect(t.points, 64);
      expect(t.traceNumber, greaterThan(0));
      // Triggered on the rise through 0.5, 2 samples a point: 128 samples of
      // a 480-sample ramp, so it climbs from 0.5 without wrapping.
      expect(t.mins.first, closeTo(0.5, 0.01));
      for (var i = 0; i < t.points; i++) {
        expect(t.mins[i], lessThanOrEqualTo(t.maxs[i]), reason: 'point $i');
        if (i > 0) expect(t.mins[i], greaterThan(t.mins[i - 1]));
      }
      expect(t.maxs.last, inInclusiveRange(0.7, 0.8));

      // The same trace until a newer one finishes.
      final again = scope.readScope();
      expect(again.traceNumber, greaterThanOrEqualTo(t.traceNumber));
    });

    test('~scope with both inlets is X/Y', () {
      final p = newPatcher();
      final phasor = p.createObject(Obj.dPhasor, args: '100');
      final scope = p.createObject(Obj.dScope, args: '2 16');
      p.connect(phasor, outlet: 0, to: scope, inlet: 0);
      p.connect(phasor, outlet: 0, to: scope, inlet: 1);
      render(p);
      final t = scope.readScope();
      expect(t.mode, ScopeMode.xy);
      expect(t.points, 16);
      expect(t.xs, t.ys, reason: 'the same signal on X and Y');
    });

    test('[~cycle 440] -> [~* 0.5] -> [~meter]: 0.5', () {
      final p = newPatcher();
      final cycle = p.createObject(Obj.dCycle, args: '440');
      final gain = p.createObject(Obj.dMultiply, args: '0.5');
      final meter = p.createObject(Obj.dMeter);
      p.connect(cycle, outlet: 0, to: gain, inlet: 0);
      p.connect(gain, outlet: 0, to: meter, inlet: 0);

      expect(
        meter.readMeter(),
        const MeterState(level: 0, heldPeak: 0, clip: false),
      );
      render(p);
      final m = meter.readMeter();
      expect(m.level, closeTo(0.5, 0.01));
      expect(m.heldPeak, greaterThanOrEqualTo(m.level));
      expect(m.clip, isFalse);
    });

    test('~levelmeter reads -200 in silence, a level in dB after', () {
      final p = newPatcher();
      final cycle = p.createObject(Obj.dCycle, args: '1000');
      final meter = p.createObject(Obj.dLevelmeter, args: '1');
      p.connect(cycle, outlet: 0, to: meter, inlet: 0);
      expect(meter.readLevelMeter().level, -200);
      render(p);
      final m = meter.readLevelMeter();
      // A full-scale sine on a VU meter: well above its 0 (-20 dBFS).
      expect(m.level, inInclusiveRange(5, 25));
      expect(m.clip, isFalse);
    });

    test('~gridmeter: a level per cell and the mute states', () {
      final p = newPatcher();
      final cycle = p.createObject(Obj.dCycle, args: '1000');
      final grid = p.createObject(Obj.dGridmeter, args: '2');
      p.connect(cycle, outlet: 0, to: grid, inlet: 0);
      grid.sendList(0, 'mute 2 1');
      render(p);
      final g = grid.readGridMeter();
      expect(g.cells, 2);
      expect(g.levels[0], greaterThan(0.9));
      expect(g.levels[1], 0);
      expect(g.muted, [false, true]);
    });

    test('~number: monitor mode by default, output mode after mode 1', () {
      final p = newPatcher();
      final number = p.createObject(Obj.dNumber);
      expect(
        number.readSignalNumber(),
        const SignalNumberState(
          value: 0,
          monitoring: true,
          canOutput: true,
          canMonitor: true,
        ),
      );
      number.sendFloat(0, 0.25);
      number.sendList(0, 'mode 1');
      final n = number.readSignalNumber();
      expect(n.monitoring, isFalse);
      expect(n.value, 0.25);
    });

    test('~spectroscope: a 3 kHz sine peaks in its bin', () {
      final p = newPatcher();
      final cycle = p.createObject(Obj.dCycle, args: '3000');
      final spectrum = p.createObject(Obj.dSpectroscope, args: '20 0 1024');
      p.connect(cycle, outlet: 0, to: spectrum, inlet: 0);

      final before = spectrum.readSpectrum();
      expect(before.isEmpty, isTrue);
      expect(before.bins, isEmpty);

      render(p);
      final f = spectrum.readSpectrum();
      expect(f.mode, SpectrumMode.amplitude);
      expect(f.fftSize, 1024);
      expect(f.bins, hasLength(513));
      expect(f.frameNumber, greaterThan(0));
      expect(f.sampleRate, greaterThan(0));
      var peak = 0;
      for (var j = 1; j < f.bins.length; j++) {
        if (f.bins[j] > f.bins[peak]) peak = j;
      }
      final binWidth = f.sampleRate / f.fftSize;
      expect(f.binFrequency(peak), closeTo(3000, binWidth));
      expect(f.bins[peak], closeTo(1, 0.1), reason: 'reads its amplitude');
    });

    test('[~cycle 750] -> [~plot 64 1 0 30]: frames of the signal', () {
      final p = newPatcher();
      // 64 samples are one whole cycle at 48 kHz, so every frame reaches
      // the peaks wherever it starts.
      final cycle = p.createObject(Obj.dCycle, args: '750');
      final plot = p.createObject(Obj.dPlot, args: '64 1 0 30');
      p.connect(cycle, outlet: 0, to: plot, inlet: 0);
      plot.sendList(0, 'definerange 0 10 log');
      render(p);
      final f = plot.readPlot();
      expect(f.points, 64);
      expect(f.frameNumber, greaterThan(0));
      expect(f.subplots, hasLength(1));
      final s = f.subplots.single;
      expect(
        s.domain,
        const PlotAxis(start: 0, end: 1, scale: PlotScale.linear),
      );
      expect(s.range, const PlotAxis(start: 0, end: 10, scale: PlotScale.log));
      expect(s.filter, PlotFilter.none);
      expect(s.values, hasLength(64));
      expect(s.values, everyElement(inInclusiveRange(-1.0001, 1.0001)));
      expect(s.values.any((v) => v.abs() > 0.9), isTrue);
    });

    test('~waveform: the view of a ~buffer', () {
      final p = newPatcher();
      p.createObject(Obj.dBuffer, args: 'drums 100');
      final view = p.createObject(Obj.dWaveform, args: 'drums');
      final w = view.readWaveform();
      expect(w.bufferId, greaterThan(0));
      expect(w.channel, 1);
      expect(w.displayLength, 0, reason: 'the whole buffer');
      expect(w.mode, WaveformMode.select);
      expect(w.unit, WaveformUnit.ms);
      expect(w.snap, WaveformSnap.none);
      expect(w.grid, 1000);
      expect(w.bpm, 120);
      expect(w.beats, 4);
      expect(w.verticalZoom, 1);

      view.sendFloat(2, 10); // selection start
      final after = view.readWaveform();
      expect(after.selectionStart, 10);
      expect(after.changeNumber, greaterThan(w.changeNumber));
    });

    test('a reader on an object of another type throws', () {
      final p = newPatcher();
      final meter = p.createObject(Obj.dMeter);
      final level = p.createObject(Obj.dLevelmeter);
      final slider = p.createObject(Obj.gSlider);
      expect(meter.readScope, throwsStateError);
      expect(level.readMeter, throwsStateError);
      expect(meter.readLevelMeter, throwsStateError);
      expect(slider.readPlot, throwsStateError);
      expect(slider.readWaveform, throwsStateError);
      // The right reader still works on the same handle.
      expect(meter.readMeter().clip, isFalse);
    });
  });

  group('PHandle.dumpState / restoreState (#111)', () {
    test('copies an unnamed .coll, keeping the copy\'s ID and cords', () {
      final p = newPatcher();
      final coll = p.createObject(Obj.gColl);
      coll.sendList(0, '1 60 64 67');
      coll.sendList(0, '2 72');
      final copy = p.createObject(Obj.gColl);
      final sink = p.createObject(Obj.gInt);
      p.connect(copy, outlet: 0, to: sink, inlet: 0);
      final id = copy.id;

      final state = coll.dumpState();
      expect(copy.dumpState(), isEmpty);
      expect(sink.dumpState(), isEmpty, reason: 'a .i saves nothing');

      copy.restoreState(state);
      expect(copy.dumpState(), state);
      expect(copy.id, id);
      expect(copy.connectionTargetId(0, 0), sink.id);
      copy.sendInt(0, 2);
      expect(sink.guiValue, '72');
      expect(coll.dumpState(), state);
    });

    test('is the state of the object\'s dump record', () {
      final p = newPatcher();
      final coll = p.createObject(Obj.gColl);
      // Longer than the first read buffer, and not ASCII only.
      for (var i = 0; i < 100; i++) {
        coll.sendList(0, '$i é$i');
      }
      final state = coll.dumpState();
      expect(state.length, greaterThan(256));
      final dump = p.dumpJson();

      Object? found;
      void visit(Object? node) {
        if (node is Map) {
          found ??= node['state'];
          node.values.forEach(visit);
        } else if (node is List) {
          node.forEach(visit);
        }
      }

      visit(jsonDecode(dump));
      expect(found, isNotNull);
      expect(jsonDecode(state), found);
    });

    test('copies a .function\'s points', () {
      final p = newPatcher();
      final original = p.createObject(Obj.gFunction);
      original.sendList(0, '0.25 0.75');
      final copy = p.createObject(Obj.gFunction);
      expect(original.guiValue, isNot(copy.guiValue));

      copy.restoreState(original.dumpState());
      expect(copy.dumpState(), original.dumpState());
      expect(copy.guiValue, original.guiValue);
    });

    test('an empty state changes nothing', () {
      final p = newPatcher();
      final coll = p.createObject(Obj.gColl);
      coll.sendList(0, '1 5');
      final before = coll.dumpState();
      coll.restoreState('');
      coll.restoreState('null');
      expect(coll.dumpState(), before);
    });

    test('a bad state throws and leaves the object as it was', () {
      final p = newPatcher();
      final coll = p.createObject(Obj.gColl);
      coll.sendList(0, '1 5');
      final before = coll.dumpState();
      for (final bad in [
        '{ not json',
        // Well-formed, but a .coll cannot read it.
        '{"entries": [{"key": 1, "value": "7"}]}',
      ]) {
        expect(
          () => coll.restoreState(bad),
          throwsA(
            isA<YseException>().having(
              (e) => e.message,
              'message',
              allOf(isNotEmpty, isNot('<no detail>')),
            ),
          ),
        );
        expect(coll.dumpState(), before);
      }
    });

    test('a named .coll keeps the contents its name holds', () {
      final p = newPatcher();
      final named = p.createObject(Obj.gColl, args: 'shared111');
      named.sendList(0, '1 11');
      final other = p.createObject(Obj.gColl);
      other.sendList(0, '1 99');
      final before = named.dumpState();
      named.restoreState(other.dumpState());
      expect(named.dumpState(), before);
    });

    test('a .preset names objects by ID, which a copy remaps', () {
      final p = newPatcher();
      // Deleting an object leaves a hole, so the pad's ID is not its rank.
      final gap = p.createObject(Obj.gInt);
      final pad = p.createObject(Obj.gXyslider, args: '0 127 0 127');
      p.deleteObject(gap);
      final preset = p.createObject(Obj.gPreset, args: '4');
      pad.sendList(0, '10 20');
      preset.sendList(0, 'store 0');
      final stored = pad.guiValue;
      final padCopy = p.createObject(Obj.gXyslider, args: '0 127 0 127');
      final presetCopy = p.createObject(Obj.gPreset, args: '4');

      final ids = <Object?>[];
      final remapped = jsonEncode(
        jsonDecode(
          preset.dumpState(),
          reviver: (key, value) {
            if (key != 'object') return value;
            ids.add(value);
            return value == pad.id ? padCopy.id : value;
          },
        ),
      );
      expect(ids, contains(pad.id));
      presetCopy.restoreState(remapped);

      pad.sendList(0, '1 2');
      final moved = pad.guiValue;
      presetCopy.sendInt(0, 0);
      expect(padCopy.guiValue, stored);
      expect(pad.guiValue, moved);
    });
  });

  group('setParams without a render (#152)', () {
    // Upstream #1409 and #1414: the new arguments used to wait for a block.
    Future<void> check(Patcher p) async {
      final add = p.createObject(Obj.gAdd, args: '1');
      final send = p.createObject(Obj.gSend, args: 'sum');
      p.connect(add, outlet: 0, to: send, inlet: 0);
      final got = <BusValue>[];
      final sub = p.messages.listen((m) => got.add(m.value));
      addTearDown(sub.cancel);

      add.sendFloat(0, 5);
      add.setParams('10');
      add.sendFloat(0, 5);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(got, const [BusFloat(6), BusFloat(15)]);
    }

    test('takes effect at once on an unmounted patcher', () async {
      await check(newPatcher());
    });

    test('takes effect at once when its sound is stopped', () async {
      final p = newPatcher();
      final sound = Sound.fromPatcher(p);
      addTearDown(sound.dispose);
      pumpUntilReady(sys, sound);
      await check(p);
    });
  });

  group('libYSE 3.2 behaviour (#116)', () {
    /// Master post-fader peak over a few update + render cycles.
    double renderPeak() {
      var peak = 0.0;
      for (var i = 0; i < 20; i++) {
        sys.update();
        sys.renderOffline(4);
        final level = Channel.master.peakLinearPost();
        if (level > peak) peak = level;
      }
      return peak;
    }

    /// Collects every engine log line, warnings included, until the test
    /// ends.
    List<String> captureLog() {
      final log = Log.instance;
      final level = log.level;
      log.level = LogLevel.warning;
      addTearDown(() => log.level = level);
      final lines = <String>[];
      final sub = Log.instance.messages.listen(lines.add);
      addTearDown(sub.cancel);
      return lines;
    }

    /// Pumps the engine (and the event loop, so log lines arrive) until
    /// [condition] holds or [timeout] passes.
    Future<void> pumpUntil(
      bool Function() condition, {
      Duration timeout = const Duration(seconds: 5),
    }) async {
      final deadline = DateTime.now().add(timeout);
      while (!condition()) {
        if (DateTime.now().isAfter(deadline)) {
          fail('condition not met within $timeout');
        }
        sys.update();
        sys.renderOffline(1);
        await Future<void>.delayed(const Duration(milliseconds: 2));
      }
    }

    test('several signal cords into one inlet are all kept', () {
      // Upstream #1036: the inlet sums its sources. Up to 3.1 the second
      // cord was refused.
      final p = newPatcher();
      final a = p.createObject(Obj.dSine, args: '440');
      final b = p.createObject(Obj.dSine, args: '660');
      final dac = p.createObject(Obj.dDac);
      p.connect(a, outlet: 0, to: dac, inlet: 0);
      p.connect(b, outlet: 0, to: dac, inlet: 0);

      expect(a.connectionCount(0), 1);
      expect(b.connectionCount(0), 1);
      expect(b.connectionTargetId(0, 0), dac.id);
    });

    test('a cord that closes a signal loop is refused and logged', () async {
      // Upstream #1038: the loop would never render. Use ~tapin / ~tapout.
      final log = captureLog();
      final p = newPatcher();
      final a = p.createObject(Obj.dMultiply, args: '1');
      final b = p.createObject(Obj.dMultiply, args: '1');
      p.connect(a, outlet: 0, to: b, inlet: 0);
      p.connect(b, outlet: 0, to: a, inlet: 0);

      expect(a.connectionCount(0), 1);
      expect(b.connectionCount(0), 0, reason: 'the closing cord is refused');
      await pumpUntil(
        () => log.any((l) => l.contains('would close a signal loop')),
      );
    });

    test('~/ by 0 outputs silence', () {
      // Upstream #1044: up to 3.1 a 0 divisor passed the signal through.
      final p = newPatcher();
      final sine = p.createObject(Obj.dSine, args: '440');
      final div = p.createObject(Obj.dDivide, args: '0');
      final dac = p.createObject(Obj.dDac);
      p.connect(sine, outlet: 0, to: div, inlet: 0);
      p.connect(div, outlet: 0, to: dac, inlet: 0);
      p.connect(div, outlet: 0, to: dac, inlet: 1);

      final sound = Sound.fromPatcher(p)
        ..position = const Pos(0, 0, 1)
        ..play();
      addTearDown(sound.dispose);
      pumpUntilReady(sys, sound);
      expect(renderPeak(), lessThan(1e-4));

      // A non-zero divisor lets it through, so the silence is the divisor's.
      div.sendFloat(1, 2);
      expect(renderPeak(), greaterThan(0.01));
    });

    test('stop and start on a ~dac switch the patcher audio', () {
      // Upstream #1043.
      final p = newPatcher();
      final sine = p.createObject(Obj.dSine, args: '440');
      final dac = p.createObject(Obj.dDac, args: '1 2');
      p.connect(sine, outlet: 0, to: dac, inlet: 0);
      p.connect(sine, outlet: 0, to: dac, inlet: 1);

      final sound = Sound.fromPatcher(p)
        ..position = const Pos(0, 0, 1)
        ..play();
      addTearDown(sound.dispose);
      pumpUntilReady(sys, sound);
      expect(renderPeak(), greaterThan(0.01));

      dac.sendList(0, 'stop');
      renderPeak(); // let the release settle
      expect(renderPeak(), lessThan(1e-4), reason: 'audio off');

      dac.sendList(0, 'start');
      expect(renderPeak(), greaterThan(0.01), reason: 'audio back on');
    });

    group('patch file writes', () {
      late Directory work;
      late Directory outside;
      late Directory savedCwd;

      setUp(() {
        // Writes resolve against the working directory (on Windows too,
        // since upstream #1249), so run each test in a scratch one.
        savedCwd = Directory.current;
        work = Directory.systemTemp.createTempSync('yse_patch_write_');
        outside = Directory.systemTemp.createTempSync('yse_patch_outside_');
        Directory.current = work;
        addTearDown(() {
          Directory.current = savedCwd;
          work.deleteSync(recursive: true);
          outside.deleteSync(recursive: true);
        });
      });

      PHandle coll(Patcher p) {
        final c = p.createObject(Obj.gColl);
        c.sendList(0, 'store 1 hello');
        return c;
      }

      test('a relative name is written in the working directory', () async {
        final p = newPatcher();
        coll(p).sendList(0, 'write inside.txt');
        final file = File('${work.path}/inside.txt');
        await pumpUntil(file.existsSync);
        await pumpUntil(() => file.readAsStringSync().contains('hello'));
      });

      test('an absolute name is refused with a warning', () async {
        // Upstream #1315: with no path resolver a patch cannot write
        // outside the working directory.
        final log = captureLog();
        final p = newPatcher();
        final target = File('${outside.path}/abs.txt');
        coll(p).sendList(0, 'write ${target.path}');
        await pumpUntil(() => log.any((l) => l.contains('write refused')));
        expect(target.existsSync(), isFalse);
      });

      test('a name that climbs out with .. is refused', () async {
        final log = captureLog();
        final p = newPatcher();
        final sibling = outside.path.split(Platform.pathSeparator).last;
        coll(p).sendList(0, 'write ../$sibling/up.txt');
        await pumpUntil(() => log.any((l) => l.contains('write refused')));
        expect(File('${outside.path}/up.txt').existsSync(), isFalse);
      });
    });
  });

  group('PCategory', () {
    test('every registered type maps to a category without throwing', () {
      final cats = {for (final t in PatcherRegistry.types()) t.category};
      // The 3.0 registry files objects under the categories added after 2.4
      // (routing, list, io, ...); they must not all collapse to `unset`.
      expect(cats, contains(PCategory.io));
      expect(cats, contains(PCategory.routing));
      expect(cats.length, greaterThan(8));
    });

    test('every member carries a distinct native value', () {
      final natives = PCategory.values.map((c) => c.native).toSet();
      expect(natives.length, PCategory.values.length);
      expect(PCategory.values.length, 24);
    });
  });
}
