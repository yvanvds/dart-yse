dsp.ScopeTrace
==============

.. code-block:: dart

   class ScopeTrace

One finished oscilloscope trace (`~scope`).

A trace is [points] points, each a pair: in [ScopeMode.waveform] the
minimum and maximum of the samples the point stands for, in
[ScopeMode.xy] the X sample and the Y sample beside it. [first] and
[second] hold the two halves of every pair; [mins] / [maxs] and [xs] /
[ys] are the same lists under the names that fit the mode.

Before the first trace finishes, [traceNumber] is 0 and the trace has
no points ([isEmpty]).

Read from a patcher with [PHandle.readScope], or from a standalone
`dsp.ScopeCapture` (`package:yse/dsp.dart`).

Constructors
------------

.. code-block:: dart

   ScopeTrace({required this.mode, required this.traceNumber, required this.first, required this.second})

A trace of `first.length` points.

Properties
----------

.. code-block:: dart

   final ScopeMode mode

What the points hold.

.. code-block:: dart

   final int traceNumber

Counts the traces the scope has finished, from 1; 0 before the first.
A host that sees the same number twice is looking at the same trace.

.. code-block:: dart

   final Float32List first

The first value of every point: the minimum, or X.

.. code-block:: dart

   final Float32List second

The second value of every point: the maximum, or Y.

.. code-block:: dart

   int get points

How many points the trace has.

.. code-block:: dart

   bool get isEmpty

Whether this is the empty trace a scope reports before its first.

.. code-block:: dart

   Float32List get mins

[first], named for [ScopeMode.waveform]: each point's minimum.

.. code-block:: dart

   Float32List get maxs

[second], named for [ScopeMode.waveform]: each point's maximum.

.. code-block:: dart

   Float32List get xs

[first], named for [ScopeMode.xy]: each point's X.

.. code-block:: dart

   Float32List get ys

[second], named for [ScopeMode.xy]: each point's Y.

Methods
-------

.. code-block:: dart

   String toString()

