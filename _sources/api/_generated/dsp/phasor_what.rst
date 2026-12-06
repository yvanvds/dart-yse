dsp.PhasorWhat
==============

.. code-block:: dart

   class PhasorWhat extends DspProcessor

Sends an impulse, a 1 for one sample, each time a 0 .. 1 ramp (a
`Phasor` output) passes one of a list of phase values ([setMatches]):
rhythmic triggers on a phasor clock.

Mirrors the engine's `YSE::DSP::phasorWhat`.

Constructors
------------

.. code-block:: dart

   PhasorWhat()

A phase matcher with an empty list.

Properties
----------

.. code-block:: dart

   int get count

The number of values in the list in use (not a waiting one).

Methods
-------

.. code-block:: dart

   void setMatches(List<double> values)

Sets the phase values, each wrapped into 0 .. 1, at most 64. An empty list
clears them.

.. code-block:: dart

   void clear()

Empty the list (with sync on, at the next wrap).

.. code-block:: dart

   void setTriggerMode(PhasorWhatMode mode)

How values are matched. [PhasorWhatMode.both] by default.

.. code-block:: dart

   void setSyncUpdate(bool on)

A new list waits for the input to wrap. Off by default.

.. code-block:: dart

   double processSample(double phase)

Runs one sample with the given [phase] and returns the output.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output]. Every block must
hold at least [length] samples, and an output may be an input block (in
place). Returns the number of samples written.

