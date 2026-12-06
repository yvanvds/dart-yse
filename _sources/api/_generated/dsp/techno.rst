dsp.Techno
==========

.. code-block:: dart

   class Techno extends DspProcessor

A step sequencer read by a 0 .. 1 phase signal (a `Phasor` output): per
step a pitch, an amplitude, a pitch slide and attack and decay shapes,
for drum patterns and acid lines at sample accuracy.

Mirrors the engine's `YSE::DSP::techno`.

Constructors
------------

.. code-block:: dart

   Techno({int capacity = 16})

Room for [capacity] steps (clamped to 1024).

Properties
----------

.. code-block:: dart

   int get capacity

The most steps, fixed at construction. A step index at or past it is
ignored by a setter and reads 0.

.. code-block:: dart

   int get length

.. code-block:: dart

   set length(int value)

The steps in use, the first [length] of them, evenly spaced; clamped to 1
.. [capacity].

Methods
-------

.. code-block:: dart

   double pitch(int step)

Step `step`'s pitch in Hz. 440 by default.

.. code-block:: dart

   void setPitch(int step, double hz)

Sets what [pitch] reads for `step` to `hz`.

.. code-block:: dart

   double amplitude(int step)

Step `step`'s amplitude. 1 by default.

.. code-block:: dart

   void setAmplitude(int step, double value)

Sets what [amplitude] reads for `step` to `value`.

.. code-block:: dart

   double curve(int step)

The exponent of the pitch slide into step `step`. 0 (no slide).

.. code-block:: dart

   void setCurve(int step, double exponent)

Sets what [curve] reads for `step` to `exponent`.

.. code-block:: dart

   double attack(int step)

The exponent of the rise of step [step]; 1 by default.

.. code-block:: dart

   void setAttack(int step, double exponent)

Sets what [attack] reads for `step` to `exponent`.

.. code-block:: dart

   double decay(int step)

The exponent of the decay of step [step]; 1 by default.

.. code-block:: dart

   void setDecay(int step, double exponent)

Sets what [decay] reads for `step` to `exponent`.

.. code-block:: dart

   double position(int step)

Where step `step` starts, as a fraction of the sequence; clamped between
its neighbours. Ignored, and read as 0, at or past the length.

.. code-block:: dart

   void setPosition(int step, double start)

Sets what [position] reads for `step` to `start`.

.. code-block:: dart

   bool repeatPositions(List<double> starts)

Repeats a pattern of step starts over the sequence: [starts] holds n
increasing values strictly between 0 and 1, where steps 1 .. n of each
segment of n + 1 steps start, as fractions of the segment. With 8 steps,
`[0.66]` swings every pair of steps two thirds to one third. False,
changing nothing, when the length is not a multiple of n + 1 or the values
are out of order or out of range. An empty list spaces the steps evenly.

.. code-block:: dart

   int process(DspBlock output, {required DspBlock phase, DspBlock? envelope, DspBlock? position, int? length})

Produces [length] samples (by default as many as [phase] holds), reading
[phase] per sample (one value per sample), into [output], [envelope] and
[position]. [envelope] and [position] are optional: pass only the ones you
read. Every block must hold at least [length] samples, and an output may
be an input block (in place). Returns the number of samples written. The
pitch in Hz for a 0 .. 1 phase over the sequence. [envelope] gets the
amplitude envelope and [position] the position in steps.

