dsp.WaveReader
==============

.. code-block:: dart

   class WaveReader extends DspProcessor

A region of a [SampleBuffer] read as one cycle at the phases a signal
gives (a [Phasor] output), optionally cut into rows a second phase picks
from: wavetable synthesis from a buffer. Max's `wave~` and `2d.wave~`.

Mirrors the engine's `YSE::DSP::waveReader`.

Constructors
------------

.. code-block:: dart

   WaveReader({int channels = 1})

An unbound reader with [channels] outputs (1 .. 64, held there),
output k reading buffer channel k.

Properties
----------

.. code-block:: dart

   int get channels

.. code-block:: dart

   set channels(int value)

The number of outputs, 1 .. 64 (held there). Setting it allocates: call it
off a real-time loop.

.. code-block:: dart

   double get start

.. code-block:: dart

   set start(double value)

The region's start in ms into the buffer. 0 by default.

.. code-block:: dart

   double get end

.. code-block:: dart

   set end(double value)

The region's end in ms into the buffer; 0 (the default) is the end of the
buffer.

.. code-block:: dart

   int get rows

.. code-block:: dart

   set rows(int value)

The rows the region is cut into; 0 and 1 are one row. 1 by default.

.. code-block:: dart

   WaveInterp get interp

.. code-block:: dart

   set interp(WaveInterp value)

How the region is read between two samples; [WaveInterp.linear] by
default.

.. code-block:: dart

   double get bias

.. code-block:: dart

   set bias(double value)

The bias of the [WaveInterp.hermite] curve; 0 by default.

.. code-block:: dart

   double get tension

.. code-block:: dart

   set tension(double value)

The tension of the [WaveInterp.hermite] curve; 0 by default.

Methods
-------

.. code-block:: dart

   int process(DspBlock phase, List<DspBlock?> outputs, {int? length})

Reads [length] samples at the phases of [phase] (by default as many
as it holds), in the first row, into [outputs]. Returns the number of
samples written.

.. code-block:: dart

   int processRows(DspBlock phase, DspBlock rowPhase, List<DspBlock?> outputs, {int? length})

[process] in the rows [rowPhase] (0 .. 1) picks, sample by sample.

.. code-block:: dart

   void setBuffer(SampleBuffer? buffer)

Reads (or writes) [buffer] from the next call on; null unbinds, and an
unbound processor reads silence and writes nothing. The processor takes a
share of the buffer of its own, so it goes on with the buffer after every
[SampleBuffer] handle on it is disposed, and lets go of it at the next
[setBuffer] or at [dispose]. Allocates and locks: call it off a real-time
loop.

.. code-block:: dart

   double read(int channel, double phase, double rowPhase)

One sample of buffer channel [channel] at [phase] (0 .. 1 over the
region), in the row [rowPhase] (0 .. 1) picks.

