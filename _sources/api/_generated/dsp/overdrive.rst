dsp.Overdrive
=============

.. code-block:: dart

   class Overdrive extends DspProcessor

A soft clipper: amplifies a signal by [drive] and rounds its peaks off
into -1 .. 1.

For `|x| < 1` the output is `sign(x) * (1 - (1 - |x|)^drive)`, and
`sign(x)` beyond. A drive of 1 is linear inside the range.

Mirrors the engine's `YSE::DSP::overdrive`.

Constructors
------------

.. code-block:: dart

   Overdrive()

A soft clipper at drive 1.

Properties
----------

.. code-block:: dart

   double get drive

.. code-block:: dart

   set drive(double value)

The drive factor: 1 (the default) is linear, above 1 amplifies small
samples and rounds the peaks off (the usual range is 1 to 10), below 1
bends the curve the other way. Not finite: ignored.

Methods
-------

.. code-block:: dart

   double processSample(double input)

Runs one sample, [input], through the processor and returns the output.

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

.. code-block:: dart

   int processSignal(DspBlock input, DspBlock output, {required DspBlock drive, int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, reading [drive] per sample (one value per sample), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
The last drive read stays as [drive].

