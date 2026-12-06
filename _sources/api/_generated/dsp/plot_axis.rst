dsp.PlotAxis
============

.. code-block:: dart

   class PlotAxis

One axis of a [PlotSubplot]: the span it shows and how it is spread.

Constructors
------------

.. code-block:: dart

   PlotAxis({required this.start, required this.end, required this.scale})

An axis from [start] to [end].

Properties
----------

.. code-block:: dart

   final double start

Where the axis starts.

.. code-block:: dart

   final double end

Where the axis ends.

.. code-block:: dart

   final PlotScale scale

Whether the axis is linear or logarithmic.

.. code-block:: dart

   int get hashCode

Methods
-------

.. code-block:: dart

   bool ==(Object other)

.. code-block:: dart

   String toString()

