dsp.BandLimitedRandom
=====================

.. code-block:: dart

   class BandLimitedRandom extends DspProcessor

A band-limited random signal: a new random value in -1 .. 1 every
`1 / frequency` seconds, with straight lines in between. Slow random
modulation: vibrato drift, a wandering cutoff or pan.

A new generator starts from the same seed, so two renders are the same;
[seed] restarts the sequence. Mirrors the engine's
`YSE::DSP::bandLimitedRandom`.

Constructors
------------

.. code-block:: dart

   BandLimitedRandom()

A band-limited random generator at the default seed.

Methods
-------

.. code-block:: dart

   void seed(int seed)

Restart the sequence from `seed`; the output goes back to 0.

.. code-block:: dart

   int process(DspBlock output, {required double frequency, int? length})

Produces [length] samples (by default as many as [output] holds), with
[frequency] fixed for the call, into [output]. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. A new random value every 1 /
frequency seconds, with lines in between.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock frequency, int? length})

Produces [length] samples (by default as many as [frequency] holds),
reading [frequency] per sample (one value per sample), into [output].
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written.

