enum dsp.PlotFilter
===================

.. code-block:: dart

   enum PlotFilter

What the values of a [PlotSubplot] are.

Values match `YSE::DSP::plotData::FILTER` (see
`dsp/analysis/plotData.hpp`).

Values
------

.. _plot_filter.none:

``none``

   The values as they are.

.. _plot_filter.atodb:

``atodb``

   Every value converted from an amplitude to decibels.

Constructors
------------

.. code-block:: dart

   PlotFilter(this.native)

Static methods
--------------

.. code-block:: dart

   static PlotFilter fromNative(raw.YseDspPlotFilter native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspPlotFilter native

The raw FFI enum value used by the C ABI.

