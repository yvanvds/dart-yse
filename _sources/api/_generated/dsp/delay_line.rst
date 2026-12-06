dsp.DelayLine
=============

.. code-block:: dart

   class DelayLine extends DspProcessor

A delay line one writer fills and any number of [DelayTap]s read, each
at its own delay: Max's `tapin~`.

Work one block at a time, of at most [blockSize] samples: per block,
[beginBlock], then [write] and the tap reads in any order, all of the
same length. A tap reads relative to where the line was at
[beginBlock], never closer than the block, so it gives the same output
whether it reads before or after the block's [write]: feeding a tap's
output back into the line is legal.

The memory is allocated by the constructor, for the longest delay at
the highest sample rate it supports, plus a block; at a lower rate the
line uses less of it. [isFrozen] loops what the line holds.

Mirrors the engine's `YSE::DSP::delayLine`.

Constructors
------------

.. code-block:: dart

   DelayLine({double maximumDelay = 100, int highestSampleRate = 192000})

A silent line holding up to [maximumDelay] ms (below 0: 0) at sample
rates up to [highestSampleRate]. Throws [YseException] for a delay
that is not finite or a line too long to address.

Static accessors
----------------

.. code-block:: dart

   static const int blockSize

The most samples one [write] or tap call takes.

Properties
----------

.. code-block:: dart

   double get maximumDelay

.. code-block:: dart

   set maximumDelay(double value)

The longest delay in ms, clamped to 0 .. [capacity]. Setting it clears the
line.

.. code-block:: dart

   double get capacity

The longest [maximumDelay] the memory allows, in ms.

.. code-block:: dart

   bool get isFrozen

.. code-block:: dart

   set isFrozen(bool value)

Whether the line is frozen: it records nothing new and loops the last
[maximumDelay] ms it holds, so the taps replay them. Off by default.

Methods
-------

.. code-block:: dart

   int write(DspBlock input, {int? length})

Records one block of [length] samples of [input] (by default all of
it), or loops the line when [isFrozen]. Returns the number of samples
taken. Throws [RangeError] when [length] is past [blockSize] or the
block.

.. code-block:: dart

   void beginBlock()

Starts a block: the taps read relative to where the line is now. Call it
once per block, before [write] and the tap reads.

.. code-block:: dart

   void clear()

Silences the whole line.

