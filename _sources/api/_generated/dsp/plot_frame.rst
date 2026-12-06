dsp.PlotFrame
=============

.. code-block:: dart

   class PlotFrame

One frame of a 2-D plot (`~plot`): every subplot's axes and values.

Read from a patcher with [PHandle.readPlot], or from a standalone
`dsp.PlotData` (`package:yse/dsp.dart`).

Constructors
------------

.. code-block:: dart

   PlotFrame({required this.points, required this.frameNumber, required this.subplots})

A frame of [subplots], each [points] values long.

Properties
----------

.. code-block:: dart

   final int points

How many values each subplot has.

.. code-block:: dart

   final int frameNumber

Counts the frames published, from 1: it goes up with every change of
data or settings.

.. code-block:: dart

   final List<PlotSubplot> subplots

The subplots, in inlet order.

Methods
-------

.. code-block:: dart

   String toString()

