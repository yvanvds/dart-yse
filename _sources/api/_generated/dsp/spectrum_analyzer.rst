dsp.SpectrumAnalyzer
====================

.. code-block:: dart

   class SpectrumAnalyzer extends DspProcessor

Measures the spectrum of a signal every [interval]: a spectrogram from
the newest frame, a sonogram from successive ones. The analyser owns
the numbers; the reader draws.

[acquire] and [held] are the reader side: they copy a finished frame
into a [SpectrumFrame], the value class a patcher's `~spectroscope`
reads into, and never wait for the analysis.

Mirrors the engine's `YSE::DSP::spectrumAnalyzer`.

Constructors
------------

.. code-block:: dart

   SpectrumAnalyzer({int capacity = 16384})

An analyser of FFT sizes up to [capacity], made a power of two in
16 .. 16384.

Properties
----------

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(int value)

The FFT size: the power of two at or above the value set, 16 ..
[capacity]; 4096 (or the capacity when that is smaller) by default.
Applies from the next frame.

.. code-block:: dart

   double get interval

.. code-block:: dart

   set interval(double value)

The update interval in ms, held to 10 .. 2000; 20 by default. NaN is
ignored.

.. code-block:: dart

   SpectrumMode get mode

.. code-block:: dart

   set mode(SpectrumMode value)

What the bins hold; [SpectrumMode.amplitude] by default. Applies from the
next frame.

.. code-block:: dart

   int get capacity

The largest FFT size, fixed at construction.

.. code-block:: dart

   int get frames

How many frames have finished.

Methods
-------

.. code-block:: dart

   bool processBins(DspBlock real, DspBlock imaginary, {required int firstBin, required int bins, required int size, required int hop, int? count})

Takes in a run of a spectral frame's bins, already transformed: the
first [count] (by default all) values of [real] and [imaginary], from
bin [firstBin] of a frame of [bins] bins, FFT size [size] and hop
[hop]. A [firstBin] of 0 starts a frame. For a host that has its own
FFT. Returns whether the run was taken.

.. code-block:: dart

   SpectrumFrame acquire()

Reader side: takes the newest finished frame (or keeps the one held
when none is newer) and returns it; an empty frame
([SpectrumFrame.isEmpty]) before the first.

.. code-block:: dart

   SpectrumFrame held()

Reader side: the frame the last [acquire] took, without taking a
newer one.

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken.
Finishes a frame at every [interval].

.. code-block:: dart

   void reset()

Forgets the samples taken in and starts the interval again. Finished
frames stay.

