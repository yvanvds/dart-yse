dsp.SampleIndexWriter
=====================

.. code-block:: dart

   class SampleIndexWriter extends DspProcessor

Writes a signal into a [SampleBuffer] at the indexes another signal
gives: Max's `poke~`.

Mirrors the engine's `YSE::DSP::sampleIndexWriter`.

Constructors
------------

.. code-block:: dart

   SampleIndexWriter()

An unbound writer of channel 0.

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel written, from 0; 0 by default.

Methods
-------

.. code-block:: dart

   int process(DspBlock values, DspBlock indexes, {int? length})

Writes sample i of [values] at the frame sample i of [indexes] gives
(truncated; below 0, NaN or past the end writes nothing), for
[length] samples (by default as many as [values] holds). Returns how
many samples were written.

.. code-block:: dart

   int processValue(double value, DspBlock indexes, {int? length})

[process] with one constant [value] at the per-sample [indexes].

.. code-block:: dart

   int processIndex(DspBlock values, double index, {int? length})

[process] with per-sample [values] at one [index]: each engine block
of 128 samples writes its last value, so the call leaves the last of
[values] there.

.. code-block:: dart

   bool write(double value, double index)

Writes [value] at [index]. False when nothing was written.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Writes [buffer] from the next call on; null unbinds, and an unbound writer
writes nothing. The writer takes a share of the buffer of its own, so it
goes on writing it after every [SampleBuffer] handle on it is disposed,
and lets go of it at the next [setBuffer] or at [dispose]. Allocates and
locks: call it off a real-time loop.

