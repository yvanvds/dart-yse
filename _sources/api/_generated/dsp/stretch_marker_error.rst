enum dsp.StretchMarkerError
===========================

.. code-block:: dart

   enum StretchMarkerError

Why [TimeStretch.setMarkers] refused a marker list.

Values match `YSE::DSP::timeStretch::MARKER_ERROR`.

Values
------

.. _stretch_marker_error.ok:

``ok``

   Accepted.

.. _stretch_marker_error.notFinite:

``notFinite``

   A time is not a finite number.

.. _stretch_marker_error.negative:

``negative``

   A time is below 0.

.. _stretch_marker_error.sourceOrder:

``sourceOrder``

   A source time is not after the one before.

.. _stretch_marker_error.destinationOrder:

``destinationOrder``

   A destination time is not after the one before.

.. _stretch_marker_error.stretch:

``stretch``

   A segment's stretch is out of range.

.. _stretch_marker_error.pitch:

``pitch``

   A pitch is below 0 or not finite.

Constructors
------------

.. code-block:: dart

   StretchMarkerError(this.native)

Static methods
--------------

.. code-block:: dart

   static StretchMarkerError fromNative(raw.YseDspStretchMarkerError native)

Maps a raw C-side value to its Dart enum.

Properties
----------

.. code-block:: dart

   final raw.YseDspStretchMarkerError native

The raw FFI enum value used by the C ABI.

