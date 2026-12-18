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

Two runnable programs show the page in use, neither needing an audio
device: ``example/demo21_dsp_processors.dart`` renders a filtered,
enveloped oscillator block by block and writes it to a WAV file, and
``example/demo22_shared_buffer.dart`` fills a `sample buffer
<Sample buffers_>`_ from Dart that a patch plays, and reads back what the
patch recorded.

.. contents:: On this page
   :local:
   :depth: 1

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

A minimal render loop, a band-limited sawtooth through a resonant lowpass
into a ``Float32List``:

.. code-block:: dart

   final saw = dsp.BlSaw();
   final filter = dsp.Lores()..cutoff = 1200;
   final block = dsp.DspBlock(128); // allocate once, reuse every call
   final out = Float32List(48000);
   for (var start = 0; start < out.length; start += 128) {
     saw.process(block, frequency: 110);
     filter.process(block, block); // in place
     out.setAll(start, block.samples);
   }

**Threading.** A processor is not part of the engine's audio graph, so the
``System.init()`` isolate rule does not apply to it:

- It needs no engine session, and may be created and used on any isolate,
  including a worker isolate that never called ``System.init()``. Long
  offline work (a ``TimeStretch`` render, the analysis of a whole file)
  belongs on one.
- It stays on the isolate that made it: a processor is ``Finalizable`` and
  cannot be sent to another isolate. Two isolates
  wanting the same samples share a named :class:`dsp.SampleBuffer` instead.
- Its calls run synchronously on the calling thread and return when the
  block is done; none waits for the audio thread. The exceptions are the
  streaming file tasks, which run on the engine's background file thread
  and complete a ``Future`` (see `Streaming`_), and the
  :class:`dsp.Stft` frame callback, which runs inside ``process``, on the
  calling isolate (see `Spectral`_).
- It runs at the engine's live sample rate: 48000 Hz until a session opens,
  the session's rate while one is open.

Design decision 6 at the end of this page has the reasoning.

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

Operators
---------

Arithmetic the other way round, bit manipulation, comparison, rounding,
folding, mapping, trigonometry and unit conversion. A binary operator takes
its right operand in ``process`` as a number (``minimum.process(block, out,
right: 0.5)``) and in ``processSignal`` as a block, one value per sample.
The stateless ones have a static ``value`` that computes one sample without
a processor, every setting an argument (``dsp.Round.value(0.7, 0.5)``,
``dsp.AmpToDb.value(0.5)``); the two converters with two outputs give a
record (``dsp.CartToPolar.value(3, 4).magnitude``) and take both block
outputs as optional. :class:`dsp.Scale` is ``YSE::DSP::scale``, a mapping,
not the music scale.

.. include:: _generated/dsp/accumulator.rst

.. include:: _generated/dsp/reverse_subtract.rst

.. include:: _generated/dsp/reverse_divide.rst

.. include:: _generated/dsp/modulo.rst

.. include:: _generated/dsp/bitwise.rst

.. include:: _generated/dsp/bitnot.rst

.. include:: _generated/dsp/bitshift.rst

.. include:: _generated/dsp/bitsafe.rst

.. include:: _generated/dsp/compare.rst

.. include:: _generated/dsp/minimum.rst

.. include:: _generated/dsp/maximum.rst

.. include:: _generated/dsp/degrade.rst

.. include:: _generated/dsp/delta.rst

.. include:: _generated/dsp/downsample.rst

.. include:: _generated/dsp/fold.rst

.. include:: _generated/dsp/overdrive.rst

.. include:: _generated/dsp/cart_to_polar.rst

.. include:: _generated/dsp/polar_to_cart.rst

.. include:: _generated/dsp/phase_wrap.rst

.. include:: _generated/dsp/round.rst

.. include:: _generated/dsp/trunc.rst

.. include:: _generated/dsp/scale.rst

.. include:: _generated/dsp/trig.rst

.. include:: _generated/dsp/arc_tangent2.rst

.. include:: _generated/dsp/amp_to_db.rst

.. include:: _generated/dsp/db_to_amp.rst

