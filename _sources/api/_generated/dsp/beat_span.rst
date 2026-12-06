dsp.BeatSpan
============

.. code-block:: dart

   class BeatSpan extends DspProcessor

The beat positions of one block's samples on a beat clock, from the one
beat position and tempo the clock gives per block.

Read it once per block of at most 128 samples ([read]), from a transport
of your own or a domain clock, then hand it to [ClockFollower.processSpan]
or `Phasor.processSpan`. Mirrors the engine's `YSE::DSP::beatSpan`.

Constructors
------------

.. code-block:: dart

   BeatSpan()

A span without a reading.

Properties
----------

.. code-block:: dart

   bool get isValid

Whether the block has a reading.

.. code-block:: dart

   double get start

The beat at the block's first sample.

.. code-block:: dart

   double get end

The beat at the block's end (the first sample of the next block).

.. code-block:: dart

   double get tempo

The clock's tempo in BPM at the end of the block.

.. code-block:: dart

   int get length

The samples in the block; 0 before the first reading.

.. code-block:: dart

   double get step

The beats from one sample to the next.

.. code-block:: dart

   bool get isMoving

Whether the clock moved in this block.

Methods
-------

.. code-block:: dart

   void read({required double beat, required double bpm, required int length})

Takes this block's reading: the clock stands at [beat] at the end of a
block of [length] samples (1 .. 128, clamped), at [bpm]. A reading that is
not finite is taken as [lose].

.. code-block:: dart

   void lose()

No reading this block; the span is not valid until the next read.

.. code-block:: dart

   double at(int index)

The beat at sample [index] of the block.

