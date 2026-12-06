DSP processors
==============

Standalone signal processors: the engine's ``YSE::DSP`` class library, the
classes behind the patcher's ``~`` objects, as objects your code runs one
block at a time on its own samples. They live in their own library, the
Dart counterpart of the ``YSE::DSP`` namespace, imported with the prefix
``dsp``:

.. code-block:: dart

   import 'package:yse/dsp.dart' as dsp;

   final lowpass = dsp.Lores()
     ..cutoff = 800
     ..resonance = 0.3;
   final block = dsp.DspBlock(128);
   // ... fill block.samples ...
   lowpass.process(block, block); // in place
   lowpass.dispose();

A processor is not an effect: it is not attached to a sound or channel and
the engine never runs it. It needs no engine session (it runs at 48000 Hz
until one opens, and at the session's rate after that) and may be used on
any isolate, for offline rendering, analysis or a processing loop of your
own. For a chainable insert effect see :class:`DspObject`; for a graph see
:class:`Patcher`.

Upstream: :yse-cpp:`DSP classes <api/dsp_classes.html>` and the
:yse-cpp:`C API <api/c_api.html>` (``yse_dsp_processor.h`` and the category
headers).

Core
----

Samples cross in :class:`dsp.DspBlock`\ s: native float arrays you allocate once
and reuse, with a ``Float32List`` view (``samples``) of the same memory.
Every ``process`` call reads its inputs from blocks and writes its outputs
into blocks, copies nothing on the Dart side and returns the number of
samples written. An output may be an input block (in place), and one block
can be passed from processor to processor down a chain. Any length is
accepted; the engine works through it in blocks of 128 samples, so a
setting the engine reads "once per block" is read once per 128 samples.

Most filters have three ways to run: ``process`` (a block at the current
settings), ``processSignal`` (a block whose settings are read per sample
from more blocks, which also update the getters) and ``processSample``
(one sample, for a per-sample loop).

.. include:: _generated/dsp/dsp_processor.rst

.. include:: _generated/dsp/dsp_block.rst

Filters
-------

.. include:: _generated/dsp/one_pole.rst

.. include:: _generated/dsp/lores.rst

.. include:: _generated/dsp/reson.rst

.. include:: _generated/dsp/state_variable_filter.rst

.. include:: _generated/dsp/allpass.rst

.. include:: _generated/dsp/phase_shift.rst

.. include:: _generated/dsp/biquad_cascade.rst

.. include:: _generated/dsp/crossover.rst

.. include:: _generated/dsp/filter_bank.rst

.. include:: _generated/dsp/filter_coefficients.rst

.. include:: _generated/dsp/slide.rst

.. include:: _generated/dsp/ramp_smooth.rst

.. include:: _generated/dsp/slew_limiter.rst

Filter design
-------------

These classes process no samples. They hold a design or an editor's state
and produce coefficient lists for a :class:`dsp.BiquadCascade`: five values per
section, ``a0 a1 a2 b1 b2``, the feedback coefficients subtracted.

.. include:: _generated/dsp/filter_design.rst

.. include:: _generated/dsp/filter_response.rst

.. include:: _generated/dsp/filter_bands.rst

.. include:: _generated/dsp/z_plane.rst

Oscillators and noise
---------------------

Generators have no audio input: ``process`` takes the output block first and
the settings a call reads as numbers (``phasor.process(block, frequency:
440)``); ``processSignal`` and the like read those settings per sample from
more blocks. The phase shapers (:class:`dsp.Kink`, :class:`dsp.TriangleShape`,
:class:`dsp.TrapezoidShape`) read a 0 .. 1 ``phase`` block, a
:class:`dsp.Phasor`'s output, and have a per-sample formula as a static
``value``. The noise generators start from a fixed seed, so a render
repeats; ``seed`` restarts them.

.. include:: _generated/dsp/phasor.rst

.. include:: _generated/dsp/cycle.rst

.. include:: _generated/dsp/bl_saw.rst

.. include:: _generated/dsp/bl_rect.rst

.. include:: _generated/dsp/bl_tri.rst

.. include:: _generated/dsp/pink_noise.rst

.. include:: _generated/dsp/band_limited_random.rst

.. include:: _generated/dsp/click.rst

.. include:: _generated/dsp/pulse_train.rst

.. include:: _generated/dsp/kink.rst

.. include:: _generated/dsp/oscillator_bank.rst

.. include:: _generated/dsp/triangle_shape.rst

.. include:: _generated/dsp/trapezoid_shape.rst

.. include:: _generated/dsp/sample_counter.rst

Envelopes and sequencers
------------------------

Several of these report what the last ``process`` call did (an envelope that
started or finished, a zigzag that reached its end, the events a sequencer
fired): poll them after the call; they cover every sample it wrote. Side
outputs (an ADSR's gate, a line's activity, a zigzag's index) are optional
blocks: pass only the ones you read. Lists cross as Dart lists, copied.

.. include:: _generated/dsp/adsr.rst

.. include:: _generated/dsp/curve_segments.rst

.. include:: _generated/dsp/line_segments.rst

.. include:: _generated/dsp/zigzag.rst

.. include:: _generated/dsp/techno.rst

.. include:: _generated/dsp/event_sequencer.rst

.. include:: _generated/dsp/updown.rst

.. include:: _generated/dsp/shape_envelope.rst

.. include:: _generated/dsp/triggered_ramp.rst

Phasor toolkit and clock followers
----------------------------------

Most of these read a 0 .. 1 ramp, a :class:`dsp.Phasor`'s output, and derive
rhythm from it: faster or slower ramps, subdivisions, swing, triggers at
given phases, step sequences. A :class:`dsp.BeatSpan` turns the one beat a
clock gives per block into a beat for every sample, for
:meth:`dsp.ClockFollower.processSpan` and :meth:`dsp.Phasor.processSpan`.

.. include:: _generated/dsp/phasor_rate.rst

.. include:: _generated/dsp/phasor_subdiv.rst

.. include:: _generated/dsp/phasor_step_div.rst

.. include:: _generated/dsp/phasor_swing.rst

.. include:: _generated/dsp/phasor_twist.rst

.. include:: _generated/dsp/phasor_where.rst

.. include:: _generated/dsp/phasor_what.rst

.. include:: _generated/dsp/step_counter.rst

.. include:: _generated/dsp/step_function.rst

.. include:: _generated/dsp/sample_hold_memory.rst

.. include:: _generated/dsp/signal_stash.rst

.. include:: _generated/dsp/snowfall.rst

.. include:: _generated/dsp/beat_span.rst

.. include:: _generated/dsp/clock_follower.rst

Enums
-----

.. include:: _generated/dsp/frequency_mode.rst

.. include:: _generated/dsp/filter_type.rst

.. include:: _generated/dsp/design_response.rst

.. include:: _generated/dsp/design_topology.rst

.. include:: _generated/dsp/design_units.rst

.. include:: _generated/dsp/band_mode.rst

.. include:: _generated/dsp/adsr_stage.rst

.. include:: _generated/dsp/curve_shape.rst

.. include:: _generated/dsp/zigzag_loop.rst

.. include:: _generated/dsp/zigzag_mode.rst

.. include:: _generated/dsp/ramp_duration_mode.rst

.. include:: _generated/dsp/rate_sync.rst

.. include:: _generated/dsp/subdiv_silent.rst

.. include:: _generated/dsp/subdiv_update.rst

.. include:: _generated/dsp/phasor_what_mode.rst

.. include:: _generated/dsp/step_counter_direction.rst

.. include:: _generated/dsp/step_counter_sync.rst

.. include:: _generated/dsp/step_function_sync.rst

.. include:: _generated/dsp/memory_direction.rst

.. include:: _generated/dsp/sash_mode.rst

.. include:: _generated/dsp/stash_trigger.rst

.. include:: _generated/dsp/stash_mode.rst

.. include:: _generated/dsp/stash_range.rst

.. include:: _generated/dsp/stash_interpolation.rst

.. include:: _generated/dsp/snowfall_boundary.rst

.. include:: _generated/dsp/snowfall_end.rst

.. include:: _generated/dsp/snowfall_start.rst

Design decisions
----------------

libYSE 3.2 exposes about 2150 processor functions over 14 category headers
and some 140 classes. The decisions below were settled with the first two
categories (filters and filter design, dart-yse #113) and hold for the
categories that follow (#120 oscillators, envelopes and the phasor toolkit,
#121 operators and analysis, #122 delay, dynamics and routing, #123 sample
buffers and sampling, #124 streaming, #125 spectral).

1. Layout: a library of its own, imported as a namespace
   The C++ engine keeps its host-facing classes (``sound``, ``channel``,
   ``patcher``, ``synth``, ...) directly in ``YSE::`` and its processor
   classes in ``YSE::DSP``. The Dart package follows that split:
   ``package:yse/yse.dart`` is ``YSE::`` and ``package:yse/dsp.dart`` is
   ``YSE::DSP``. Dart has no namespaces; the counterpart is a library
   imported with a prefix, so the documented form is
   ``import 'package:yse/dsp.dart' as dsp;`` and ``YSE::DSP::onePole``
   reads ``dsp.OnePole``. The API pages are titled that way.

   The processors keep their C++ names, even where the engine library
   already uses one: ``dsp.Scale`` (``YSE::DSP::scale``) next to the music
   ``Scale`` (``YSE::scale``), ``dsp.DelayTap`` next to the basic delay's
   ``DelayTap``. Code that imports both libraries without a prefix still
   compiles; Dart reports an ambiguous name only where it is used, and a
   prefix or a ``hide`` resolves it.

   The engine library does not re-export the processors: some 140 short,
   generic names (``Delta``, ``Round``, ``Phasor``, ``Cycle``, ...) would
   crowd it, and an application that never runs a processor should not see
   them. Under ``lib/src/`` the code is organised per category, as
   CLAUDE.md asks: ``dsp_processor.dart`` holds the base class and the
   block type, and each category header gets one hand-written library
   (``dsp_filters.dart``) plus its generated part
   (``dsp_filters.g.dart``). The enums join the others in ``enums.dart``.

2. Base class and lifetime
   ``abstract base class DspProcessor implements Finalizable``, with an
   idempotent ``dispose()`` and a ``NativeFinalizer`` on
   ``yse_dsp_processor_destroy``, as ``DspObject`` and ``DspBuffer`` do. Each
   concrete class is ``final`` and takes the handle of its own C
   constructor, so a handle never reaches another class's functions; the
   cross-class calls (``FilterResponse.analyseDesign``,
   ``FilterBands.response``) take the typed Dart object. A disposed
   processor throws ``StateError`` rather than passing NULL along. A
   processor is released at once: the engine never holds a processor pointer
   (it is not in the audio graph and no engine thread runs it), so nothing
   can read it after the destroy returns.

3. Block I/O: ``DspBlock``, caller-allocated native memory
   A Dart-heap ``Float32List`` cannot be handed to the C ABI through the
   generated bindings: they are non-leaf calls, and ``TypedData.address``
   only works as a direct argument of a leaf call. Generating ``@Native``
   leaf bindings instead would resolve the library by asset id and so ignore
   ``YSE_DLL_PATH``, loading a second engine. Nothing in the package fitted
   (``DspBuffer`` is an engine object with copy-in / copy-out ``read`` and
   ``write``), so ``DspBlock`` was added: it allocates native floats once
   and exposes them as a ``Float32List`` view, and the memory is owned by
   that view (``asTypedList`` with a native finalizer), so a view you keep
   never outlives its memory and the block needs no ``dispose``. It is
   zero-copy, explicit, and reusable across a chain. Measured on Linux x64
   (Dart 3.13, libYSE 3.2, ``test/dsp_processor_test.dart``):
   a 128-sample ``OnePole.process`` call takes about 470 ns, of which the
   wrapper and the FFI transition are about 18 ns (the same call with
   ``length: 0``) and a property read about 17 ns. Copying 128 samples in
   and out of the Dart heap, what a copying API would add, costs about
   65 ns; a per-sample ``processSample`` loop costs about 3500 ns per 128
   samples.

4. Enums
   Each ``YseDsp*`` enum a processor uses becomes a Dart enum in
   ``enums.dart`` in the existing style: one value per C value (sentinels
   such as ``YSE_DSP_FILTER_TYPE_COUNT`` left out), a ``native`` field
   holding the generated FFI enum, and a ``fromNative`` mapper. They are
   exported from ``package:yse/dsp.dart``.

5. Codegen for the mechanical members
   ``tool/gen_dsp_processors.dart`` reads the pinned category headers and
   emits, per class, a private ``base mixin _<Class>Generated on
   DspProcessor`` into the category's part file. It covers the shapes that
   need no judgement: get/set pairs (properties, or indexed pairs such as
   ``frequency(i)`` / ``setFrequency(i, hz)``), read-only getters, setters
   without a getter and other void calls (methods), ``processSample``,
   block ``process`` calls over host arrays and snprintf-style list getters.
   ``int`` flags become ``bool``, enums the Dart enum, and ``unsigned int``
   arguments are range-checked. Docs come from the header doc comment with
   the C-only sentences ("... for a NULL handle") dropped; a member without
   a usable header doc needs a docs entry in ``tool/dsp_processor_spec.dart``
   and the tool refuses to run without one, as it refuses a name clash. The
   hand-written class mixes the part in and adds the constructor and every
   member with a shape of its own (fixed-size array getters, records for
   multi-output samples, static helpers, calls taking another processor).
   Across all 14 headers about 1200 of the 2126 functions have a generated
   shape (693 in get/set pairs, 261 read-only getters, 131 void calls, 47
   setters without a getter, 82 process calls, 32 list getters); for
   filters and filter design it generates 194 of 242 functions (124 of 146
   and 70 of 96). Hand-writing that many one-liners invites crossed wires
   (a ``set_up`` bound to ``get_down`` round-trips in a test and is still
   wrong), and the generator keeps names, checks and docs uniform across
   the six category issues to come. ``--check`` and
   ``test/gen_dsp_processors_test.dart`` fail when the generated files drift
   from the pinned headers, and a coverage test fails until every function
   of a wrapped header is wrapped or listed as deliberately unwrapped.

   The generator categories (#120: oscillators, envelopes, the phasor
   toolkit) added the shapes generators need: block calls that take some
   settings as numbers (``process(output, frequency: 440)``, the output
   block positional and first when there is no ``in`` input), optional
   per-sample inputs, list setters (``setPattern(List<double>)``, copied),
   ``is_X`` flags, 64-bit counts, scalar calls with a result, and
   ``processSample`` calls with several inputs. Header docs are read in Dart
   terms: a C enum value becomes a reference to its Dart value, a flag's
   "(0 / 1)" goes, and a bare trailing default ("Off.", "0.5.") reads
   "... by default". The generator covers 120 of 141 oscillator functions,
   166 of 192 envelope functions and 175 of 203 toolkit functions; the rest
   are constructors, records for multi-output samples, multi-list setters,
   text events and clock bytes. ``YseDspSampleBuffer`` is not wrapped yet,
   so ``yse_dsp_cycle_set_buffer`` waits for the sample buffers (#123).

6. Threading: processors are exempt from the ``System.init()`` isolate rule
   A processor touches none of the engine's per-isolate command queues:
   its calls run on the calling thread, allocate nothing, take no lock and
   leave ``yse_last_error`` alone (the constructors set it, thread-locally,
   only on failure). So a processor may be created and used on any isolate,
   including one that never called ``System.init()``, for example a worker
   isolate for offline analysis. The engine's own rule is one thread per
   handle at a time; Dart gives that by construction, as a processor (a
   ``Finalizable``) cannot be sent to another isolate and an isolate runs
   one call at a time. The sample rate it follows is the process-wide live
   engine rate. ``test/dsp_processor_test.dart`` runs processors on worker
   isolates, alone and four at once, and checks that a processor cannot be
   sent. The proposed exception to CLAUDE.md's threading boundary:

     **Exception:** standalone DSP processors (``package:yse/dsp.dart``,
     the ``DspProcessor`` subclasses and ``DspBlock``) may be created and
     used on any isolate, including one that never called
     ``System.init()``. Each stays on the isolate that created it (it cannot
     be sent), and must not be called from the audio callback thread
     through a native callback.
