dsp.Adsr
========

.. code-block:: dart

   class Adsr extends DspProcessor

An ADSR envelope with its times in milliseconds, triggered by calls
([trigger]) or by a gate signal ([processGate]): the standard synth
envelope.

A trigger with a non-zero amplitude starts it: the level rises in a line
to the amplitude over [attack], falls to [sustain] times the amplitude
over [decay] and holds there. A release (a trigger of 0) takes it down to
0 over [release]. [stage] tells the segment it is in, [started] and
[finished] what the last process call did.

Mirrors the engine's `YSE::DSP::adsr`.

Constructors
------------

.. code-block:: dart

   Adsr()

An envelope at rest, every time 0 and the sustain 1.

Properties
----------

.. code-block:: dart

   double get attack

.. code-block:: dart

   set attack(double value)

The attack time in milliseconds; 0 by default.

.. code-block:: dart

   double get decay

.. code-block:: dart

   set decay(double value)

The decay time in milliseconds; 0 by default.

.. code-block:: dart

   double get sustain

.. code-block:: dart

   set sustain(double value)

The sustain level as a factor of the amplitude. 1 by default.

.. code-block:: dart

   double get release

.. code-block:: dart

   set release(double value)

The release time in milliseconds; 0 by default.

.. code-block:: dart

   double get retrigger

.. code-block:: dart

   set retrigger(double value)

The ramp down before a non-legato restart. 5 ms by default.

.. code-block:: dart

   double get maxSustain

.. code-block:: dart

   set maxSustain(double value)

The longest sustain in milliseconds; negative (the default, read back as
-1) holds until released.

.. code-block:: dart

   bool get legato

.. code-block:: dart

   set legato(bool value)

Restart from the current level without a ramp down. Off by default.

.. code-block:: dart

   bool get playToEnd

.. code-block:: dart

   set playToEnd(bool value)

Run every start to the end, ignoring triggers until at rest. Off by
default.

.. code-block:: dart

   bool get started

Whether the envelope started from rest during the last process call.

.. code-block:: dart

   bool get finished

Whether the envelope came to rest during the last process call.

.. code-block:: dart

   bool get isActive

Whether the envelope is not at rest.

.. code-block:: dart

   AdsrStage get stage

The segment the envelope is in after the last sample.

.. code-block:: dart

   double get level

The level of the last sample.

Methods
-------

.. code-block:: dart

   void trigger(double amplitude)

Start (non-zero) or release (0) at the first sample of the next process
call. Not a finite number: ignored.

.. code-block:: dart

   void reset()

Back to rest at once with no pending trigger; keeps the settings.

.. code-block:: dart

   int process(DspBlock output, {DspBlock? gateOut, int? length})

Produces [length] samples (by default as many as [output] holds), into
[output] and [gateOut]. [gateOut] is optional: pass it only to read it.
Every block must hold at least [length] samples, and an output may be an
input block (in place). Returns the number of samples written. Triggered
by [trigger] only, at the set times. [gateOut] gets 1 during attack, decay
and sustain, else 0.

.. code-block:: dart

   int processGate(DspBlock output, {required DspBlock gate, DspBlock? gateOut, int? length})

Produces [length] samples (by default as many as [gate] holds), reading
[gate] per sample (one value per sample), into [output] and [gateOut].
[gateOut] is optional: pass it only to read it. Every block must hold at
least [length] samples, and an output may be an input block (in place).
Returns the number of samples written. Triggered by [gate] too, a 0 /
non-zero signal. [gateOut] gets 1 during attack, decay and sustain, else
0.

.. code-block:: dart

   int processSignal(DspBlock output, {required DspBlock attack, required DspBlock decay, required DspBlock sustain, required DspBlock release, DspBlock? gateOut, int? length})

Produces [length] samples (by default as many as [attack] holds), reading
[attack], [decay], [sustain] and [release] per sample (one value per
sample), into [output] and [gateOut]. [gateOut] is optional: pass it only
to read it. Every block must hold at least [length] samples, and an output
may be an input block (in place). Returns the number of samples written.
Per-sample attack, decay and release (ms) and sustain level. [gateOut]
gets 1 during attack, decay and sustain, else 0.

.. code-block:: dart

   int processGateSignal(DspBlock output, {required DspBlock gate, required DspBlock attack, required DspBlock decay, required DspBlock sustain, required DspBlock release, DspBlock? gateOut, int? length})

Produces [length] samples (by default as many as [gate] holds), reading
[gate], [attack], [decay], [sustain] and [release] per sample (one value
per sample), into [output] and [gateOut]. [gateOut] is optional: pass it
only to read it. Every block must hold at least [length] samples, and an
output may be an input block (in place). Returns the number of samples
written. A [gate] signal and per-sample times and sustain. [gateOut] gets
1 during attack, decay and sustain, else 0.

