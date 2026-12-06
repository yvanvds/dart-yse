dsp.PlotSubplot
===============

.. code-block:: dart

   class PlotSubplot

One subplot of a [PlotFrame]: its axes and its values.

Constructors
------------

.. code-block:: dart

   PlotSubplot({required this.domain, required this.range, required this.xOrigin, required this.yOrigin, required this.filter, required this.values})

A subplot showing [values].

Properties
----------

.. code-block:: dart

   final PlotAxis domain

The horizontal axis, 0 to 1 unless `definedomain` set it.

.. code-block:: dart

   final PlotAxis range

The vertical axis, -1 to 1 unless `definerange` set it.

.. code-block:: dart

   final double xOrigin

Where the vertical axis crosses the horizontal one.

.. code-block:: dart

   final double yOrigin

Where the horizontal axis crosses the vertical one.

.. code-block:: dart

   final PlotFilter filter

Whether [values] are shown as they are or in decibels.

.. code-block:: dart

   final Float32List values

The values, spread evenly across [domain].

Methods
-------

.. code-block:: dart

   String toString()

