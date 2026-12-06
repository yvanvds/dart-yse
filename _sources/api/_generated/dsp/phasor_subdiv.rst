dsp.PhasorSubdiv
================

.. code-block:: dart

   class PhasorSubdiv extends DspProcessor

Splits each cycle of a 0 .. 1 ramp (a `Phasor` output) into a whole
number ([div]) of shorter ramps: tuplets and ratchets. A duration
pattern ([setPattern]) and a probability pattern ([setProb]) vary the
steps.

Mirrors the engine's `YSE::DSP::phasorSubdiv`.

Constructors
------------

.. code-block:: dart

   PhasorSubdiv()

A subdivider with [div] 1.

Properties
----------

.. code-block:: dart

   int get div

.. code-block:: dart

   set div(int value)

The number of subdivisions, 1 .. 16384; 1 by default. Reads the last one
set, landed or not.

.. code-block:: dart

   int get patternLength

The steps in the duration pattern ([setPattern]).

.. code-block:: dart

   int get probLength

The steps in the probability pattern ([setProb]).

.. code-block:: dart

   bool get lockProb

.. code-block:: dart

   set lockProb(bool value)

Whether there is one probability per duration step rather than one per
subdivision unit; off by default.

.. code-block:: dart

   SubdivSilent get silentMode

.. code-block:: dart

   set silentMode(SubdivSilent value)

The index a sub-ramp that does not play reports; [SubdivSilent.hold] by
default.

.. code-block:: dart

   SubdivUpdate get syncUpdate

.. code-block:: dart

   set syncUpdate(SubdivUpdate value)

When a new subdivision or duration pattern lands; [SubdivUpdate.now] by
default.

Methods
-------

.. code-block:: dart

   void setPattern(List<int> steps)

Sets the duration pattern: each step's length in subdivision units, at
most 64 steps. An empty list clears it.

.. code-block:: dart

   ({double output, double index}) processSample(double phase)

Runs one sample of [phase] and returns the output and the number of
the step playing (-1 for a silent step in [SubdivSilent.minusOne]).

.. code-block:: dart

   void setProb(List<double> chances)

Sets the probability pattern: the chance, 0 .. 1, that each step plays. An
empty list clears it.

.. code-block:: dart

   void seed(int seed)

Restart the random source of the probability draws.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, DspBlock? indexOut, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output] and [indexOut].
[indexOut] is optional: pass it only to read it. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. [indexOut] gets the number of the
step playing (-1 for a silent step in [SubdivSilent.minusOne]).

