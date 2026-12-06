dsp.MixMatrix
=============

.. code-block:: dart

   class MixMatrix extends DspProcessor

A signal matrix: [inputs] inputs, [outputs] outputs, both counted from
0, and a gain at every crosspoint. Each output is the sum of every
input times the gain of their crosspoint. Max's `matrix~`.

A crosspoint with a gain of 0 is disconnected, any other gain (negative
too) connects it, and every crosspoint starts disconnected. Every
change ramps over [rampTime], so switching and mixing do not click. In
[exclusive] mode a connection disconnects the ones it would share an
input or an output with.

Mirrors the engine's `YSE::DSP::mixMatrix`.

Constructors
------------

.. code-block:: dart

   MixMatrix({int inputs = 1, int outputs = 1, double defaultGain = 1})

A matrix of [inputs] inputs and [outputs] outputs (each clamped to 1
.. 128), nothing connected, with [defaultGain] the gain [connect]
uses.

Properties
----------

.. code-block:: dart

   int get inputs

The inputs, fixed at construction.

.. code-block:: dart

   int get outputs

The outputs, fixed at construction.

.. code-block:: dart

   double get rampTime

.. code-block:: dart

   set rampTime(double value)

The time in ms a change ramps over; 10 by default. Below 0 is 0; not
finite: ignored.

.. code-block:: dart

   double get defaultGain

.. code-block:: dart

   set defaultGain(double value)

The gain [connect] uses, set at construction. Not finite: ignored.

.. code-block:: dart

   MixExclusive get exclusive

.. code-block:: dart

   set exclusive(MixExclusive value)

What a new connection disconnects; [MixExclusive.off] by default. Turning
it on leaves the connections already made alone.

.. code-block:: dart

   bool get isRamping

Whether any crosspoint is ramping.

Methods
-------

.. code-block:: dart

   void setGain(int input, int output, double gain, {double? ramp})

Sets the gain from [input] to [output], ramped over [rampTime], or
over [ramp] ms for this change alone (below 0 is 0; not finite uses
[rampTime]). 0 disconnects. A port the matrix lacks, or a gain that
is not finite, is ignored.

.. code-block:: dart

   int process(List<DspBlock?> inputs, List<DspBlock?> outputs, {int? length})

Mixes [length] samples: every output the sum of the inputs connected
to it, each times its gain. `inputs[i]` is input i and `outputs[o]`
output o. A null input, or an input past the list, is silent (its
ramps still run); a null output is not written, and one past
[outputs] gets silence. An output must not be an input block.

[length] is by default the shortest block given. Every block must
hold at least [length] samples. Returns the number of samples written.

.. code-block:: dart

   void connect(int input, int output)

Connects [input] to [output] at [defaultGain], ramped over [rampTime].

.. code-block:: dart

   void disconnect(int input, int output)

Disconnects [input] from [output], ramped over [rampTime].

.. code-block:: dart

   void clear()

Disconnects every crosspoint, each ramped over [rampTime].

.. code-block:: dart

   double gain(int input, int output)

The gain from [input] to [output] now, part way through a ramp while it
moves; 0 for a port the matrix lacks.

.. code-block:: dart

   double target(int input, int output)

The gain from [input] to [output] is heading for, the last one set; 0 for
a port the matrix lacks.

