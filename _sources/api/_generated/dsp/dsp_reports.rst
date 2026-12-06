dsp.DspReports
==============

.. code-block:: dart

   class DspReports implements Finalizable

Where in a process call an analyser found something, in native memory
an analyser writes to: the sample positions, and for a [SpikeDetector]
or a [PeakTracker] a value with each.

Allocate one once and pass it to every process call, like a
[DspBlock]. The call writes the positions it found, in order, up to
[capacity], and [count] says how many it found in all, so [truncated]
tells you when the capacity was too small; [positions] and [values]
hold the first [length] of them. A position is a sample index into the
last call's input, which may span many 128-sample blocks.

The memory is freed when the reports and every view of them are
unreachable. There is no `dispose`.

Constructors
------------

.. code-block:: dart

   factory DspReports(int capacity)

Room for [capacity] reports, at least 1.

Properties
----------

.. code-block:: dart

   final int capacity

The most reports the memory holds.

.. code-block:: dart

   int get count

How many reports the last call that was given these found, written
or not; 0 before any.

.. code-block:: dart

   bool get truncated

Whether the last call found more than [capacity] reports, so only the
first [capacity] are in [positions].

.. code-block:: dart

   int get length

How many reports [positions] and [values] hold: [count], at most
[capacity].

.. code-block:: dart

   Uint32List get positions

The sample positions, in order: a view of the native memory, valid
until the next call that is given these reports.

.. code-block:: dart

   Float32List get values

The value with each position: the interval in ms of a
[SpikeDetector], the peak of a [PeakTracker]; 0 for the other
analysers. A view of the native memory, like [positions].

Methods
-------

.. code-block:: dart

   String toString()

