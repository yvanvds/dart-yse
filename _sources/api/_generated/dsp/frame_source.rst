dsp.FrameSource
===============

.. code-block:: dart

   class FrameSource extends DspProcessor

Puts out a stored frame, bin by bin, frame after frame: a spectrum drawn
from data, or a frozen one. MSP's `frame~`; mirrors the engine's
`YSE::DSP::frameSource`.

[setValues] sets the values; every frame then puts out bin `k` as value
`k`, and the bins no value was set for put out the [fill] value. In a
full-spectrum frame the bins above Nyquist put out 0, or with [mirror]
on the bin `size - k`. A value that is not finite is kept as 0; values
past [capacity] are not kept.

Constructors
------------

.. code-block:: dart

   FrameSource({int capacity = _defaultCapacity})

Room for [capacity] values (clamped to 1 .. 65536), none set.

Properties
----------

.. code-block:: dart

   int get capacity

How many values the processor keeps.

.. code-block:: dart

   int get length

One past the last bin set: the bins from here on put out the [fill] value.

.. code-block:: dart

   double get fill

.. code-block:: dart

   set fill(double value)

What the bins no value was set for put out (not finite counts as 0); 0 by
default.

.. code-block:: dart

   bool get mirror

.. code-block:: dart

   set mirror(bool value)

Whether a full-spectrum frame's bins above Nyquist mirror those below
(rather than put out 0); off by default.

Methods
-------

.. code-block:: dart

   void setValues(List<double> values, {int offset = 0})

Sets bins [offset] .. [offset] + `values.length` - 1 to [values] (those
past the capacity are dropped). The bins before [offset] keep their
values and those after the last are no longer set, so values handed
over in consecutive pieces build up one frame, and a set from 0
replaces the whole frame. Copies [values].

.. code-block:: dart

   void copy(FrameSource source)

Takes over [source]'s values (as many as [capacity] holds), fill and
mirror.

.. code-block:: dart

   int processFrame(StftFrame frame, DspBlock output)

One run of bins, [StftFrame.firstBin] on: [StftFrame.count] values
into [output]. Returns the count.

.. code-block:: dart

   void clear()

Unsets every bin: the whole frame is the [fill] value.

.. code-block:: dart

   double value(int bin)

What bin `bin` puts out in a half-spectrum frame or a block.

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Each 128-sample block (and a shorter last one) is one whole frame: sample
i of each is [value] i.