.. include:: _generated/dsp/ms_to_samples.rst

.. include:: _generated/dsp/samples_to_ms.rst

Analysis and meters
-------------------

Analysers take samples in and write none, or few: their ``process`` returns
the number of samples taken, and what they found is read after the call.
Counts (an edge detector's ``rises``, a pitch tracker's ``analyses``, a
meter's ``reports``) cover every sample of the last ``process`` call, which
may span many 128-sample blocks. Where an analyser also reports *where* it
found something, pass a :class:`dsp.DspReports`: native memory allocated
once, like a block, that the call fills with sample positions (and for a
spike detector or a peak tracker a value with each) up to its capacity.
Its ``count`` says how many there were in all, so ``truncated`` tells you
when the capacity was too small:

.. code-block:: dart

   final edges = dsp.EdgeDetector();
   final rises = dsp.DspReports(64);
   edges.process(block, rises: rises);
   for (final position in rises.positions) {
     // a rise at sample `position` of block
   }
   if (rises.truncated) {
     // more than 64 rises: rises.count of them
   }

The four display analysers publish what a host draws: :class:`dsp.LevelMeter`
a reading, :class:`dsp.ScopeCapture` traces, :class:`dsp.SpectrumAnalyzer`
frames and :class:`dsp.PlotData` plots. Their reader calls (``read``,
``acquire``, ``held``) copy the newest published frame into the value
classes a patcher's display objects read into (:class:`ScopeTrace`,
:class:`SpectrumFrame`, :class:`PlotFrame`, see the patcher's GUI state),
which ``package:yse/dsp.dart`` exports too.

.. include:: _generated/dsp/direction.rst

.. include:: _generated/dsp/edge_detector.rst

.. include:: _generated/dsp/schmitt_trigger.rst

.. include:: _generated/dsp/spike_detector.rst

.. include:: _generated/dsp/zero_crossing.rst

.. include:: _generated/dsp/peak_tracker.rst

.. include:: _generated/dsp/moving_average.rst

.. include:: _generated/dsp/min_max.rst

.. include:: _generated/dsp/loudness_meter.rst

.. include:: _generated/dsp/pitch_tracker.rst

.. include:: _generated/dsp/sample_capture.rst

.. include:: _generated/dsp/level_meter.rst

.. include:: _generated/dsp/scope_capture.rst

.. include:: _generated/dsp/spectrum_analyzer.rst

.. include:: _generated/dsp/plot_data.rst

.. include:: _generated/dsp/dsp_reports.rst

.. include:: _generated/dsp/level_reading.rst

.. include:: _generated/dsp/scope_trace.rst

.. include:: _generated/dsp/spectrum_frame.rst

.. include:: _generated/dsp/plot_frame.rst

.. include:: _generated/dsp/plot_subplot.rst

.. include:: _generated/dsp/plot_axis.rst

Delays and shifters
-------------------

A :class:`dsp.Comb` and a :class:`dsp.SampleDelay` delay their own input; a
:class:`dsp.DelayLine` is written once and read by any number of
:class:`dsp.DelayTap`\ s, each at its own delay. Lines and taps work one
block of at most 128 samples at a time, so that a tap reads the same
samples before or after the block's write and feedback through a line is
legal:

.. code-block:: dart

   final line = dsp.DelayLine(maximumDelay: 500);
   final tap = dsp.DelayTap();
   final input = dsp.DspBlock(128);
   final echo = dsp.DspBlock(128);
   // per block:
   line.beginBlock();
   tap.process(line, echo, delay: 250); // ms; before or after the write
   line.write(input);

:class:`dsp.PitchShifter` shifts the pitch and keeps the duration (granular
for low latency, a phase vocoder for quality); :class:`dsp.Retune` detects
the pitch and corrects it toward a :class:`dsp.Tuning`, a processor of its
own that processes no samples and is copied in; :class:`dsp.FrequencyShifter`
moves every frequency by the same number of Hz. Each delay's memory is
allocated by its constructor; no setter allocates.

.. include:: _generated/dsp/comb.rst

.. include:: _generated/dsp/delay_line.rst

.. include:: _generated/dsp/delay_tap.rst

.. include:: _generated/dsp/sample_delay.rst

.. include:: _generated/dsp/pitch_shifter.rst

.. include:: _generated/dsp/tuning.rst

.. include:: _generated/dsp/retune.rst

.. include:: _generated/dsp/frequency_shifter.rst

Dynamics
--------

The single-band compressor is the chainable :class:`Compressor` effect of
``package:yse/yse.dart``; the processors here are a lookahead limiter, a
multiband compressor, a mixer fader and a normalizer. The limiter and the
multiband compressor take several channels at once and link them (one gain
for all, so the balance does not move): a list of blocks in, one per
channel, and a list out, where a null input reads as silence and a null
output is not written:

.. code-block:: dart

   final limiter = dsp.Limiter(channels: 2)..threshold = -1;
   final left = dsp.DspBlock(128);
   final right = dsp.DspBlock(128);
   // ... fill left.samples and right.samples ...
   limiter.processChannels([left, right], [left, right]); // in place

.. include:: _generated/dsp/limiter.rst

.. include:: _generated/dsp/multiband_compressor.rst

.. include:: _generated/dsp/gain_fader.rst

.. include:: _generated/dsp/normalize.rst

Routing
-------

A :class:`dsp.SignalSelector` picks one of several inputs or sends one input
to one of several outputs, its channels counted from 1 (0 is closed); a
:class:`dsp.MixMatrix` sums every input into every output at the gain of
their crosspoint, counted from 0, ramping each change. Both take lists of
blocks, as the dynamics do. A :class:`dsp.VoiceAllocator` processes no
samples: it allocates notes to a pool of voices, the policy of a patcher's
``.poly`` and ``~poly``. The engine's named signal buses are not wrapped:
they are the transport of a patcher's ``~send`` / ``~receive``, on the
patcher's own block clock.

.. include:: _generated/dsp/signal_selector.rst

.. include:: _generated/dsp/mix_matrix.rst

.. include:: _generated/dsp/voice_allocator.rst

Sample buffers
--------------

A :class:`dsp.SampleBuffer` is the memory behind a patch's ``~buffer name``:
samples in one or more channels that the host, every patch and the sampling
processors share. ``SampleBuffer.named`` reaches the same flat namespace as
a patch's ``~buffer``, ``~play``, ``~groove`` and ``~record``, so a Dart
host can load a file a patch plays, or read back what a patch recorded:

.. code-block:: dart

   import 'package:yse/dsp.dart' as dsp;

   final drums = dsp.SampleBuffer.named('drums')..replace('drums.wav');
   // [~play drums] and [~groove drums] in any patch now play it.

   final take = dsp.SampleBuffer.named('take')
     ..setContents(channels: 1, frames: 48000);
   // ... a patch's [~record take] runs ...
   final samples = take.copyOut(0);

**A handle is a share, not the buffer.** A buffer is reference counted: it
lives while anything holds a share of it, a :class:`dsp.SampleBuffer`
handle, a processor bound to it (``setBuffer``), a
:class:`dsp.SampleReader` or :class:`dsp.SampleWriter`, a
:class:`dsp.SampleSet` or a patch. ``SampleBuffer.named``, ``find``,
``findById`` and ``share`` each return a new handle; ``dispose`` (or the
garbage collector, for a handle never disposed) drops exactly that one
share. Disposing the host's handle never frees samples a patch or a
processor still reads: a ``~play drums`` goes on playing. A name is free
again once its last share is gone.

A change (a file load, a resize, an edit) builds new storage and publishes
it at once; a reader in the middle of a block finishes it on the old
storage, so a change is heard from the next block and never half. The calls
that change a buffer, read or write a file, copy samples or compute peaks
may allocate, lock or touch the disk, so keep them off a real-time loop;
the shape getters never wait. A :class:`dsp.SampleReader` or
:class:`dsp.SampleWriter` reads or writes a buffer on a processing loop,
allocating nothing.

**When to redraw.** A host that draws a buffer compares two counters with
what they were at its last drawing. ``version`` counts changes of the buffer
(a load, a resize, an edit); ``writes`` counts writes into its samples in
place, by a :class:`dsp.SampleWriter` or a patch's ``~record`` or ``~poke``.
Read both before the samples, so a write made meanwhile shows next time:

.. code-block:: dart

   final version = take.version, writes = take.writes;
   if (version != drawnVersion || writes != drawnWrites) {
     draw(take.copyOut(0));
     drawnVersion = version;
     drawnWrites = writes;
   }

``read``, ``replace`` and ``write`` take the path as given, relative to the
process's working directory: standalone buffer files are not routed
through the patcher's path resolver, so the host resolves a path itself.
Since libYSE 3.2 a patch's own ``~buffer`` writes are confined to its
working directory unless the host installs a :py:attr:`Patcher.pathResolver`.

:class:`DspBuffer` (with ``Sound.fromBuffer``) is a different engine
buffer: single-channel, what a sound plays. The two share no memory and
there is no native copy between them; copy through a ``Float32List``,
``sampleBuffer.copyIn(0, dspBuffer.read())`` one way and
``dspBuffer.write(sampleBuffer.copyOut(0))`` the other.

.. include:: _generated/dsp/sample_buffer.rst

.. include:: _generated/dsp/sample_buffer_info.rst

.. include:: _generated/dsp/sample_instrument.rst

.. include:: _generated/dsp/sample_loop.rst

.. include:: _generated/dsp/sample_set.rst

.. include:: _generated/dsp/sample_reader.rst

.. include:: _generated/dsp/sample_writer.rst

.. include:: _generated/dsp/sample_shape.rst

Sampling
--------

The processors behind the patcher's sampling objects. A class that reads or
writes a buffer block after block (the players, the recorder, the lookups,
the wave reader, the FIR filter, the index reader and writer, and
:class:`dsp.Cycle`) binds it with ``setBuffer``: the processor takes a share
of its own, so it goes on with the buffer after every handle on it is
disposed, and an unbound one reads silence. A call that touches a buffer
once (:class:`dsp.SampleAccess`, ``Stutter.copyTo``,
``WaveformView.mouse``, ``PlotData.processBuffer``) takes a sample reader or
writer for that call. Players and readers with several channels write a list
of blocks, as the dynamics do:

.. code-block:: dart

   final kick = dsp.SampleBuffer.named('kick')..replace('kick.wav');
   final player = dsp.BufferPlayer(channels: 2)..setBuffer(kick);
   final left = dsp.DspBlock(128);
   final right = dsp.DspBlock(128);
   player.start();
   player.process([left, right]);

:class:`dsp.TimeStretch` stretches and pitch-shifts whole buffers offline;
its ``render`` and ``process`` run as long as the audio is long, so call
them on a worker isolate. :class:`dsp.WaveformView` keeps the state of a
waveform display (the part shown, the selection, the mouse) and reports
what each call changed; the host draws.

.. include:: _generated/dsp/buffer_player.rst

.. include:: _generated/dsp/groove_player.rst

.. include:: _generated/dsp/buffer_recorder.rst

.. include:: _generated/dsp/sample_access.rst

.. include:: _generated/dsp/sample_index_reader.rst

.. include:: _generated/dsp/sample_index_writer.rst

.. include:: _generated/dsp/table_lookup.rst

.. include:: _generated/dsp/transfer_lookup.rst

.. include:: _generated/dsp/wave_reader.rst

.. include:: _generated/dsp/fir_filter.rst

.. include:: _generated/dsp/stutter.rst

.. include:: _generated/dsp/time_stretch.rst

.. include:: _generated/dsp/stretch_marker.rst

.. include:: _generated/dsp/waveform_view.rst

.. include:: _generated/dsp/waveform_event.rst

Streaming
---------

The processors that stream sound files from disk, record to disk and play
an SFZ instrument: the engines of a patch's ``~sfplay``, ``~sflist``,
``~playlist``, ``~sfrecord`` and ``~sfizz``. A
:class:`dsp.FileStreamPlayer` plays an open file (cue 1) and the numbered
cues of a :class:`dsp.FileStreamCues` table, which a named table shares
with the host and other players; a :class:`dsp.FilePlaylist` plays a list
of clips one at a time; a :class:`dsp.FileRecorder` writes its inputs to a
file through a ring a background thread drains; a :class:`dsp.SfzSampler`
plays an ``.sfz`` file or an :class:`dsp.SfzInstrument`.

**Two sides.** Each class has a control side, which opens files and
allocates, and an audio side, which plays and never waits: the transport,
the settings, ``process`` and the getters of what the last call did. The
engine lets the two run on two threads at once; a Dart processor stays on
its isolate, so both run there, on one thread, which is allowed. The
class pages say which member is which side. Getters documented as taking
the control lock may wait while a task of the same processor runs.

**File tasks.** The control calls that open a file (``open``, ``preload``,
``sync``, ``append``, ``load``, ...) do not run on the calling thread:
each takes one of the processor's four task slots and the engine's
background file thread makes the call, one task at a time in the order
they were submitted. In Dart each returns a ``Future`` that completes when
the task is done (with its result, such as a clip number) and fails with a
:class:`YseException` when it fails. A call the engine refuses outright,
because every slot is taken, throws at once (``droppedTasks`` counts
those):

.. code-block:: dart

   final player = dsp.FileStreamPlayer(channels: 2);
   await player.open('loop.wav'); // cue 1 exists once this completes
   await player.preload(2, file: 'hit.wav', endMs: 250);
   player.play(1);
   player.process([left, right]); // block after block

Order is the host's to keep: a transport call that needs what a task opens
waits for its ``Future``. A finished task holds its slot until it is
polled once, so the wrapper polls a processor's outstanding tasks on a
short periodic timer while there are any, drains every slot and stops the
timer when the last one reports; the timer also keeps the processor
reachable meanwhile. ``detach: true`` submits a task nobody waits for: the
``Future`` completes once the task is submitted, its slot frees itself and
only ``failedTasks`` counts a failure. ``dispose`` waits for the task that
runs and fails the ones that wait; a ``Future`` that had not reported
fails with a :class:`YseException`. The background thread runs without an
engine session too, but not while the engine is shut down: between
``System.close`` and the next ``System.init`` a task fails at once.

Paths are taken as given, relative to the working directory, as for a
:class:`dsp.SampleBuffer`: they are not routed through the patcher's path
resolver, and the patch-side write confinement of libYSE 3.2 does not
apply to a host's :class:`dsp.FileRecorder`.

.. include:: _generated/dsp/file_stream_player.rst

.. include:: _generated/dsp/file_stream_cues.rst

.. include:: _generated/dsp/stream_cue.rst

.. include:: _generated/dsp/file_playlist.rst

.. include:: _generated/dsp/playlist_clip.rst

.. include:: _generated/dsp/file_recorder.rst

.. include:: _generated/dsp/sfz_sampler.rst

.. include:: _generated/dsp/sfz_instrument.rst

Spectral
--------

The frequency-domain classes behind a patch's ``~fft``, ``~ifft``,
``~pfft``, ``~vectral``, ``~framedelta``, ``~frameaccum``,
``~frameaverage``, ``~framesmooth``, ``~frame``, ``~framesnap``, ``~gizmo``
and ``~fbinshift``. A :class:`dsp.StreamingFft` and a
:class:`dsp.StreamingInverseFft` transform a stream frame by frame and put
the bins out as a stream, one per sample. An :class:`dsp.Stft` cuts a
stream into overlapping windowed frames and hands each frame's spectrum to
a Dart callback that may change its bins in place, then transforms it back:

.. code-block:: dart

   final stft = dsp.Stft(size: 2048, overlap: 4);
   final shift = dsp.SpectralPitchShift(ratio: 2); // an octave up
   stft.process(input, output, onFrame: shift.processInPlace);

   // Or edit the bins yourself: a spectral gate.
   stft.process(input, output, onFrame: (frame) {
     final re = frame.real!.samples, im = frame.imaginary!.samples;
     for (var i = 0; i < frame.count; i++) {
       if (re[i] * re[i] + im[i] * im[i] < 1) re[i] = im[i] = 0;
     }
   });

**The frame callback.** The engine calls the callback synchronously, on
the calling thread, inside ``process``, once for every frame that
completes in the call. That thread is the processor's isolate, so the
callback is an ordinary Dart closure run before ``process`` returns. Its
:class:`dsp.StftFrame` and the blocks ``frame.real`` and
``frame.imaginary`` (``Float32List`` views in their ``samples``) are
over the engine's own spectrum and are valid only during the callback: do
not keep them. The callback gets the same frame object and the same two
blocks every frame, so the bridge allocates nothing per frame. It must not
call ``process`` or ``dispose`` on its own transform (both throw
``StateError``). When it throws, the rest of the call's frames pass on
unchanged and the error is rethrown after the engine returns.

**Frames of your own.** The frame classes (:class:`dsp.FrameDelta`,
:class:`dsp.FrameAccumulate`, :class:`dsp.FrameAverage`,
:class:`dsp.FrameSmooth`, :class:`dsp.FrameSource`,
:class:`dsp.FrameSnapshot`) and the shifters
(:class:`dsp.SpectralPitchShift`, :class:`dsp.SpectralFreqShift`) take
frames as runs of bins described by an :class:`dsp.StftFrame`: a
callback's frame, or one you make (its native memory allocated once, its
fields changed between calls). Their block ``process`` calls take samples
instead and treat each 128-sample block as a whole frame, unless a
``frameSize`` is set. A frame loop of your own runs an
:class:`dsp.StftAnalysis` and an :class:`dsp.StftSynthesis` on a
:class:`dsp.FrameClock`; the engine's ``stft::analysis()`` and
``synthesis()`` accessors, which reach into an ``Stft``'s halves, are not
mirrored.

