dsp.GainFader
=============

.. code-block:: dart

   class GainFader extends DspProcessor

A mixer fader: multiplies a signal by the gain of a slider [position],
read off a log taper, and ramps to each new gain over [time] so a move
does not click. Max's `gain~`.

The slider has [size] steps, positions 0 .. size - 1. Position 0 is
silence; any other position p has the gain `scale * increment ^ (p -
size)` ([gainOf]). With the defaults a step is 0.6 dB, position 128 is
unity gain and the top, 157, 17.4 dB above it. A new fader is at
position 0, so the first position set fades in.

Mirrors the engine's `YSE::DSP::gainFader`.

Constructors
------------

.. code-block:: dart

   GainFader()

A fader at position 0 (silence) with the default taper.

Static accessors
----------------

.. code-block:: dart

   static const int defaultSize

The [size] of a new fader.

.. code-block:: dart

   static const double defaultScale

The [scale] of a new fader.

.. code-block:: dart

   static const double defaultIncrement

The [increment] of a new fader: 0.6 dB.

Static methods
--------------

.. code-block:: dart

   static double gainOf(int position, {int size = defaultSize, double scale = defaultScale, double increment = defaultIncrement})

The gain of [position] on a slider of [size] steps: 0 at position 0
(or below), `scale * increment ^ (position - size)` otherwise. No
processor needed.

.. code-block:: dart

   static int positionOf(double position, int size)

[position] as a fader of [size] steps uses it: its whole part, held
to 0 .. size - 1. NaN is 0.

.. code-block:: dart

   static int sizeOf(double steps)

[steps] as a fader uses it as a [size]: its whole part, held to 2 ..
1048576. NaN is [defaultSize].

Properties
----------

.. code-block:: dart

   int get position

.. code-block:: dart

   set position(num value)

The slider position in use, 0 .. [size] - 1; 0 by default. Setting it
takes the whole part of the value ([positionOf]) and ramps the gain
there over [time]; NaN is ignored.

.. code-block:: dart

   int get size

.. code-block:: dart

   set size(num value)

The number of steps in use; 158 by default. Setting it takes the
whole part of the value, held to 2 .. 1048576 ([sizeOf]), and holds
the [position] to the new slider; NaN is ignored.

.. code-block:: dart

   double get scale

.. code-block:: dart

   set scale(double value)

The gain one step below the top of the slider times [increment]; 7.94321
by default, which makes position 128 of 158 unity gain. A negative scale
inverts the signal. Not finite: ignored.

.. code-block:: dart

   double get increment

.. code-block:: dart

   set increment(double value)

The factor between neighbouring positions; 1.071519 (0.6 dB) by default.
Not a finite number above 0: ignored.

.. code-block:: dart

   double get time

.. code-block:: dart

   set time(double value)

The time in ms a new gain ramps over; 10 by default. Negative is 0.

.. code-block:: dart

   double get gain

The gain of the [position]: where the ramp heads.

.. code-block:: dart

   double get value

The gain applied to the last sample processed.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, DspBlock output, {int? length})

Runs [length] samples of [input] (by default all of it) through the
processor, into [output]. Every block must hold at least [length] samples,
and an output may be an input block (in place). Returns the number of
samples written.

