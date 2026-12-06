dsp.PinkNoise
=============

.. code-block:: dart

   class PinkNoise extends DspProcessor

Pink noise: random samples with equal energy in every octave, falling by
3 dB per octave. Sounds like wind or rain; the usual test signal for a
room or a speaker.

A new generator starts from the same seed, so two renders are the same;
[seed] restarts the sequence. Mirrors the engine's `YSE::DSP::pinkNoise`.

Constructors
------------

.. code-block:: dart

   PinkNoise()

A pink noise generator at the default seed.

Methods
-------

.. code-block:: dart

   void seed(int seed)

Restart the sequence from `seed` and clear the filter: the next samples
are those of a new generator with this seed.

.. code-block:: dart

   int process(DspBlock output, {int? length})

Produces [length] samples (by default as many as [output] holds), into
[output]. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.