.. include:: _generated/dsp/streaming_transform.rst

.. include:: _generated/dsp/streaming_fft.rst

.. include:: _generated/dsp/streaming_inverse_fft.rst

.. include:: _generated/dsp/stft.rst

.. include:: _generated/dsp/stft_frame.rst

.. include:: _generated/dsp/stft_analysis.rst

.. include:: _generated/dsp/stft_synthesis.rst

.. include:: _generated/dsp/frame_clock.rst

.. include:: _generated/dsp/vectral.rst

.. include:: _generated/dsp/frame_delta.rst

.. include:: _generated/dsp/frame_accumulate.rst

.. include:: _generated/dsp/frame_average.rst

.. include:: _generated/dsp/frame_smooth.rst

.. include:: _generated/dsp/frame_source.rst

.. include:: _generated/dsp/frame_snapshot.rst

.. include:: _generated/dsp/spectral_pitch_shift.rst

.. include:: _generated/dsp/spectral_freq_shift.rst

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

.. include:: _generated/dsp/bitwise_op.rst

.. include:: _generated/dsp/bit_mode.rst

.. include:: _generated/dsp/compare_op.rst

.. include:: _generated/dsp/fold_mode.rst

.. include:: _generated/dsp/scale_mode.rst

.. include:: _generated/dsp/trig_function.rst

