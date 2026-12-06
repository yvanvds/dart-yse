dsp.Cycle
=========

.. code-block:: dart

   class Cycle extends DspProcessor

A wavetable oscillator: reads one cycle of a waveform over and over at a
given frequency, with linear interpolation, and adds a phase input to
the running phase for phase modulation.

The default waveform is a cosine from a built-in table of 16384 points,
so at phase 0 the output is 1. [setTable] swaps in any other
single-cycle waveform; [cosine] goes back.

Mirrors the engine's `YSE::DSP::cycle`.

Constructors
------------

.. code-block:: dart

   Cycle()

A cosine oscillator at phase 0.

Properties
----------

.. code-block:: dart

   DspBlock? get table

The block passed to the last [setTable], or null.

.. code-block:: dart

   int get tableSize

The number of points in the table in use.

.. code-block:: dart

   double get phase

The running phase the next sample starts from, without the phase input.

Methods
-------

.. code-block:: dart

   void setTable(DspBlock table, {int? length})

Reads the first [length] samples of [table] (by default all of it) as
the waveform from the next block on.

The samples are not copied: the oscillator reads [table] itself, so a
change to its samples is heard from the next block. The oscillator
keeps the block alive until the next [setTable], or until it is
disposed. A length of 0 is an empty table, which outputs silence.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer, {int offset = 0, int size = 0})

Reads channel 0 of [buffer] as the waveform, from frame [offset] for
[size] frames (0, the default: 512; negative: to the end of the
buffer; cut short at the end). An empty buffer, or an offset past its
end, is silence.

The buffer is read afresh every 128-sample block, so an edit or a
reload is heard from the next block. The oscillator takes a share of
the buffer of its own: the buffer lives on after every [SampleBuffer]
handle on it is disposed. [setTable] and [cosine] switch to another
table but keep the binding until the next [setBuffer]; null lets go
of it (and goes back to the cosine when the buffer was the table in
use). Allocates and locks: call it off a real-time loop.

.. code-block:: dart

   void cosine()

Go back to the built-in cosine table.

.. code-block:: dart

   void reset(double phase)

Set the running phase now, wrapped into 0..1.

.. code-block:: dart

   int process(DspBlock output, {required double frequency, required double phase, int? length})

Produces [length] samples (by default as many as [output] holds), with
[frequency] and [phase] fixed for the call, into [output]. Every block
must hold at least [length] samples, and an output may be an input block
(in place). Returns the number of samples written. A frequency in Hz and a
phase offset in cycles, both constant.

.. code-block:: dart

   int processFrequency(DspBlock output, {required DspBlock frequency, required double phase, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] per sample (one value per sample), with [phase] fixed
for the call, into [output]. Every block must hold at least [length]
samples, and an output may be an input block (in place). Returns the
number of samples written.

.. code-block:: dart

   int processPhase(DspBlock output, {required double frequency, required DspBlock phase, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), with [frequency] fixed for the
call, into [output]. Every block must hold at least [length] samples, and
an output may be an input block (in place). Returns the number of samples
written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, required DspBlock phase, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] and [phase] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

