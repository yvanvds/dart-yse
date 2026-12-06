enum dsp.PlotScale
==================

.. code-block:: dart

   enum PlotScale

How a [PlotAxis] is spread.

Values match `YSE::DSP::plotData::SCALE` (see
`dsp/analysis/plotData.hpp`).

Values
------

.. _plot_scale.linear:

``linear``

.. _plot_scale.log:

``log``

Constructors
------------

.. code-block:: dart

   PlotScale(this.native)

Static methods
--------------

.. code-block:: dart

   static PlotScale fromNative(raw.YseDspPlotScale native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspPlotScale native

The raw FFI enum value used by the C ABI.