.. include:: _generated/dsp/average_mode.rst

.. include:: _generated/dsp/capture_mode.rst

.. include:: _generated/dsp/level_detector.rst

.. include:: _generated/dsp/level_ballistics.rst

.. include:: _generated/dsp/scope_trigger.rst

.. include:: _generated/dsp/scope_mode.rst

.. include:: _generated/dsp/spectrum_mode.rst

.. include:: _generated/dsp/plot_scale.rst

.. include:: _generated/dsp/plot_filter.rst

.. include:: _generated/dsp/pitch_quality.rst

.. include:: _generated/dsp/limiter_mode.rst

.. include:: _generated/dsp/compressor_detector.rst

.. include:: _generated/dsp/mix_exclusive.rst

.. include:: _generated/dsp/sample_window.rst

.. include:: _generated/dsp/sample_file.rst

.. include:: _generated/dsp/groove_loop.rst

.. include:: _generated/dsp/table_interp.rst

.. include:: _generated/dsp/table_extend.rst

.. include:: _generated/dsp/table_mode.rst

.. include:: _generated/dsp/table_trigger.rst

.. include:: _generated/dsp/wave_interp.rst

.. include:: _generated/dsp/stretch_quality.rst

.. include:: _generated/dsp/stretch_mode.rst

.. include:: _generated/dsp/stretch_marker_error.rst

