dsp.Tuning
==========

.. code-block:: dart

   class Tuning extends DspProcessor

The notes a [Retune] corrects toward: a scale of degrees in cents above
a base note, repeated every octave, of which any subset is enabled.

Degree 0 is the [base] note itself; [setNotes] sets the others, as a
Scala note list does. The base note is [base] semitones above C, in
equal temperament from the A at [standardPitch]. Only an enabled degree
([enable], [enabledMask], [midiNote]) is a target. A new tuning is the
chromatic scale on C, every note enabled, A at 440 Hz.

A tuning processes no samples: set it up, then copy it into a retune
with [Retune.setTuning].

Mirrors the engine's `YSE::DSP::tuning`.

Constructors
------------

.. code-block:: dart

   Tuning()

The chromatic scale on C, every note enabled, A at 440 Hz.

Static accessors
----------------

.. code-block:: dart

   static const int maxNotes

The most degrees a tuning has, degree 0 included.

Static methods
--------------

.. code-block:: dart

   static double ratioToCents(double ratio)

[ratio] in cents, `1200 log2(ratio)` (a ratio such as 9/8 as a Scala
degree); 0 for a ratio that is not a finite number above 0.

Properties
----------

.. code-block:: dart

   double get standardPitch

.. code-block:: dart

   set standardPitch(double value)

The A the base note is reckoned from, in Hz; 440 by default. At or below
0, or not finite: ignored.

.. code-block:: dart

   int get size

How many degrees the scale has, degree 0 (the base) included.

.. code-block:: dart

   int get base

.. code-block:: dart

   set base(int value)

The base note in semitones above C, taken mod 12 (0 C, 9 A, 11 B); 0 by
default.

.. code-block:: dart

   int get enabledMask

.. code-block:: dart

   set enabledMask(int value)

The enabled degrees as a mask, bit i for degree i; every bit by default.
Only an enabled degree is a target.

Methods
-------

.. code-block:: dart

   void setScale(Scale scale)

Sets the pitch classes of a music [Scale] (`package:yse/yse.dart`,
not `dsp.Scale`) as the degrees: base C, each of the scale's classes
a degree above it, all of them enabled, and C (degree 0) enabled only
when the scale has it. The standard pitch stays. Throws [StateError]
for a disposed scale.

.. code-block:: dart

   double? nearest(double cents)

The enabled pitch nearest [cents], both in cents from the standard
pitch, at any octave (the lower on a tie); null when no degree is
enabled or [cents] is not finite.

.. code-block:: dart

   void chromatic()

Sets the chromatic scale, every note enabled; the base and the standard
pitch stay.

.. code-block:: dart

   void setNotes(List<double> cents)

Sets the degrees above the base, in cents, as a Scala note list does
(`[200, 400, 500, 700, 900, 1100]` the major scale); values not strictly
between 0 and 1200 are skipped. The enabled notes stay.

.. code-block:: dart

   double note(int index)

Degree [index] in cents above the base; 0 for degree 0 and past the last.

.. code-block:: dart

   void enable(int index, bool on)

Enables degree [index] or not; an index of 64 or more is ignored.

.. code-block:: dart

   bool isEnabled(int index)

Whether degree [index] is a degree and enabled.

.. code-block:: dart

   void enableAll()

Enables every degree.

.. code-block:: dart

   void midiNote(int note, int velocity)

Enables (a [velocity] above 0) or disables the degree the note number
[note] falls on: `(note - base) mod size`.

