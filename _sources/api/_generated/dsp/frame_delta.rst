dsp.FrameDelta
==============

.. code-block:: dart

   class FrameDelta extends DspProcessor

The change of every bin since the previous frame: `out = in - previous`,
bin by bin, the phase deviation of a phase vocoder given the phases of
successive frames. MSP's `framedelta~`; mirrors the engine's
`YSE::DSP::frameDelta`.

Frames come as runs of bins described by an [StftFrame], the values in
blocks of their own (what is differenced is usually a bin's phase, not
its real part): a whole frame from an [Stft] callback, or a frame cut
into runs in bin order. Every bin starts at 0, so the first frame comes
out as it went in. Bins at or past [capacity] put out 0; a frame with a
different number of bins than the one before clears every bin first;
an input that is not finite counts as 0.

Constructors
------------

.. code-block:: dart

   FrameDelta({int capacity = _defaultCapacity})

Room for frames of [capacity] bins (clamped to 1 .. 65536).

Properties
----------

.. code-block:: dart

   int get capacity

How many bins the processor keeps.

Methods
-------

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock input, DspBlock output)

One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
from [input] into [output] (which may be [input]). Returns the count.

.. code-block:: dart

   void clear()

Sets every stored bin to 0: the next frame comes out as it goes in.

.. code-block:: dart

   double previous(int bin)

The value bin `bin` had in the last frame; 0 past the capacity.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. Each 128-sample block (and a shorter last one) is one
whole frame: sample i against sample i of the block before.

