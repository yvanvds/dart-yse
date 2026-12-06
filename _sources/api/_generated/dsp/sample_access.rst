dsp.SampleAccess
================

.. code-block:: dart

   class SampleAccess extends DspProcessor

One sample at a time at an index of a [SampleBuffer], read and written
through a [SampleWriter] given to each call: Max's `peek~`.

Mirrors the engine's `YSE::DSP::sampleAccess`.

Constructors
------------

.. code-block:: dart

   SampleAccess()

An accessor of channel 0, clipping what it writes.

Properties
----------

.. code-block:: dart

   int get channel

.. code-block:: dart

   set channel(int value)

The channel read and written, from 0; 0 by default.

.. code-block:: dart

   bool get clip

.. code-block:: dart

   set clip(bool value)

Whether a written value is limited to -1 .. 1 first; on by default.

Methods
-------

.. code-block:: dart

   double? read(SampleWriter writer, int index)

The sample at [index] of the [channel], through [writer]; null outside
the buffer.

.. code-block:: dart

   bool write(SampleWriter writer, int index, double value)

Writes [value] at [index] of the [channel] through [writer], limited
to -1 .. 1 first when [clip] is on. False, writing nothing, outside
the buffer.

