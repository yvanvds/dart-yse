dsp.Kink
========

.. code-block:: dart

   class Kink extends DspProcessor

Phase distortion: bends a 0 .. 1 ramp (a [Phasor] output) so it reaches
0.5 sooner or later than the input, the core of Casio-CZ-style synthesis
when the bent phase reads a cosine.

For a phase `x` and a slope `s`, the output is `x * s` up to the knee
where it reaches 0.5, then a second line to 1 at `x = 1`. A slope of 1
leaves the ramp unchanged. Mirrors the engine's `YSE::DSP::kink`.

Constructors
------------

.. code-block:: dart

   Kink()

A phase bender.

Static methods
--------------

.. code-block:: dart

   static double value(double phase, double slope)

One sample of the shape, without a processor: [phase] bent by [slope].

Methods
-------

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, required double slope, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), with [slope] fixed for the
call, into [output]. Every block must hold at least [length] samples, and
an output may be an input block (in place). Returns the number of samples
written.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock phase, required DspBlock slope, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] and [slope] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

