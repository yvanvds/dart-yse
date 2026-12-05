DSP processors
==============

Standalone signal processors: the engine's ``YSE::DSP`` class library, the
classes behind the patcher's ``~`` objects, as objects your code runs one
block at a time on its own samples. They live in their own library:

.. code-block:: dart

   import 'package:yse/dsp.dart';

   final lowpass = Lores()
     ..cutoff = 800
     ..resonance = 0.3;
   final block = DspBlock(128);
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

Samples cross in :class:`DspBlock`\ s: native float arrays you allocate once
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

.. include:: _generated/dsp_processor.rst

.. include:: _generated/dsp_block.rst

Filters
-------

.. include:: _generated/one_pole.rst

.. include:: _generated/lores.rst

.. include:: _generated/reson.rst

.. include:: _generated/state_variable_filter.rst

.. include:: _generated/allpass.rst

.. include:: _generated/phase_shift.rst

.. include:: _generated/biquad_cascade.rst

.. include:: _generated/crossover.rst

.. include:: _generated/filter_bank.rst

.. include:: _generated/filter_coefficients.rst

.. include:: _generated/slide.rst

.. include:: _generated/ramp_smooth.rst

.. include:: _generated/slew_limiter.rst

Filter design
-------------

These classes process no samples. They hold a design or an editor's state
and produce coefficient lists for a :class:`BiquadCascade`: five values per
section, ``a0 a1 a2 b1 b2``, the feedback coefficients subtracted.

.. include:: _generated/filter_design.rst

.. include:: _generated/filter_response.rst

.. include:: _generated/filter_bands.rst

.. include:: _generated/z_plane.rst

Enums
-----

.. include:: _generated/frequency_mode.rst

.. include:: _generated/filter_type.rst

.. include:: _generated/design_response.rst

.. include:: _generated/design_topology.rst

.. include:: _generated/design_units.rst

.. include:: _generated/band_mode.rst

Design decisions
----------------

libYSE 3.2 exposes about 2150 processor functions over 14 category headers
and some 140 classes. The decisions below were settled with the first two
categories (filters and filter design, dart-yse #113) and hold for the
categories that follow (#120 oscillators, envelopes and the phasor toolkit,
#121 operators and analysis, #122 delay, dynamics and routing, #123 sample
buffers and sampling, #124 streaming, #125 spectral).

1. Layout: a library of its own
   ``package:yse/dsp.dart`` exports the processors; ``package:yse/yse.dart``
   does not. 140 classes with short, generic names (``Scale``, ``Delta``,
   ``Round``, ``Phasor``, ``Cycle``, ...) would crowd the engine surface and
   collide with it (``Scale`` and ``DelayTap`` already exist there), and an
   application that never runs a processor should not see them. Under
   ``lib/src/`` the code is organised per category, as CLAUDE.md asks:
   ``dsp_processor.dart`` holds the base class and the block type, and each
   category header gets one hand-written library (``dsp_filters.dart``)
   plus its generated part (``dsp_filters.g.dart``). The enums join the
   others in ``enums.dart``. The two public libraries share no names, so
   they can be imported side by side without a prefix; a test enforces
   that, so a later class whose natural name is taken on the engine side
   gets a distinct one.

2. Base class and lifetime
   ``abstract base class DspProcessor implements Finalizable``, with an
   idempotent ``dispose()`` and a ``NativeFinalizer`` on
   ``yse_dsp_processor_destroy``, as ``DspObject`` and ``DspBuffer`` do. Each
   concrete class is ``final`` and takes the handle of its own C
   constructor, so a handle never reaches another class's functions; the
   cross-class calls (``FilterResponse.analyseDesign``,
   ``FilterBands.response``) take the typed Dart object. A disposed
   processor throws ``StateError`` rather than passing NULL along. Unlike a
   sound's source (#130, ``EngineSettle``), a processor is released at once:
   the engine never holds a processor pointer (it is not in the audio graph
   and no engine thread runs it), so nothing can read it after the destroy
   returns and there is no settle window to wait out.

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
   (Dart 3.13, the pinned v3.2.0 engine, ``test/dsp_processor_test.dart``):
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
