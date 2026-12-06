dsp.LevelMeter
==============

.. code-block:: dart

   class LevelMeter extends DspProcessor

Measures the level of a signal for a meter: the peak or the RMS of
every [interval], smoothed by [attack] and [release] ballistics, with a
peak hold and a clip indicator. The meter owns the numbers; whoever
shows them does the drawing.

[read] takes one consistent [LevelReading], the reader side: it copies
the reading published at the end of the last call that changed it, and
never waits for the analysis.

Mirrors the engine's `YSE::DSP::levelMeter`.

Constructors
------------

.. code-block:: dart

   LevelMeter()

A peak meter with 20 ms windows and no ballistics.

Static accessors
----------------

.. code-block:: dart

   static const double silence

The reading of silence in dB, and the lowest one given: -200.

Static methods
--------------

.. code-block:: dart

   static ({double attack, double release, double offset}) ballisticsSettings(LevelBallistics standard)

The attack and release in ms and the offset in dB of [standard].

.. code-block:: dart

   static double position(double db, double floorDb, double ceilingDb)

Where [db] lies on a scale from [floorDb] (0) to [ceilingDb] (1): 0 at
or below the floor, above 1 past the ceiling; 0 for an empty scale or
NaN. For drawing a meter.

Properties
----------

.. code-block:: dart

   int get reports

Windows that ended in the last process call.

.. code-block:: dart

   double get level

The level after the ballistics, as an amplitude.

.. code-block:: dart

   double get levelDb

The level in dB, the offset included; -200 for silence.

.. code-block:: dart

   double get peakHold

The held peak, as an amplitude.

.. code-block:: dart

   double get peakHoldDb

The held peak in dB, the offset included; -200 for silence.

.. code-block:: dart

   bool get isClipped

Whether a sample above 1 in magnitude came by since the last [clear].

.. code-block:: dart

   LevelDetector get detector

.. code-block:: dart

   set detector(LevelDetector value)

What one window is worth; [LevelDetector.peak] by default. Applies from
the next window end.

.. code-block:: dart

   double get interval

.. code-block:: dart

   set interval(double value)

The update interval, the length of a window, in ms; 20 by default. Below
one sample is one sample; NaN is ignored.

.. code-block:: dart

   double get attack

.. code-block:: dart

   set attack(double value)

The attack time in ms, the time constant of a rising level; 0 (jump) by
default. Negative or NaN is 0.

.. code-block:: dart

   double get release

.. code-block:: dart

   set release(double value)

The release time in ms, the time constant of a falling level; 0 (jump) by
default. Negative or NaN is 0.

.. code-block:: dart

   double get hold

.. code-block:: dart

   set hold(double value)

How long the held peak stays, in ms; 0 (the held peak is the level) by
default. Negative or NaN is 0.

.. code-block:: dart

   double get offset

.. code-block:: dart

   set offset(double value)

The reference level in dBFS that reads 0 dB; 0 by default.

Methods
-------

.. code-block:: dart

   LevelReading read()

Reader side: the newest published reading. The meter publishes one at
the end of every call that can change it (the process calls,
[setLevel], [setLevelDb], [clear], [reset], setting [offset] and
[setBallistics]).

.. code-block:: dart

   bool processSample(double input)

Takes one sample, [input]. Returns whether a window ends on [input].

.. code-block:: dart

   int process(DspBlock input, {int? length})

Takes [length] samples of [input] (by default all of it). Every block must
hold at least [length] samples. Returns the number of samples taken.
[reports] then says how many windows ended in it.

.. code-block:: dart

   void setLevel(double amplitude)

Shows [amplitude] now, as if a window with that value had just ended: it
goes through the ballistics and the hold, and turns the clip indicator on
above 1. NaN is ignored.

.. code-block:: dart

   void setLevelDb(double db)

As [setLevel], from a reading in dB, the offset included.

.. code-block:: dart

   void clear()

Turns the clip indicator off and drops the held peak to the level.

.. code-block:: dart

   void reset()

Back to silence: the level, the hold, the clip indicator and the window
being measured. The settings stay.

.. code-block:: dart

   void setBallistics(LevelBallistics standard)

Sets the attack, release and offset of a standard meter.

