dsp.Bitwise
===========

.. code-block:: dart

   class Bitwise extends DspProcessor

Bitwise and, or or exclusive-or of a signal with a 32-bit [mask] or a
second signal: glitch and bitcrush sounds.

[mode] says how a sample is read as 32 bits: its float bit pattern
([BitMode.bits]: [BitwiseOp.and] with `0xFFFF0000` drops the low mantissa
bits) or the integer it converts to. A bit-pattern result that is NaN or
infinity gives 0, so none leaves the processor.

Mirrors the engine's `YSE::DSP::bitwise`.

Constructors
------------

.. code-block:: dart

   Bitwise({BitwiseOp op = BitwiseOp.and, int mask = 0, BitMode mode = BitMode.bits})

A bitwise [op] against [mask], reading the operands as [mode].

Static methods
--------------

.. code-block:: dart

   static double value(BitwiseOp op, double left, int rightBits, {BitMode mode = BitMode.bits})

One sample, without a processor: [left] [op] the 32 bits [rightBits],
the operands read as [mode].

Properties
----------

.. code-block:: dart

   BitwiseOp get op

.. code-block:: dart

   set op(BitwiseOp value)

The operation; [BitwiseOp.and] by default.

.. code-block:: dart

   int get mask

.. code-block:: dart

   set mask(int value)

The 32 bits [process] works against, used as they are in every mode; 0 by
default.

.. code-block:: dart

   BitMode get mode

.. code-block:: dart

   set mode(BitMode value)

How the operands are read; [BitMode.bits] by default.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written. Works against [mask].

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock right, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [right] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Works against [right] sample by sample, read with the right half of
[mode].

