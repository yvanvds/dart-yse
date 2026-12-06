dsp.OscillatorBank
==================

.. code-block:: dart

   class OscillatorBank extends DspProcessor

A bank of table-lookup oscillators summed into one signal: additive
synthesis, and resynthesis from analysis data.

Each oscillator has a frequency in Hz, a magnitude (its amplitude) and a
running phase; the output is the sum of every running oscillator's
`magnitude * table(phase)`. The table is a sine until [setTable] gives
another. A new frequency or magnitude ramps over [frequencySmoothing] or
[magnitudeSmoothing] samples.

Mirrors the engine's `YSE::DSP::oscillatorBank`.

Constructors
------------

.. code-block:: dart

   OscillatorBank({int capacity = 64, bool interpolating = false, int tableSize = 4096})

A bank of [capacity] oscillators, all at frequency 0 and magnitude 0,
reading a table of [tableSize] points (rounded to a power of two in
2 .. 65536), between points when [interpolating].

Properties
----------

.. code-block:: dart

   int get capacity

The most oscillators the bank runs, fixed at construction.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The oscillators that run, 0 .. size - 1; clamped to 1 .. [capacity], which
it starts at.

.. code-block:: dart

   int get frequencySmoothing

.. code-block:: dart

   set frequencySmoothing(int value)

The samples a new frequency ramps over; 0 or 1 jumps.

.. code-block:: dart

   int get magnitudeSmoothing

.. code-block:: dart

   set magnitudeSmoothing(int value)

The samples a new magnitude ramps over; 0 or 1 jumps.

.. code-block:: dart

   bool get frameSync

.. code-block:: dart

   set frameSync(bool value)

Hold values sent per sample until the next index 0.

.. code-block:: dart

   bool get interpolating

Whether the bank reads its table between points, fixed at construction.

.. code-block:: dart

   int get tableSize

.. code-block:: dart

   set tableSize(int value)

The points in the table, a power of two in 2 .. 65536 (a size set is
rounded to one). Setting it goes back to the sine.

.. code-block:: dart

   bool get customTable

Whether the table is one from [setTable] rather than the sine.

Methods
-------

.. code-block:: dart

   void setPairs(List<double> pairs)

Sets oscillators 0, 1, ... from [pairs], a frequency (Hz) and a
magnitude per oscillator; every other oscillator ramps to magnitude 0.
A trailing odd value is ignored.

.. code-block:: dart

   void setTable(List<double> samples)

Copies [samples] as the table in place of the sine: the first [tableSize]
samples are used, missing ones are 0. An empty list goes back to the sine.
Allocates when the table is larger than any this bank had before, so call
it at a new size off a real-time loop.

.. code-block:: dart

   void setOscillator(int index, double frequency, double magnitude)

Oscillator [index] ramps to [frequency] (Hz) and [magnitude]. An index at
or past the capacity is ignored, here and in the other per-oscillator
calls.

.. code-block:: dart

   double frequency(int index)

The frequency in Hz of oscillator [index] as it is now, mid-ramp included;
0 past the capacity. Setting it ramps there over [frequencySmoothing]
samples; an index past the capacity is ignored.

.. code-block:: dart

   void setFrequency(int index, double frequency)

Sets what [frequency] reads for `index` to `frequency`.

.. code-block:: dart

   double magnitude(int index)

The magnitude (amplitude) of oscillator [index] as it is now, mid-ramp
included; 0 past the capacity. Setting it ramps there over
[magnitudeSmoothing] samples; an index past the capacity is ignored.

.. code-block:: dart

   void setMagnitude(int index, double magnitude)

Sets what [magnitude] reads for `index` to `magnitude`.

.. code-block:: dart

   double phase(int index)

The running phase of oscillator [index], in cycles; 0 past the capacity.
Setting it jumps there, wrapped into 0 .. 1.

.. code-block:: dart

   void setPhase(int index, double phase)

Sets what [phase] reads for `index` to `phase`.

.. code-block:: dart

   void fadeFrom(int first)

Every oscillator from `first` on ramps to magnitude 0.

.. code-block:: dart

   void clear()

Every frequency and magnitude to 0 at once. Phases stay.

.. code-block:: dart

   void silence()

Every magnitude to 0 at once. Frequencies stay.

.. code-block:: dart

   void reset()

Clear, and every phase back to 0.

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written. A
block with the oscillators as they are set.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, required DspBlock magnitude, DspBlock? phase, required DspBlock index, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency], [magnitude], [phase] and [index] per sample (one
value per sample), into [output]. [phase] is optional: leave it out for
none. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written. At
sample i oscillator `index[i]` gets `frequency[i]` and `magnitude[i]`, and
with [frameSync] `phase[i]`; without [phase] the phases run on through a
frame.

