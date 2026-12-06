dsp.PeakTracker
===============

.. code-block:: dart

   class PeakTracker extends DspProcessor

Tracks the peak of a signal since the last report: at every [interval]
(or on [take]) it reports the peak of the window and starts a new one.

The peak is a magnitude, or with [isSigned] the sample with the largest
magnitude, sign kept.

Mirrors the engine's `YSE::DSP::peakTracker`.

Constructors
------------

.. code-block:: dart

   PeakTracker()

A peak tracker that reports only on [take].

Properties
----------

.. code-block:: dart

   int get reports

Interval reports in the last process call.

.. code-block:: dart

   double get lastReport

The most recent report, from [take] or an interval; 0 before the first.

.. code-block:: dart

   double get peak

The peak of the running window, without ending it.

.. code-block:: dart

   double get interval

.. code-block:: dart

   set interval(double value)

The reporting interval in ms; 0 (the default) reports only on take.

.. code-block:: dart

   bool get isSigned

.. code-block:: dart

   set isSigned(bool value)

Whether the peak keeps its sample's sign rather than being a magnitude;
off by default.

Methods
-------

.. code-block:: dart

   int process(DspBlock input, {DspReports? reports, int? length})

Tracks the peak of [length] samples of [input] (by default all of it);
writes no samples.

[reports], when given, gets the positions of the interval reports and
as the values their peaks. [PeakTracker.reports] counts them either
way. Returns the number of samples taken.

.. code-block:: dart

   bool processSample(double input)

Takes one sample, [input]. Returns whether an interval report falls on
[input]; its peak is then [lastReport].

.. code-block:: dart

   double take()

Reports now: the running window's peak, starting a new window.

.. code-block:: dart

   void reset()

Starts a new window and forgets the last report and the reports.