.. include:: _generated/dsp/waveform_mode.rst

.. include:: _generated/dsp/waveform_output.rst

.. include:: _generated/dsp/waveform_snap.rst

.. include:: _generated/dsp/waveform_unit.rst

.. include:: _generated/dsp/waveform_mouse.rst

.. include:: _generated/dsp/playlist_setting.rst

.. include:: _generated/dsp/recorder_file_type.rst

.. include:: _generated/dsp/recorder_sample_type.rst

.. include:: _generated/dsp/recorder_dither.rst

.. include:: _generated/dsp/recorder_quantize.rst

.. include:: _generated/dsp/stft_window.rst

.. include:: _generated/dsp/vectral_mode.rst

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
   text events and clock bytes. ``yse_dsp_cycle_set_buffer`` waited for the
   sample buffers (#123) and is now ``Cycle.setBuffer``.

   The operators and analysers (#121) added three more: block calls that
   take samples in and write none (an analyser's ``process``, returning the
   samples taken), ``processSample`` calls that return a flag, a code or
   nothing instead of a sample, and an ``is_X`` flag with a ``set_X`` setter
   as one property (``peakTracker.isSigned``). A ``plot`` or ``channel``
   leading a call's parameters is positional, like an ``index``. The
   generator covers 110 of 165 operator functions and 194 of 236 analysis
   functions; the rest are constructors, the static ``value`` formulas, the
   calls that report positions (:class:`dsp.DspReports`), the readers and a
   few properties. ``yse_dsp_plot_data_process_buffer`` takes a sample
   reader and arrived with the sample buffers (#123) as
   ``PlotData.processBuffer``.

   The delays, dynamics and routing (#122) added no shape: the generator
   covers 114 of 132 delay functions, 67 of 82 dynamics functions and 34 of
   50 routing functions. The rest are constructors, the static helpers
   (``PitchShifter.centsToRatio``, ``GainFader.gainOf``, ...), the calls
   that take another processor (a tap's line, a retune's tuning) or a music
   ``Scale``, the per-sample calls with two outputs, the voice allocator's
   flag lists and the calls over several channels. Those take a list of
   blocks in and a list out, N inputs to M outputs; each processor
   allocates the native arrays of block addresses once and refills them on
   every call, so a call allocates nothing (the arrays grow only when a call
   passes more blocks than any before it).

   The sample buffers and the sampling processors (#123) added four
   shapes: ``set_buffer``, which binds a sample buffer
   (``setBuffer(SampleBuffer? buffer)``, null unbinding; the processor
   takes its own share, so the Dart side keeps nothing), setters that
   return a status and throw on failure (the players' channel counts,
   which allocate), ``has_X`` flags read like ``is_X``, and handle types
   of a header that are not processors (``YseDspSampleBuffer``,
   ``YseDspSampleSet``), whose functions are all hand-written. The
   generator covers 7 of 75 sample buffer functions and 218 of 268
   sampling functions; the rest are the buffer and set handles,
   constructors, the calls over several channels, the calls that take a
   sample reader or writer, the waveform view's calls that report an event,
   and the time stretch's markers and renders with their progress
   callback.

   The streaming processors (#124) added no shape: the generator covers
   122 of 180 streaming functions. The rest are the cue table handle
   (:class:`dsp.FileStreamCues`, a share like a sample buffer), the
   constructors, the file tasks and their four counters, the calls over
   several channels, the list getters of structs and the Scala helpers.
   A file task takes an ``unsigned int*`` for its id, so none fits a
   generated shape, and each returns a ``Future`` (decision 6).

   The spectral classes (#125) added no shape: the generator covers 120
   of 160 spectral functions. The rest are the constructors, the static
   helpers (``fitSize``, the window shapes), the calls that take a
   ``YseDspStftFrame`` (each frame class's ``processFrame``, the
   shifters' ``processInPlace``), the calls over a bin range or a block of
   any length (``StftAnalysis.write`` and ``spectrum``,
   ``StftSynthesis.setBins`` and ``read``), ``FrameSource.setValues`` and
   ``copy``, and ``Stft.process`` with its frame callback. The frame is a
   Dart class over a native ``YseDspStftFrame`` (:class:`dsp.StftFrame`),
   allocated once by a frame of your own and repointed, not reallocated,
   for each frame of a callback. ``streamingTransform``'s calls take either
   transform's handle; they are generated once, under ``streaming_fft``,
   and mixed into the abstract :class:`dsp.StreamingTransform` both
   transforms extend.

   A :class:`dsp.SampleBuffer` is a ``Finalizable`` share, not an owner:
   ``dispose`` and the ``NativeFinalizer`` on
   ``yse_dsp_sample_buffer_destroy`` each drop exactly the one share the
   handle holds, and the engine frees the samples with the last share, so
   no Dart call can free samples a patch or a processor still reads. A
   processor's ``setBuffer`` takes a share of its own, so a bound processor
   needs no Dart-side reference to the buffer. The sample buffers and
   :class:`DspBuffer` stay separate types with no native copy between
   them: a ``Float32List`` is the copy path (``copyOut`` then
   ``DspBuffer.write``, ``DspBuffer.read`` then ``copyIn``).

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

   The four display analysers (#121: level meter, scope capture, spectrum
   analyser, plot data) let the engine read a published frame on one other
   thread while the analysing thread goes on. A Dart processor never leaves
   its isolate, so both sides run there: the reader calls (``read``,
   ``acquire``, ``held``) are documented as the reader side, copy the newest
   published frame into new Dart value objects, and never wait for or
   disturb the analysis, so a UI isolate can analyse and draw one processor
   between frames. The engine's lock-free hand-over between threads is not
   used across isolates.

   The streaming processors (#124) have a control side and an audio side
   that the engine lets run on two threads at once; in Dart both run on
   the processor's isolate. Their file tasks run on the engine's background
   file thread and report through a lock-free poll. A task call returns a
   ``Future`` and the processor polls its outstanding tasks from a
   ``Timer.periodic`` (2 ms) on its own isolate while it has any, never in
   a busy loop, so every slot is drained; the engine's update tick was not
   used, as a processor needs no session and may run on an isolate that
   never calls ``System.update``.

   The STFT frame callback (#125) is a ``NativeCallable.isolateLocal``,
   not a ``listener``. ``yse_dsp_stft_process`` calls it synchronously, on
   the calling thread, inside the call, and the callback changes the bins
   in place through pointers valid only during that call. The calling
   thread is the processor's isolate, so an isolate-local callable runs the
   Dart closure right there and its changes reach the output; a listener
   would post each frame to the event loop after the call had returned and
   the pointers were gone. The isolate rule above is what makes this safe:
   the native side never calls back from another thread. Each
   :class:`dsp.Stft` makes its callable the first time a callback is
   passed and keeps it (``keepIsolateAlive`` off) until ``dispose``, or
   until a ``Finalizer`` closes it once a transform that was never
   disposed is collected; the callable holds no reference to the
   transform. Measured on Linux x64 (Dart 3.13, libYSE 3.2.1,
   ``test/dsp_spectral_test.dart``), a 512-sample, 4-times-overlapped
   transform takes about 5 us per 128-sample block (one frame) with no
   callback, and an empty Dart callback adds about 0.5 to 0.6 us per frame:
   about 0.2 ms a second of 48 kHz audio, against about 1.9 ms for the
   transform itself.
