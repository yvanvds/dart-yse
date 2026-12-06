dsp.Bitshift
============

.. code-block:: dart

   class Bitshift extends DspProcessor

Shifts the bits of every sample left (a positive [shift], toward the
sign bit) or right (a negative one).

In [BitMode.bits] the shift is logical on the float bit pattern; in
[BitMode.integer] a left shift doubles the integer per bit and a right
shift halves it, keeping the sign. A bit-pattern result that is NaN or
infinity gives 0.

Mirrors the engine's `YSE::DSP::bitshift`.

Constructors
------------

.. code-block:: dart

   Bitshift({int shift = 0, BitMode mode = BitMode.bits})

A shift of [shift] bits, reading the samples as [mode].

Static methods
--------------

.. code-block:: dart

   static double value(double input, int shift, {BitMode mode = BitMode.bits})

One sample, without a processor: [input] shifted by [shift] bits, read
as [mode].

Properties
----------

.. code-block:: dart

   int get shift

.. code-block:: dart

   set shift(int value)

The shift in bits: a positive one moves bits left (toward the sign bit), a
negative one right; 0 by default.

.. code-block:: dart

   BitMode get mode

.. code-block:: dart

   set mode(BitMode value)

How the samples are read; [BitMode.bits] by default. Only the left half
counts: [BitMode.bitsInteger] acts as [BitMode.bits] and
[BitMode.integerBits] as [BitMode.integer].

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

